--!nonstrict
--[[
	KILAU — efek layar: kilatan, bingkai sinema, tepi layar menyala, garis laju, bara melayang,
	tulisan yang tersapu cahaya, dan tirai hitam untuk pergantian adegan.
	Semua dari Frame biasa (tanpa gambar), dipakai ulang, dan berhenti bekerja saat tidak terlihat.
]]
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Hemat = require(script.Parent.Hemat)
local A = require(script.Parent.Alat)
local V = require(script.Parent.Setelan).nilai
local C, buat, kotak, teks, tween, sudut = A.C, A.buat, A.kotak, A.teks, A.tween, A.sudut
local Kilau = {}
local PUTIH = Color3.new(1, 1, 1)
local V2 = Vector2.new
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local GAYA, KELUAR = Enum.EasingStyle, Enum.EasingDirection
local NS, NK, CS, CK = NumberSequence.new, NumberSequenceKeypoint.new, ColorSequence.new, ColorSequenceKeypoint.new

local TEPI_HALUS = NS({ NK(0, 1), NK(0.5, 0), NK(1, 1) })
Kilau.TEPI_HALUS = TEPI_HALUS

local function ukuranLayar()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or V2(1280, 720)
end

------------------------------------------------------------------ tiap frame: hanya jalan kalau ada yang hidup
local hidup = {}
function Kilau.tiapFrame(fn) -- fn(dt) mengembalikan false kalau sudah selesai
	hidup[fn] = true
end
RunService.PreRender:Connect(function(dt)
	for fn in hidup do
		if fn(dt) == false then
			hidup[fn] = nil
		end
	end
end)

------------------------------------------------------------------ tulisan: warna logam, muncul tersapu dari kiri
function Kilau.logam(label, warna, gelap) -- terang di atas, meredup ke bawah. Warnanya dari pemanggil: menu putih, layar duel berwarna
	local g = label:FindFirstChild("Logam") or buat("UIGradient", { Name = "Logam", Rotation = 90, Parent = label })
	local w = warna or C.tulang
	label.TextColor3 = PUTIH
	g.Color = CS({ CK(0, w:Lerp(PUTIH, 0.35)), CK(0.5, w), CK(1, w:Lerp(C.malam, gelap or 0.28)) })
	return g
end
-- UIGradient hanya satu per tulisan, jadi sapuan memakai tabir CanvasGroup di induknya
function Kilau.tabir(induk, sifat) -- wadah yang bisa dibuka seperti disapu cahaya
	sifat.BackgroundTransparency = 1
	sifat.Parent = induk
	local grup = buat("CanvasGroup", sifat)
	local g = buat("UIGradient", { Name = "Sapu", Rotation = 14, Parent = grup })
	g.Transparency = NS({ NK(0, 0), NK(0.42, 0), NK(0.58, 1), NK(1, 1) })
	g.Offset = V2(-1, 0)
	return grup, function(buka, lama, langsung)
		local ke = V2(buka and 1 or -1, 0)
		if langsung then
			g.Offset = ke
		else
			tween(g, lama or 0.5, { Offset = ke }, GAYA.Quad)
		end
	end
end

------------------------------------------------------------------ lapisan layar penuh
local layar = A.layar("SetanKilau", 7)
layar.ScreenInsets = Enum.ScreenInsets.None -- sampai ke tepi kaca, termasuk di samping poni HP
local function penuh(s)
	s.Position = s.Position or UDim2.fromOffset(-200, -80)
	s.Size = s.Size or UDim2.new(1, 400, 1, 160)
	s.Parent = layar
	return kotak(s)
end

local kilat = penuh({ BackgroundColor3 = PUTIH, BackgroundTransparency = 1, ZIndex = 9 })
function Kilau.kilat(warna, kuat, lama)
	kuat = (kuat or 0.6) * Config.Tampilan.KilatLayar * V.Kilatan / 100
	if kuat <= 0.01 then
		return
	end
	kilat.BackgroundColor3 = warna or PUTIH
	kilat.BackgroundTransparency = 1 - kuat
	tween(kilat, lama or 0.35, { BackgroundTransparency = 1 }, GAYA.Quad)
end

-- tepi layar menyala (nyawa sekarat, kena pukul berat, ultimate)
local tepi = {}
for i, d in { { 0, 0, 0, UDim2.new(0.24, 0, 1, 0), 0, 0 }, { 1, 0, 180, UDim2.new(0.24, 0, 1, 0), 1, 0 }, { 0, 0, 90, UDim2.new(1, 0, 0.3, 0), 0, 0 }, { 0, 1, -90, UDim2.new(1, 0, 0.3, 0), 0, 1 } } do
	tepi[i] = kotak({ BackgroundColor3 = C.darah, BackgroundTransparency = 1, AnchorPoint = V2(d[1], d[2]), Position = UDim2.fromScale(d[5], d[6]), Size = d[4], ZIndex = 2, Visible = false, Parent = layar }, { buat("UIGradient", { Rotation = d[3], Transparency = NS({ NK(0, 0), NK(0.45, 0.72), NK(1, 1) }) }) })
