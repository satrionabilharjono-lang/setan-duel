--!nonstrict
-- LAYAR — menu, HUD, tombol HP, pengumuman. Semua dibuat lewat kode, tidak perlu aset gambar.
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Aturan = require(Shared.Aturan)
local Layar = {}

local A = require(script.Parent.Alat)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween = A.buat, A.kotak, A.teks, A.garis, A.tween
local layar, wadah, gui, semuaSkala = A.layar, A.wadah, A.gui, A.semuaSkala
local Kartu = require(script.Parent.Kartu)
local Ikon = require(script.Parent.Ikon)
local Kilau = require(script.Parent.Kilau)
local Hemat = require(script.Parent.Hemat)
local Efek = require(script.Parent.Efek)
local Wujud = require(script.Parent.Wujud)
local Perisai = require(script.Parent.Perisai)
local Panel = require(script.Parent.Panel)
local Potret = Wujud.potret

------------------------------------------------------------------ HUD
local hud = layar("SetanHUD", 5)
hud.Enabled = false
local bilah = {}
local sentuh = false -- true = pemain memakai layar sentuh
local hp = layar("SetanSentuh", 6) -- tombol HP (isinya di bawah)
hp.Enabled = false
local atas = wadah(hud, 0.5, 0, 0.5, 0, 1160, 130)
-- di layar sempit, bar HP mengecil supaya tidak tertimpa tombol Roblox di kiri atas
local skalaAtas = table.remove(semuaSkala)
local function aturAtas()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local lebar = hud.AbsoluteSize.X > 10 and hud.AbsoluteSize.X or v.X
	local s = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.5, 1.6)
	skalaAtas.Scale = math.clamp(math.min(s, (lebar / 2 - 178) / (Hemat.aktif and 490 or 566)), 0.36, 1.6)
	for _, b in bilah do -- nama karakter tetap terbaca di layar kecil; nama pemain (tulisan kecil) disembunyikan
		b.nama.TextSize = math.clamp(13 / skalaAtas.Scale, 24, 33)
		b.pemilik.Visible = skalaAtas.Scale >= 0.62
	end
end
hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(aturAtas)
local dasar = wadah(hud, 0.5, 1, 0.5, 1, 600, 220)
local tengah = wadah(hud, 0.5, 0.5, 0.5, 0.29, 1200, 260)

local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
local function buatBilah(kiri)
	local ax = kiri and 1 or 0 -- sisi dekat jam
	local geser = kiri and -62 or 62
	local induk = kotak({ Name = kiri and "Kiri" or "Kanan", BackgroundTransparency = 1, AnchorPoint = Vector2.new(ax, 0), Position = UDim2.new(0.5, geser, 0, 34), Size = UDim2.new(0, 426, 0, 74), Parent = atas })
	local latar = kotak({ BackgroundColor3 = C.malam, BackgroundTransparency = 0.35, Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 0, 14), ZIndex = 2, Parent = induk })
	local bayang = Panel.kuas(induk, "jendela", nil, { z = 0, tembus = 0.45 }) -- hitam yang memudar di belakang bar, supaya terbaca di arena terang
	bayang.Position, bayang.Size = UDim2.new(0.5, 0, 0, 32), UDim2.new(1, 130, 0, 128)
	local dalam = kotak({ BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), Parent = latar })
	local function isi(warna, z)
		return kotak({ BackgroundColor3 = warna, AnchorPoint = Vector2.new(ax, 0), Position = UDim2.fromScale(ax, 0), Size = UDim2.fromScale(1, 1), ZIndex = z, Parent = dalam })
	end
	local bekas, nyawa = isi(Color3.fromRGB(240, 214, 170), 2), isi(Color3.new(1, 1, 1), 3)
	buat("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(246, 70, 60)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(196, 26, 32)), ColorSequenceKeypoint.new(1, Color3.fromRGB(116, 10, 20)) }), Parent = nyawa }) -- darah
	kotak({ BackgroundColor3 = Color3.fromRGB(255, 206, 180), AnchorPoint = Vector2.new(1 - ax, 0), Position = UDim2.fromScale(1 - ax, 0), Size = UDim2.new(0, 3, 1, 0), ZIndex = 2, Parent = nyawa }) -- ujungnya menyala
	local putih = isi(C.putih, 5)
	putih.BackgroundTransparency = 1
	local pLatar = kotak({ BackgroundColor3 = C.malam, BackgroundTransparency = 0.35, Position = UDim2.fromOffset(0, 45), Size = UDim2.new(1, 0, 0, 3), Parent = induk })
	local postur = kotak({ BackgroundColor3 = C.emas, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0, 1), Parent = pLatar })
	local nama = teks({ Text = "", FontFace = JUDULB, TextSize = 24, Position = UDim2.fromOffset(0, -5), Size = UDim2.new(1, 0, 0, 24), TextYAlignment = Enum.TextYAlignment.Bottom, TextXAlignment = kiri and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left, Parent = induk }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.5 }) })
	local pemilik = teks({ Text = "", TextSize = 15, TextColor3 = C.tulang:Lerp(C.abu, 0.5), Position = UDim2.fromOffset(kiri and 12 or 0, -3), Size = UDim2.new(1, -12, 0, 22), TextXAlignment = kiri and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right, Parent = induk }, { buat("UIStroke", { Color = C.malam, Thickness = 1, Transparency = 0.5 }) })
	local ronde = {}
	for k = 1, Config.Umum.RondeMenang do
		local x = (k - 1) * 22
		ronde[k] = kotak({ BackgroundColor3 = C.arang, AnchorPoint = Vector2.new(ax, 0.5), Position = UDim2.new(ax, kiri and -(k - 1) * 36 or (k - 1) * 36, 0, 59), Size = UDim2.fromOffset(30, 6), Parent = induk })
	end
	-- lambang wajah di ujung luar (PC saja; HP tidak dibuat supaya hemat)
	local lambang
	if not Hemat.aktif then
		local x = kiri and -34 or 34
		local jendela = buat("CanvasGroup", { BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1 - ax, x, 0, 28), Size = UDim2.fromOffset(84, 84), ZIndex = 3, Parent = induk }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }), buat("UIGradient", { Rotation = 90, Transparency = NS({ NK(0, 0), NK(0.6, 0), NK(0.95, 1), NK(1, 1) }) }) })
		lambang = { jendela = jendela }
	end
	return { induk = induk, posisi = induk.Position, nyawa = nyawa, bekas = bekas, putih = putih, postur = postur, nama = nama, pemilik = pemilik, ronde = ronde, lambang = lambang }
