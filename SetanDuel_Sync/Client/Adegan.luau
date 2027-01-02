--!nonstrict
--[[
	ADEGAN — panggung khas tiap karakter saat muncul: benda, cahaya, suara, dan jalur kamera.
	Gerakan badannya ada di Pose (Masuk). Di sini semuanya hanya tampilan dan dibersihkan sendiri begitu selesai.
	p = 0..1 mengikuti gerakan. Letak memakai titik di lantai: -Z = arah hadap karakter, +Y = atas.
	Ganti lamanya di Config.Masuk.Lama.
]]
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Efek = require(script.Parent.Efek)
local Skill = require(script.Parent.Skill)
local Hemat = require(script.Parent.Hemat)
local Gambar = require(script.Parent.Gambar)
local Slot = require(script.Parent.Slot)
local Kantor = require(script.Parent.Kantor)
local Adegan = {}
Adegan.__index = Adegan

local V3, CF, SUDUT, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local ASAP, NYALA = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/fire_main.dds"
local PUTIH, HITAM = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end

------------------------------------------------------------------ alat bantu; semua benda dicatat supaya pasti dibuang
function Adegan:benda(cf, ukuran, warna, bahan, bentuk, tembus)
	local p = Instance.new("Part")
	p.Shape = bentuk or Enum.PartType.Block
	p.Size, p.Color, p.Material, p.Transparency = ukuran, warna, bahan or Enum.Material.Slate, tembus or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = self.L * cf
	p.Parent = self.wadah
	return p
end
function Adegan:lampu(cf, warna, jarak, kuat)
	local p = self:benda(cf, V3(0.2, 0.2, 0.2), warna, nil, nil, 1)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = warna, jarak, kuat, false
	l.Parent = p
	return l
end
function Adegan:kilatLampu(cf, warna, jarak, kuat, lama)
	local l = self:lampu(cf, warna, jarak, kuat)
	TweenService:Create(l, TweenInfo.new(lama), { Brightness = 0 }):Play()
end
function Adegan:pancar(cf, o) -- partikel terus-menerus
	local p = self:benda(cf, o.luas or V3(1, 0.2, 1), PUTIH, nil, nil, 1)
	local e = Instance.new("ParticleEmitter")
	e.Texture = o.tekstur or "rbxasset://textures/particles/sparkles_main.dds"
	e.Rate = o.rate * Efek.padat
	e.Lifetime = NumberRange.new(o.umur * 0.6, o.umur)
	e.Speed = NumberRange.new(o.laju * 0.4, o.laju)
	e.SpreadAngle = Vector2.new(o.sebar or 15, o.sebar or 15)
	e.Acceleration = V3(0, o.naik or 0, 0)
	e.Drag = o.hambat or 0
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, o.besar * 0.4), NumberSequenceKeypoint.new(0.3, o.besar), NumberSequenceKeypoint.new(1, o.akhir or 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, o.tembus or 0), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(o.warna, o.warna2 or o.warna)
	e.LightEmission = o.terang or 1
	e.LightInfluence = o.pengaruh or 0
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-60, 60)
	e.Parent = p
	return e
end
function Adegan:titik(x, y, z)
	return (self.L * CF(x, y, z)).Position
end
function Adegan:getar(kuat) -- di menu lebih lembut
	Efek.getar(kuat * (self.menu and 0.45 or 1))
end
function Adegan:suara(nama, pos, keras)
	Efek.suara(nama, pos or self.L.Position, (keras or 1) * (self.menu and 0.55 or 1), self.w.nama)
end
function Adegan:gelapkan(kuat, warna, lama) -- suasana ikut berubah, hanya di layar pemain ini
	if self.menu then
		return
	end
	if Hemat.aktif then -- model HP lebih sederhana dan lebih gelap: suasananya jangan ikut menggelapkan
		kuat *= 0.2
	end
	local c = self.suasana
	if not c then
		c = Instance.new("ColorCorrectionEffect")
		c.Name = "SuasanaAdegan"
		c.Parent = Lighting
		self.suasana = c
	end
	TweenService:Create(c, TweenInfo.new(lama), { Brightness = -kuat, TintColor = warna or PUTIH }):Play()
end

-- gambar bercahaya di lantai: lingkaran, persegi, bintang
local function garis(induk, x1, y1, x2, y2, tebal, warna)
	local dx, dy = x2 - x1, y2 - y1
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = warna
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
	f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), tebal)
	f.Rotation = math.deg(math.atan2(dy, dx))
	f.Parent = induk
	return f
end
local function bulatan(induk, r, tebal, warna, tembus)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromOffset(r * 2, r * 2)
	local c, s = Instance.new("UICorner"), Instance.new("UIStroke")
	c.CornerRadius = UDim.new(1, 0)
	s.Color, s.Thickness, s.Transparency = warna, tebal, tembus or 0
	c.Parent, s.Parent = f, f
	f.Parent = induk
	return f
end
Adegan.bulatan, Adegan.garis = bulatan, garis
function Adegan:gambarLantai(lebar, isi)
	local p = self:benda(CF(0, 0.07, 0), V3(lebar, 0.05, lebar), PUTIH, nil, nil, 1)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Top
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = Vector2.new(512, 512)
	g.LightInfluence, g.Brightness = 0, 2.4
	local grup = Instance.new("CanvasGroup")
	grup.BackgroundTransparency = 1
	grup.Size = UDim2.fromScale(1, 1)
	grup.GroupTransparency = 1
	grup.Parent = g
	isi(grup)
	g.Parent = p
	return function(tembus, putar, skala)
		grup.GroupTransparency = tembus
		p.CFrame = self.L * CF(0, 0.07, 0) * SUDUT(0, putar or 0, 0)
		local s = lebar * (skala or 1)
		p.Size = V3(s, 0.05, s)
	end
end

------------------------------------------------------------------ panggung tiap karakter
-- { siap = function(s) -> langkah(p, dt), kejadian = { {p, fn}, ... }, kamera = { {p, letak, pandang, fov}, ... } }
local P = {}
Adegan.panggung = P

------------------------------ POCONG: kubur terbuka
P.Pocong = {
	siap = function(s)
		local hijau = s.K.Aura
		s:benda(CF(0, 0.03, 0) * SUDUT(0, 0, rad(90)), V3(0.05, 3.9, 3.9), rgb(16, 13, 12), Enum.Material.Ground, Enum.PartType.Cylinder)
		local cahaya = s:benda(CF(0, 0.07, 0) * SUDUT(0, 0, rad(90)), V3(0.05, 2.7, 2.7), hijau, Enum.Material.Neon, Enum.PartType.Cylinder, 1)
		local tanah = {}
		for i = 1, 13 do
			local a = i / 13 * 2 * pi + 0.2 * sin(i * 7)
			local b = 0.55 + 0.4 * math.abs(sin(i * 2.3))
			local cf = CF(cos(a) * 2.15, 0.1, sin(a) * 2.15) * SUDUT(sin(i) * 0.5, -a, 0.5)
			tanah[i] = { s:benda(cf, V3(b * 0.9, b * 0.62, b * 1.25), rgb(96, 78, 60):Lerp(rgb(66, 54, 44), math.abs(sin(i * 5))), Enum.Material.Ground), cf }
		end
		for _, q in { { -1.5, 2.9, 2.0, 6, -8 }, { 1.9, 2.5, 1.35, -9, -5 } } do -- dua papan nisan
			s:benda(CF(q[1], q[3] / 2, q[2]) * SUDUT(rad(q[5]), 0, rad(q[4])), V3(0.85, q[3], 0.16), rgb(104, 84, 62), Enum.Material.WoodPlanks)
			s:benda(CF(q[1], q[3], q[2]) * SUDUT(rad(q[5]), 0, rad(q[4])) * SUDUT(0, 0, rad(45)), V3(0.6, 0.6, 0.15), rgb(104, 84, 62), Enum.Material.WoodPlanks)
		end
		local l = s:lampu(CF(0, 0.8, 0), hijau, 15, 0)
		local kabut = s:pancar(CF(0, 0.1, 0), { luas = V3(2.6, 0.2, 2.6), tekstur = ASAP, rate = 14, umur = 1.7, laju = 2.2, besar = 1.6, akhir = 3.4, tembus = 0.76, warna = hijau:Lerp(PUTIH, 0.3), terang = 0.5, naik = 0.6 })
		return function(p)
			local u = halus(0, 0.22, p) * (1 - halus(0.62, 0.9, p))
			l.Brightness = (3.2 + 1.4 * sin(s.t * 17) * (p < 0.25 and 1 or 0)) * u
			cahaya.Transparency = 1 - 0.75 * u
			kabut.Enabled = p < 0.7
			local gempa = p < 0.25 and halus(0.04, 0.24, p) or 0
			local lempar = halus(0.25, 0.34, p)
			for i, t in tanah do -- tanah bergetar, lalu tersibak
				t[1].CFrame = s.L * CF(sin(s.t * 60 + i) * 0.05 * gempa, 0.12 * gempa * math.abs(sin(s.t * 40 + i * 2)), 0) * t[2] * CF(0.55 * lempar, 0.1 * lempar, 0) * SUDUT(0, 0, 0.5 * lempar)
			end
		end
	end,
	kejadian = {
		{ 0.02, function(s) s:suara("Gemuruh"); s:gelapkan(0.05, rgb(214, 236, 220), 0.5) end },
		{ 0.10, function(s) s:getar(0.4); Efek.debu(s:titik(0, 0.3, 0), 0.9) end },
		{ 0.18, function(s) s:getar(0.55); Efek.debu(s:titik(0, 0.3, 0), 1.2) end },
		{ 0.255, function(s)
			local a = s:titik(0, 0.4, 0)
			s:suara("KuburMeledak", a, 0.9)
			s:getar(1.05)
			Efek.tanah(a, 5, s.K.Aura)
			Efek.semburan(a, { arah = Vector3.yAxis, tekstur = ASAP, umur = 1.1, laju = 26, sebar = 24, besar = 1.3, akhir = 4.6, tembus = 0.4, warna = rgb(98, 84, 68), jumlah = 22, terang = 0, pengaruh = 1, jatuh = -16, hambat = 3 })
			Efek.semburan(a, { arah = Vector3.yAxis, umur = 1, laju = 34, sebar = 30, besar = 0.45, warna = s.K.Aura, jumlah = 30, jatuh = -30, hambat = 1.5 })
			s:kilatLampu(CF(0, 2, 0), s.K.Aura, 26, 9, 0.6)
		end },
		{ 0.545, function(s) s:getar(0.7); Efek.gelombang(s:titik(0, 0.1, 0), 6, s.K.Aura, 0.6); Efek.debu(s:titik(0, 0.3, 0), 1.6); s:suara("Mendarat") end },
		{ 0.725, function(s) s:suara("LeherPatah", s:titik(0, 5, 0)); s:getar(0.22) end },
		{ 0.82, function(s) s:suara("LeherPatah", s:titik(0, 5, 0)); s:getar(0.22); s:gelapkan(0, PUTIH, 0.5) end },
	},
	kamera = {
		{ 0, V3(2.6, 0.9, -6.4), V3(0, 0.6, 0), 46 }, { 0.24, V3(2.0, 0.7, -5.4), V3(0, 0.7, 0), 42 },
		{ 0.27, V3(2.2, 0.7, -7.6), V3(0, 2.4, 0), 60 }, { 0.40, V3(2.1, 0.8, -8.4), V3(0, 5.4, 0), 60 }, { 0.54, V3(1.9, 1.3, -8.2), V3(0.3, 3.6, 0), 54 },
		"potong",
		{ 0.62, V3(-2.0, 4.2, -5.6), V3(0.9, 4.9, 0), 44 }, { 1, V3(-1.1, 4.8, -4.8), V3(1.05, 5.2, 0), 38 },
	},
}