end
local denyut, tetap, warnaTepi, warnaTetap = 0, 0, C.darah, C.darah
local jamTepi, jalanTepi = 0, false
local function langkahTepi(dt)
	jamTepi += dt
	denyut *= math.exp(-dt * 4.2)
	local t = tetap * (0.62 + 0.38 * sin(jamTepi * 5.2))
	local k = math.max(denyut, t)
	local w = denyut > t and warnaTepi or warnaTetap
	for _, f in tepi do
		f.Visible = k > 0.01
		f.BackgroundColor3 = w
		f.BackgroundTransparency = 1 - k
	end
	if k <= 0.01 and tetap <= 0 then
		jalanTepi = false
		return false
	end
	return true
end
local function hidupkanTepi()
	if not jalanTepi then
		jalanTepi = true
		Kilau.tiapFrame(langkahTepi)
	end
end
function Kilau.tepi(warna, kuat)
	denyut, warnaTepi = math.max(denyut, kuat), warna
	hidupkanTepi()
end
function Kilau.bahaya(kuat) -- menyala terus selama nyawa tipis
	tetap = kuat
	if kuat > 0 then
		hidupkanTepi()
	end
end

-- bingkai sinema: dua pita hitam
local pitaAtas = kotak({ BackgroundColor3 = Color3.new(0, 0, 0), AnchorPoint = V2(0, 1), Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 0.11), ZIndex = 3, Parent = layar })
local pitaBawah = kotak({ BackgroundColor3 = Color3.new(0, 0, 0), AnchorPoint = V2(0, 0), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.11), ZIndex = 3, Parent = layar })
function Kilau.bingkai(nyala, lama)
	tween(pitaAtas, lama or 0.5, { AnchorPoint = V2(0, nyala and 0 or 1) })
	tween(pitaBawah, lama or 0.5, { AnchorPoint = V2(0, nyala and 1 or 0) })
end

-- garis laju: goresan cahaya dari tepi menuju tengah
local JUMLAH_GARIS = Hemat.aktif and 14 or 30
local goresan
function Kilau.garisLaju(warna, lama)
	if not Config.Tampilan.GarisLaju then
		return
	end
	if not goresan then
		goresan = {}
		for i = 1, JUMLAH_GARIS do
			goresan[i] = kotak({ BackgroundColor3 = PUTIH, BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ZIndex = 1, Visible = false, Parent = layar }, { buat("UIGradient", { Transparency = NS({ NK(0, 1), NK(0.6, 0.55), NK(1, 0.1) }) }) })
		end
	end
	local v = ukuranLayar()
	local pj = v.Magnitude / 2
	for i, f in goresan do
		local a = (i + math.random() * 0.8) / JUMLAH_GARIS * 2 * pi
		local panjang = pj * (0.28 + 0.3 * math.random())
		local r = pj * (0.72 + 0.2 * math.random())
		local function letak(k)
			return UDim2.new(0.5, cos(a) * r * k, 0.5, sin(a) * r * k)
		end
		f.Visible = true
		f.BackgroundColor3 = warna:Lerp(PUTIH, 0.35 + 0.5 * math.random())
		f.Size = UDim2.fromOffset(panjang, 2 + math.random() * 4)
		f.Rotation = math.deg(a)
		f.Position = letak(1.15)
		f.BackgroundTransparency = 0.35
		local d = lama * (0.6 + 0.4 * math.random())
		tween(f, d, { Position = letak(0.84), BackgroundTransparency = 1, Size = UDim2.fromOffset(panjang * 0.5, 1) }, GAYA.Quad)
	end
	task.delay(lama + 0.05, function()
		for _, f in goresan do
			if f.BackgroundTransparency >= 0.99 then
				f.Visible = false
			end
		end
	end)
end

-- warna dunia tersentak sesaat (pukulan berat, parry, ultimate)
local warnaDunia = buat("ColorCorrectionEffect", { Name = "SentakWarna", Parent = Lighting })
function Kilau.sentak(kontras, jenuh, tint, lama)
	local k = Config.Tampilan.KilatLayar * V.Kilatan / 100
	warnaDunia.Contrast, warnaDunia.Saturation, warnaDunia.TintColor = kontras * k, jenuh * k, PUTIH:Lerp(tint or PUTIH, k)
	tween(warnaDunia, lama or 0.3, { Contrast = 0, Saturation = 0, TintColor = PUTIH }, GAYA.Quad)
end