end
bilah[1], bilah[2] = buatBilah(true), buatBilah(false)
aturAtas()

-- wajah karakter di dalam lambang: model 3D diam, digambar sekali
local function pasangLambang(b, karakter, menghadapKanan)
	local L = b.lambang
	if not L or L.karakter == karakter then
		return
	end
	L.karakter = karakter
	if L.vp then
		L.vp:Destroy()
	end
	local vp = buat("ViewportFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Ambient = Color3.fromRGB(120, 120, 136), LightColor = Color3.fromRGB(255, 240, 220), LightDirection = Vector3.new(0.6, -0.8, 1), Parent = L.jendela })
	L.vp = vp
	local ok, galat = pcall(function()
		local m, wajah = Potret(karakter)
		local dunia = Instance.new("WorldModel")
		dunia.Parent = vp
		m.Parent = dunia
		local kam = Instance.new("Camera")
		kam.FieldOfView = 30
		local x = menghadapKanan and 1.5 or -1.5
		kam.CFrame = CFrame.lookAt((wajah * CFrame.new(x, 0.25, -4.7)).Position, wajah.Position)
		kam.Parent = vp
		vp.CurrentCamera = kam
	end)
	if not ok then
		warn("[SetanDuel] Lambang " .. karakter .. ": " .. tostring(galat))
	end
end

local wadahJam = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 66), Size = UDim2.fromOffset(100, 100), Parent = atas })
local skalaJam = buat("UIScale", { Parent = wadahJam })
Panel.kuas(wadahJam, "cahaya", C.malam, { z = 0, lebih = 90, tembus = 0.35 })
local jam = teks({ Text = "99", FontFace = JUDULB, TextSize = 42, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.fromOffset(100, 48), ZIndex = 3, Parent = wadahJam })

-- hitungan pukulan beruntun
local wKombo = wadah(hud, 0, 0.5, 0, 0.4, 340, 130)
local skalaKombo = buat("UIScale", {})
local isiKombo = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 48, 0.5, 0), Size = UDim2.fromOffset(300, 120), Visible = false, Parent = wKombo }, { skalaKombo })
local angkaKombo = teks({ Text = "2", FontFace = JUDULB, TextSize = 92, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(200, 90), Parent = isiKombo }, { buat("UIStroke", { Color = C.malam, Thickness = 3, Transparency = 0.35 }) })
local kataKombo = teks({ Text = "", FontFace = ISIB, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(3, 88), Size = UDim2.fromOffset(280, 24), Parent = isiKombo }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.4 }) })
local kombo = { n = 0, damage = 0, nomor = 0 }
function Layar.kombo(damage) -- pukulanmu masuk
	kombo.n += 1
	kombo.damage += damage
	kombo.nomor += 1
	local n = kombo.nomor
	if kombo.n >= 2 then
		isiKombo.Visible = true
		angkaKombo.Text = tostring(kombo.n)
		kataKombo.Text = `pukulan beruntun · {math.floor(kombo.damage + 0.5)}`
		Kilau.logam(angkaKombo, C.emas:Lerp(C.merah, math.clamp((kombo.n - 3) / 8, 0, 0.75)))
		angkaKombo.TextTransparency, angkaKombo.UIStroke.Transparency = 0, 0.35
		kataKombo.TextTransparency, kataKombo.UIStroke.Transparency = 0, 0.4
		if kombo.n % 5 == 0 then
			Efek.suara("Kombo")
		end
		skalaKombo.Scale = 1.5
		tween(skalaKombo, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	task.delay(1.7, function()
		if kombo.nomor == n then
			Layar.putusKombo()
		end
	end)
	return kombo.n
end
function Layar.putusKombo()
	kombo.n, kombo.damage = 0, 0
	kombo.nomor += 1
	if isiKombo.Visible then
		local n = kombo.nomor
		for _, t in { angkaKombo, kataKombo } do
			tween(t, 0.3, { TextTransparency = 1 })
			tween(t.UIStroke, 0.25, { Transparency = 1 })
		end
		task.delay(0.32, function()
			if kombo.nomor == n then
				isiKombo.Visible = false
			end
		end)
	end
end

-- pengumuman: pita gelap, tulisan logam yang tersapu cahaya, garis emas melebar dari tengah
local umum = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Visible = false, Parent = tengah })
local skalaUmum = buat("UIScale", { Parent = umum })
local pita = kotak({ BackgroundColor3 = C.malam, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1400, 170), BackgroundTransparency = 1, Parent = umum }, { buat("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.45), NumberSequenceKeypoint.new(0.5, 0.25), NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1) }) }) })
local garisUmum = {}
for k = 1, 2 do
	garisUmum[k] = kotak({ BackgroundColor3 = C.emas, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, k == 1 and -74 or 74), Size = UDim2.fromOffset(0, 2), Parent = umum }, { buat("UIGradient", { Transparency = Kilau.TEPI_HALUS }) })
end
local grupUmum, bukaUmum = Kilau.tabir(umum, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1200, 200) })
local besar = teks({ Text = "", FontFace = JUDULB, TextSize = 100, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 130), Parent = grupUmum })
local kecil = teks({ Text = "", FontFace = ISIB, TextSize = 26, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 58), Size = UDim2.new(1, 0, 0, 30), Parent = grupUmum })
local nomorUmum = 0
function Layar.umumkan(a, b, lama, warna, kuat)
	nomorUmum += 1
	local n = nomorUmum
	local ringkas = a == nil or a == "" -- hanya satu baris: jurus, eksekusi
	local adaKecil = not ringkas and b ~= nil and b ~= ""
	besar.Text, kecil.Text = ringkas and (b or "") or a, adaKecil and b or ""
	besar.TextSize = ringkas and 52 or 100
	besar.Position = UDim2.new(0.5, 0, 0.5, adaKecil and -14 or 0)
	Kilau.logam(besar, warna or C.tulang)
	local tinggi = ringkas and 40 or adaKecil and 84 or 66
	umum.Visible = true
	bukaUmum(false, 0, true)
	bukaUmum(true, kuat and 0.22 or 0.4)
	pita.Size = UDim2.fromOffset(1400, 4)
	pita.BackgroundTransparency = 0
	tween(pita, 0.3, { Size = UDim2.fromOffset(1400, tinggi * 2) })
	for k, g in garisUmum do
		g.BackgroundColor3 = warna or C.emas
		g.BackgroundTransparency = 0
		g.Position = UDim2.fromScale(0.5, 0.5)
		g.Size = UDim2.fromOffset(0, 2)
		tween(g, 0.45, { Size = UDim2.fromOffset(ringkas and 620 or 900, 2), Position = UDim2.new(0.5, 0, 0.5, k == 1 and -tinggi or tinggi) })
	end
	skalaUmum.Scale = kuat and 1.7 or 1.12
	tween(skalaUmum, kuat and 0.24 or 0.5, { Scale = 1 }, kuat and Enum.EasingStyle.Quart or Enum.EasingStyle.Quint)
	task.delay(lama or 1, function()
		if n ~= nomorUmum then
			return
		end
		bukaUmum(false, 0.28)
		tween(pita, 0.28, { Size = UDim2.fromOffset(1400, 0), BackgroundTransparency = 1 })
		for _, g in garisUmum do
			tween(g, 0.28, { Size = UDim2.fromOffset(0, 2), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 })
		end
		task.wait(0.3)
		if n == nomorUmum then
			umum.Visible = false
		end
	end)