------------------------------ KUNTILANAK: turun bersama cahaya bulan
P.Kuntilanak = {
	siap = function(s)
		local ungu = s.K.Aura
		local l = s:lampu(CF(0, 6, -1.5), ungu:Lerp(PUTIH, 0.35), 20, 0)
		local kabut = s:pancar(CF(0, 0.4, 0), { luas = V3(9, 0.2, 9), tekstur = ASAP, rate = 20, umur = 2.4, laju = 1, besar = 2.8, akhir = 5, tembus = 0.8, warna = ungu:Lerp(rgb(200, 206, 230), 0.4), terang = 0.35, sebar = 80 })
		local bunga = s:pancar(CF(0, 11, 0), { luas = V3(8, 0.2, 8), rate = 11, umur = 3, laju = 1.5, besar = 0.3, akhir = 0.22, tembus = 0.1, warna = rgb(246, 240, 255), warna2 = ungu, naik = -2.6, sebar = 60 })
		return function(p)
			local u = halus(0, 0.2, p) * (1 - halus(0.9, 1, p))
			l.Brightness = 2.6 * u * (p > 0.66 and p < 0.8 and 0.25 + 0.75 * math.abs(sin(s.t * 30)) or 1)
			kabut.Enabled, bunga.Enabled = p < 0.8, p < 0.5
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.07, rgb(206, 200, 244), 0.6); s:suara("Melayang", nil, 0.6); Skill.tiangCahaya(s.L.Position, s.K.Aura:Lerp(PUTIH, 0.25), 1.9) end },
		{ 0.30, function(s) s:suara("Melayang", s:titik(0, 5, 0), 0.5) end },
		{ 0.54, function(s) Efek.gelombang(s:titik(0, 0.1, 0), 7, s.K.Aura, 1); Efek.asap(s:titik(0, 1, 0), s.K.Aura) end },
		{ 0.68, function(s) s:suara("LeherPatah", s:titik(0, 5, 0)); s:getar(0.25); s:gelapkan(0.16, rgb(190, 180, 240), 0.05) end },
		{ 0.755, function(s) s:suara("LeherPatah", s:titik(0, 5, 0)); s:getar(0.25) end },
		{ 0.835, function(s)
			s:gelapkan(0, PUTIH, 0.2)
			s:suara("Jeritan", s:titik(0, 5, 0))
			s:getar(0.95)
			s:kilatLampu(CF(0, 5, -3.5), s.K.Aura:Lerp(PUTIH, 0.5), 22, 8, 0.5)
			for i = 0, 2 do
				Efek.cincin(CFrame.lookAlong(s:titik(0, 5, 0.5), s.L.LookVector), 4.2 - i * 0.9, s.K.Aura, 0.55 + i * 0.1, 0.3 + i * 0.2, s.L.LookVector * (1.5 + i))
			end
		end },
	},
	kamera = {
		{ 0, V3(-1.5, 1.1, -9.6), V3(0, 10.5, 0), 50 }, { 0.30, V3(-0.4, 1.7, -9.2), V3(0.1, 8, 0), 48 }, { 0.55, V3(1.0, 3.6, -8.6), V3(0.7, 5.0, 0), 46 },
		"potong",
		{ 0.58, V3(2.1, 5.3, -7.6), V3(0.95, 5.95, 0), 44 }, { 0.80, V3(1.8, 5.4, -7.2), V3(0.95, 6.05, 0), 42 },
		{ 0.86, V3(1.3, 5.7, -10.4), V3(1.0, 5.9, -2), 52 }, { 1, V3(1.0, 5.7, -10.2), V3(1.1, 6.0, -2), 49 },
	},
}

P.KuntilanakMerah = { -- panggung yang sama, tapi kelopak mawar dan cahaya merah
	siap = function(s)
		local merah = s.K.Aura
		local l = s:lampu(CF(0, 6, -1.5), merah:Lerp(PUTIH, 0.25), 20, 0)
		local belakang = s:lampu(CF(0, 4, 4), rgb(255, 40, 40), 18, 0)
		local kabut = s:pancar(CF(0, 0.4, 0), { luas = V3(9, 0.2, 9), tekstur = ASAP, rate = 20, umur = 2.4, laju = 1, besar = 2.8, akhir = 5, tembus = 0.78, warna = rgb(120, 40, 50), terang = 0.25, sebar = 80 })
		local bunga = s:pancar(CF(0, 11, 0), { luas = V3(9, 0.2, 9), rate = 34, umur = 3.2, laju = 1.6, besar = 0.46, akhir = 0.34, tembus = 0.05, warna = rgb(236, 26, 48), warna2 = rgb(150, 8, 26), naik = -2.4, sebar = 70, terang = 0.4 })
		local bara = s:pancar(CF(0, 0.3, 0), { luas = V3(7, 0.2, 7), rate = 16, umur = 2, laju = 4, besar = 0.2, warna = rgb(255, 150, 80), warna2 = merah, naik = 2, sebar = 14 })
		return function(p)
			local u = halus(0, 0.2, p) * (1 - halus(0.9, 1, p))
			l.Brightness = 2.6 * u * (p > 0.66 and p < 0.8 and 0.25 + 0.75 * math.abs(sin(s.t * 30)) or 1)
			belakang.Brightness = 2 * u
			kabut.Enabled, bunga.Enabled, bara.Enabled = p < 0.8, p < 0.86, p > 0.3 and p < 0.9
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.08, rgb(255, 196, 196), 0.6); s:suara("Melayang", nil, 0.6); Skill.tiangCahaya(s.L.Position, s.K.Aura:Lerp(PUTIH, 0.1), 1.9) end },
		{ 0.30, function(s) s:suara("Melayang", s:titik(0, 5, 0), 0.5) end },
		{ 0.54, function(s) Efek.gelombang(s:titik(0, 0.1, 0), 7, s.K.Aura, 1); Efek.asap(s:titik(0, 1, 0), s.K.Aura:Lerp(HITAM, 0.4)) end },
		{ 0.68, function(s) s:suara("LeherPatah", s:titik(0, 5, 0)); s:getar(0.25); s:gelapkan(0.18, rgb(255, 150, 150), 0.05) end },
		{ 0.755, function(s) s:suara("LeherPatah", s:titik(0, 5, 0)); s:getar(0.25) end },
		{ 0.835, function(s)
			s:gelapkan(0, PUTIH, 0.2)
			s:suara("Jeritan", s:titik(0, 5, 0))
			s:getar(0.95)
			s:kilatLampu(CF(0, 5, -3.5), s.K.Aura:Lerp(PUTIH, 0.35), 24, 9, 0.5)
			for i = 0, 2 do
				Efek.cincin(CFrame.lookAlong(s:titik(0, 5, 0.5), s.L.LookVector), 4.2 - i * 0.9, s.K.Aura, 0.55 + i * 0.1, 0.3 + i * 0.2, s.L.LookVector * (1.5 + i))
			end
			Efek.semburan(s:titik(0, 5, -0.5), { arah = s.L.LookVector, umur = 1.3, laju = 26, sebar = 50, besar = 0.5, akhir = 0.3, warna = rgb(226, 20, 44), jumlah = 40, jatuh = -4, hambat = 2, terang = 0.35 })
		end },
	},
	kamera = P.Kuntilanak.kamera,
}

