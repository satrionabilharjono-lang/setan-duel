--!nonstrict
-- PENGATURAN — jendela grafik, suara, dan kontrol. Dibuka dari tombol kecil di pojok kanan atas, atau tombol P.
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Kilau = require(script.Parent.Kilau)
local Efek = require(script.Parent.Efek)
local Setelan = require(script.Parent.Setelan)
local Grafik = require(script.Parent.Grafik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local V = Setelan.nilai
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween, sudut = A.buat, A.kotak, A.teks, A.garis, A.tween, A.sudut
local V2 = Vector2.new
local KIRI, KANAN = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local REDUP = C.tulang:Lerp(C.abu, 0.45)
local Pengaturan = { terbuka = false }
local HP = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local L, T = 860, HP and 436 or 568 -- HP: papan lebih pendek dan isinya digulir, jadi tulisan dan tombolnya lebih besar

local layar = A.layar("SetanPengaturan", 25)
layar.ScreenInsets = Enum.ScreenInsets.None
layar.Enabled = false
local gelap = buat("TextButton", { Name = "Gelap", Text = "", AutoButtonColor = false, Modal = true, Active = true, BackgroundColor3 = C.malam, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = layar })
local skala = buat("UIScale", {})
local papan = buat("Frame", { Name = "Papan", Active = true, BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(L, T), Parent = layar }, { skala })
Panel.kuas(papan, "jendela", Panel.DEBU, { z = -6, lebih = HP and 30 or 56 })
buat("TextButton", { Name = "Alas", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = papan }) -- menahan klik supaya tidak tembus ke luar papan
local ukuran = 1
local function aturSkala()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or V2(1280, 720)
	ukuran = math.clamp(math.min(v.X / (L + 60), v.Y / (T + (HP and 10 or 28))), 0.4, 1.35)
	skala.Scale = ukuran
	A.hindariTombol(papan, L, T, ukuran)
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(aturSkala)
end
aturSkala()

local judul = teks({ Text = "SETTINGS", FontFace = JUDULB, TextSize = 40, TextXAlignment = KIRI, Position = UDim2.fromOffset(36, 20), Size = UDim2.fromOffset(420, 48), Parent = papan })
Kilau.logam(judul, C.tulang)
if not UserInputService.KeyboardEnabled then -- HP: judul di kanan supaya tidak tertimpa tombol Roblox di kiri atas
	judul.TextXAlignment = KANAN
	judul.Position = UDim2.fromOffset(L - 456, 14)
end

------------------------------------------------------------------ tab
local halaman, tab = {}, {}
local garisTab = kotak({ BackgroundTransparency = 1, Position = UDim2.fromOffset(36, 118), Size = UDim2.fromOffset(96, 10), Parent = papan })
Panel.kuas(garisTab, "garis", C.putih, { z = 0 })
kotak({ BackgroundColor3 = C.tulang, BackgroundTransparency = 0.86, Position = UDim2.fromOffset(36, 120), Size = UDim2.fromOffset(L - 72, 1), Parent = papan })
local dipilih
local function pilihTab(n, diam)
	dipilih = n
	for k, h in halaman do
		h.Visible = k == n
		tab[k].TextTransparency = k == n and 0 or 0.5
	end
	tween(garisTab, 0.25, { Position = UDim2.fromOffset(tab[n].Position.X.Offset - 6, 114) })
	local h = halaman[n]
	h.Position = UDim2.fromOffset(56, 130)
	tween(h, 0.3, { Position = UDim2.fromOffset(36, 130) })
	if not diam then
		Efek.suara("Klik")
	end
end
for i, n in { "Grafik", "Suara", "Kontrol" } do
	tab[n] = buat("TextButton", { Name = "Tab" .. n, Text = n, FontFace = ISIB, TextSize = 22, TextColor3 = C.tulang, TextXAlignment = KIRI, AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(36 + (i - 1) * 124, 76), Size = UDim2.fromOffset(116, 42), Parent = papan })
	halaman[n] = buat("ScrollingFrame", { Name = "Hal" .. n, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(36, 130), Size = UDim2.fromOffset(L - 72, T - 204), CanvasSize = UDim2.fromOffset(0, n == "Kontrol" and 110 or 364), ScrollBarThickness = HP and 7 or 0, ScrollBarImageColor3 = Color3.fromRGB(110, 110, 112), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollingEnabled = HP, Visible = false, Parent = papan })
	tab[n].Activated:Connect(function()
		if dipilih ~= n then
			pilihTab(n)
		end
	end)
end

------------------------------------------------------------------ bentuk baris
local segar = {} -- fungsi untuk menyamakan tampilan dengan nilai
local TINGGI = 52
local function baris(induk, i, label, ket)
	local b = kotak({ BackgroundColor3 = C.tulang, BackgroundTransparency = i % 2 == 0 and 1 or 0.965, Position = UDim2.fromOffset(0, (i - 1) * TINGGI), Size = UDim2.new(1, 0, 0, TINGGI - 2), Parent = induk }, { sudut(4) })
	teks({ Text = label, FontFace = ISIB, TextSize = 19, TextXAlignment = KIRI, Position = UDim2.fromOffset(14, ket and 5 or 0), Size = UDim2.new(0.5, 0, 0, ket and 22 or TINGGI - 2), Parent = b })
	local k = ket and teks({ Text = ket, TextSize = 15, TextColor3 = REDUP, TextXAlignment = KIRI, Position = UDim2.fromOffset(14, 26), Size = UDim2.new(0.52, 0, 0, 18), Parent = b })
	return b, k
end
local function pilihan(induk, i, nama, label, ket, daftar)
	local b, k = baris(induk, i, label, ket)
	local lebar = 392 / #daftar
	local w = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(392, 38), Parent = b })
	local sorot = kotak({ BackgroundColor3 = Color3.fromRGB(112, 112, 115), Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(lebar - 4, 34), Parent = w }, { buat("UIGradient", { Transparency = Kilau.TEPI_HALUS }) })
	local t = {}
	for q, isi in daftar do
		t[q] = buat("TextButton", { Name = nama .. isi, Text = isi, FontFace = ISIB, TextSize = 17, TextColor3 = C.tulang, AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 2, Position = UDim2.fromOffset((q - 1) * lebar, 0), Size = UDim2.new(0, lebar, 1, 0), Parent = w })
		t[q].Activated:Connect(function()
			if V[nama] ~= isi then
				Efek.suara("Klik")
				Setelan.atur(nama, isi)
			end
		end)
	end
	table.insert(segar, function(cepat)
		local ke = table.find(daftar, V[nama])
		sorot.Visible = ke ~= nil
		for q, o in t do
			o.TextColor3 = q == ke and C.putih or C.tulang
			o.TextTransparency = q == ke and 0 or 0.35
		end
		if ke then
			tween(sorot, cepat and 0 or 0.2, { Position = UDim2.fromOffset((ke - 1) * lebar + 2, 2) })
		end
	end)
	return k