end

-- nama ultimate: pita miring yang menyabet layar
local sabet = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.33), Size = UDim2.new(1.3, 0, 0, 96), Visible = false, Parent = hud })
local badanSabet = kotak({ BackgroundColor3 = C.malam, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Parent = sabet }, { buat("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) }) }) })
local tepiSabet = {}
for k = 1, 2 do
	tepiSabet[k] = kotak({ BackgroundColor3 = C.emas, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, k - 1), Size = UDim2.new(1, 0, 0, 2), Parent = badanSabet }, { buat("UIGradient", { Transparency = Kilau.TEPI_HALUS }) })
end
local tulisSabet = teks({ Text = "", FontFace = JUDULB, TextSize = 66, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 1, 0), Parent = sabet }, { buat("UIStroke", { Color = C.malam, Thickness = 3, Transparency = 0.2 }) })
local skalaSabet = buat("UIScale", { Parent = tulisSabet })
local nomorSabet = 0
function Layar.sabet(t, warna, lama, y) -- y: letak pita (0 atas, 1 bawah)
	sabet.Position = UDim2.fromScale(0.5, y or 0.33)
	nomorSabet += 1
	local n = nomorSabet
	local cam = workspace.CurrentCamera
	local k = math.clamp((cam and cam.ViewportSize.Y or 720) / 720, 0.5, 1.6)
	skalaSabet.Scale = k
	tulisSabet.Text = t
	Kilau.logam(tulisSabet, C.tulang:Lerp(warna, 0.45))
	for _, g in tepiSabet do
		g.BackgroundColor3 = warna
	end
	sabet.Visible = true
	sabet.Size = UDim2.new(1.3, 0, 0, 0)
	tween(sabet, 0.2, { Size = UDim2.new(1.3, 0, 0, 96 * k) }, Enum.EasingStyle.Quart)
	tulisSabet.TextTransparency, tulisSabet.UIStroke.Transparency = 0, 0.2
	tulisSabet.Position = UDim2.fromScale(-0.1, 0.5)
	tween(tulisSabet, 0.22, { Position = UDim2.fromScale(0.48, 0.5) }, Enum.EasingStyle.Quart)
	task.delay(0.22, function()
		if n == nomorSabet then
			tween(tulisSabet, lama - 0.45, { Position = UDim2.fromScale(0.525, 0.5) }, Enum.EasingStyle.Linear)
		end
	end)
	task.delay(lama - 0.22, function()
		if n ~= nomorSabet then
			return
		end
		tween(tulisSabet, 0.24, { Position = UDim2.fromScale(1.2, 0.5), TextTransparency = 1 }, Enum.EasingStyle.Quad)
		tween(sabet, 0.24, { Size = UDim2.new(1.3, 0, 0, 0) }, Enum.EasingStyle.Quad)
		task.wait(0.26)
		if n == nomorSabet then
			sabet.Visible = false
		end
	end)
end
local catatan = teks({ Text = "", FontFace = JUDULB, TextSize = 32, TextTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(300, 60), Size = UDim2.fromOffset(500, 40), Parent = dasar }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 1 }) })
local nomorCatat = 0
function Layar.catat(t, warna)
	if Layar.nonton then -- pesan ini untuk petarungnya, bukan penonton
		return
	end
	catatan.Text = t
	catatan.TextColor3 = warna or C.emas
	catatan.TextTransparency = 0
	catatan.UIStroke.Transparency = 0.15
	catatan.Position = UDim2.fromOffset(300, 60)
	tween(catatan, 0.2, { Position = UDim2.fromOffset(300, 40) })
	nomorCatat += 1
	local n = nomorCatat
	task.delay(0.55, function() -- terbaca dulu, baru memudar
		if n == nomorCatat then
			tween(catatan, 0.4, { TextTransparency = 1 }, Enum.EasingStyle.Quad)
			tween(catatan.UIStroke, 0.4, { Transparency = 1 }, Enum.EasingStyle.Quad)
		end
	end)