------------------------------ GENDERUWO: jatuh dari langit, tanah retak membara
P.Genderuwo = {
	siap = function(s)
		local bara = rgb(255, 62, 16)
		local bayang = s:benda(CF(0, 0.05, 0) * SUDUT(0, 0, rad(90)), V3(0.04, 1, 1), HITAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, 1)
		local retak = {}
		for i = 1, 11 do -- retakan bercabang dari titik jatuh
			local a = i / 11 * 2 * pi + 0.25 * sin(i * 3)
			local r = 0.9
			for k = 1, 3 do
				local pj = 1.7 - k * 0.3 + 0.4 * math.abs(sin(i * k * 1.7))
				local a2 = a + 0.42 * sin(i * 5 + k * 2.4)
				local cf = CF(cos(a) * r, 0.05, sin(a) * r) * SUDUT(0, -a2, 0) * CF(pj / 2, 0, 0)
				retak[#retak + 1] = { s:benda(cf, V3(pj, 0.06, 0.2 - k * 0.045), bara, Enum.Material.Neon, nil, 1), k, i }
				r += pj * 0.92
			end
		end
		local l = s:lampu(CF(0, 1.2, 0), bara, 22, 0)
		local e = s:pancar(CF(0, 0.2, 0), { luas = V3(6, 0.2, 5), rate = 32, umur = 1.7, laju = 5, besar = 0.2, warna = rgb(255, 190, 90), warna2 = bara, naik = 2, sebar = 25 })
		return function(p)
			local b = halus(0, 0.26, p)
			bayang.Size = V3(0.04, 1.5 + 5 * b, 1.5 + 5 * b)
			bayang.Transparency = p < 0.27 and 1 - 0.6 * b or 1
			local n = p < 0.27 and 0 or 1 - halus(0.72, 1, p)
			l.Brightness = 3.4 * n * (0.85 + 0.15 * sin(s.t * 14))
			e.Enabled = p > 0.27 and p < 0.86
			for _, r in retak do
				local u = halus(0.265 + r[2] * 0.012, 0.29 + r[2] * 0.02, p) * n
				r[1].Transparency = 1 - u * (0.82 + 0.18 * sin(s.t * 9 + r[3]))
			end
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:suara("Gemuruh", nil, 0.7); s:gelapkan(0.05, rgb(248, 214, 196), 0.4) end },
		{ 0.262, function(s)
			local a = s:titik(0, 0.3, 0)
			s:suara("Hantam", a, 1)
			s:getar(1.35)
			Efek.zoom(8)
			Efek.tanah(a, 6.5, rgb(255, 120, 50))
			Efek.gelombang(a, 13, rgb(255, 120, 50), 0.7)
			Efek.gelombang(a, 8, rgb(255, 176, 110), 0.9)
			Efek.semburan(a, { tekstur = ASAP, umur = 1.4, laju = 34, sebar = 180, besar = 1.6, akhir = 5.5, tembus = 0.45, warna = rgb(96, 82, 70), jumlah = 26, terang = 0, pengaruh = 1, jatuh = 1, hambat = 5 })
			s:kilatLampu(CF(0, 2, 0), rgb(255, 130, 60), 30, 10, 0.7)
		end },
		{ 0.69, function(s) s:suara("PukulDada", s:titik(0, 4.5, 0)); s:getar(0.4) end },
		{ 0.74, function(s) s:suara("PukulDada", s:titik(0, 4.5, 0)); s:getar(0.4) end },
		{ 0.79, function(s) s:suara("PukulDada", s:titik(0, 4.5, 0)); s:getar(0.4) end },
		{ 0.875, function(s)
			s:suara("Auman", s:titik(0, 5.5, 0))
			s:getar(1)
			s:gelapkan(0, PUTIH, 0.4)
			for i = 0, 3 do
				task.delay(i * 0.07, function()
					Efek.cincin(CFrame.lookAlong(s:titik(0, 6, -0.6), (s.L * SUDUT(rad(14), 0, 0)).LookVector), 4.5, rgb(255, 170, 110), 0.5, 0.35 + i * 0.12, s.L.LookVector * 5)
				end)
			end
		end },
	},
	kamera = {
		{ 0, V3(-3.0, 0.9, -10.5), V3(0, 8.5, 2), 60 }, { 0.22, V3(-2.8, 0.9, -10), V3(0, 6, 0.5), 58 }, { 0.29, V3(-2.7, 0.9, -9.6), V3(0.2, 2.2, 0), 56 }, { 0.50, V3(-2.0, 1.2, -8.2), V3(0.9, 3.0, 0), 50 },
		"potong",
		{ 0.58, V3(2.8, 2.2, -8.8), V3(1.1, 4.5, 0), 50 }, { 0.84, V3(2.0, 2.8, -8.2), V3(1.35, 4.9, 0), 46 }, { 1, V3(1.5, 3.5, -7.4), V3(1.5, 5.3, 0), 43 },
	},
}

------------------------------ TUNG TUNG: tiga ketukan di dalam gelap
local function ketukan(n)
	return function(s)
		local pos = s:titik(0, 3.4, -0.9)
		s:suara("Ketuk", pos, 1.3)
		s:getar(0.5)
		s.nyala = 1
		Efek.gelombang(s:titik(0, 0.1, 0), 5 + n * 1.5, s.K.Aura, 0.7)
		Efek.cincin(CFrame.lookAlong(pos, s.L.LookVector), 3 + n * 0.5, s.K.Aura, 0.6, 0.3)
		Efek.semburan(pos, { umur = 0.5, laju = 16, sebar = 180, besar = 0.4, warna = s.K.Aura, jumlah = 12 })
		-- bunyinya muncul sebagai tulisan di dunia
		local letak = ({ V3(2.5, 4.9, -0.4), V3(-2.3, 3.7, -0.4), V3(2.35, 4.3, -0.3) })[n]
		local p = s:benda(CF(letak), V3(0.2, 0.2, 0.2), PUTIH, nil, nil, 1)
		local g = Instance.new("BillboardGui")
		g.Size = n == 3 and UDim2.fromScale(2.3, 0.9) or UDim2.fromScale(3.2, 1.2)
		g.LightInfluence = 0
		g.Adornee = p
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromScale(0.5, 0.5)
		t.Size = UDim2.fromScale(0.5, 0.5)
		t.Rotation = n == 2 and 7 or -7
		t.Text = "TUNG"
		t.TextScaled = true
		t.FontFace = Font.new(Font.fromEnum(Enum.Font.Bodoni).Family, Enum.FontWeight.Bold)
		t.TextColor3 = rgb(255, 214, 160)
		local k = Instance.new("UIStroke")
		k.Color, k.Thickness, k.Transparency = rgb(60, 28, 8), 3, 0.2
		k.Parent = t
		t.Parent = g
		g.Parent = p
		TweenService:Create(t, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 1) }):Play()
		TweenService:Create(t, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 }):Play()
		TweenService:Create(k, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
		TweenService:Create(p, TweenInfo.new(0.6), { CFrame = p.CFrame + V3(0, 0.4, 0) }):Play()
	end
end
P.TungTung = {
	siap = function(s)
		s.nyala = 0
		local l = s:lampu(CF(0, 4.2, -3), rgb(255, 170, 92), 19, 0)
		local debu = s:pancar(CF(0, 0.3, 0), { luas = V3(7, 0.2, 7), rate = 15, umur = 2, laju = 2, besar = 0.2, warna = rgb(255, 196, 120), warna2 = s.K.Aura, naik = 1.2, sebar = 40 })
		return function(p, dt)
			s.nyala *= math.exp(-dt * 3.4)
			l.Brightness = 5 * s.nyala + 2.6 * halus(0.56, 0.7, p) * (1 - halus(0.9, 1, p))
			debu.Enabled = p < 0.9
		end
	end,
	kejadian = {
		{ 0.005, function(s) s:gelapkan(0.17, rgb(236, 206, 176), 0.02) end },
		{ 0.155, ketukan(1) }, { 0.325, ketukan(2) }, { 0.495, ketukan(3) },
		{ 0.60, function(s) s:gelapkan(0, PUTIH, 0.35); s:suara("Berat", s:titik(0, 3, 0), 0.8) end },
		{ 0.75, function(s)
			s:suara("Mendarat")
			s:getar(0.7)
			Efek.debu(s:titik(0, 0.3, 0), 1.6)
			Efek.gelombang(s:titik(0, 0.1, 0), 8, s.K.Aura, 0.7)
		end },
		{ 0.835, function(s)
			local a = s:titik(0.5, 3.6, -3.4)
			Efek.semburan(a, { umur = 0.45, laju = 20, sebar = 180, besar = 0.6, warna = rgb(255, 224, 170), jumlah = 16 })
			s:kilatLampu(CF(0.5, 3.6, -3.4), rgb(255, 210, 150), 15, 6, 0.4)
		end },
	},
	kamera = {
		{ 0, V3(5.2, 2.2, -11.5), V3(0, 3.2, 0), 46 }, { 0.235, V3(4.6, 2.3, -10.8), V3(0, 3.3, 0), 44 },
		"potong",
		{ 0.24, V3(-4.4, 1.5, -7.4), V3(0.5, 3.4, 0), 44 }, { 0.41, V3(-4.0, 1.6, -6.9), V3(0.5, 3.5, 0), 42 },
		"potong",
		{ 0.415, V3(1.5, 4.7, -5.2), V3(0.7, 4.5, 0), 42 }, { 0.57, V3(1.4, 4.7, -4.8), V3(0.7, 4.6, 0), 40 }, { 0.72, V3(1.3, 3.0, -8.8), V3(0.8, 3.5, 0), 52 }, { 1, V3(0.7, 3.3, -8.0), V3(1.3, 3.9, 0), 45 },
	},
}

------------------------------ USTADZ: cahaya fajar menembus kabut
P.Ustadz = {
	siap = function(s)
		local fajar, emas = rgb(255, 196, 132), rgb(255, 224, 150)
		local l = s:lampu(CF(0, 5, 4), fajar, 26, 0)
		local depan = s:lampu(CF(0, 5, -4), fajar, 16, 0)
		local segel = s:gambarLantai(11, function(g)
			bulatan(g, 236, 4, emas)
			bulatan(g, 216, 2, fajar, 0.3)
			for i = 0, 1 do -- dua persegi bersilang: hiasan geometris
				local f = Instance.new("Frame")
				f.BackgroundTransparency = 1
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position, f.Size, f.Rotation = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(296, 296), i * 45
				local st = Instance.new("UIStroke")
				st.Color, st.Thickness, st.LineJoinMode = emas, 4, Enum.LineJoinMode.Miter
				st.Parent = f
				f.Parent = g
			end
			bulatan(g, 112, 3, fajar, 0.2)
		end)
		local kabut = s:pancar(CF(0, 0.6, -2), { luas = V3(12, 0.2, 9), tekstur = ASAP, rate = 22, umur = 2.2, laju = 1, besar = 3, akhir = 5, tembus = 0.78, warna = rgb(150, 156, 172), terang = 0.1, pengaruh = 0.6, sebar = 80 })
		local cahaya = s:pancar(CF(0, 0.2, 0), { luas = V3(8, 0.2, 8), rate = 26, umur = 2.2, laju = 4, besar = 0.24, warna = emas, warna2 = fajar, naik = 1.6, sebar = 10 })
		return function(p)
			local u = halus(0.02, 0.24, p)
			local habis = 1 - halus(0.9, 1, p)
			l.Brightness = 3.6 * u * habis
			depan.Brightness = 2.2 * halus(0.4, 0.6, p) * habis
			segel(1 - 0.85 * halus(0.12, 0.4, p) * habis, s.t * 0.35, 0.75 + 0.25 * u + 0.15 * halus(0.78, 0.9, p))
			kabut.Enabled, cahaya.Enabled = p < 0.6, p > 0.05 and p < 0.85
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.04, rgb(255, 232, 206), 0.6); s:suara("Hembus", nil, 0.5) end },
		{ 0.08, function(s) Skill.tiangCahaya(s:titik(0, 0, 1.2), rgb(255, 206, 146), 2.2) end },
		{ 0.62, function(s) s:suara("Cahaya", s:titik(0, 4, 0), 1.2) end },
		{ 0.79, function(s)
			local a, h = s:titik(0, 4.3, -1.6), s.L.LookVector
			s:suara("Hembus", a, 1.2)
			s:getar(0.8)
			s:gelapkan(0, PUTIH, 0.3)
			for i = 0, 2 do
				Efek.cincin(CFrame.lookAlong(a, h), 5 - i, rgb(255, 214, 160), 0.7, 0.2 + i * 0.2, h * (6 - i * 1.4))
			end
			Efek.semburan(a, { arah = h, tekstur = ASAP, umur = 0.8, laju = 40, sebar = 40, besar = 1.4, akhir = 5, tembus = 0.66, warna = rgb(214, 206, 188), jumlah = 16, terang = 0.2, pengaruh = 0.7, jatuh = 0, hambat = 3 })
			Efek.semburan(a, { arah = h, umur = 0.8, laju = 50, sebar = 32, besar = 0.5, warna = rgb(255, 226, 160), jumlah = 34, jatuh = 0, hambat = 3 })
			s:kilatLampu(CF(0, 4, -3), rgb(255, 214, 150), 26, 8, 0.6)
		end },
	},
	kamera = {
		{ 0, V3(-4.2, 1.4, -10.5), V3(0, 4.2, 0), 46 }, { 0.30, V3(-2.8, 2.0, -9.4), V3(0.3, 4.4, 0), 44 }, { 0.58, V3(-1.2, 4.3, -7.6), V3(0.9, 4.9, 0), 42 },
		{ 0.77, V3(-0.6, 4.7, -6.6), V3(1.0, 5.1, 0), 39 }, { 0.84, V3(-0.4, 4.2, -9.0), V3(1.3, 4.6, 0), 52 }, { 1, V3(-0.2, 4.4, -8.3), V3(1.4, 4.8, 0), 47 },
	},
}