end
local function saklar(induk, i, nama, label, ket)
	local b = baris(induk, i, label, ket)
	local s = buat("TextButton", { Name = nama, Text = "", AutoButtonColor = false, BackgroundColor3 = C.arang, AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(72, 36), Parent = b }, { sudut(18) })
	local bulat = kotak({ BackgroundColor3 = C.tulang, AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(28, 28), Parent = s }, { sudut(14) })
	s.Activated:Connect(function()
		Efek.suara("Klik")
		Setelan.atur(nama, not V[nama])
	end)
	table.insert(segar, function(cepat)
		local d = cepat and 0 or 0.18
		tween(bulat, d, { Position = UDim2.new(0, V[nama] and 40 or 4, 0.5, 0) })
		tween(s, d, { BackgroundColor3 = V[nama] and Color3.fromRGB(128, 128, 131) or C.arang })
	end)
end
local geser -- pengatur yang sedang ditarik
local function penggeser(induk, i, nama, label, ket, maks)
	local b = baris(induk, i, label, ket)
	local angka = teks({ Text = "", FontFace = ISIB, TextSize = 18, TextXAlignment = KANAN, AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(52, 24), Parent = b })
	-- area tekan lebih tinggi dari garisnya supaya mudah ditarik di HP
	local area = buat("TextButton", { Name = nama, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -78, 0.5, 0), Size = UDim2.fromOffset(312, 44), Parent = b })
	local rel = kotak({ BackgroundColor3 = C.arang, AnchorPoint = V2(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 8), Parent = area }, { sudut(4) })
	local isi = kotak({ BackgroundColor3 = Color3.fromRGB(176, 176, 178), Size = UDim2.fromScale(0, 1), Parent = rel }, { sudut(4) })
	local kenop = kotak({ BackgroundColor3 = C.tulang, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(16, 16), ZIndex = 2, Parent = rel }, { sudut(8) })
	local lalu
	local function dari(x)
		local u = math.clamp((x - area.AbsolutePosition.X) / math.max(area.AbsoluteSize.X, 1), 0, 1)
		local n = math.floor(u * maks / 5 + 0.5) * 5
		if n ~= V[nama] then
			Setelan.atur(nama, n)
			if n ~= lalu and n % 10 == 0 then
				Efek.suara("Geser")
			end
			lalu = n
		end
	end
	area.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			geser = dari
			dari(input.Position.X)
		end
	end)
	table.insert(segar, function()
		local u = math.clamp(V[nama] / maks, 0, 1)
		isi.Size = UDim2.fromScale(u, 1)
		kenop.Position = UDim2.fromScale(u, 0.5)
		angka.Text = tostring(V[nama])
	end)