end

-- perisai ketahanan milik sendiri. PC: di bawah tengah; HP: di dalam tombol TANGKIS (lihat siapkanSentuh)
local jaga -- { s, kata, isi, papan }
local jagaHP
local KATA = { "Perisai utuh", "Perisai retak", "Hampir pecah!", "PERISAI PECAH" }
local function tingkatJaga(f)
	if Perisai.pecahkah(f) then
		return 4
	end
	local r = (f.postur or 0) / Config.Umum.PosturMaks
	return r < 0.04 and 1 or r < 0.68 and 2 or 3
end
local WARNA_JAGA = { C.tulang, Color3.fromRGB(255, 206, 122), Color3.fromRGB(255, 120, 84), Color3.fromRGB(255, 84, 64) }
local function siapkanJaga()
	if jaga then
		return
	end
	local papanJ = kotak({ Name = "Perisai", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, -86, 1, -8), Size = UDim2.fromOffset(200, 142), Parent = dasar })
	local bingkai = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(150, 108), Parent = papanJ })
	local garisHitam = buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.3 })
	local kata = teks({ Text = KATA[1], FontFace = ISIB, TextSize = 17, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 106), Size = UDim2.fromOffset(200, 20), Parent = papanJ }, { garisHitam })
	-- batang parry: penuh dan menyala = tekanan berikutnya bisa parry
	local alur = kotak({ BackgroundColor3 = C.malam, BackgroundTransparency = 0.35, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 130), Size = UDim2.fromOffset(104, 6), Parent = papanJ }, { A.sudut(3) })
	local isiP = kotak({ BackgroundColor3 = C.emas, Size = UDim2.fromScale(1, 1), Parent = alur }, { A.sudut(3) })
	local tulisP = teks({ Text = "parry", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, 7, 0.5, 0), Size = UDim2.fromOffset(40, 16), Parent = alur }, { buat("UIStroke", { Color = C.malam, Thickness = 1.2, Transparency = 0.4 }) })
	jaga = { s = Perisai.baru(bingkai, { isi = 0.74, tembus = 0.08 }), kata = kata, isi = isiP, tulis = tulisP, papan = papanJ, tingkat = 1 }
end
local function langkahJaga(j, now, f, dt)
	local s = j.s
	s:postur((f.postur or 0) / Config.Umum.PosturMaks)
	local pecah = Perisai.pecahkah(f)
	if pecah then
		s:pecah()
	else
		s:pulih()
	end
	s:langkah(dt)
	return tingkatJaga(f), pecah and 0 or Perisai.siapParry(f, now)
end
function Layar.perisaiKena(parry) -- tangkisanmu kena pukul, atau berhasil menepis
	for _, j in { jaga, jagaHP } do
		if parry then
			j.s:parry()
		else
			j.s:pukul()
		end
	end
end
local function utuhkanJaga()
	for _, j in { jaga, jagaHP } do
		j.s:utuh()
	end
end
Layar.perisaiUtuh = utuhkanJaga

-- PENGHITAMAN: tinta menciprat ke pinggir layar korban. Tengah layar tetap terang supaya lawan masih kelihatan
local tinta = kotak({ Name = "Tinta", BackgroundTransparency = 1, Position = UDim2.fromOffset(-100, -100), Size = UDim2.new(1, 200, 1, 200), ZIndex = 0, Visible = false, Parent = hud })
local noda, nomorTinta = {}, 0
for i, n in { { 0.06, 0.2, 0.62 }, { 0.95, 0.16, 0.66 }, { 0.03, 0.78, 0.7 }, { 0.97, 0.8, 0.62 }, { 0.32, 0.02, 0.44 }, { 0.68, 1, 0.5 }, { 0.24, 0.98, 0.42 }, { 0.72, 0.03, 0.4 } } do
	for lapis = 1, 2 do -- dua lapis: inti pekat, tepi memudar
		local o = Panel.kuas(tinta, "asap", C.malam, { z = 0 })
		o.ImageColor3, o.SizeConstraint, o.Position = Color3.new(0, 0, 0), Enum.SizeConstraint.RelativeYY, UDim2.fromScale(n[1], n[2])
		table.insert(noda, { o = o, l = n[3] * (lapis == 1 and 1.7 or 1.25), r = i * 67 + lapis * 110 })
	end