------------------------------ DUKUN: lingkaran ritual, asap, lima keris
P.Dukun = {
	siap = function(s)
		local ungu, hijau = rgb(196, 84, 214), rgb(150, 224, 116)
		s.w:pudar(1)
		local ritual = s:gambarLantai(12, function(g)
			bulatan(g, 240, 5, ungu)
			bulatan(g, 206, 3, ungu, 0.2)
			local t = {}
			for i = 0, 6 do
				local a = i / 7 * 2 * pi - pi / 2
				t[i] = { 256 + cos(a) * 204, 256 + sin(a) * 204 }
			end
			for i = 1, 7 do
				local a, b = t[(i - 1) * 3 % 7], t[i * 3 % 7]
				garis(g, a[1], a[2], b[1], b[2], 4, hijau)
			end
			for i = 1, 14 do
				local a = i / 14 * 2 * pi
				local f = garis(g, 256 + cos(a) * 214, 256 + sin(a) * 214, 256 + cos(a) * 232, 256 + sin(a) * 232, i % 2 == 0 and 5 or 12, ungu)
				f.Rotation += i % 3 * 30
			end
		end)
		local lilin = {}
		for i = 1, 7 do -- lilin di ujung bintang
			local a = i / 7 * 2 * pi - pi / 2
			local x, z = cos(a) * 5.4, sin(a) * 5.4
			s:benda(CF(x, 0.35, z) * SUDUT(0, 0, rad(90)), V3(0.7, 0.26, 0.26), rgb(220, 206, 214), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
			lilin[i] = s:benda(CF(x, 0.92, z), V3(0.16, 0.34, 0.16), hijau, Enum.Material.Neon, Enum.PartType.Ball, 1)
		end
		local l = s:lampu(CF(0, 2, 0), ungu, 22, 0)
		local muka = s:lampu(CF(0, 3.2, -5), rgb(255, 226, 206), 14, 0) -- dari bawah, supaya wajah di balik blangkon terbaca
		local asap = s:pancar(CF(0, 0.3, 0), { luas = V3(3.4, 0.2, 3.4), tekstur = ASAP, rate = 46, umur = 1.5, laju = 7, besar = 2.4, akhir = 4.4, tembus = 0.5, warna = rgb(58, 30, 66), warna2 = rgb(96, 40, 92), terang = 0.05, pengaruh = 0.3, naik = 1, sebar = 14 })
		local keris = {}
		for i = 1, 5 do
			keris[i] = Skill.alat("Keris", s.wadah, 1.25)
		end
		s.habisi = function()
			s.w.tuTransparan = 0
		end
		return function(p)
			local habis = 1 - halus(0.84, 1, p)
			ritual(1 - 0.92 * halus(0, 0.12, p) * habis, s.t * 0.8, 0.5 + 0.5 * halus(0, 0.2, p))
			for i, c in lilin do
				local u = halus(0.02 + i * 0.018, 0.06 + i * 0.018, p) * habis
				c.Transparency = 1 - 0.95 * u
				c.Size = V3(0.18, 0.4 + 0.1 * sin(s.t * 13 + i * 2), 0.18)
			end
			l.Brightness = 2.3 * halus(0, 0.15, p) * habis * (0.85 + 0.15 * sin(s.t * 11))
			muka.Brightness = 3 * halus(0.2, 0.4, p) * habis
			asap.Enabled = p < 0.3
			if p > 0.2 then
				s.w.tuTransparan = 0
			end
			for i, atur in keris do -- muncul mengelilingi badan, lalu masuk ke genggaman
				local m = halus(0.36 + i * 0.02, 0.46 + i * 0.02, p)
				local kumpul = halus(0.66 + i * 0.012, 0.76 + i * 0.012, p)
				if m <= 0.01 or kumpul >= 0.99 then
					atur(nil)
				else
					local a = i / 5 * 2 * pi + s.t * (2.2 + 3 * kumpul)
					local r = 3 - 0.3 * sin(s.t * 3 + i)
					local pos = s:titik(cos(a) * r, 1 + 3.4 * m + 0.25 * sin(s.t * 4 + i * 2), sin(a) * r)
					local tangan = s.w.skill:telapak("RightHand").Position
					local cf = CF(pos:Lerp(tangan, kumpul * kumpul)) * SUDUT(0, a, 0) * SUDUT(rad(12), 0, 0)
					atur(cf, 1 - m)
				end
			end
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.09, rgb(228, 200, 240), 0.5) end },
		{ 0.22, function(s)
			s:suara("Asap", nil, 0.9)
			s:getar(0.45)
			Efek.gelombang(s:titik(0, 0.1, 0), 8, rgb(196, 84, 214), 0.8)
			Efek.semburan(s:titik(0, 1.5, 0), { tekstur = ASAP, umur = 1.1, laju = 24, sebar = 180, besar = 1.6, akhir = 4.6, tembus = 0.5, warna = rgb(70, 34, 78), jumlah = 24, terang = 0, pengaruh = 0.4, jatuh = 2, hambat = 5 })
			s:kilatLampu(CF(0, 3, 0), rgb(196, 84, 214), 22, 6, 0.5)
		end },
		{ 0.38, function(s) s:suara("KerisMuncul", s:titik(0, 4, 0), 1) end },
		{ 0.40, function(s) s:suara("Tawa", s:titik(0, 5, 0)) end },
		{ 0.80, function(s)
			local a = s:titik(0.7, 4, -2)
			s:suara("KerisMuncul", a, 0.7)
			s:getar(0.5)
			s:gelapkan(0, PUTIH, 0.3)
			Efek.semburan(a, { arah = s.L.LookVector, umur = 0.5, laju = 26, sebar = 60, besar = 0.5, warna = rgb(240, 214, 250), jumlah = 20 })
			Efek.gelombang(s:titik(0, 0.1, 0), 9, rgb(150, 224, 116), 0.8)
			s:kilatLampu(CF(0.7, 4, -2.4), rgb(236, 200, 255), 18, 7, 0.45)
		end },
	},
	kamera = {
		{ 0, V3(0, 11.5, -6.5), V3(0, 0, 0), 52 }, { 0.20, V3(-3.6, 7.4, -7.4), V3(0, 1.4, 0), 50 }, { 0.36, V3(-4.0, 2.6, -8.4), V3(0.3, 3.4, 0), 50 }, { 0.62, V3(-2.2, 2.8, -8.2), V3(0.8, 4.0, 0), 47 },
		{ 0.76, V3(-1.2, 3.6, -7.4), V3(1.0, 4.4, 0), 44 }, { 0.82, V3(-0.5, 4.2, -6.9), V3(1.2, 4.6, 0), 46 }, { 1, V3(-0.3, 4.3, -6.3), V3(1.25, 4.7, 0), 42 },
	},
}

