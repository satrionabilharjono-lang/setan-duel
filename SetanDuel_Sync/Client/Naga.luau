--!nonstrict
--[[
	NAGA — naga petir milik Zeus (biru) dan Hades (merah). Muncul dari awan, melingkar di langit, lalu menukik menyambar lawan.
	Kepala, ruas badan, dan ekornya mesh (ReplicatedStorage > ModelKarakter > AlatSkill). Badannya mengikuti jejak kepala, jadi selalu meliuk halus.
	Hanya tampilan. Di HP ruasnya lebih sedikit dan tanpa petir tambahan.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Efek = require(script.Parent.Efek)
local Kantor = require(script.Parent.Kantor)
local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local PUTIH = Color3.new(1, 1, 1)
local Naga = {}
local PUSAT = { NagaKepala = V3(0.008, 0.591, 0.194), NagaMata = V3(-0.001, 0.355, -0.421), NagaRuas = V3(0, 0.2145, 0), NagaEkor = V3(-0.004, 0, 0.639) }
local UKURAN = { NagaKepala = V3(2.038, 2.521, 4.335), NagaMata = V3(1.082, 0.142, 0.271), NagaRuas = V3(1.39, 1.536, 1.24), NagaEkor = V3(0.842, 0.992, 2.759) }

local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local function potong(nama, induk, warna, bahan)
	local g = ReplicatedStorage:FindFirstChild("ModelKarakter")
	g = g and g:FindFirstChild("AlatSkill")
	local asal = g and g:FindFirstChild(nama, true)
	local p
	if asal and asal:IsA("MeshPart") then
		p = asal:Clone()
		p:ClearAllChildren()
	else -- mesh belum ada: balok pengganti supaya jurusnya tetap terbaca
		p = Instance.new("Part")
	end
	p.Name, p.Color, p.Material = nama, warna, bahan
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = CF(0, -500, 0)
	p.Parent = induk
	return p
end
--[[ jalur(u) -> titik kepala untuk u = 0..1. o = { jalur, lama, warna, inti, skala, saat = { { u, fungsi(titik) }, ... } } ]]
function Naga.terbang(o)
	local ringan = Efek.padat < 0.6
	local m = Instance.new("Model")
	m.Name = "NagaPetir"
	local S = o.skala or 1.5
	local inti, warna = o.inti or o.warna:Lerp(PUTIH, 0.62), o.warna
	local gelap = warna:Lerp(Color3.new(0, 0, 0), 0.42) -- ruas menyala diredam supaya sisiknya tidak hilang ditelan silau
	local N = ringan and 13 or 24
	local JARAK = (ringan and 1.75 or 1.02) * S
	local badan = {}
	local function tambah(nama, skala, w, bahan)
		local p = potong(nama, m, w, bahan)
		p.Size = UKURAN[nama] * skala
		return { p = p, geser = CF(PUSAT[nama] * skala), skala = skala }
	end
	local kepala = tambah("NagaKepala", S, warna:Lerp(PUTIH, 0.25), Enum.Material.SmoothPlastic) -- bukan Neon: rahang, tanduk, dan taringnya harus terbaca
	local mata = tambah("NagaMata", S * 1.02, Color3.fromRGB(255, 252, 226), Enum.Material.Neon)
	for i = 1, N do
		local u = i / N
		local k = S * (0.92 + 0.35 * sin(math.min(u * 1.5, 1) * pi) - 0.55 * u ^ 2)
		badan[i] = tambah(i == N and "NagaEkor" or "NagaRuas", k, i % 2 == 0 and warna:Lerp(PUTIH, 0.12) or gelap, i % 2 == 0 and Enum.Material.SmoothPlastic or Enum.Material.Neon)
		if ringan and i < N then
			badan[i].p.Size *= V3(1, 1, 1.7)
		end
	end
	local lampu = Instance.new("PointLight")
	lampu.Color, lampu.Range, lampu.Brightness = warna, 34, 5
	local depanMuka = Instance.new("Attachment") -- lampu di depan atas moncong: wajahnya tersorot
	depanMuka.Position, depanMuka.Parent = V3(0, 2.2, -3.4) * S, kepala.p
	lampu.Parent = depanMuka
	local ekor = {}
	for i, w in { 1.5, 0.6 } do -- jejak cahaya di sepanjang badan
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = V3(0, w * S * 0.5, 0), V3(0, -w * S * 0.5, 0)
		a.Parent, b.Parent = kepala.p, kepala.p
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1, t.FaceCamera, t.Lifetime, t.MinLength = a, b, true, i == 1 and 0.55 or 0.8, 0.1
		t.LightEmission, t.Brightness = 1, i == 1 and 0.7 or 1.3
		t.Color = ColorSequence.new(i == 1 and warna or inti, warna)
		t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, i == 1 and 0.86 or 0.62), NumberSequenceKeypoint.new(1, 1) })
		t.WidthScale = NumberSequence.new(1, 0.2)
		t.Parent = kepala.p
		ekor[i] = t
	end
	m.Parent = Efek.wadah
	local jejak = {} -- titik yang sudah dilewati kepala, terbaru di depan
	for i = 0, 60 do -- ekornya datang dari arah awal
		local a, b = o.jalur(0), o.jalur(0.02)
		local d = (b - a).Magnitude > 0.01 and (b - a).Unit or Vector3.xAxis
		jejak[i + 1] = a - d * (i * JARAK * 0.6)
	end
	local sudah, petirLalu = {}, 0
	local ATAS = Vector3.yAxis
	Kantor.tiapFrame(o.lama + 0.55, function(_, t)
		local u = math.clamp(t / o.lama, 0, 1)
		local pos = o.jalur(u)
		if (pos - jejak[1]).Magnitude > 0.12 then
			table.insert(jejak, 1, pos)
			if #jejak > 420 then
				table.remove(jejak)
			end
		end
		local lenyap = halus(o.lama - 0.02, o.lama + 0.5, t)
		local muncul = halus(0, 0.1, u)
		-- telusuri jejak: tiap ruas berjarak sama di sepanjang jalur
		local i, sisa, lalu = 2, 0, jejak[1]
		local function mundur(jarak)
			sisa += jarak
			while i <= #jejak do
				local d = (jejak[i] - lalu).Magnitude
				if d >= sisa then
					lalu = lalu:Lerp(jejak[i], d > 1e-4 and sisa / d or 0)
					sisa = 0
					return lalu
				end
				sisa -= d
				lalu = jejak[i]
				i += 1
			end
			return lalu
		end
		local depan = o.jalur(math.min(u + 0.015, 1)) - o.jalur(math.max(u - 0.015, 0))
		depan = depan.Magnitude > 0.01 and depan.Unit or Vector3.zAxis
		local function hadap(titik, arah, putarZ)
			if arah.Magnitude < 1e-3 then
				arah = Vector3.zAxis
			end
			local a = math.abs(arah.Unit.Y) > 0.97 and Vector3.xAxis or ATAS
			return CFrame.lookAt(titik, titik + arah, a) * SUDUT(0, 0, putarZ)
		end
		local ck = hadap(pos, depan, 0.18 * sin(t * 6)) * SUDUT(rad(6 * sin(t * 9)), 0, 0)
		local kedip = 0.05 + 0.14 * math.abs(sin(t * 23) * sin(t * 13))
		for _, b in { kepala, mata } do
			b.p.CFrame = ck * b.geser
			b.p.Transparency = math.max(1 - muncul, lenyap)
		end
		local sebelum = pos
		for n, b in badan do
			local q = mundur(n == 1 and JARAK * 1.25 or JARAK)
			local goyang = V3(sin(t * 7 - n * 0.55), cos(t * 6 - n * 0.5), sin(t * 5 - n * 0.6)) * (0.16 * S * math.min(n / 4, 1))
			q += goyang
			b.p.CFrame = hadap(q, sebelum - q, 0) * b.geser
			b.p.Transparency = math.max(1 - muncul, lenyap, kedip * (n % 3 == 0 and 1.6 or 1))
			sebelum = q
		end
		lampu.Brightness = 5 * (1 - lenyap) * (0.8 + 0.4 * sin(t * 31))
		if not ringan and t - petirLalu > 0.07 and lenyap < 0.3 then
			petirLalu = t
			local p = badan[math.random(1, N - 1)].p.Position
			Efek.petir(p, p + V3(math.random() - 0.5, math.random() - 0.7, math.random() - 0.5) * 7 * S, warna, 0.09 * S, 0.18, 0)
		end
		for k, s in o.saat or {} do
			if not sudah[k] and u >= s[1] then
				sudah[k] = true
				s[2](pos)
			end
		end
	end, function()
		m:Destroy()
	end)
end
-- melingkar di atas pusat, lalu menukik ke tujuan. tujuan() dibaca terus supaya tetap mengikuti lawan
function Naga.menukik(pusat, tujuan, tinggi, putaran, uTukik, sudutAwal)
	return function(u)
		if u < uTukik then
			local v = u / uTukik
			local a = (sudutAwal or 0) + v * putaran * 2 * pi
			local r = 9.5 - 3 * v
			return pusat + V3(cos(a) * r, tinggi + 4 * (1 - v) + 1.3 * sin(a * 2), sin(a) * r)
		end
		local v = (u - uTukik) / (1 - uTukik)
		local a = (sudutAwal or 0) + putaran * 2 * pi
		local dari = pusat + V3(cos(a) * 6.5, tinggi + 1.3 * sin(a * 2), sin(a) * 6.5)
		local singgung = V3(-sin(a), 0.25, cos(a)) * 8
		local ke = tujuan()
		local p1, p2 = dari + singgung, ke + V3(0, 8.5, 0)
		local e = v * v * (1.6 - 0.6 * v)
		local w = 1 - e
		return dari * (w * w * w) + p1 * (3 * w * w * e) + p2 * (3 * w * e * e) + ke * (e * e * e)
	end
end
return Naga