end
function Layar.tinta(lama)
	nomorTinta += 1
	local n = nomorTinta
	tinta.Visible = true
	for i, q in noda do
		q.o.Rotation, q.o.ImageTransparency, q.o.Size = q.r, 0, UDim2.fromScale(q.l * 0.4, q.l * 0.4)
		tween(q.o, 0.16 + 0.01 * i, { Size = UDim2.fromScale(q.l, q.l) }, Enum.EasingStyle.Back)
	end
	task.delay(lama * 0.55, function()
		if n == nomorTinta then
			for _, q in noda do
				tween(q.o, lama * 0.45, { ImageTransparency = 1, Size = UDim2.fromScale(q.l * 0.9, q.l * 1.06) }, Enum.EasingStyle.Quad)
			end
		end
	end)
	task.delay(lama, function()
		if n == nomorTinta then
			tinta.Visible = false
		end
	end)
end

local tanda = buat("BillboardGui", { Name = "TandaKunci", Size = UDim2.fromOffset(18, 18), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, ResetOnSpawn = false, Parent = gui }, {
	kotak({ BackgroundColor3 = C.tulang, BackgroundTransparency = 0.1, Rotation = 45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(8, 8) }, { garis(C.malam, 2, 0.2) }),
})
function Layar.kunci(part)
	tanda.Adornee = part
	tanda.Enabled = part ~= nil
end

function Layar.mulaiLaga(info)
	Layar.saya = info.saya
	Layar.nonton = info.nonton == true
	Layar.diSinema = false
	hud.Enabled = info.masuk ~= true
	Kilau.bahaya(0)
	Layar.putusKombo()
	jam.Text, jam.TextColor3 = tostring(Config.Umum.WaktuRonde), C.tulang
	for k = 1, 2 do
		local i = k == 1 and info.saya or 3 - info.saya
		local b = bilah[k]
		b.nama.Text = Config.Karakter[info.karakter[i]].Nama
		b.pemilik.Text = info.nama[i]
		b.nyawa.Size, b.bekas.Size = UDim2.fromScale(1, 1), UDim2.fromScale(1, 1)
		b.postur.Size = UDim2.fromScale(0, 1)
		b.hp = nil
		b.induk.Position = b.posisi
		pasangLambang(b, info.karakter[i], k == 1)
		for _, r in b.ronde do
			r.BackgroundColor3 = C.arang
		end
	end
	Layar.karakterSaya = not Layar.nonton and info.karakter[info.saya] or nil
	if not sentuh and not Layar.nonton then
		Kartu.pasang(hud, Layar.karakterSaya)
		siapkanJaga()
	end
	utuhkanJaga()
	if jaga then
		jaga.papan.Visible = not sentuh and not Layar.nonton
	end
end
function Layar.gantiPandangan(saya, karakter, nama, f) -- penonton pindah ke sisi petarung lain: isi kedua bar ditukar
	Layar.saya = saya
	Kilau.bahaya(0)
	Layar.putusKombo()
	for k = 1, 2 do
		local i = k == 1 and saya or 3 - saya
		local b = bilah[k]
		b.nama.Text, b.pemilik.Text = Config.Karakter[karakter[i]].Nama, nama[i]
		b.hp, b.nomor = nil, (b.nomor or 0) + 1
		local h = math.clamp((f[i].hp or 0) / Config.Umum.NyawaMaks, 0, 1)
		b.bekas.Size, b.nyawa.Size = UDim2.fromScale(h, 1), UDim2.fromScale(h, 1)
		pasangLambang(b, karakter[i], k == 1)
		Layar.status(i, { hp = f[i].hp, postur = f[i].postur })
		b.induk.Position = b.posisi + UDim2.fromOffset(k == 1 and -90 or 90, 0)
		tween(b.induk, 0.35, { Position = b.posisi })
	end
	-- wajik ronde ikut bertukar
	for k, r in bilah[1].ronde do
		local s = bilah[2].ronde[k]
		r.BackgroundColor3, s.BackgroundColor3 = s.BackgroundColor3, r.BackgroundColor3
	end