------------------------------ TUYUL: menghitung koin curian, kaget ketahuan, bersalto, lalu menyentil koin
P.Tuyul = {
	siap = function(s)
		local emas, lumut = rgb(255, 196, 64), rgb(206, 226, 140)
		local tumpuk = {} -- tumpukan koin di depannya
		for i = 1, 16 do
			local a, r = i * 2.4, 0.12 * math.sqrt(i) * 1.7
			local tinggi = 0.06 + 0.10 * ((16 - i) // 4)
			tumpuk[i] = s:benda(CF(cos(a) * r, tinggi, -1.9 + sin(a) * r) * SUDUT(rad(i * 7 % 13 - 6), i, rad(90 + i * 5 % 11 - 5)), V3(0.09, 0.52, 0.52), emas, Enum.Material.Metal, Enum.PartType.Cylinder)
			tumpuk[i].Reflectance = 0.2
		end
		local jejak = {} -- jejak kaki kecil yang menyala dari belakang menuju tempatnya jongkok
		for i = 1, 8 do
			local x, z = (i % 2 == 0 and 0.38 or -0.38) + 1.6 * sin((8 - i) * 0.34), 0.9 + (8 - i) * 0.95
			local sol = s:benda(CF(x, 0.06, z) * SUDUT(0, 0, rad(90)), V3(0.05, 0.42, 0.42), lumut, Enum.Material.Neon, Enum.PartType.Cylinder, 1)
			local jari = {}
			for k = 1, 3 do
				jari[k] = s:benda(CF(x + (k - 2) * 0.17, 0.06, z - 0.33) * SUDUT(0, 0, rad(90)), V3(0.05, 0.14, 0.14), lumut, Enum.Material.Neon, Enum.PartType.Cylinder, 1)
			end
			jejak[i] = { sol, jari[1], jari[2], jari[3] }
		end
		local pantul = s:lampu(CF(0, 1.0, -2.6), emas, 11, 0) -- pantulan emas di wajahnya
		local belakang = s:lampu(CF(0, 5, 4), lumut, 18, 0)
		local koin = s:benda(CF(0, -20, 0), V3(0.09, 0.5, 0.5), emas, Enum.Material.Neon, Enum.PartType.Cylinder)
		local kabut = s:pancar(CF(0, 0.4, 1), { luas = V3(9, 0.2, 7), tekstur = ASAP, rate = 14, umur = 2, laju = 1, besar = 2, akhir = 4, tembus = 0.8, warna = rgb(120, 136, 104), terang = 0.1, pengaruh = 0.6, sebar = 80 })
		return function(p)
			local habis = 1 - halus(0.9, 1, p)
			pantul.Brightness = (1.1 + 0.2 * sin(s.t * 9)) * halus(0, 0.08, p) * habis
			belakang.Brightness = 1.2 * halus(0.3, 0.5, p) * habis
			for i, j in jejak do
				local u = halus(0.01 + i * 0.016, 0.04 + i * 0.016, p) * (1 - 0.7 * halus(0.4, 0.7, p)) * habis
				for _, o in j do
					o.Transparency = 1 - 0.8 * u
				end
			end
			if p > 0.725 and p < 0.80 then -- koin melambung dari jarinya lalu ditangkap lagi
				local u = (p - 0.725) / 0.075
				local t = s.w.skill:telapak("RightHand").Position
				koin.CFrame = CF(t + V3(0, 0.3 + 4 * 1.5 * u * (1 - u), 0)) * SUDUT(s.t * 26, 0.4, 0)
			else
				koin.CFrame = CF(0, -500, 0)
			end
			kabut.Enabled = p < 0.6
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.05, rgb(228, 236, 200), 0.5) end },
		{ 0.13, function(s) s:suara("Koin", s:titik(0, 1, -2), 0.5) end },
		{ 0.30, function(s) s:suara("Diam", s:titik(0, 2, 0), 1.2) end },
		{ 0.41, function(s) -- kabur sambil menendang tumpukan koinnya
			local a = s:titik(0, 0.4, -1.9)
			Skill.koin(a, 16, 1.1, s.L.LookVector * 3, a.Y - 0.3)
			Efek.debu(s:titik(0, 0.3, 0), 1.2)
			s:suara("Elak", s:titik(0, 2, 0))
			s:suara("Koin", a)
			for _, d in s.wadah:GetChildren() do
				if d:IsA("Part") and d.Material == Enum.Material.Metal then
					d.Transparency = 1
				end
			end
		end },
		{ 0.57, function(s)
			Efek.debu(s:titik(0, 0.3, 0), 1.6)
			Efek.gelombang(s:titik(0, 0.1, 0), 6, rgb(206, 226, 140), 0.5)
			s:getar(0.45)
		end },
		{ 0.72, function(s) s:suara("Koin", s:titik(0, 4, -1), 0.8) end },
		{ 0.82, function(s)
			local a = s:titik(0.5, 3.3, -1.3)
			s:suara("Tawa", s:titik(0, 4, 0))
			s:gelapkan(0, PUTIH, 0.3)
			Efek.semburan(a, { umur = 0.5, laju = 16, sebar = 180, besar = 0.4, warna = rgb(255, 210, 96), jumlah = 18, jatuh = -4 })
			s:kilatLampu(CF(0.5, 3.4, -2), rgb(255, 206, 96), 15, 5, 0.5)
		end },
	},
	kamera = {
		{ 0, V3(-3.2, 1.1, -6.4), V3(0, 1.5, -0.6), 44 }, { 0.26, V3(-1.3, 1.2, -5.6), V3(0.1, 1.9, -0.2), 40 }, { 0.37, V3(-1.0, 1.4, -6.2), V3(0.1, 2.3, 0), 44 },
		{ 0.47, V3(-1.8, 1.6, -11.5), V3(0.2, 3.7, 0), 62 }, { 0.59, V3(-1.6, 1.7, -7.4), V3(0.4, 2.4, 0), 48 },
		{ 0.72, V3(-1.0, 3.0, -6.0), V3(0.7, 3.3, 0), 43 }, { 0.84, V3(-0.6, 3.3, -5.6), V3(0.8, 3.4, 0), 42 }, { 1, V3(-0.3, 3.4, -5.1), V3(0.85, 3.45, 0), 40 },
	},
}

------------------------------ AKANG: bersila di lingkar kujang, bangkit, kembangan silat, roh macan mengaum di belakangnya
P.Jawara = {
	siap = function(s)
		local toska, bambu = s.K.Aura, rgb(150, 206, 110)
		local l = s:lampu(CF(0, 5.5, -3), rgb(214, 255, 240), 20, 0)
		local belakang = s:lampu(CF(0, 5, 4.5), toska, 24, 0)
		local segel = s:gambarLantai(10.5, function(g)
			bulatan(g, 238, 4, toska)
			bulatan(g, 218, 2, PUTIH, 0.4)
			bulatan(g, 104, 3, toska, 0.2)
			for i = 0, 7 do -- delapan arah langkah silat
				local a = i * pi / 4
				garis(g, 256 + cos(a) * 108, 256 + sin(a) * 108, 256 + cos(a) * 214, 256 + sin(a) * 214, i % 2 == 0 and 5 or 2, i % 2 == 0 and toska or PUTIH)
			end
			for i = 0, 1 do
				local f = Instance.new("Frame")
				f.BackgroundTransparency = 1
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position, f.Size, f.Rotation = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(150, 150), i * 45
				local st = Instance.new("UIStroke")
				st.Color, st.Thickness = toska, 2
				st.Parent = f
				f.Parent = g
			end
		end)
		local rumpun = {} -- rumpun bambu tumbuh di belakang
		for i = 1, 9 do
			local x = (i - 5) * 1.35 + (i % 2 == 0 and 0.4 or -0.3)
			local z = 4.4 + (i % 3) * 0.9
			local tinggi = 11 + (i * 7 % 5)
			local miring = SUDUT(rad((i % 3 - 1) * 3), 0, rad((5 - i) * 1.6))
			rumpun[i] = { cf = CF(x, 0, z) * miring, t = tinggi, p = s:benda(CF(0, -40, 0), V3(tinggi, 0.42, 0.42), rgb(70, 104, 54), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder), r = {} }
			for q = 1, 4 do
				rumpun[i].r[q] = s:benda(CF(0, -40, 0), V3(0.1, 0.52, 0.52), rgb(122, 138, 84), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
			end
		end
		local daun = s:pancar(CF(0, 10, 0), { luas = V3(12, 0.2, 8), rate = 20, umur = 3, laju = 2, besar = 0.34, akhir = 0.24, tembus = 0.05, warna = bambu, warna2 = rgb(214, 226, 130), naik = -2.6, sebar = 70, terang = 0.2, pengaruh = 0.4 })
		local kabut = s:pancar(CF(0, 0.5, 1), { luas = V3(12, 0.2, 9), tekstur = ASAP, rate = 18, umur = 2.4, laju = 1, besar = 3, akhir = 5, tembus = 0.8, warna = rgb(190, 214, 206), terang = 0.15, pengaruh = 0.6, sebar = 80 })
		return function(p)
			local habis = 1 - halus(0.9, 1, p)
			local u = halus(0.02, 0.2, p)
			l.Brightness = 0.9 * u * habis
			belakang.Brightness = (0.7 * u + 1.7 * halus(0.72, 0.78, p) * (1 - halus(0.84, 0.92, p))) * habis
			segel(1 - 0.85 * halus(0.04, 0.22, p) * habis, s.t * 0.3, 0.7 + 0.3 * u + 0.18 * halus(0.72, 0.8, p))
			for i, b in rumpun do
				local naik = halus(0.02 + i * 0.012, 0.22 + i * 0.012, p)
				local goyang = SUDUT(0, 0, rad(1.6 * sin(s.t * 1.3 + i) + 5 * halus(0.74, 0.78, p) * (1 - halus(0.82, 0.92, p)) * sin(s.t * 14 + i)))
				local dasar = s.L * b.cf * goyang
				b.p.CFrame = dasar * CF(0, b.t * (naik - 0.5), 0) * SUDUT(0, 0, rad(90))
				for q, r in b.r do
					r.CFrame = dasar * CF(0, b.t * (naik - 1) + b.t * q / 5, 0) * SUDUT(0, 0, rad(90))
				end
			end
			daun.Enabled, kabut.Enabled = p < 0.86, p < 0.8
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.05, rgb(214, 244, 232), 0.6) end },
		{ 0.35, function(s) Efek.debu(s:titik(0, 0.2, 0), 1); s:suara("Langkah") end },
		{ 0.46, function(s) s:suara("Ringan1", nil, 0.9); Efek.semburan(s:titik(1.5, 4, -1), { umur = 0.8, laju = 12, sebar = 180, besar = 0.34, warna = rgb(150, 206, 110), jumlah = 12, jatuh = -4, hambat = 3, terang = 0.2 }) end },
		{ 0.58, function(s) s:suara("Ringan2", nil, 0.9); Efek.semburan(s:titik(-1.5, 4, -1), { umur = 0.8, laju = 12, sebar = 180, besar = 0.34, warna = rgb(150, 206, 110), jumlah = 12, jatuh = -4, hambat = 3, terang = 0.2 }) end },
		{ 0.75, function(s) -- roh macan putih
			s:suara("Auman", s:titik(0, 5, 0), 1.2)
			s:getar(0.9)
			s:gelapkan(0.12, rgb(190, 255, 232), 0.12)
			Efek.gambar(s:titik(0, 6.6, 1.9), Gambar.id("Maung"), { besar = 5, akhir = 12.5, lama = 1.15, warna = s.K.Aura:Lerp(PUTIH, 0.45), masuk = 0.15, terang = 2.6 })
			Efek.gelombang(s:titik(0, 0.1, 0), 11, s.K.Aura, 0.8, 0.4)
			s:kilatLampu(CF(0, 6, 3), s.K.Aura, 26, 4, 0.7)
		end },
		{ 0.88, function(s) s:gelapkan(0, PUTIH, 0.3) end },
	},
	kamera = {
		{ 0, V3(3.4, 1.3, -8.6), V3(0, 2.6, 0), 44 }, { 0.32, V3(2.2, 2.2, -8.2), V3(0.1, 3.4, 0), 44 },
		"potong",
		{ 0.36, V3(-4.4, 3.4, -7.4), V3(0.2, 3.6, 0), 48 }, { 0.68, V3(-2.0, 3.6, -8.4), V3(0.5, 4.0, 0), 48 },
		{ 0.77, V3(-0.6, 2.6, -9.6), V3(0.7, 5.0, 0), 56 }, { 1, V3(-0.3, 3.4, -8.6), V3(1.1, 4.6, 0), 49 },
	},
}

