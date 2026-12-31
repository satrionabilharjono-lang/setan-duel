--!nonstrict
--[[
	GERAK — otak gerakan badan. Murni hitungan (tidak menyentuh Instance), jadi bisa dites di luar Studio.

	Alur tiap frame:
	  1. Gerakan dasar (diam/jalan/lompat/melayang) dihitung dari kecepatan ASLI badan -> kaki tidak meluncur.
	  2. Kalau ada aksi (serang, tangkis, kena, ...), pose aksi mengambil alih.
	  3. Kaki Genderuwo & Pocong selalu dipasang ke tanah lewat IK, jadi menurunkan pinggul = lutut menekuk sendiri.
	  4. Setiap pergantian gerakan dihaluskan secara inersia: selisih pose lama->baru dilebur, tidak pernah lompat.

	Sudut pose = derajat {X, Y, Z}. X+ = angkat ke depan / condong ke belakang untuk badan,
	Y+ = putar ke kiri, Z+ = miring/angkat ke kanan. Lengan nol = lurus ke bawah.
]]
local RigSpec = require(script.Parent.RigSpec)
local Pose = require(script.Parent.Pose)

local Gerak = {}
Gerak.__index = Gerak

local rad, sin, cos, pi, abs, exp, sqrt = math.rad, math.sin, math.cos, math.pi, math.abs, math.exp, math.sqrt
local I = CFrame.identity
local V3 = Vector3.new
local MAKS_PUTAR = rad(1700) -- batas laju putar sendi per detik

-- urutan induk -> anak
Gerak.Sendi = {
	"LowerTorso", "UpperTorso", "Head",
	"RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightUpperLeg", "RightLowerLeg", "RightFoot",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
}
Gerak.Induk = {
	UpperTorso = "LowerTorso", Head = "UpperTorso",
	RightUpperArm = "UpperTorso", RightLowerArm = "RightUpperArm", RightHand = "RightLowerArm",
	LeftUpperArm = "UpperTorso", LeftLowerArm = "LeftUpperArm", LeftHand = "LeftLowerArm",
	RightUpperLeg = "LowerTorso", RightLowerLeg = "RightUpperLeg", RightFoot = "RightLowerLeg",
	LeftUpperLeg = "LowerTorso", LeftLowerLeg = "LeftUpperLeg", LeftFoot = "LeftLowerLeg",
}
local SINGKAT = {
	LowerTorso = "P", UpperTorso = "T", Head = "H",
	RightUpperArm = "RA", RightLowerArm = "RE", RightHand = "RH",
	LeftUpperArm = "LA", LeftLowerArm = "LE", LeftHand = "LH",
	RightUpperLeg = "RL", RightLowerLeg = "RK", RightFoot = "RF",
	LeftUpperLeg = "LL", LeftLowerLeg = "LK", LeftFoot = "LF",
}
local SALURAN = { "P", "T", "H", "RA", "RE", "RH", "LA", "LE", "LH", "RL", "RK", "RF", "LL", "LK", "LF", "O", "FR", "FL", "R" }
local ATAS = { P = true, T = true, H = true, RA = true, RE = true, RH = true, LA = true, LE = true, LH = true }

-- gerak susulan: {frekuensi Hz, redaman}. Redaman < 1 = lewat sedikit lalu kembali, seperti daging & kain sungguhan.
local SUSUL = {
	Berjalan = {
		UpperTorso = { 15, 0.85 }, Head = { 8, 0.6 },
		RightUpperArm = { 17, 0.85 }, LeftUpperArm = { 17, 0.85 }, RightLowerArm = { 12, 0.65 }, LeftLowerArm = { 12, 0.65 }, RightHand = { 8.5, 0.48 }, LeftHand = { 8.5, 0.48 },
	},
	Melayang = {
		UpperTorso = { 13, 0.8 }, Head = { 6.5, 0.55 },
		RightUpperArm = { 15, 0.8 }, LeftUpperArm = { 15, 0.8 }, RightLowerArm = { 10.5, 0.6 }, LeftLowerArm = { 10.5, 0.6 }, RightHand = { 7.5, 0.45 }, LeftHand = { 7.5, 0.45 },
		RightUpperLeg = { 4.2, 0.5 }, LeftUpperLeg = { 3.9, 0.5 }, RightLowerLeg = { 3.6, 0.42 }, LeftLowerLeg = { 3.3, 0.42 }, RightFoot = { 3.4, 0.4 }, LeftFoot = { 3.1, 0.4 },
	},
	Lompat = { UpperTorso = { 10, 0.6 }, Head = { 6.5, 0.45 } },
}
local MAKS_AYUN = rad(1500)