end
function Layar.hudMasuk() -- semua bagian HUD meluncur dari tepi layar
	hud.Enabled = true
	hp.Enabled = sentuh
	A.stik(true)
	for k, b in bilah do
		b.induk.Position = b.posisi + UDim2.fromOffset(k == 1 and -760 or 760, 0)
		tween(b.induk, 0.7, { Position = b.posisi })
	end
	skalaJam.Scale = 0
	task.delay(0.25, tween, skalaJam, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	if sentuh then
		Layar.sentuhMasuk()
	else
		if jaga then
			jaga.papan.Position = UDim2.new(0.5, -86, 1, 260)
			tween(jaga.papan, 0.7, { Position = UDim2.new(0.5, -86, 1, -8) }, Enum.EasingStyle.Back)
		end
		Kartu.masuk()
	end
end
function Layar.sinema(ya) -- adegan penutup ultimate: HUD menepi sebentar, lalu kembali
	if not hud.Enabled then
		return
	end
	hp.Enabled = sentuh and not ya and not Layar.nonton
	A.stik(not ya and not Layar.nonton)
	for k, b in bilah do
		tween(b.induk, ya and 0.25 or 0.5, { Position = ya and b.posisi + UDim2.fromOffset(k == 1 and -1100 or 1100, 0) or b.posisi })
	end
	tween(skalaJam, 0.25, { Scale = ya and 0 or 1 })
	Layar.diSinema = ya
	if jaga then
		tween(jaga.papan, ya and 0.25 or 0.5, { Position = UDim2.new(0.5, -86, 1, ya and 260 or -8) })
	end
	if not sentuh and not Layar.nonton then
		Kartu.geser(ya)
	end
end
function Layar.tutupHud() -- layar hasil mengambil alih
	Kilau.bahaya(0)
	Layar.putusKombo()
	hud.Enabled, hp.Enabled = false, false
	A.stik(false)
end
function Layar.akhiriLaga()
	nomorTinta += 1
	tinta.Visible = false
	Layar.nonton = false
	Layar.diSinema = false
	A.stik(true)
	hud.Enabled = false
	Kilau.bahaya(0)
	Layar.putusKombo()
	umum.Visible, sabet.Visible = false, false
	Kartu.lepas()
	Layar.kunci(nil)
end

function Layar.status(i, s)
	local b = bilah[i == Layar.saya and 1 or 2]
	if s.hp then
		local h = math.clamp(s.hp / Config.Umum.NyawaMaks, 0, 1)
		if b.hp ~= h then
			tween(b.nyawa, 0.12, { Size = UDim2.fromScale(h, 1) })
			if b.hp and h < b.hp then -- kena: bar berkedip putih dan tersentak
				local turun = b.hp - h
				b.putih.Size = UDim2.fromScale(b.hp, 1)
				b.putih.BackgroundTransparency = 0.15
				tween(b.putih, 0.22, { BackgroundTransparency = 1, Size = UDim2.fromScale(h, 1) }, Enum.EasingStyle.Quad)
				if hud.Enabled and turun > 0.03 and not Layar.diSinema then
					local arah = b == bilah[1] and -1 or 1
					b.induk.Position = b.posisi + UDim2.fromOffset(arah * math.min(6 + turun * 60, 18), math.min(2 + turun * 20, 7))
					tween(b.induk, 0.35, { Position = b.posisi }, Enum.EasingStyle.Elastic)
				end
			end
			if b == bilah[1] then
				Kilau.bahaya(h > 0 and h <= 0.3 and 0.2 + 0.28 * (0.3 - h) / 0.3 or 0)
			end
			local nomor = (b.nomor or 0) + 1
			b.nomor = nomor
			if b.hp and h > b.hp then
				b.bekas.Size = UDim2.fromScale(h, 1)
			end
			task.delay(0.55, function()
				if b.nomor == nomor then
					tween(b.bekas, 0.45, { Size = UDim2.fromScale(h, 1) })
				end
			end)
			b.hp = h
		end
	end
	if s.postur then
		local p = math.clamp(s.postur / Config.Umum.PosturMaks, 0, 1)
		tween(b.postur, 0.15, { Size = UDim2.fromScale(p, 1), BackgroundColor3 = C.emas:Lerp(C.merah, p * p) })
	end
	if s.menang then
		for k, r in b.ronde do
			local isiR = k <= s.menang
			if isiR and not r:GetAttribute("Menang") and hud.Enabled then -- ronde baru saja dimenangkan
				r.Size = UDim2.fromOffset(30, 20)
				tween(r, 0.55, { Size = UDim2.fromOffset(30, 6) }, Enum.EasingStyle.Back)
			end
			r:SetAttribute("Menang", isiR)
			r.BackgroundColor3 = isiR and C.emas or C.arang
		end
	end
end

local isiTombol -- diisi oleh tombol HP
function Layar.tiapFrame(now, f, habis, dt)
	if not hud.Enabled then
		return
	end
	local j = habis and tostring(math.max(0, math.ceil(habis - now))) or "—"
	if jam.Text ~= j then
		jam.Text = j
		local genting = habis ~= nil and habis - now <= 10
		jam.TextColor3 = genting and Color3.fromRGB(255, 72, 58) or C.tulang
		if genting and not Layar.diSinema then
			skalaJam.Scale = 1.28
			tween(skalaJam, 0.5, { Scale = 1 })
			Efek.suara("HitungMundur")
		end
	end
	if sentuh then
		if isiTombol then
			isiTombol(now, f, dt or 1 / 60)
		end
	else
		Kartu.tiapFrame(now, f, dt or 1 / 60)
		if jaga and jaga.papan.Visible then
			local n, u = langkahJaga(jaga, now, f, dt or 1 / 60)
			if n ~= jaga.tingkat then
				jaga.tingkat = n
				jaga.kata.Text = KATA[n]
				jaga.kata.TextColor3 = WARNA_JAGA[n]
				jaga.kata.TextSize = n >= 3 and 23 or 19
				tween(jaga.kata, 0.3, { TextSize = n >= 3 and 19 or 17 }, Enum.EasingStyle.Back)
			end
			jaga.isi.Size = UDim2.fromScale(u, 1)
			local siap = u >= 1
			if jaga.siap ~= siap then
				jaga.siap = siap
				jaga.isi.BackgroundColor3 = siap and Color3.fromRGB(255, 220, 132) or C.abu
				jaga.tulis.TextColor3 = siap and Color3.fromRGB(255, 226, 150) or C.abu
			end
		end
	end
end
function Layar.kartuDipakai(id)
	Kartu.dipakai(id)
end

------------------------------------------------------------------ tombol HP
-- Susunan busur mengikuti ayunan jempol kanan: PUKUL paling besar di bawah jempol, sisanya sejauh satu geseran.
Layar.tombol = nil
local skalaHP = buat("UIScale", {})
local papan = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(420, 330), Parent = hp }, { skalaHP })
local function aturHP()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	skalaHP.Scale = math.clamp(v.Y / 540, 0.62, 1.35) * Config.HP.SkalaTombol
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(aturHP)
end
aturHP()
function Layar.siapkanSentuh(tekan, lepas)
	local T = {}
	local TT = Config.HP.TembusTombol
	local function tombol(id, label, x, y, d, warna)
		-- area sentuh lebih besar dari gambarnya, jadi tidak gampang meleset
		local b = buat("TextButton", { Name = id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -x, 1, -y), Size = UDim2.fromOffset(d + 16, d + 16), Parent = papan })
		local gambar = kotak({ Name = "Gambar", BackgroundColor3 = C.putih, BackgroundTransparency = TT, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(d, d), Parent = b }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }), garis(C.tulang, 1.5, 0.75) })
		local gradasi = buat("UIGradient", { Rotation = -90, Color = ColorSequence.new(warna or C.malam), Parent = gambar })
		local gRiak = buat("UIStroke", { Color = warna and C.emas or C.tulang, Thickness = 3, Transparency = 1 })
		local riak = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(d, d), Parent = b }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }), gRiak })
		local tulisan = teks({ Text = label, FontFace = ISIB, TextSize = d > 90 and 21 or 15, Size = UDim2.fromScale(1, 1), Parent = gambar }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.45 }) })
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				gambar.Size = UDim2.fromOffset(d * 0.88, d * 0.88)
				gambar.BackgroundTransparency = TT * 0.45
				riak.Size = UDim2.fromOffset(d * 0.9, d * 0.9)
				gRiak.Transparency = 0.15
				tween(riak, 0.35, { Size = UDim2.fromOffset(d * 1.45, d * 1.45) })
				tween(gRiak, 0.35, { Transparency = 1 }, Enum.EasingStyle.Quad)
				tekan(id)
				local putus
				putus = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
						putus:Disconnect()
						tween(gambar, 0.16, { Size = UDim2.fromOffset(d, d), BackgroundTransparency = TT }, Enum.EasingStyle.Back)
						lepas(id)
					end
				end)
			end
		end)
		T[id] = { tombol = b, asal = b.Position, tepi = gambar:FindFirstChildOfClass("UIStroke"), gambar = gambar, gradasi = gradasi, tulisan = tulisan, label = label, isi = -1 }
	end
	tombol("Ringan", "PUKUL", 96, 100, 124, Color3.fromRGB(172, 34, 36))
	tombol("Berat", "BERAT", 222, 70, 84)
	tombol("Tangkis", "TANGKIS", 206, 170, 88)
	tombol("Elak", "ELAK", 104, 222, 84)
	tombol("Jurus", "JURUS", 318, 78, 76)
	tombol("Ultimate", "ULTI", 306, 178, 80)
	tombol("Kunci", "KUNCI", 214, 266, 54)
	Layar.tombol = T
	T.Kunci.tulisan.Text = "" -- cukup gambar bidikan
	Ikon.buat(T.Kunci.gambar, "bidik", 34)
	-- tombol TANGKIS memuat perisainya sendiri: retak, pecah, dan pulih langsung di bawah jempol
	do
		local t = T.Tangkis
		local bingkai = kotak({ Name = "Jaga", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.43), Size = UDim2.fromOffset(92, 74), Parent = t.gambar })
		jagaHP = { s = Perisai.baru(bingkai, { isi = 0.76 }), tingkat = 1 }
		t.tulisan.ZIndex = 3
		t.tulisan.TextSize = 12
		t.tulisan.TextYAlignment = Enum.TextYAlignment.Bottom
		t.tulisan.Size = UDim2.new(1, 0, 1, -7)
	end
	-- tombol terisi dari bawah ke atas seperti air: penuh = siap
	local function isi(t, u, penuh, kosong)
		u = math.floor(math.clamp(u, 0, 1) * 40 + 0.5) / 40
		if t.isi == u then
			return false
		end
		local lama = t.isi
		t.isi = u
		if u <= 0.02 then
			t.gradasi.Color = ColorSequence.new(kosong)
		elseif u >= 0.98 then
			t.gradasi.Color = ColorSequence.new(penuh)
		else
			t.gradasi.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, penuh:Lerp(kosong, 0.35)), ColorSequenceKeypoint.new(u, penuh:Lerp(kosong, 0.35)), ColorSequenceKeypoint.new(math.min(u + 0.01, 0.999), kosong), ColorSequenceKeypoint.new(1, kosong) })
		end
		return u >= 0.98 and lama >= 0 and lama < 0.98
	end
	-- karakter yang punya ikon sendiri: gambar di tengah tombol, namanya kecil di bawah
	local ikonKini
	local LABEL = { Ringan = "PUKUL", Berat = "BERAT", Elak = "ELAK", Jurus = "JURUS", Ultimate = "ULTI" }
	local UKURAN = { Ringan = 58, Jurus = 36 }
	local function pasangIkon(karakter)
		if ikonKini == karakter then
			return
		end
		ikonKini = karakter
		for id, label in LABEL do
			local t = T[id]
			if t.ikon then
				t.ikon:Destroy()
				t.ikon = nil
			end
			local nama = Ikon.tombol(karakter, id)
			t.label = id == "Elak" and Aturan.elak(karakter).Judul and string.upper(Aturan.elak(karakter).Judul) or label
			t.tulisan.Text = t.label
			t.tulisan.TextSize = id == "Ringan" and 15 or nama and 12 or 15
			t.tulisan.TextYAlignment = nama and Enum.TextYAlignment.Bottom or Enum.TextYAlignment.Center
			t.tulisan.Size = UDim2.new(1, 0, 1, id == "Ringan" and -14 or nama and -9 or 0)
			if nama then
				t.ikon = Ikon.buat(t.gambar, nama, UKURAN[id] or 40)
				t.ikon.Position = UDim2.fromScale(0.5, 0.41)
			end
		end
	end
	-- angka hitung mundur memakai seluruh tombol; ikonnya disembunyikan dulu
	local function tulis(t, angka)
		local isiT = angka or t.label
		if t.tulisan.Text ~= isiT then
			t.tulisan.Text = isiT
			if t.ikon then
				t.ikon.Visible = angka == nil
				t.tulisan.TextSize = angka and 22 or 12
				t.tulisan.TextYAlignment = angka and Enum.TextYAlignment.Center or Enum.TextYAlignment.Bottom
				t.tulisan.Size = UDim2.new(1, 0, 1, angka and 0 or -9)
			end
		end
	end
	isiTombol = function(now, f, dt)
		local K = Config.Karakter[Layar.karakterSaya]
		pasangIkon(Layar.karakterSaya)
		local aura = K.Aura:Lerp(C.malam, 0.35)
		local sisa = math.max((f.jurusSiap or 0) - now, 0)
		local j = T.Jurus
		if isi(j, 1 - sisa / K.Serangan.Jurus.Jeda, aura, C.malam) then
			j.gambar.Size = UDim2.fromOffset(96, 96)
			Efek.suara("JurusSiap")
			tween(j.gambar, 0.4, { Size = UDim2.fromOffset(76, 76) }, Enum.EasingStyle.Back)
		end
		tulis(j, sisa > 0 and tostring(math.ceil(sisa)) or nil)
		local m = math.clamp((f.meter or 0) / Config.Umum.MeterMaks, 0, 1)
		local ul = T.Ultimate
		if isi(ul, m, Color3.fromRGB(218, 160, 62), C.malam) then
			ul.gambar.Size = UDim2.fromOffset(104, 104)
			Efek.suara("UltimateSiap")
			tween(ul.gambar, 0.4, { Size = UDim2.fromOffset(80, 80) }, Enum.EasingStyle.Back)
		end
		local terpakai = (f.ultiPakai or 0) >= Config.Ultimate.MaksPerRonde
		ul.tulisan.Text = terpakai and "HABIS" or ul.label
		ul.tulisan.TextTransparency = m >= 1 and 0 or 0.45
		local pudarU = m >= 1 and 1 or terpakai and 0.3 or 0.55
		if ul.ikon then
			ul.ikon.Visible = not terpakai
		end
		if ul.pudar ~= pudarU then
			ul.pudar = pudarU
			ul.gambar.UIStroke.Thickness = m >= 1 and 3 or 2
		end
		ul.tepi.Color = m >= 1 and C.emas or C.tulang -- tepinya berdenyut saat ultimate siap
		ul.tepi.Transparency = m >= 1 and 0.25 + 0.25 * math.sin(now * 6) or 0.5
		j.tepi.Color = sisa <= 0 and K.Aura or C.tulang
		j.tepi.Transparency = sisa <= 0 and 0.35 or 0.8
		local g = T.Tangkis
		local n, u = langkahJaga(jagaHP, now, f, dt)
		if n ~= jagaHP.tingkat then
			jagaHP.tingkat = n
			g.tulisan.Text = n == 4 and "PECAH" or n == 3 and "AWAS" or "TANGKIS"
			g.tulisan.TextColor3 = WARNA_JAGA[n == 2 and 1 or n]
		end
		local siap = u >= 1 -- tepi emas = parry siap
		g.tepi.Color = n >= 3 and WARNA_JAGA[n] or siap and Color3.fromRGB(255, 220, 132) or C.abu
		g.tepi.Thickness = siap and 3 or 2
		g.tepi.Transparency = n == 3 and 0.2 + 0.3 * math.sin(now * 9) or siap and 0.15 or 0.6
		isi(T.Elak, 1 - math.max((f.elakSiap or 0) - now, 0) / Aturan.jedaElak(Layar.karakterSaya), C.arang, C.malam)
	end