------------------------------ AKANG RUNGKAD (skin): pusing di depan mesin slot, menarik tuas, lalu kejatuhan 7 7 7
P.JawaraSlot = {
	siap = function(s)
		local l = s:lampu(CF(0, 5.5, -4), rgb(255, 236, 206), 20, 0)
		local ungu = s:lampu(CF(-3, 5, 3), s.K.Warna, 24, 0)
		local segel = s:gambarLantai(10.5, function(g)
			bulatan(g, 238, 5, s.K.Aura)
			bulatan(g, 214, 2, s.K.Warna, 0.2)
			for i = 0, 11 do
				local a = i / 12 * 2 * pi
				garis(g, 256 + cos(a) * 120, 256 + sin(a) * 120, 256 + cos(a) * 200, 256 + sin(a) * 200, i % 3 == 0 and 7 or 3, i % 2 == 0 and s.K.Aura or s.K.Warna)
			end
		end)
		local hujan = s:pancar(CF(0, 11, 0), { luas = V3(10, 0.2, 8), rate = 26, umur = 2.6, laju = 1.6, besar = 0.36, akhir = 0.24, warna = s.K.Aura, warna2 = rgb(255, 240, 180), naik = -4, sebar = 60 })
		hujan.Enabled = false
		local mesin = Slot.mesin({ cf = s.L * CF(2.7, 0, 3.2) * SUDUT(0, rad(14), 0), skala = 1.12, hasil = { "7", "7", "7" }, lama = 8 })
		s.mesin = mesin
		function s.habisi()
			mesin:tutup()
		end
		return function(p)
			local habis = 1 - halus(0.9, 1, p)
			local u = halus(0.02, 0.2, p)
			l.Brightness = 1.1 * u * habis
			ungu.Brightness = (0.9 * u + 1.6 * halus(0.7, 0.75, p)) * habis
			segel(1 - 0.85 * u * habis, s.t * 0.4, 0.7 + 0.3 * u)
			hujan.Enabled = p > 0.7 and p < 0.92
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.05, rgb(255, 226, 250), 0.6); s:suara("MesinMuncul") end },
		{ 0.4, function(s) s.mesin:tarik() end },
		{ 0.54, function(s) s.mesin:henti(1) end },
		{ 0.62, function(s) s.mesin:henti(2) end },
		{ 0.70, function(s)
			s.mesin:henti(3)
			s:suara("Jackpot", s:titik(0, 4, 0))
			s:getar(0.5)
			s:gelapkan(0.1, rgb(255, 240, 200), 0.12)
			Slot.tulisan(s:titik(-2.6, 7.6, 1.5), "7 7 7", rgb(255, 70, 70))
			local a = s.mesin:mulut()
			Skill.koin(a, 30, 1.1, s.L.LookVector * 9 + V3(0, 6, 0), s:titik(0, 0.2, 0).Y)
			Efek.gelombang(s:titik(0, 0.1, 0), 10, s.K.Aura, 0.8, 0.4)
			s:kilatLampu(CF(-2.7, 4, 0), s.K.Aura, 24, 6, 0.7)
		end },
		{ 0.88, function(s) s:gelapkan(0, PUTIH, 0.3) end },
	},
	kamera = {
		{ 0, V3(3.6, 1.6, -8.4), V3(0.6, 3.2, 1), 46 }, { 0.36, V3(2.4, 2.6, -8.6), V3(0.4, 3.6, 1), 46 },
		"potong",
		{ 0.38, V3(-3.6, 3.2, -7.6), V3(0.8, 3.6, 1.6), 50 }, { 0.68, V3(-2.2, 3.4, -8.4), V3(0.7, 3.8, 1.4), 50 },
		{ 0.76, V3(-0.6, 2.8, -9.4), V3(0.6, 4.2, 1), 54 }, { 1, V3(-0.2, 3.4, -8.6), V3(0.7, 4.2, 0.6), 49 },
	},
}