end
UserInputService.InputChanged:Connect(function(input)
	if geser and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		geser(input.Position.X)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		geser = nil
	end
end)

------------------------------------------------------------------ isi
local G, S, K = halaman.Grafik, halaman.Suara, halaman.Kontrol
local ketGrafik = pilihan(G, 1, "Grafik", "Kualitas", " ", { "Otomatis", "Rendah", "Sedang", "Tinggi" })
pilihan(G, 2, "Bayangan", "Bayangan", "Paling berat untuk kartu grafis", { "Mati", "Sedang", "Penuh" })
pilihan(G, 3, "Efek", "Efek gerakan", "Percikan, debu, sabetan, bayangan elak", { "Sedikit", "Sedang", "Penuh" })
pilihan(G, 4, "Detail", "Detail map", "Semak, batu, lilin, dan hiasan", { "Rendah", "Sedang", "Tinggi" })
saklar(G, 5, "Suasana", "Suasana", "Kabut, daun gugur, sinar bulan, awan")
saklar(G, 6, "EfekLayar", "Efek layar", "Pendar cahaya dan kabur di kejauhan")
saklar(G, 7, "TampilFPS", "Tampilkan FPS", nil)
penggeser(S, 1, "VolumeUtama", "Volume utama", nil, 100)
penggeser(S, 2, "VolumeMusik", "Musik", nil, 100)
penggeser(S, 3, "VolumeEfek", "Pertarungan dan tombol", nil, 100)
penggeser(S, 4, "VolumeSuasana", "Suasana malam", nil, 100)
saklar(S, 5, "Bisu", "Bisukan semua", "Matikan semua suara tanpa mengubah angkanya")
penggeser(K, 1, "Guncangan", "Guncangan kamera", nil, 100)
penggeser(K, 2, "Kilatan", "Kilatan layar", nil, 100)
local PC = UserInputService.KeyboardEnabled
if PC then
	penggeser(K, 3, "KepekaanMouse", "Kepekaan mouse", "Saat kamera tidak mengunci lawan", 200)
	local w = kotak({ BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 172), Size = UDim2.new(1, 0, 0, 190), Parent = K })
	for i, r in { { "Ctrl", "bebaskan / kunci kursor" }, { "P", "buka pengaturan" }, { "Klik kiri", "pukulan ringan" }, { "Klik kanan", "pukulan berat" }, { "F", "parry, tahan untuk block" }, { "Q / Shift", "elak" }, { "E", "jurus" }, { "R", "ultimate" }, { "T", "kunci lawan" }, { "Spasi", "lewati adegan masuk" } } do
		local x, y = i > 5 and 400 or 0, ((i - 1) % 5) * 34
		teks({ Text = r[1], FontFace = ISIB, TextSize = 17, TextXAlignment = KANAN, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(100, 28), Parent = w })
		teks({ Text = r[2], TextSize = 17, TextColor3 = REDUP, TextXAlignment = KIRI, Position = UDim2.fromOffset(x + 116, y), Size = UDim2.fromOffset(270, 28), Parent = w })
	end
end
table.insert(segar, function()
	ketGrafik.Text = V.Grafik == "Otomatis" and `Sekarang memakai: {Setelan.otomatis}` or V.Grafik == "Khusus" and "Pilihanmu sendiri" or "Berlaku langsung"
end)

------------------------------------------------------------------ tombol bawah
local function tombol(nama, x, lebar, penuh, saatKlik)
	local H = Panel.tombol(papan, { nama = nama, teks = nama, gaya = penuh and "utama" or "biasa", huruf = 19, fn = saatKlik })
	H.taruh(x, T - 66, lebar, 46)
	return H
end
local bKeluar
local yakin = 0
local saatKeluar = function() end
tombol("Tutup", L - 36 - 170, 170, true, function()
	Pengaturan.tutup()
end)
tombol("Kembalikan awal", 36, 190, false, function()
	Efek.suara("Kembali")
	Setelan.kembalikan()
end)
bKeluar = tombol("Keluar dari duel", 240, 220, false, function()
	if os.clock() - yakin > 3 then -- minta ditekan dua kali supaya tidak keluar karena salah tekan
		yakin = os.clock()
		Efek.suara("Klik")
		bKeluar.label.Text = "Tekan lagi untuk keluar"
		task.delay(3, function()
			bKeluar.label.Text = "Keluar dari duel"
		end)
	else
		yakin = 0
		Efek.suara("Kembali")
		Pengaturan.tutup()
		saatKeluar()
	end
end)
bKeluar.b.Visible = false