local function halus(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function satuan(v, cadangan)
	local m = v.Magnitude
	return m > 1e-5 and v / m or cadangan
end

-- orientasi tulang yang menunjuk ke `arah`, sumbu X sebisa mungkin tetap ke kanan badan
local function basis(arah, kanan)
	local up = -arah
	local x = kanan or V3(1, 0, 0)
	local r = x - up * x:Dot(up)
	r = satuan(r, V3(0, 0, 1))
	return CFrame.fromMatrix(Vector3.zero, r, up, r:Cross(up))
end

local function pegas(x, v, target, waktuParuh, dt) -- pegas teredam kritis
	local y = (4 * 0.69314718056) / (waktuParuh + 1e-5) / 2
	local j0 = x - target
	local j1 = v + j0 * y
	local e = exp(-y * dt)
	return e * (j0 + j1 * dt) + target, e * (v - j1 * y * dt)
end

------------------------------------------------------------------ kurva pose
local function siapkanKurva(kunci, siaga, akhir)
	-- kunci: { {p, pose}, ... } -> per saluran: daftar titik + kemiringan (PCHIP: mulus tanpa kebablasan)
	local hasil = {}
	for _, s in SALURAN do
		local d0 = siaga[s] or Pose.Nol
		local titik = { { 0, d0 } }
		for _, k in ipairs(kunci) do
			local v = k[2][s]
			if v then
				if k[1] <= 0 then
					titik[1] = { 0, v }
				else
					table.insert(titik, { k[1], v })
				end
			end
		end
		if titik[#titik][1] < akhir then
			table.insert(titik, { akhir, kunci.Tahan and titik[#titik][2] or d0 })
		end
		local n = #titik
		if n > 2 or titik[1][2] ~= titik[2][2] or titik[1][2] ~= d0 then
			local m = {}
			for i = 1, n do
				local a = {}
				for c = 1, 3 do
					if i == 1 or i == n then
						a[c] = 0
					else
						local h0, h1 = titik[i][1] - titik[i - 1][1], titik[i + 1][1] - titik[i][1]
						local d0_ = (titik[i][2][c] - titik[i - 1][2][c]) / h0
						local d1_ = (titik[i + 1][2][c] - titik[i][2][c]) / h1
						if d0_ * d1_ <= 0 then
							a[c] = 0
						else
							local w1, w2 = 2 * h1 + h0, h1 + 2 * h0
							a[c] = (w1 + w2) / (w1 / d0_ + w2 / d1_)
						end
					end
				end
				m[i] = a
			end
			hasil[s] = { titik = titik, m = m }
		else
			hasil[s] = { tetap = d0 }
		end
	end
	return hasil
end

local function bacaKurva(k, p)
	if k.tetap then
		return k.tetap
	end
	local t = k.titik
	local n = #t
	if p <= t[1][1] then
		return t[1][2]
	elseif p >= t[n][1] then
		return t[n][2]
	end
	local i = 1
	while p > t[i + 1][1] do
		i += 1
	end
	local a, b = t[i], t[i + 1]
	local h = b[1] - a[1]
	local u = (p - a[1]) / h
	local u2, u3 = u * u, u * u * u
	local h00, h10, h01, h11 = 2 * u3 - 3 * u2 + 1, u3 - 2 * u2 + u, -2 * u3 + 3 * u2, u3 - u2
	local ma, mb = k.m[i], k.m[i + 1]
	local o = {}
	for c = 1, 3 do
		o[c] = h00 * a[2][c] + h10 * h * ma[c] + h01 * b[2][c] + h11 * h * mb[c]
	end
	return o
end

------------------------------------------------------------------ objek
function Gerak.baru(nama, gaya)
	local spec = RigSpec[nama]
	local self = setmetatable({}, Gerak)
	self.nama = nama
	self.gaya = gaya
	self.spec = spec
	self.data = Pose.Karakter[nama]
	self.siaga = self.data.Siaga
	self.waktu = math.random() * 10
	self.v = Vector3.zero -- kecepatan lokal yang sudah dihaluskan
	self.dv = Vector3.zero
	self.fase = 0
	self.m = 0 -- 0 diam .. 1 jalan
	self.condong = Vector3.zero
	self.dcondong = Vector3.zero
	self.ayun = Vector3.zero -- ayunan kain/rambut
	self.dayun = Vector3.zero
	self.belok = 0
	self.dbelok = 0
	self.aksi = nil
	self.kurva = {}
	self.keluaran = {}
	self.selisih = {}
	self.hasil, self.laju = {}, {}
	self.blendT, self.blendLama = 1, 1
	self.pertama = true
	self.jejak = {} -- kejadian langkah kaki utk suara/debu
	self.denyut = 0
	-- orientasi diam tiap sendi
	local S = spec.Sendi
	local A = {}
	A.LowerTorso, A.UpperTorso, A.Head = I, I, I
	for _, s in { "Right", "Left" } do
		if self.data.LenganDiam then
			A[s .. "UpperArm"], A[s .. "LowerArm"], A[s .. "Hand"] = I, I, I
		else
			A[s .. "UpperArm"] = basis((S[s .. "LowerArm"] - S[s .. "UpperArm"]).Unit)
			A[s .. "LowerArm"] = basis((S[s .. "Hand"] - S[s .. "LowerArm"]).Unit)
			A[s .. "Hand"] = basis((spec.Ujung[s .. "Hand"] - S[s .. "Hand"]).Unit)
		end
		A[s .. "UpperLeg"] = basis((S[s .. "LowerLeg"] - S[s .. "UpperLeg"]).Unit)
		A[s .. "LowerLeg"] = basis((S[s .. "Foot"] - S[s .. "LowerLeg"]).Unit)
		A[s .. "Foot"] = I
	end
	self.Ainv, self.A = {}, A
	for k, c in A do
		self.Ainv[k] = c:Inverse()
	end
	self.pjg = {
		Right = { (S.RightLowerLeg - S.RightUpperLeg).Magnitude, (S.RightFoot - S.RightLowerLeg).Magnitude },
		Left = { (S.LeftLowerLeg - S.LeftUpperLeg).Magnitude, (S.LeftFoot - S.LeftLowerLeg).Magnitude },
	}
	for _, j in Gerak.Sendi do
		self.keluaran[j] = I
		self.selisih[j] = I
	end
	return self
end

function Gerak:_kurvaAksi(id, akhir)
	local kunciNama = id .. "|" .. akhir
	local k = self.kurva[kunciNama]
	if not k then
		local sumber = self.data[id] or Pose.Umum[id]
		if not sumber then
			return nil
		end
		if self.data.LenganDiam and not self.data[id] then -- lengan Pocong terikat di dalam kain
			local bersih = { Tahan = sumber.Tahan }
			for i, x in ipairs(sumber) do
				local q = table.clone(x[2])
				q.RA, q.RE, q.RH, q.LA, q.LE, q.LH = nil, nil, nil, nil, nil, nil
				bersih[i] = { x[1], q }
			end
			k = siapkanKurva(bersih, self.siaga, akhir)
		else
			k = siapkanKurva(sumber, self.siaga, akhir)
		end
		k.Info = sumber
		self.kurva[kunciNama] = k
	end
	return k
end

function Gerak:_mulaiBlend(lama)
	self.rekam = true
	self.blendLama = lama
	self.blendT = 0
end

--[[ main("Ringan1", {Kena = {0.24}, Selesai = 0.6, Lewat = 0.05, Arah = Vector3, Lama = ...})
	Garis waktu pose memakai angka p: 0 = mulai, 1 = pukulan pertama, 2 = pukulan kedua, ..., n+1 = selesai.
	Jadi kalau angka Kena di Config diubah, gerakannya ikut menyesuaikan. ]]
function Gerak:main(id, info)
	info = info or {}
	local tonggak = {}
	for _, t in (info.Kena or {}) do
		table.insert(tonggak, t)
	end
	table.insert(tonggak, info.Selesai or 0.5)
	local k = self:_kurvaAksi(id, #tonggak)
	if not k then
		return false
	end
	self.aksi = {
		id = id, kurva = k, tonggak = tonggak, t = 0, p = 0, beku = 0,
		arah = info.Arah, tahan = info.Tahan or k.Info.Tahan, bersih = false,
	}
	self:_mulaiBlend(info.Blend or 0.13)
	if (info.Lewat or 0) > 0 then
		self:_majuAksi(info.Lewat)
	end
	return true
end

function Gerak:stop(blend)
	if self.aksi then
		self.aksi = nil
		self:_mulaiBlend(blend or 0.24)
	end
end

function Gerak:beku(detik) -- hit-stop: pose berhenti sejenak lalu mengejar
	if self.aksi then
		self.aksi.beku = math.max(self.aksi.beku, detik)
	end
	self.bekuDasar = detik
end

function Gerak:sentak(kuat) -- getaran badan saat kena
	self.denyut = kuat
end

function Gerak:_majuAksi(dt)
	local a = self.aksi
	a.t += dt
	if a.beku > 0 then
		a.beku -= dt
		return
	end
	local n = #a.tonggak
	-- kejar tonggak berikutnya; laju p selalu kontinu sehingga hit-stop tidak menggeser waktu
	local i = math.floor(a.p + 1e-4) + 1
	local sisa = dt
	while i <= n and sisa > 0 do
		local tuju = a.tonggak[i]
		local waktuSisa = math.max(tuju - (a.t - sisa), 0)
		if waktuSisa <= sisa then
			a.p = i
			sisa -= waktuSisa
			i += 1
			if waktuSisa <= 0 and sisa <= 0 then
				break
			end
		else
			a.p += (i - a.p) * (sisa / waktuSisa)
			sisa = 0
		end
	end
	if a.t >= a.tonggak[n] and not a.tahan then
		self:stop(0.2)
	end
end

------------------------------------------------------------------ gerakan dasar
local function salin(p)
	local o = {}
	for _, s in SALURAN do
		local v = p[s] or Pose.Nol
		o[s] = { v[1], v[2], v[3] }
	end
	return o
end

function Gerak:_dasarBerjalan(dt, c)
	local v = self.v
	local laju = v.Magnitude
	local dir = laju > 0.05 and v / laju or V3(0, 0, -1)
	local depan, samping = -dir.Z, dir.X
	local S = 4.3 * abs(depan) + 2.5 * abs(samping)
	S *= (0.72 + 0.28 * math.clamp(laju / 10, 0, 1.2)) * (self.data.Langkah or 1)
	local lama = self.fase
	if laju > 0.35 then
		self.fase = (self.fase + laju / S * dt) % 1
	end
	local m = self.m
	local f = self.fase
	local d = 0.60
	local function kaki(ph)
		ph %= 1
		if ph < d then
			local u = ph / d
			local pitch = (u < 0.16 and (1 - u / 0.16) * 14 or 0) - (u > 0.72 and ((u - 0.72) / 0.28) ^ 2 * 30 or 0)
			return S * d * (0.5 - u), (u > 0.72 and ((u - 0.72) / 0.28) ^ 2 * 0.16 or 0), pitch
		end
		local u = (ph - d) / (1 - d)
		local e = halus(u) * 0.75 + u * 0.25
		return S * d * (e - 0.5), sin(pi * u ^ 0.85) * 0.62 + (1 - u) * 0.16, -30 * (1 - u) ^ 1.5 + 14 * u ^ 2
	end
	for i, s in { "FL", "FR" } do
		local ph = (f + (i == 2 and 0.5 or 0)) % 1
		local maju, naik, pitch = kaki(ph)
		c[s][1] += dir.X * maju * m
		c[s][3] += dir.Z * maju * m
		c[s][2] += naik * m
		self["pitch" .. s] = pitch * m * depan
		-- kejadian kaki menapak
		local phLama = (lama + (i == 2 and 0.5 or 0)) % 1
		if ph < phLama - 0.5 and m > 0.4 then
			table.insert(self.jejak, { sisi = i == 2 and "Right" or "Left", kuat = math.clamp(laju / 10, 0.3, 1.2) })
		end
	end
	local w = 2 * pi * f
	c.O[2] -= m * (0.10 + 0.13 * cos(2 * (w - 0.55)))
	c.O[1] -= m * 0.15 * cos(w - 2 * pi * 0.30)
	local ay = sin(w + 0.5)
	c.P[2] += m * 9 * ay * depan
	c.P[3] += m * 3.5 * cos(w - 1.9)
	c.P[1] -= m * 3 * depan
	c.T[2] -= m * 17 * ay * depan
	c.T[3] -= m * 4 * cos(w - 2.2)
	c.T[1] -= m * (4 * depan + 2.5 * cos(2 * w - 1.6))
	c.H[2] += m * 7 * ay * depan
	c.H[1] += m * (4 * depan + 2 * cos(2 * w - 2.4))
	c.H[3] += m * 2.5 * cos(w - 2.4)
	local ln = sin(w + 0.15)
	c.RA[1] += m * 24 * ln * depan
	c.LA[1] -= m * 24 * ln * depan
	c.RE[1] += m * (6 + 12 * sin(w - 0.6)) * abs(depan)
	c.LE[1] += m * (6 - 12 * sin(w - 0.6)) * abs(depan)
	c.RA[3] += m * 4
	c.LA[3] -= m * 4
	-- diam: napas berat + pindah tumpuan
	local t = self.waktu
	local q = 1 - m
	local n = sin(t * 1.75)
	c.O[2] += q * 0.045 * n
	c.O[1] += q * 0.07 * sin(t * 0.62)
	c.T[1] += q * 2.4 * n
	c.T[2] += q * 2.5 * sin(t * 0.62 + 0.6)
	c.H[1] -= q * 2.0 * sin(t * 1.75 - 0.5)
	c.H[2] += q * 4 * sin(t * 0.47)
	c.RA[1] += q * 2.5 * sin(t * 1.75 - 0.7)
	c.LA[1] += q * 2.5 * sin(t * 1.75 - 0.9)
	c.RA[3] += q * 2.2 * n
	c.LA[3] -= q * 2.2 * n
	c.RE[1] += q * 3 * sin(t * 1.75 - 1.2)
	c.LE[1] += q * 3 * sin(t * 1.75 - 1.4)
end

function Gerak:_dasarLompat(dt, c)
	local v = self.v
	local laju = v.Magnitude
	local dir = laju > 0.05 and v / laju or V3(0, 0, -1)
	local depan, samping = -dir.Z, dir.X
	local S = (3.5 + 1.0 * math.clamp((laju - 8) / 8, 0, 1)) * (0.45 + 0.55 * math.clamp(laju / 11, 0, 1))
	local d = 0.40
	local lama = self.fase
	if laju > 0.5 then
		self.fase = (self.fase + laju / S * dt) % 1
	elseif self.m < 0.05 then
		self.fase = 0.12
	end
	local m, f = self.m, self.fase
	local maju, y, tekan, udara
	if f < d then
		local u = f / d
		maju = S * d * (0.5 - u)
		local s = sin(pi * u)
		y = -0.46 * s * (1 - 0.25 * u)
		tekan, udara = s, 0
	else
		local u = (f - d) / (1 - d)
		maju = S * d * (halus(u) - 0.5)
		y = 1.12 * 4 * u * (1 - u)
		tekan, udara = 0, sin(pi * u)
	end
	self.menapak = f < d
	if lama < d and f >= d and m > 0.4 then
		table.insert(self.jejak, { sisi = "Lepas", kuat = 0.6 })
	elseif lama > 0.6 and f < d and m > 0.4 then
		table.insert(self.jejak, { sisi = "Mendarat", kuat = math.clamp(laju / 11, 0.4, 1) })
	end
	local naikKaki = f >= d and y or 0
	local uu = f >= d and (f - d) / (1 - d) or 0
	for _, s in { "FL", "FR" } do
		c[s][1] += dir.X * maju * m
		c[s][3] += dir.Z * maju * m
		c[s][2] += (naikKaki + udara * 0.16) * m
		self["pitch" .. s] = m * depan * (udara > 0 and (-26 * (1 - uu) ^ 1.3 + 16 * uu ^ 2) or 0)
	end
	c.O[2] += y * m
	-- badan menyusul: sedikit terlambat dari kaki supaya kain terasa berat
	local w = 2 * pi * f
	local tunda = sin(w - 0.55)
	c.P[1] -= m * depan * (5 + 7 * tekan - 8 * udara)
	c.T[1] -= m * (depan * 4 + 11 * sin(w - 0.2) * (f < d and 1 or 0.55))
	c.H[1] += m * (depan * 6 + 12 * tunda)
	c.P[3] -= m * samping * (6 + 5 * tekan)
	c.T[3] += m * samping * (3 + 6 * tunda)
	c.H[3] += m * samping * 5 * sin(w - 1)
	c.RA[3] += m * 7 * udara
	c.LA[3] -= m * 7 * udara
	-- diam: oleng pelan + kedutan
	local t = self.waktu
	local q = 1 - m
	c.O[2] += q * 0.03 * sin(t * 1.5)
	c.O[1] += q * 0.05 * sin(t * 0.9)
	c.P[3] += q * 1.6 * sin(t * 0.9)
	c.T[3] -= q * 2.6 * sin(t * 0.9 - 0.5)
	c.T[1] += q * 2.0 * sin(t * 1.5)
	c.T[2] += q * 3.0 * sin(t * 0.55)
	c.H[3] += q * 5 * sin(t * 0.7 + 1)
	c.H[2] += q * 6 * sin(t * 0.43)
	local kedut = math.max(0, sin(t * 0.83) - 0.965) * 28 -- sesekali kepala tersentak
	c.H[3] += q * kedut * 13 * sin(t * 31)
	c.H[2] += q * kedut * 9 * sin(t * 27)
	c.RA[1] += q * 4 * sin(t * 1.5)
	c.LA[1] += q * 4 * sin(t * 1.5 + 1)
end

function Gerak:_dasarMelayang(dt, c)
	local t = self.waktu
	local v = self.v
	local m = self.m
	local k = self.condong
	c.O[2] += 0.85 + 0.13 * sin(t * 1.7) + 0.05 * sin(t * 2.9) - 0.12 * m
	c.O[1] += 0.10 * sin(t * 0.85)
	c.O[3] += 0.08 * sin(t * 0.6)
	c.P[1] += v.Z * 1.35 + sin(t * 1.7) * 1.2
	c.P[3] -= v.X * 1.25
	c.P[2] += 3 * sin(t * 0.5)
	c.T[1] += v.Z * 0.45 + 2.2 * sin(t * 1.7 - 0.6)
	c.T[3] += v.X * 0.35 + 1.5 * sin(t * 0.85)
	c.T[2] += 3.5 * sin(t * 0.7 + 1)
	c.H[1] += -v.Z * 0.95 + 2.5 * sin(t * 1.7 - 1.1)
	c.H[3] += 6 * sin(t * 0.55) + v.X * 0.5
	c.H[2] += 4 * sin(t * 0.38)
	-- lengan terseret angin
	c.RA[1] += v.Z * 2.6 + 4 * sin(t * 1.3)
	c.LA[1] += v.Z * 2.6 + 4 * sin(t * 1.3 + 0.9)
	c.RA[3] += 3.5 * sin(t * 1.1) + math.max(0, -v.X) * 1.0
	c.LA[3] -= 3.5 * sin(t * 1.1 + 0.7) + math.max(0, v.X) * 1.0
	c.RE[1] += 5 * sin(t * 1.3 - 0.8)
	c.LE[1] += 5 * sin(t * 1.3 + 0.1)
	c.RH[1] += 9 * sin(t * 1.3 - 1.5)
	c.LH[1] += 9 * sin(t * 1.3 - 0.6)
	-- gaun: tertinggal dari gerakan, ujungnya paling lambat
	local a = self.ayun
	for i, s in { "R", "L" } do
		local o = i * 1.7
		c[s .. "L"][1] += math.clamp(a.Z * 1.35, -20, 18) + 4 * sin(t * 1.5 + o)
		c[s .. "L"][3] += math.clamp(-a.X * 1.4, -17, 17) + (i == 1 and 2 or -2) + 2.5 * sin(t * 1.2 + o)
		c[s .. "K"][1] += math.clamp(a.Z * 1.15 - abs(a.X) * 0.3, -24, 8) - 5 + 6 * sin(t * 1.5 + o - 1)
		c[s .. "K"][3] += math.clamp(-a.X * 1.2, -18, 18)
		c[s .. "F"][1] += -32 + 5 * sin(t * 1.5 + o - 1.6)
	end
end

------------------------------------------------------------------ langkah utama
local function e2c(e)
	return CFrame.fromEulerAnglesYXZ(rad(e[1]), rad(e[2]), rad(e[3]))
end

--[[ dt, kecepatan lokal (X kanan, Z belakang, stud/detik), laju putar (rad/detik)
	-> tabel transform per sendi (putaran relatif pose diam, dalam sumbu badan) ]]
function Gerak:langkah(dt, vLokal, lajuPutar, luar)
	dt = math.min(dt, 0.1)
	if self.bekuDasar and self.bekuDasar > 0 and not self.pertama then -- pose pertama selalu dihitung: penonton bisa masuk tepat saat hit-stop
		self.bekuDasar -= dt
		if self.aksi then
			self:_majuAksi(dt)
		end
		return self.hasil
	end
	self.waktu += dt
	local vl = V3(vLokal.X, 0, vLokal.Z)
	local x, dx = pegas(self.v.X, self.dv.X, vl.X, 0.055, dt)
	local z, dz = pegas(self.v.Z, self.dv.Z, vl.Z, 0.055, dt)
	self.v, self.dv = V3(x, 0, z), V3(dx, 0, dz)
	local laju = self.v.Magnitude
	local mt = halus(laju / 3.2)
	self.m += (mt - self.m) * (1 - exp(-dt * (mt > self.m and 13 or 9)))
	-- condong mengikuti percepatan (terasa berat saat mulai & berhenti)
	local cx, dcx = pegas(self.condong.X, self.dcondong.X, math.clamp(self.dv.X, -70, 70), 0.10, dt)
	local cz, dcz = pegas(self.condong.Z, self.dcondong.Z, math.clamp(self.dv.Z, -70, 70), 0.10, dt)
	self.condong, self.dcondong = V3(cx, 0, cz), V3(dcx, 0, dcz)
	local ax, dax = pegas(self.ayun.X, self.dayun.X, self.v.X, 0.20, dt)
	local az, daz = pegas(self.ayun.Z, self.dayun.Z, self.v.Z, 0.20, dt)
	self.ayun, self.dayun = V3(ax, 0, az), V3(dax, 0, daz)
	self.belok, self.dbelok = pegas(self.belok, self.dbelok, math.clamp(lajuPutar or 0, -8, 8), 0.12, dt)

	local c = salin(self.siaga)
	self.pitchFL, self.pitchFR = 0, 0
	if self.gaya == "Berjalan" then
		self:_dasarBerjalan(dt, c)
	elseif self.gaya == "Lompat" then
		self:_dasarLompat(dt, c)
	else
		self:_dasarMelayang(dt, c)
	end
	local berat = self.gaya == "Berjalan" and 0.20 or 0.26
	c.P[1] += self.condong.Z * berat
	c.P[3] -= self.condong.X * berat
	c.T[1] += self.condong.Z * berat * 0.7
	c.T[2] += self.belok * 2.2
	c.H[2] += self.belok * 3.4
	c.H[1] -= self.condong.Z * berat * 0.9

	if self.aksi then
		self:_majuAksi(dt)
	end
	local a = self.aksi
	if a then
		local inf = a.kurva.Info
		for _, s in SALURAN do
			if not inf.AtasSaja or ATAS[s] then
				local k = a.kurva[s]
				local nilai = bacaKurva(k, a.p)
				local dasar = c[s]
				if inf.AtasSaja then
					-- pertahankan ayunan jalan: tambahkan selisih gerakan dasar terhadap siaga
					local s0 = self.siaga[s] or Pose.Nol
					for i = 1, 3 do
						dasar[i] = nilai[i] + (dasar[i] - s0[i]) * 0.45
					end
				elseif self.gaya == "Melayang" and (s == "RL" or s == "RK" or s == "RF" or s == "LL" or s == "LK" or s == "LF") then
					local s0 = self.siaga[s] or Pose.Nol
					for i = 1, 3 do
						dasar[i] += nilai[i] - s0[i] -- gaun tetap berkibar saat menyerang
					end
				else
					for i = 1, 3 do
						dasar[i] = nilai[i]
					end
				end
			end
		end
		if not inf.AtasSaja then
			self.pitchFL, self.pitchFR = 0, 0
			if self.gaya == "Melayang" then
				c.O[2] += 0.85 + 0.06 * sin(self.waktu * 1.7)
			end
		end
		if a.arah and inf.Arah then -- elak / kena: badan miring sesuai arah
			local g = math.sin(math.clamp(a.p, 0, 1) * pi)
			c.P[1] += a.arah.Z * inf.Arah * g
			c.P[3] -= a.arah.X * inf.Arah * g
			c.T[1] += a.arah.Z * inf.Arah * 0.5 * g
			c.T[3] -= a.arah.X * inf.Arah * 0.35 * g
		end
	end
	if self.denyut > 0.01 then
		self.denyut *= exp(-dt * 11)
		local g = self.denyut
		c.O[1] += 0.11 * g * sin(self.waktu * 95)
		c.O[3] += 0.09 * g * sin(self.waktu * 83 + 1)
		c.T[2] += 5 * g * sin(self.waktu * 71)
	end

	local kaku = self.data.Kaku
	if kaku then -- badan kayu: lengkungan badan dipindah ke pinggul
		for i = 1, 3 do
			c.P[i] += c.T[i] * (1 - kaku) * 0.55
			c.T[i] *= kaku
			c.H[i] *= kaku
		end
	end

	-- pose -> orientasi global -> putaran relatif
	local G, M, tuju = {}, {}, {}
	local O = V3(c.O[1], c.O[2], c.O[3])
	for _, j in Gerak.Sendi do
		local ind = Gerak.Induk[j]
		local L = e2c(c[SINGKAT[j]])
		G[j] = ind and G[ind] * L or L
	end
	if self.gaya ~= "Melayang" then
		self:_ik(G, c, O)
	end
	for _, j in Gerak.Sendi do
		M[j] = G[j] * self.Ainv[j]
		local ind = Gerak.Induk[j]
		if ind then
			tuju[j] = M[ind]:Inverse() * M[j]
		else
			-- R = putaran seluruh badan (jatuh, salto, berputar) dengan poros di tanah / di tengah badan
			local poros = V3(0, (self.gaya == "Melayang" and not (a and a.kurva.Info.PorosTanah)) and 0 or self.spec.Bawah, 0)
			tuju[j] = CFrame.new(poros) * e2c(c.R) * CFrame.new(-poros) * CFrame.new(O) * M[j]
		end
	end
	if luar then -- sendi yang digerakkan animasi buatan sendiri (Animator) tidak ditimpa
		for j, cf in luar do
			tuju[j] = cf
		end
	end
	return self:_susul(dt, self:_lebur(dt, tuju), luar)
end

-- haluskan pergantian (juga dipakai untuk animasi buatan sendiri)
function Gerak:_lebur(dt, tuju)
	local keluar = self.keluaran
	if self.rekam then
		self.rekam = false
		for _, j in Gerak.Sendi do
			self.selisih[j] = tuju[j]:Inverse() * keluar[j]
		end
	end
	local s = 0
	if self.blendT < self.blendLama then
		self.blendT += dt
		local u = math.clamp(self.blendT / self.blendLama, 0, 1)
		s = 1 - u * u * u * (u * (u * 6 - 15) + 10)
	end
	local maks = self.pertama and math.huge or MAKS_PUTAR * dt
	self.pertama = false
	for _, j in Gerak.Sendi do
		local baru = s > 0 and tuju[j] * I:Lerp(self.selisih[j], s) or tuju[j]
		if j ~= "LowerTorso" then -- rem: tidak ada sendi yang boleh melompat dalam satu frame
			local beda = keluar[j]:Inverse() * baru
			local _, sudut = beda:ToAxisAngle()
			if sudut > maks then
				baru = keluar[j]:Lerp(baru, maks / sudut)
			end
		end
		keluar[j] = baru
	end
	return keluar
end

-- tiap sendi mengejar posenya lewat pegas: ujung badan (tangan, kepala, gaun) sedikit menyusul dan berayun
function Gerak:_susul(dt, tuju, luar)
	local S = SUSUL[self.gaya]
	local hasil = self.hasil
	local n = math.clamp(math.ceil(dt * 200), 1, 8)
	local h = dt / n
	for _, j in Gerak.Sendi do
		local p = S[j]
		local t = tuju[j]
		if not p or not hasil[j] or (luar and luar[j]) then
			hasil[j] = t
			self.laju[j] = Vector3.zero
		else
			local q, w = hasil[j], self.laju[j]
			local w0 = 2 * pi * p[1]
			local k, c = w0 * w0, 2 * p[2] * w0
			for _ = 1, n do
				local sumbu, sudut = (t * q:Inverse()):ToAxisAngle()
				if sudut > 1e-4 then
					w += sumbu * (sudut * k * h)
				end
				w *= 1 / (1 + c * h)
				local m = w.Magnitude
				if m > MAKS_AYUN then
					w *= MAKS_AYUN / m
					m = MAKS_AYUN
				end
				if m > 1e-4 then
					q = CFrame.fromAxisAngle(w / m, m * h) * q
				end
			end
			hasil[j], self.laju[j] = q:Orthonormalize(), w
		end
	end
	return hasil
end

function Gerak:_ik(G, c, O)
	local S = self.spec.Sendi
	local pinggul = G.LowerTorso
	for _, s in { "Right", "Left" } do
		local f = c[s == "Right" and "FR" or "FL"]
		local pitch = self[s == "Right" and "pitchFR" or "pitchFL"]
		local hip = O + pinggul * S[s .. "UpperLeg"]
		local pergelangan = S[s .. "Foot"] + V3(f[1], f[2], f[3])
		-- jinjit memutar di ujung kaki, bukan di pergelangan
		local l1, l2 = self.pjg[s][1], self.pjg[s][2]
		local ke = pergelangan - hip
		local jarak = ke.Magnitude
		local maks = (l1 + l2) * 0.998
		local n = satuan(ke, V3(0, -1, 0))
		-- lutut melambat sebelum lurus penuh, jadi tidak menyentak saat kaki terentang
		local lembut = maks * 0.95
		local d = jarak
		if d > lembut then
			d = lembut + (maks - lembut) * (1 - exp(-(jarak - lembut) / (maks - lembut)))
		end
		d = math.max(d, abs(l1 - l2) + 0.15)
		local kutub = (pinggul * V3(s == "Right" and 0.12 or -0.12, 0, -1))
		kutub = satuan(kutub - n * kutub:Dot(n), V3(0, 0, -1))
		local ca = math.clamp((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1)
		local dirU = n * ca + kutub * sqrt(1 - ca * ca)
		local lutut = hip + dirU * l1
		local dirL = satuan(hip + n * d - lutut, V3(0, -1, 0))
		local kanan = kutub:Cross(V3(0, 1, 0))
		kanan = satuan(kanan, V3(1, 0, 0))
		G[s .. "UpperLeg"] = basis(dirU, kanan)
		G[s .. "LowerLeg"] = basis(dirL, kanan)
		local e = c[s == "Right" and "RF" or "LF"]
		local lebih = jarak > maks and 0 or 0
		G[s .. "Foot"] = CFrame.fromEulerAnglesYXZ(rad(e[1] + pitch + lebih), rad(e[2]), rad(e[3]))
	end
end

-- letak sendi terhadap akar badan. Sumbunya: -Y searah tulang (tangan), -Z depan. Dipakai untuk senjata & efek.
function Gerak:letak(j)
	local S, h = self.spec.Sendi, self.hasil
	local rantai = {}
	local k = j
	while k do
		table.insert(rantai, 1, k)
		k = Gerak.Induk[k]
	end
	local cf = I
	for _, n in rantai do
		local ind = Gerak.Induk[n]
		cf = cf * CFrame.new(ind and S[n] - S[ind] or S[n]) * (h[n] or I)
	end
	return cf * self.A[j]
end

function Gerak:ambilJejak()
	local j = self.jejak
	if #j > 0 then
		self.jejak = {}
	end
	return j
end

return Gerak