------------------------------ ZEUS: turun dari langit bersama petir, menghantam pualam, lalu memanggil badai
P.Zeus = {
	siap = function(s)
		local biru, emas = s.K.Aura, s.K.Emas
		local l = s:lampu(CF(0, 6, -4), rgb(214, 232, 255), 22, 0)
		local belakang = s:lampu(CF(0, 7, 4), biru, 28, 0)
		local segel = s:gambarLantai(11, function(g)
			bulatan(g, 238, 5, emas)
			bulatan(g, 224, 2, emas, 0.3)
			bulatan(g, 150, 3, biru, 0.1)
			for i = 0, 11 do -- pola kunci yunani di tepi
				local a = i / 12 * 2 * pi
				local f = Instance.new("Frame")
				f.BackgroundTransparency = 1
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position, f.Size, f.Rotation = UDim2.fromOffset(256 + cos(a) * 187, 256 + sin(a) * 187), UDim2.fromOffset(42, 42), math.deg(a)
				local st = Instance.new("UIStroke")
				st.Color, st.Thickness, st.LineJoinMode = emas, 4, Enum.LineJoinMode.Miter
				st.Parent = f
				f.Parent = g
			end
			for i, t in { { 292, 130, 218, 268 }, { 218, 268, 296, 250 }, { 296, 250, 222, 384 } } do -- lambang petir
				garis(g, t[1], t[2], t[3], t[4], 13, i == 2 and emas or emas)
			end
		end)
		local tiang = {} -- pilar pualam naik dari tanah
		for i = 1, 4 do
			local x, z = (i <= 2 and -1 or 1) * (i % 2 == 0 and 3.6 or 5.6), i % 2 == 0 and 5.4 or 3.2
			local isi = { s:benda(CF(0, -40, 0), V3(8.4, 1.15, 1.15), rgb(150, 146, 138), Enum.Material.Marble, Enum.PartType.Cylinder) }
			for q = 1, 2 do
				isi[q + 1] = s:benda(CF(0, -40, 0), V3(1.75, 0.5, 1.75), q == 1 and rgb(142, 138, 130) or rgb(176, 134, 58), q == 1 and Enum.Material.Marble or Enum.Material.Metal)
			end
			tiang[i] = { x = x, z = z, isi = isi }
		end
		local awan = s:pancar(CF(0, 13, 1), { luas = V3(16, 1, 12), tekstur = ASAP, rate = 26, umur = 2.4, laju = 1.4, besar = 5, akhir = 8, tembus = 0.45, warna = rgb(66, 76, 108), terang = 0, pengaruh = 0.5, sebar = 80 })
		local percik = s:pancar(CF(0, 0.3, 0), { luas = V3(8, 0.2, 8), rate = 24, umur = 1.4, laju = 5, besar = 0.22, warna = biru:Lerp(PUTIH, 0.4), warna2 = emas, naik = 2, sebar = 12 })
		return function(p)
			local habis = 1 - halus(0.9, 1, p)
			l.Brightness = (0.9 * halus(0.02, 0.2, p) + 0.2 * halus(0.36, 0.4, p)) * habis
			belakang.Brightness = 1.3 * halus(0, 0.2, p) * habis * (0.7 + 0.3 * sin(s.t * 21) * sin(s.t * 13))
			segel(1 - 0.88 * halus(0.36, 0.42, p) * habis, 0, 0.6 + 0.4 * halus(0.36, 0.46, p))
			for i, k in tiang do
				local naik = halus(0.38 + i * 0.03, 0.52 + i * 0.03, p)
				local y = -9.5 * (1 - naik)
				k.isi[1].CFrame = s.L * CF(k.x, y + 4.2, k.z) * SUDUT(0, 0, rad(90))
				k.isi[2].CFrame = s.L * CF(k.x, y + 0.25, k.z)
				k.isi[3].CFrame = s.L * CF(k.x, y + 8.5, k.z)
			end
			awan.Enabled, percik.Enabled = p < 0.84, p > 0.36 and p < 0.9
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.1, rgb(196, 214, 255), 0.5); s:suara("Guntur", s:titik(0, 9, 0), 0.7) end },
		{ 0.12, function(s) Efek.petir(s:titik(-6, 18, 3), s:titik(-3, 0, 4), s.K.Aura, 0.16, 0.34, 3); s:kilatLampu(CF(-3, 6, 3), s.K.Aura, 26, 5, 0.35) end },
		{ 0.24, function(s) Efek.petir(s:titik(7, 18, 3), s:titik(3.6, 0, 3.4), s.K.Aura, 0.16, 0.34, 3); s:kilatLampu(CF(3, 6, 3), s.K.Aura, 26, 5, 0.35) end },
		{ 0.365, function(s) -- mendarat
			Efek.petir(s:titik(0.6, 22, 0), s:titik(0, 0, 0), s.K.Emas, 0.34, 0.4, 4)
			s:suara("Sambar", s:titik(0, 1, 0), 1.2)
			s:getar(1.1)
			s:gelapkan(0, PUTIH, 0.15)
			Efek.gelombang(s:titik(0, 0.1, 0), 11, s.K.Aura, 0.7, 0.3)
			Efek.debu(s:titik(0, 0.3, 0), 2)
			s:kilatLampu(CF(0, 4, 3), rgb(196, 220, 255), 26, 4.5, 0.4)
		end },
		{ 0.76, function(s) -- petir menjawab tangannya
			local a = s.w.skill:telapak("RightHand").Position
			Efek.petir(a + V3(0.6, 17, 0.4), a, s.K.Aura, 0.24, 0.5, 4)
			Efek.petir(a + V3(-1.4, 16, 0.8), a, s.K.Emas, 0.12, 0.4, 2)
			s:suara("Sambar", a, 1)
			s:getar(0.8)
			s:kilatLampu(CF(1, 11, 1), s.K.Aura, 26, 4, 0.6)
			Efek.gelombang(s:titik(0, 0.1, 0), 9, s.K.Emas, 0.7, 0.4)
		end },
	},
	kamera = {
		{ 0, V3(-2.6, 1.1, -9.8), V3(0, 9.6, 0), 52 }, { 0.32, V3(-1.6, 1.4, -9.6), V3(0, 5.6, 0), 50 }, { 0.40, V3(-1.2, 2.0, -10.8), V3(0.1, 3.7, 0), 50 }, { 0.54, V3(-0.6, 2.8, -9.6), V3(0.5, 4.5, 0), 48 },
		"potong",
		{ 0.58, V3(2.9, 2.0, -7.6), V3(0.7, 5.8, 0), 52 }, { 0.80, V3(2.0, 2.4, -8.8), V3(0.9, 6.0, 0), 56 }, { 1, V3(0.7, 3.7, -9.2), V3(1.2, 5.0, 0), 49 },
	},
}
------------------------------ MAS RASDI: lembur sendirian di kantor gelap, jam menunjuk tengah malam, lalu ia berdiri
P.Rasdi = {
	siap = function(s)
		local l = s:lampu(CF(0, 6, -4), rgb(255, 240, 222), 20, 0)
		local belakang = s:lampu(CF(0, 5, 4), s.K.Aura, 24, 0)
		local segel = s:gambarLantai(10.5, function(g)
			bulatan(g, 238, 5, s.K.Aura)
			bulatan(g, 206, 2, PUTIH, 0.3)
			for i = 0, 11 do -- muka jam di lantai
				local a = i / 12 * 2 * pi
				local d = i % 3 == 0 and 34 or 18
				garis(g, 256 + cos(a) * (200 - d), 256 + sin(a) * (200 - d), 256 + cos(a) * 200, 256 + sin(a) * 200, i % 3 == 0 and 9 or 4, i % 3 == 0 and s.K.Aura or PUTIH)
			end
		end)
		local KAYU, TUA = rgb(116, 72, 44), rgb(70, 42, 28)
		local meja = { -- meja kerja penuh berkas di depannya
			s:benda(CF(0, 2.35, -2.5), V3(5.4, 0.22, 1.9), KAYU, Enum.Material.Wood), s:benda(CF(-2.4, 1.15, -2.5), V3(0.5, 2.3, 1.7), TUA, Enum.Material.Wood), s:benda(CF(2.4, 1.15, -2.5), V3(0.5, 2.3, 1.7), TUA, Enum.Material.Wood), s:benda(CF(0, 1.5, -3.2), V3(4.4, 1.3, 0.14), TUA, Enum.Material.Wood),
			s:benda(CF(-1.7, 2.75, -2.5), V3(1.1, 0.6, 1.3), rgb(150, 144, 130), Enum.Material.SmoothPlastic), s:benda(CF(1.75, 2.66, -2.4), V3(1.1, 0.42, 1.3), rgb(140, 132, 116), Enum.Material.SmoothPlastic), s:benda(CF(1.7, 2.95, -2.45), V3(1.05, 0.16, 1.2), rgb(176, 44, 48), Enum.Material.SmoothPlastic),
			s:benda(CF(-0.6, 2.62, -3), V3(0.1, 0.32, 0.32), rgb(236, 230, 214), nil, Enum.PartType.Cylinder), s:benda(CF(0.45, 2.52, -2.45), V3(1.3, 0.08, 0.9), rgb(46, 46, 52), Enum.Material.SmoothPlastic), s:benda(CF(0.45, 2.98, -2.95) * SUDUT(rad(-14), 0, 0), V3(1.3, 0.86, 0.07), rgb(46, 46, 52), Enum.Material.SmoothPlastic), s:benda(CF(0.45, 2.98, -2.9) * SUDUT(rad(-14), 0, 0), V3(1.18, 0.74, 0.05), rgb(196, 214, 236), Enum.Material.Neon), -- laptop yang masih menyala
		}
		local kursi = { s:benda(CF(0, 1.45, 0.55), V3(1.9, 0.3, 1.8), rgb(40, 34, 38), Enum.Material.Leather), s:benda(CF(0, 3.1, 1.45), V3(1.8, 3, 0.3), rgb(48, 40, 44), Enum.Material.Leather), s:benda(CF(0, 0.7, 0.55), V3(0.3, 1.3, 0.3), rgb(90, 90, 98), Enum.Material.Metal) }
		local asal = {}
		for _, d in { meja, kursi } do
			for _, p in d do
				asal[p] = s.L:ToObjectSpace(p.CFrame)
			end
		end
		local lampuMeja = s:lampu(CF(0.4, 3.2, -2.4), rgb(255, 214, 150), 11, 0)
		local kertas = s:pancar(CF(0, 9, 1), { luas = V3(12, 0.2, 8), rate = 16, umur = 3.2, laju = 1.6, besar = 0.5, akhir = 0.4, warna = rgb(244, 240, 226), naik = -2.4, sebar = 70, terang = 0.1, pengaruh = 0.8 })
		kertas.Enabled = false
		return function(p)
			local habis = 1 - halus(0.9, 1, p)
			local bangun = halus(0.40, 0.52, p)
			l.Brightness = (0.25 + 0.85 * halus(0.42, 0.55, p)) * habis
			belakang.Brightness = (0.4 + 1.4 * halus(0.68, 0.74, p)) * habis
			lampuMeja.Brightness = 2.4 * halus(0, 0.05, p) * (1 - bangun)
			segel(1 - 0.86 * halus(0.42, 0.56, p) * habis, 0, 0.6 + 0.4 * halus(0.42, 0.56, p))
			for _, b in meja do -- meja disingkirkan ke samping saat ia berdiri
				b.CFrame = s.L * CF(-9 * bangun ^ 1.6, 2.2 * sin(bangun * pi), 1.5 * bangun) * SUDUT(rad(-16 * bangun), rad(60 * bangun), rad(38 * bangun)) * asal[b]
				b.Transparency = halus(0.75, 1, bangun)
			end
			for _, b in kursi do
				b.CFrame = s.L * CF(0, 0, 5 * bangun) * SUDUT(rad(30 * bangun), 0, 0) * asal[b]
				b.Transparency = halus(0.75, 1, bangun)
			end
			kertas.Enabled = p > 0.42 and p < 0.88
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.12, rgb(255, 226, 206), 0.5); Kantor.jam(s.L * CF(0, 7.6, 4.6), 3.1, s.K.Aura, 3.4 * 0.5, false) end },
		{ 0.05, function(s) s:suara("Detak", nil, 0.7) end }, { 0.13, function(s) s:suara("Detak", nil, 0.8) end }, { 0.21, function(s) s:suara("Detak", nil, 0.9) end }, { 0.29, function(s) s:suara("Detak", nil, 1) end },
		{ 0.4, function(s) s:suara("Koper", s:titik(-2, 2, -2), 0.8); Kantor.kertas(s:titik(0, 2.6, -2.4), 26); s:getar(0.6); Efek.debu(s:titik(0, 0.2, 0), 1.2) end },
		{ 0.72, function(s)
			s:suara("Koper", nil, 0.6)
			s:getar(0.7)
			s:gelapkan(0.05, rgb(255, 214, 206), 0.15)
			Efek.gelombang(s:titik(0, 0.1, 0), 10, s.K.Aura, 0.8, 0.4)
			s:kilatLampu(CF(0, 5, 3), s.K.Aura, 26, 4, 0.6)
		end },
		{ 0.88, function(s) s:gelapkan(0, PUTIH, 0.3) end },
	},
	kamera = {
		{ 0, V3(3.2, 4.4, -8.4), V3(0, 3.2, 0), 46 }, { 0.36, V3(1.8, 4.0, -7.4), V3(0, 3.6, 0), 44 },
		"potong",
		{ 0.38, V3(-4.6, 2.6, -8.0), V3(0, 3.6, 0), 50 }, { 0.64, V3(-2.4, 3.4, -8.0), V3(0.2, 4.4, 0), 46 },
		{ 0.74, V3(-1.0, 3.6, -8.8), V3(0.6, 4.6, 0), 52 }, { 1, V3(-0.3, 3.6, -8.6), V3(1.0, 4.5, 0), 49 },
	},
}