------------------------------------------------------------------ buka & tutup
local nomor = 0
function Pengaturan.buka()
	if Pengaturan.terbuka then
		return
	end
	nomor += 1
	Pengaturan.terbuka = true
	aturSkala()
	for _, fn in segar do
		fn(true)
	end
	pilihTab(dipilih or "Grafik", true)
	layar.Enabled = true
	Efek.suara("BukaPengaturan")
	gelap.BackgroundTransparency = 1
	tween(gelap, 0.25, { BackgroundTransparency = 0.12 })
	skala.Scale = ukuran * (Panel.ringan() and 1 or 0.9)
	tween(skala, 0.26, { Scale = ukuran }, Enum.EasingStyle.Back)
end
function Pengaturan.tutup()
	if not Pengaturan.terbuka then
		return
	end
	nomor += 1
	local n = nomor
	Pengaturan.terbuka = false
	geser = nil
	Efek.suara("TutupPengaturan")
	tween(gelap, 0.12, { BackgroundTransparency = 1 })
	tween(skala, 0.13, { Scale = ukuran * 0.86 }, Enum.EasingStyle.Quad)
	task.delay(0.13, function()
		if n == nomor then
			layar.Enabled = false
		end
	end)
end
function Pengaturan.saklar()
	if Pengaturan.terbuka then
		Pengaturan.tutup()
	else
		Pengaturan.buka()
	end
end
gelap.Activated:Connect(function() -- menekan di luar papan = tutup
	Pengaturan.tutup()
end)
Setelan.dengar(function()
	if Pengaturan.terbuka then
		for _, fn in segar do
			fn(false)
		end
	end
end)

------------------------------------------------------------------ tombol kecil kanan atas, tanda kursor bebas, dan FPS
local kecil = A.layar("SetanTombolSetelan", 9)
local skalaKecil = buat("UIScale", {})
local bSetelan = buat("TextButton", { Name = "BukaSetelan", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = V2(1, 0), Position = UDim2.new(1, -14, 0, 7), Size = UDim2.fromOffset(44, 44), Visible = false, Parent = kecil }, { skalaKecil })
local gigi = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(38, 38), Parent = bSetelan })
Potret.ikon(gigi, "atur")
local diTarung = false
bSetelan.MouseEnter:Connect(function()
	tween(gigi, 0.35, { Rotation = 50 }, Enum.EasingStyle.Back)
end)
bSetelan.MouseLeave:Connect(function()
	tween(gigi, 0.3, { Rotation = 0 })
end)
bSetelan.Activated:Connect(function()
	gigi.Rotation = 0
	tween(gigi, 0.5, { Rotation = 180 }, Enum.EasingStyle.Back)
	if diTarung then -- di tengah duel langsung terbuka
		Pengaturan.buka()
	else
		Panel.terbang("atur", gigi, Panel.DEBU, Pengaturan.buka) -- pembukaannya hanya sekali tiap sesi
	end
end)
local tanda = kotak({ BackgroundColor3 = C.malam, BackgroundTransparency = 0.25, AnchorPoint = V2(0, 1), Position = UDim2.new(0, 18, 1, -18), Size = UDim2.fromOffset(268, 34), Visible = false, Parent = kecil }, { sudut(17) })
teks({ Text = "Kursor bebas. Ctrl untuk mengunci lagi", TextSize = 15, Size = UDim2.fromScale(1, 1), Parent = tanda })
local fps = teks({ Text = "", FontFace = ISIB, TextSize = 15, TextColor3 = Color3.fromRGB(191, 191, 191), TextXAlignment = KANAN, AnchorPoint = V2(1, 1), Position = UDim2.new(1, -14, 1, -4), Size = UDim2.fromOffset(90, 18), Visible = false, Parent = kecil }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.4 }) })
task.spawn(function()
	while true do
		task.wait(0.5)
		fps.Visible = V.TampilFPS
		if V.TampilFPS then
			local f = math.floor(Grafik.fps + 0.5)
			fps.Text = f .. " FPS"
			fps.TextColor3 = f >= 50 and Color3.fromRGB(191, 191, 191) or f >= 30 and C.kunyit or Color3.fromRGB(131, 131, 131)
		end
	end
end)
local keadaan
function Pengaturan.keadaan(diDuel, bebas, santai) -- santai = di lobi atau menu. Dipanggil tiap frame; hanya bekerja kalau berubah
	local k = (diDuel and 1 or 0) + (bebas and 2 or 0) + (santai and 4 or 0)
	if keadaan == k then
		return
	end
	keadaan = k
	diTarung = diDuel
	bKeluar.b.Visible = diDuel
	bSetelan.Visible = santai or diDuel and (bebas or not PC)
	tanda.Visible = diDuel and bebas and PC
end
function Pengaturan.pasang(fnKeluar)
	saatKeluar = fnKeluar
end

return Pengaturan