------------------------------------------------------------------ bara melayang (menu, layar pembuka, layar hasil)
function Kilau.bara(induk, jumlah, warna)
	local n = math.floor(jumlah * (Hemat.aktif and 0.35 or 1) + 0.5)
	local o = { warna = warna, nyala = true }
	local butir = {}
	for i = 1, n do
		local d = 2 + math.random() * 4
		butir[i] = {
			f = kotak({ BackgroundColor3 = warna, AnchorPoint = V2(0.5, 0.5), Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1, Parent = induk }, { sudut(6) }),
			x = math.random(), u = math.random(), laju = 0.05 + 0.09 * math.random(), ayun = math.random() * 6, lebar = 0.01 + 0.03 * math.random(), terang = 0.35 + 0.5 * math.random(),
		}
	end
	local t = 0
	Kilau.tiapFrame(function(dt)
		if not induk.Parent then
			return false
		end
		if not o.nyala then
			return true
		end
		t += dt
		for _, b in butir do
			b.u += b.laju * dt
			if b.u > 1 then
				b.u, b.x = 0, math.random()
				b.f.BackgroundColor3 = o.warna:Lerp(PUTIH, 0.3 * math.random())
			end
			b.f.Position = UDim2.fromScale(b.x + b.lebar * sin(t * 0.9 + b.ayun), 1.04 - 1.1 * b.u)
			b.f.BackgroundTransparency = 1 - b.terang * sin(b.u * pi) * (0.7 + 0.3 * sin(t * 5 + b.ayun * 3))
		end
		return true
	end)
	return o
end

------------------------------------------------------------------ kilau yang melintas di atas tombol / judul
function Kilau.lintas(induk, warna, lebar)
	local f = kotak({ Name = "Kilau", BackgroundColor3 = warna or PUTIH, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(-0.4, 0.5), Size = UDim2.new(lebar or 0.22, 0, 2.6, 0), Rotation = 18, ZIndex = 5, Parent = induk }, { buat("UIGradient", { Transparency = NS({ NK(0, 1), NK(0.5, 0.45), NK(1, 1) }) }) })
	return function(lama)
		f.Position = UDim2.fromScale(-0.4, 0.5)
		tween(f, lama or 0.7, { Position = UDim2.fromScale(1.4, 0.5) }, GAYA.Sine)
	end
end

-- kilau yang hanya mengenai huruf: salinan putih yang terlihat sebatas pita cahaya
function Kilau.lintasTeks(label)
	local t = label:Clone()
	local lama = t:FindFirstChildOfClass("UIGradient")
	if lama then
		lama:Destroy()
	end
	t.Name = "KilauTeks"
	t.TextColor3 = PUTIH
	t.ZIndex = label.ZIndex + 1
	local g = buat("UIGradient", { Rotation = 20, Offset = V2(-1, 0), Transparency = NS({ NK(0, 1), NK(0.42, 1), NK(0.5, 0.05), NK(0.58, 1), NK(1, 1) }), Parent = t })
	t.Parent = label.Parent
	return function(lamanya)
		g.Offset = V2(-0.7, 0)
		tween(g, lamanya or 1, { Offset = V2(0.7, 0) }, GAYA.Sine)
	end
end

------------------------------------------------------------------ tirai: hitam yang menyapu lembut dari kiri ke kanan, menjalankan sesuatu, lalu tersapu pergi
local tirai = A.layar("SetanTirai", 20)
tirai.ScreenInsets = Enum.ScreenInsets.None
-- lebar 2x layar: separuhnya hitam penuh, seperempat di tiap ujungnya memudar
local kain = kotak({ BackgroundColor3 = Color3.new(0, 0, 0), AnchorPoint = V2(0.5, 0.5), Size = UDim2.new(2.1, 0, 1, 4), Position = UDim2.fromScale(-1.1, 0.5), Visible = false, Parent = tirai }, { buat("UIGradient", { Transparency = NS({ NK(0, 1), NK(0.12, 0.6), NK(0.24, 0), NK(0.76, 0), NK(0.88, 0.6), NK(1, 1) }) }) })
local nomorTirai = 0
Kilau.LAMA_TUTUP = 0.44
function Kilau.tutup()
	nomorTirai += 1
	kain.Visible = true
	kain.Position = UDim2.fromScale(-1.1, 0.5)
	tween(kain, Kilau.LAMA_TUTUP - 0.02, { Position = UDim2.fromScale(0.5, 0.5) }, GAYA.Quad)
end
function Kilau.buka()
	nomorTirai += 1
	local n = nomorTirai
	if kain.Visible then
		tween(kain, 0.5, { Position = UDim2.fromScale(2.1, 0.5) }, GAYA.Quad)
	end
	task.delay(0.55, function()
		if n == nomorTirai then
			kain.Visible = false
		end
	end)
end
function Kilau.tirai(saatGelap, warna)
	Kilau.tutup(warna)
	local n = nomorTirai
	task.delay(Kilau.LAMA_TUTUP + 0.02, function()
		saatGelap()
		task.wait(0.14)
		if n == nomorTirai then
			Kilau.buka()
		end
	end)
end

------------------------------------------------------------------ angka yang menghitung naik
function Kilau.hitung(label, tuju, lama, akhiran)
	local t = 0
	Kilau.tiapFrame(function(dt)
		if not label.Parent then
			return false
		end
		t += dt
		local u = math.clamp(t / lama, 0, 1)
		label.Text = math.floor(tuju * (1 - (1 - u) ^ 3) + 0.5) .. (akhiran or "")
		return u < 1
	end)
end

Kilau.layar = layar
return Kilau