------------------------------ MAYOR DAUF (skin): masuk berbaris menembus debu, memberi hormat, suar hijau menyala
P.MayorDauf = {
	siap = function(s)
		local l = s:lampu(CF(0, 6, -4), rgb(246, 246, 222), 22, 0)
		local suar = { s:lampu(CF(-5, 8, 4), s.K.Aura, 26, 0), s:lampu(CF(5, 8, 4), s.K.Aura, 26, 0) }
		local segel = s:gambarLantai(10.5, function(g)
			bulatan(g, 238, 6, s.K.Aura)
			for i = 0, 3 do
				local a = i / 4 * 2 * pi
				garis(g, 256 + cos(a) * 60, 256 + sin(a) * 60, 256 + cos(a) * 226, 256 + sin(a) * 226, 6, s.K.Aura)
			end
			bulatan(g, 120, 3, PUTIH, 0.2)
		end)
		local tiang = {}
		for i, x in { -5, 5 } do
			tiang[i] = s:benda(CF(x, 3.6, 4), V3(0.24, 7.2, 0.24), rgb(70, 74, 58), Enum.Material.Metal)
			s:benda(CF(x, 7.4, 4), V3(1.3, 0.9, 0.7), rgb(54, 58, 44), Enum.Material.Metal)
			s:benda(CF(x, 7.4, 3.62), V3(1.05, 0.66, 0.1), s.K.Aura:Lerp(PUTIH, 0.5), Enum.Material.Neon)
		end
		for x = -4, 4 do -- karung pasir
			s:benda(CF(x * 1.25, 0.45, 4.6), V3(1.2, 0.8, 0.9), x % 2 == 0 and rgb(150, 136, 98) or rgb(132, 120, 86), Enum.Material.Fabric)
			if x > -4 then
				s:benda(CF(x * 1.25 - 0.62, 1.2, 4.6), V3(1.2, 0.76, 0.86), x % 2 == 0 and rgb(138, 126, 90) or rgb(156, 142, 104), Enum.Material.Fabric)
			end
		end
		local debu = s:pancar(CF(0, 0.4, 1), { luas = V3(12, 0.2, 8), tekstur = ASAP, rate = 22, umur = 2.2, laju = 1.6, besar = 2.6, akhir = 5, tembus = 0.74, warna = rgb(176, 166, 130), terang = 0, pengaruh = 0.8, sebar = 80 })
		return function(p)
			local habis = 1 - halus(0.9, 1, p)
			l.Brightness = 1 * halus(0.02, 0.2, p) * habis
			for i, q in suar do
				q.Brightness = (0.5 + 1.6 * halus(0.5, 0.56, p)) * habis * (0.85 + 0.15 * sin(s.t * 19 + i))
			end
			segel(1 - 0.86 * halus(0.44, 0.56, p) * habis, 0, 0.7 + 0.3 * halus(0.44, 0.56, p))
			debu.Enabled = p < 0.8
		end
	end,
	kejadian = {
		{ 0.01, function(s) s:gelapkan(0.06, rgb(232, 240, 206), 0.5) end },
		{ 0.08, function(s) s:suara("Langkah", nil, 1.4); s:getar(0.25); Efek.debu(s:titik(0.4, 0.2, -0.4), 0.8) end }, { 0.23, function(s) s:suara("Langkah", nil, 1.4); s:getar(0.25); Efek.debu(s:titik(-0.4, 0.2, -0.4), 0.8) end }, { 0.38, function(s) s:suara("Langkah", nil, 1.8); s:getar(0.4); Efek.debu(s:titik(0, 0.2, -0.3), 1.2) end },
		{ 0.53, function(s) s:suara("Koper", nil, 0.5); Efek.gelombang(s:titik(0, 0.1, 0), 10, s.K.Aura, 0.8, 0.4); s:kilatLampu(CF(0, 6, 3), s.K.Aura, 26, 4, 0.7) end },
		{ 0.88, function(s) s:gelapkan(0, PUTIH, 0.3) end },
	},
	kamera = {
		{ 0, V3(2.6, 0.8, -7.2), V3(0, 2.2, 0), 46 }, { 0.4, V3(1.6, 1.4, -7.8), V3(0, 3.2, 0), 46 },
		"potong",
		{ 0.44, V3(-3.2, 3.0, -7.0), V3(0.2, 4.4, 0), 46 }, { 0.72, V3(-1.6, 3.4, -8.2), V3(0.5, 4.5, 0), 46 }, { 1, V3(-0.3, 3.6, -8.6), V3(1.0, 4.5, 0), 49 },
	},
}
require(script.Parent.Kost).adegan(P)
Config.turun(P)

------------------------------------------------------------------ jalur kamera: lengkung mulus, "potong" = ganti sudut seketika
local jalur = {}
local function siapkanJalur(nama)
	local ruas, r = {}, {}
	for _, k in P[nama].kamera do
		if k == "potong" then
			table.insert(ruas, r)
			r = {}
		else
			table.insert(r, k)
		end
	end
	table.insert(ruas, r)
	jalur[nama] = ruas
	return ruas
end
local function lengkung(r, p, c) -- hermite memakai waktu asli tiap titik
	local n = #r
	if p <= r[1][1] or n == 1 then
		return r[1][c]
	elseif p >= r[n][1] then
		return r[n][c]
	end
	local i = 1
	while p > r[i + 1][1] do
		i += 1
	end
	local a, b = r[i], r[i + 1]
	local h = b[1] - a[1]
	local function miring(j) -- kemiringan di titik j
		if j == 1 then
			return (r[2][c] - r[1][c]) / (r[2][1] - r[1][1]) * 0.6
		elseif j == n then
			return (r[n][c] - r[n - 1][c]) / (r[n][1] - r[n - 1][1]) * 0.3
		end
		local h0, h1 = r[j][1] - r[j - 1][1], r[j + 1][1] - r[j][1]
		local d0, d1 = (r[j][c] - r[j - 1][c]) / h0, (r[j + 1][c] - r[j][c]) / h1
		return (d0 * h1 + d1 * h0) / (h0 + h1) * 0.8
	end
	local u = (p - a[1]) / h
	local u2, u3 = u * u, u * u * u
	return a[c] * (2 * u3 - 3 * u2 + 1) + miring(i) * (h * (u3 - 2 * u2 + u)) + b[c] * (3 * u2 - 2 * u3) + miring(i + 1) * (h * (u3 - u2))
end
function Adegan.kamera(nama, L, p) -- -> posisi, titik pandang, fov
	local ruas = jalur[nama] or siapkanJalur(nama)
	local r = ruas[1]
	for i = 2, #ruas do
		if p >= ruas[i][1][1] - 1e-4 then
			r = ruas[i]
		end
	end
	return L * lengkung(r, p, 2), L * lengkung(r, p, 3), lengkung(r, p, 4)
end

------------------------------------------------------------------ hidup & selesai
function Adegan.lantai(w)
	return w.dasar * CF(0, w.spec.Bawah, 0)
end
function Adegan.baru(w, menu)
	local B = P[w.nama]
	if not B then
		return nil
	end
	local s = setmetatable({ w = w, K = Config.Karakter[w.nama], menu = menu, B = B, t = 0, lalu = -1 }, Adegan)
	s.L = Adegan.lantai(w)
	s.wadah = Instance.new("Folder")
	s.wadah.Name = "Adegan"
	s.wadah.Parent = Efek.wadah
	s.gerak = B.siap(s)
	if menu then -- di duel, suara ini dibunyikan modul Intro
		s:suara("Masuk")
	end
	if not menu then -- cahaya pengisi supaya wajah selalu terbaca kamera
		s.pengisi = s:lampu(CF(0, 6, -6), rgb(236, 232, 255), 15, 0)
	end
	return s
end
function Adegan:langkah(p, dt)
	self.t += dt
	for _, k in self.B.kejadian do
		if self.lalu < k[1] and p >= k[1] then
			k[2](self)
		end
	end
	self.lalu = p
	self.gerak(p, dt)
	if self.pengisi then
		self.pengisi.Brightness = (Hemat.aktif and 2.6 or 0.8) * halus(0.05, 0.2, p) * (1 - halus(0.95, 1, p))
	end
	local sisa = halus(0.94, 1, p) -- benda di lantai tenggelam pelan, tidak hilang mendadak
	if sisa > 0 and not self.tenggelam then
		self.tenggelam = true
		for _, d in self.wadah:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				TweenService:Create(d, TweenInfo.new(0.9), { Transparency = 1 }):Play()
			elseif d:IsA("ParticleEmitter") then
				d.Enabled = false
			end
		end
	end
end
function Adegan:selesai(langsung)
	if self.usai then
		return
	end
	self.usai = true
	if self.habisi then
		self.habisi()
	end
	if self.suasana then
		local c = self.suasana
		TweenService:Create(c, TweenInfo.new(0.3), { Brightness = 0, TintColor = PUTIH }):Play()
		Debris:AddItem(c, 0.35)
	end
	if langsung then
		self.wadah:Destroy()
	else
		for _, d in self.wadah:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				TweenService:Create(d, TweenInfo.new(0.7), { Transparency = 1 }):Play()
			elseif d:IsA("PointLight") then
				TweenService:Create(d, TweenInfo.new(0.7), { Brightness = 0 }):Play()
			elseif d:IsA("ParticleEmitter") then
				d.Enabled = false
			end
		end
		Debris:AddItem(self.wadah, 1.2)
	end
end

return Adegan
