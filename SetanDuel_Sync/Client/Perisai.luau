--!nonstrict
--[[
	PERISAI — tanda ketahanan tangkisan. Makin sering tangkisan kena pukul (postur naik), retaknya makin panjang dan warnanya
	makin merah, sampai pecah berhamburan. Dipakai di tiga tempat: HUD bawah (PC), tombol TANGKIS (HP), dan di depan badan
	kedua petarung saat menahan. Digambar dari potongan kecil di dalam ViewportFrame, jadi tidak perlu gambar unggahan.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Hemat = require(script.Parent.Hemat)
local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles
local clamp, sin, cos = math.clamp, math.sin, math.cos
-- dibuat oleh alat/perisai.py. Ukuran: tinggi 2,18 dan lebar 1,64; pusat retak di (0.1, 0.18)
local SEL = {
	{ { -0.237, 0.198 }, { 0.025, 0.537 }, { 0.356, 0.326 }, { 0.343, -0.000 }, { 0.080, -0.110 }, { -0.224, 0.093 } },
	{ { -0.800, 0.800 }, { -0.400, 0.920 }, { -0.039, 0.992 }, { 0.025, 0.537 }, { -0.237, 0.198 }, { -0.811, 0.499 } },
	{ { -0.039, 0.992 }, { 0.000, 1.000 }, { 0.400, 0.920 }, { 0.800, 0.800 }, { 0.809, 0.543 }, { 0.356, 0.326 }, { 0.025, 0.537 } },
	{ { 0.809, 0.543 }, { 0.820, 0.250 }, { 0.740, -0.220 }, { 0.726, -0.250 }, { 0.343, -0.000 }, { 0.356, 0.326 } },
	{ { 0.726, -0.250 }, { 0.541, -0.637 }, { 0.032, -0.495 }, { 0.080, -0.110 }, { 0.343, -0.000 } },
	{ { -0.588, -0.314 }, { -0.224, 0.093 }, { 0.080, -0.110 }, { 0.032, -0.495 }, { -0.050, -0.544 } },
	{ { -0.237, 0.198 }, { -0.224, 0.093 }, { -0.588, -0.314 }, { -0.683, -0.339 }, { -0.740, -0.220 }, { -0.820, 0.250 }, { -0.811, 0.499 } },
	{ { 0.541, -0.637 }, { 0.520, -0.680 }, { 0.260, -0.980 }, { 0.000, -1.180 }, { -0.183, -1.039 }, { -0.050, -0.544 }, { 0.032, -0.495 } },
	{ { -0.183, -1.039 }, { -0.260, -0.980 }, { -0.520, -0.680 }, { -0.683, -0.339 }, { -0.588, -0.314 }, { -0.050, -0.544 } },
}
local RETAK = { -- { ambang mulai (0..1), dari x, y, tengah x, y, ke x, y }
	{ 0.040, 0.356, 0.326, 0.389, 0.161, 0.343, -0.000 },
	{ 0.106, 0.080, -0.110, -0.075, -0.012, -0.224, 0.093 },
	{ 0.163, 0.080, -0.110, 0.198, -0.023, 0.343, -0.000 },
	{ 0.217, 0.356, 0.326, 0.179, 0.413, 0.025, 0.537 },
	{ 0.270, -0.237, 0.198, -0.124, 0.381, 0.025, 0.537 },
	{ 0.321, -0.224, 0.093, -0.223, 0.147, -0.237, 0.198 },
	{ 0.371, 0.080, -0.110, 0.104, -0.308, 0.032, -0.495 },
	{ 0.420, 0.343, -0.000, 0.502, -0.174, 0.726, -0.250 },
	{ 0.469, 0.356, 0.326, 0.597, 0.405, 0.809, 0.543 },
	{ 0.517, -0.224, 0.093, -0.413, -0.104, -0.588, -0.314 },
	{ 0.564, 0.025, 0.537, -0.040, 0.760, -0.039, 0.992 },
	{ 0.611, -0.237, 0.198, -0.500, 0.394, -0.811, 0.499 },
	{ 0.658, 0.032, -0.495, -0.004, -0.527, -0.050, -0.544 },
	{ 0.704, -0.050, -0.544, -0.348, -0.497, -0.588, -0.314 },
	{ 0.749, 0.032, -0.495, 0.274, -0.610, 0.541, -0.637 },
	{ 0.795, -0.588, -0.314, -0.635, -0.329, -0.683, -0.339 },
	{ 0.840, -0.050, -0.544, -0.180, -0.775, -0.183, -1.039 },
}
local TEPI = { { -0.80, 0.80 }, { -0.40, 0.92 }, { 0.00, 1.00 }, { 0.40, 0.92 }, { 0.80, 0.80 }, { 0.82, 0.25 }, { 0.74, -0.22 }, { 0.52, -0.68 }, { 0.26, -0.98 }, { 0.00, -1.18 }, { -0.26, -0.98 }, { -0.52, -0.68 }, { -0.74, -0.22 }, { -0.82, 0.25 } }

local EMAS, MERAH = Color3.fromRGB(206, 150, 62), Color3.fromRGB(190, 52, 38)
local TEPI_EMAS, TEPI_MERAH = Color3.fromRGB(255, 218, 138), Color3.fromRGB(255, 112, 84)
local BARA, BARA_PANAS = Color3.fromRGB(255, 196, 96), Color3.fromRGB(255, 78, 44)
local PUTIH, GELAP = Color3.new(1, 1, 1), Color3.fromRGB(24, 13, 10)
local TEBAL = 0.16
local PULIH, HAMBUR = 0.38, 0.75 -- detik
local Perisai = {}
Perisai.__index = Perisai

local function bagian(induk, kelas, bahan)
	local p = Instance.new(kelas)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material = bahan or Enum.Material.SmoothPlastic
	p.Parent = induk
	return p
end
-- satu segitiga = dua baji siku-siku yang bertemu di garis tingginya
local function segitiga(induk, a, b, c, daftar)
	local ab, ac, bc = b - a, c - a, c - b
	local d1, d2, d3 = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if d1 > d2 and d1 > d3 then
		c, a = a, c
	elseif d2 > d3 and d2 > d1 then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local kanan = ac:Cross(ab).Unit
	local naik = bc:Cross(kanan).Unit
	local balik = bc.Unit
	local tinggi = math.abs(ab:Dot(naik))
	for k = 1, 2 do
		local sisi = k == 1 and ab or ac
		local lebar = math.abs(sisi:Dot(balik))
		if lebar > 0.004 and tinggi > 0.004 then
			local w = bagian(induk, "WedgePart")
			w.Size = V3(TEBAL, tinggi, lebar)
			local tengah = (a + (k == 1 and b or c)) / 2
			local cf = CFrame.fromMatrix(tengah, k == 1 and kanan or -kanan, naik, k == 1 and balik or -balik)
			w.CFrame = cf
			table.insert(daftar, { w, cf })
		end
	end
end
local function batang(p, a, b, tebal, dalam, z) -- balok tipis dari a ke b
	local d = b - a
	p.Size = V3(tebal, d.Magnitude + tebal * 0.7, dalam)
	p.CFrame = CF((a.X + b.X) / 2, (a.Y + b.Y) / 2, z) * SUDUT(0, 0, math.atan2(-d.X, d.Y))
end

-- o.isi: bagian tinggi bingkai yang terisi perisai (sisanya ruang untuk pecahan), o.tembus: tembus pandang gambar
function Perisai.baru(induk, o)
	local vp = Instance.new("ViewportFrame")
	vp.Name = "Perisai"
	vp.BackgroundTransparency = 1
	vp.Size = UDim2.fromScale(1, 1)
	vp.Ambient, vp.LightColor, vp.LightDirection = Color3.fromRGB(196, 188, 184), Color3.fromRGB(120, 112, 100), V3(-0.5, -0.8, -0.9)
	vp.ImageTransparency = o.tembus or 0
	vp.ZIndex = o.z or 1
	local kam = Instance.new("Camera")
	kam.FieldOfView = 14
	kam.Parent = vp
	vp.CurrentCamera = kam
	local S = setmetatable({ vp = vp, kam = kam, tembus = o.tembus or 0, jarak = 2.18 / o.isi / 2 / math.tan(math.rad(7)), r = 0, tuju = 0, sentak = 0, silau = 0, sel = {}, retak = {}, tepi = {}, keadaan = "Utuh", t = 0 }, Perisai)
	for i, titik in SEL do
		local s = { potong = {}, terang = 0.86 + 0.075 * ((i * 5) % 4) }
		local cx, cy = 0, 0
		for _, q in titik do
			cx += q[1] / #titik
			cy += q[2] / #titik
		end
		s.pusat = V3(cx, cy, 0)
		local arah = V3(cx - 0.1, cy - 0.18, 0)
		s.arah = arah.Magnitude > 0.05 and arah.Unit or V3(0.2, 0.3, 0)
		for k = 2, #titik - 1 do
			segitiga(vp, V3(titik[1][1], titik[1][2], 0), V3(titik[k][1], titik[k][2], 0), V3(titik[k + 1][1], titik[k + 1][2], 0), s.potong)
		end
		S.sel[i] = s
	end
	for i, a in TEPI do
		local b = TEPI[i % #TEPI + 1]
		local p = bagian(vp, "Part")
		batang(p, V3(a[1], a[2], 0), V3(b[1], b[2], 0), 0.1, 0.3, 0.02)
		S.tepi[i] = p
	end
	for i, k in RETAK do
		S.retak[i] = { k, bagian(vp, "Part"), bagian(vp, "Part"), bagian(vp, "Part", Enum.Material.Neon), bagian(vp, "Part", Enum.Material.Neon) }
	end
	S:_kamera()
	S:_warna()
	S:_retak()
	vp.Parent = induk
	return S
end

function Perisai:_kamera()
	local g = self.sentak
	local x, y = 0, 0
	if g > 0.01 then
		x, y = sin(self.t * 71) * 0.09 * g, cos(self.t * 57) * 0.06 * g
	end
	self.kam.CFrame = CF(x, -0.09 + y, self.jarak * (1 - 0.09 * g))
end
function Perisai:_warna()
	local r = self.r
	local dasar = EMAS:Lerp(MERAH, clamp((r - 0.25) / 0.7, 0, 1))
	for _, s in self.sel do
		local w = dasar:Lerp(GELAP, 1 - s.terang):Lerp(PUTIH, self.silau * 0.75)
		for _, q in s.potong do
			q[1].Color = w
		end
	end
	local t = TEPI_EMAS:Lerp(TEPI_MERAH, clamp((r - 0.35) / 0.6, 0, 1)):Lerp(PUTIH, self.silau * 0.6)
	for _, p in self.tepi do
		p.Color = t
	end
end
function Perisai:_retak()
	local r = self.r
	local lebar = 0.035 + 0.055 * r
	local panas = BARA:Lerp(BARA_PANAS, clamp((r - 0.3) / 0.6, 0, 1))
	for _, q in self.retak do
		local k = q[1]
		local u = clamp((r - k[1]) / 0.13, 0, 1)
		local a, m, b = V3(k[2], k[3], 0), V3(k[4], k[5], 0), V3(k[6], k[7], 0)
		for n = 1, 2 do
			local v = clamp(u * 2 - (n - 1), 0, 1)
			local gelap, bara = q[1 + n], q[3 + n]
			local ada = v > 0.02 and 0 or 1
			gelap.Transparency, bara.Transparency = ada, ada
			if ada == 0 then
				local dari, ke = n == 1 and a or m, n == 1 and m or b
				ke = dari:Lerp(ke, v)
				gelap.Color, bara.Color = GELAP, panas
				batang(gelap, dari, ke, lebar * 1.9, 0.02, TEBAL / 2 + 0.02)
				batang(bara, dari, ke, lebar * 0.55, 0.02, TEBAL / 2 + 0.05)
			end
		end
	end
	-- potongannya ikut merenggang sedikit
	local renggang = 0.05 * r * r
	for _, s in self.sel do
		local geser = CF(s.arah * renggang)
		for _, q in s.potong do
			q[1].CFrame = geser * q[2]
		end
	end
end
function Perisai:_hambur(u, tembus) -- u 0 = di tempatnya, 1 = berhamburan jauh
	local jauh = 1 - (1 - u) ^ 3
	for i, s in self.sel do
		local putar = (i % 2 == 0 and 1 or -1) * (0.6 + (i % 3) * 0.5) * jauh
		local cf = CF(s.pusat + s.arah * jauh * (0.55 + (i % 3) * 0.2) + V3(0, -0.55 * u * u, 0)) * SUDUT(putar * 0.8, putar * 0.5, putar) * CF(-s.pusat)
		for _, q in s.potong do
			q[1].CFrame = cf * q[2]
			q[1].Transparency = tembus
		end
	end
end
function Perisai:_sembunyiRetak()
	for _, q in self.retak do
		for n = 2, 5 do
			q[n].Transparency = 1
		end
	end
end
function Perisai:_tepiTembus(n)
	for _, p in self.tepi do
		p.Transparency = n
	end
end

function Perisai:postur(r) -- 0 utuh, 1 pecah
	self.tuju = clamp(r, 0, 1)
end
function Perisai:pukul(kuat)
	self.sentak = math.max(self.sentak, kuat or 1)
	self.silau = 0.8
end
function Perisai:parry()
	self.sentak, self.silau = 0.35, 1
end
function Perisai:pecah()
	if self.keadaan == "Pecah" then
		return
	end
	self.keadaan, self.mulai = "Pecah", self.t
	self.sentak = 0
	self.silau = 1
	self.r = 1
	self:_warna()
	self:_sembunyiRetak()
	self:_tepiTembus(0.72) -- tinggal bekas tepinya
end
function Perisai:pulih()
	if self.keadaan == "Pecah" then
		self.keadaan, self.mulai = "Pulih", self.t
		self.r = self.tuju
		self:_warna()
	end
end
function Perisai:utuh() -- ronde baru
	self.keadaan = "Utuh"
	self.r, self.tuju, self.sentak, self.silau = 0, 0, 0, 0
	self:_hambur(0, 0)
	self:_tepiTembus(0)
	self:_warna()
	self:_retak()
	self:_kamera()
end
function Perisai:langkah(dt)
	self.t += dt
	if self.keadaan == "Pecah" then
		local u = (self.t - self.mulai) / HAMBUR
		if u < 1.1 then
			self:_hambur(math.min(u, 1), clamp(u * 1.35 - 0.35, 0, 1))
			self.silau = math.max(0, self.silau - dt * 3)
			self:_warna()
		end
		return
	elseif self.keadaan == "Pulih" then
		local u = clamp((self.t - self.mulai) / PULIH, 0, 1)
		self:_hambur((1 - u) ^ 2, 1 - u)
		self:_tepiTembus(0.72 * (1 - u))
		if u >= 1 then
			self.keadaan = "Utuh"
			self.silau = 0.6
			self:_retak()
		end
		return
	end
	local beda = self.tuju - self.r
	local ubah = math.abs(beda) > 0.002
	if ubah then
		self.r = math.abs(beda) < 0.01 and self.tuju or self.r + beda * math.min(1, dt * 11)
		self:_retak()
	end
	if self.silau > 0 then
		self.silau = math.max(0, self.silau - dt * 4.5)
		ubah = true
	end
	if ubah then
		self:_warna()
	end
	if self.sentak > 0 then
		self.sentak = self.sentak > 0.02 and self.sentak * math.exp(-dt * 11) or 0
		self:_kamera()
	end
end

------------------------------------------------------------------ di depan badan petarung
local Dunia = {}
Dunia.__index = Dunia
function Perisai.dunia(induk)
	local p = Instance.new("Part")
	p.Name = "PerisaiTangkis"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.Size = V3(6.6, 6.6, 0.05)
	local g = Instance.new("SurfaceGui")
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = Hemat.aktif and Vector2.new(240, 240) or Vector2.new(420, 420)
	g.LightInfluence, g.Brightness = 0, 1.15
	g.Enabled = false
	g.Name, g.ResetOnSpawn, g.Adornee = "PerisaiTangkis", false, p
	g.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") -- ViewportFrame hanya digambar dari sini
	local s = Perisai.baru(g, { isi = 0.6, tembus = 1 })
	p.Parent = induk
	return setmetatable({ part = p, gui = g, s = s, tampil = 0, sampai = 0, muka = nil }, Dunia)
end
-- badan: CFrame pinggang petarung. Hanya digambar saat menahan, baru saja menepis, atau baru pecah
function Dunia:langkah(dt, now, f, badan, boleh)
	local s = self.s
	s:postur((f.postur or 0) / Config.Umum.PosturMaks)
	local pecah = Perisai.pecahkah(f)
	if pecah and s.keadaan ~= "Pecah" then
		self.sampai = now + HAMBUR
		s:pecah()
	elseif not pecah and s.keadaan == "Pecah" then
		s:pulih()
	end
	local nyala = boleh and (f.state == "Tangkis" or now < self.sampai)
	self.tampil = clamp(self.tampil + (nyala and dt / 0.09 or -dt / 0.14), 0, 1)
	local ada = self.tampil > 0
	if self.gui.Enabled ~= ada then
		self.gui.Enabled = ada
	end
	if not ada then
		if s.keadaan ~= "Utuh" or math.abs(s.tuju - s.r) > 0.05 then
			s:langkah(dt) -- tetap disiapkan supaya benar saat muncul
		end
		return
	end
	s:langkah(dt)
	s.vp.ImageTransparency = 1 - self.tampil * (s.keadaan == "Pecah" and 0.95 or 0.52 + 0.36 * s.silau)
	local cf = badan * CF(0, 0.35, -2.1 - 0.35 * (1 - self.tampil))
	self.part.CFrame = cf
	local cam = workspace.CurrentCamera
	if cam then -- satu gambar saja: menghadap sisi tempat kamera berada
		local muka = cf:PointToObjectSpace(cam.CFrame.Position).Z > 0 and Enum.NormalId.Back or Enum.NormalId.Front
		if muka ~= self.muka then
			self.muka = muka
			self.gui.Face = muka
		end
	end
end
function Dunia:kena(now, parry)
	if parry then
		self.sampai = now + 0.26
		self.s:parry()
	else
		self.s:pukul()
	end
end
function Dunia:utuh()
	self.sampai = 0
	self.s:utuh()
end
function Dunia:hancur()
	self.gui:Destroy()
	self.part:Destroy()
end

-- penuh = sudah pecah; server menurunkannya lagi begitu petarungnya bangkit
function Perisai.pecahkah(f)
	return f.state == "Pecah" or f.state == "Dieksekusi" or (f.postur or 0) >= Config.Umum.PosturMaks
end
-- 0..1: seberapa siap parry penuh. Menekan tangkis berulang terlalu cepat membuat jendela parry menyempit
function Perisai.siapParry(f, now)
	return clamp((now - (f.tangkisLalu or -10)) / Config.Tangkis.JedaSpam, 0, 1)
end

return Perisai