end
local bidikSorot
function Layar.sorotTombol(id) -- tutorial di HP: cincin berdenyut di tombol yang harus ditekan
	if bidikSorot then
		bidikSorot:Destroy()
		bidikSorot = nil
	end
	local t = id and Layar.tombol and Layar.tombol[id]
	if not t then
		return
	end
	local c = kotak({ Name = "Sorot", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.04, 1.04), Parent = t.tombol }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }), buat("UIStroke", { Color = C.emas, Thickness = 5 }) })
	bidikSorot = c
	task.spawn(function()
		while c.Parent do
			c.Size = UDim2.fromScale(1.35, 1.35)
			tween(c, 0.55, { Size = UDim2.fromScale(0.96, 0.96) })
			task.wait(0.75)
		end
	end)
end
function Layar.sentuhMasuk()
	for _, t in Layar.tombol or {} do
		t.tombol.Position = t.asal + UDim2.fromOffset(180, 140)
		tween(t.tombol, 0.6, { Position = t.asal }, Enum.EasingStyle.Back)
	end
end
function Layar.sentuh(nyala)
	sentuh = nyala
	hp.Enabled = nyala and hud.Enabled and not Layar.diSinema and not Layar.nonton
	if not nyala and hud.Enabled and Layar.karakterSaya then
		Kartu.pasang(hud, Layar.karakterSaya)
		siapkanJaga()
		jaga.papan.Visible = true
	else
		Kartu.lepas()
		if jaga then
			jaga.papan.Visible = false
		end
	end
end

------------------------------------------------------------------ menu (isi menu ada di MenuUtama)
local MenuUtama = require(script.Parent.MenuUtama)
Layar.pilihan = MenuUtama.pilihan
Layar.pasangMenu = MenuUtama.pasang
Layar.tantangan = MenuUtama.tantangan
Layar.tantanganBatal = MenuUtama.tantanganBatal
Layar.infoTantangan = MenuUtama.info
Layar.menuTerbuka = MenuUtama.kilauJudul
Layar.menuUtama = MenuUtama
function Layar.menu(nyala, halaman)
	MenuUtama.tampil(nyala, halaman)
	hp.Enabled = false
end

Layar.tirai = Kilau.tirai
Layar.stik = A.stik

return Layar
