--!nonstrict
--[[
	IKON — gambar kecil dari Frame biasa (tanpa aset gambar), dipakai tombol HP dan pil kartu.
	Ikon.buat(induk, nama, ukuran, warna) -> Frame. Daftar namanya ada di PAKAI. Ikon.untuk(karakter, aksi) -> nama atau nil.
]]
local A = require(script.Parent.Alat)
local Gambar = require(script.Parent.Gambar)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local C, buat, kotak = A.C, A.buat, A.kotak
local rgb = Color3.fromRGB
local EMAS, TUA, HIJAU, MERAH = rgb(255, 200, 72), rgb(150, 92, 22), rgb(196, 208, 176), rgb(255, 44, 40)
local Ikon = {}

local PAKAI = {
	Tuyul = { Berat = "koin", Elak = "jejak", Jurus = "kembar", Ultimate = "kantong" },
	Jawara = { Berat = "telapak", Jurus = "cakar", Ultimate = "maung" },
	Zeus = { Berat = "lembing", Jurus = "petir", Ultimate = "badai" },
	Rasdi = { Berat = "sleding", Jurus = "tinta", Ultimate = "rudal" },
	MayorDauf = { Berat = "ranjau", Jurus = "roket", Ultimate = "rudal" },
	JawaraSlot = { Berat = "koin", Jurus = "gulungan", Ultimate = "zonk" },
	Emak = { Berat = "guling", Jurus = "sandal", Ultimate = "sapu" },
	Buto = { Berat = "bahu", Jurus = "belah", Ultimate = "remuk" },
}
-- tombol HP: semua karakter punya gambar, jadi tombolnya dikenali dari bentuk, bukan dari membaca tulisan kecil
local TOMBOL = {
	Pocong = { Berat = "hantam", Jurus = "nisan", Ultimate = "liang" },
	Kuntilanak = { Berat = "kuku", Jurus = "jerit", Ultimate = "bulan" },
	Genderuwo = { Berat = "hantam", Jurus = "gempa", Ultimate = "amuk" },
	TungTung = { Berat = "pentung", Jurus = "irama", Ultimate = "bulan" },
	Ustadz = { Berat = "telapakCahaya", Jurus = "api", Ultimate = "fajar" },
	Dukun = { Berat = "tetes", Jurus = "mata", Ultimate = "keris" },
}
Config.turun(TOMBOL)
local UMUM = { Ringan = "tinju", Elak = "elak", Kunci = "bidik" }
function Ikon.tombol(karakter, aksi)
	return PAKAI[karakter] and PAKAI[karakter][aksi] or TOMBOL[karakter] and TOMBOL[karakter][aksi] or UMUM[aksi]
end
function Ikon.untuk(karakter, aksi)
	return PAKAI[karakter] and PAKAI[karakter][aksi]
end

-- bentuk memakai angka 0..1 terhadap ukuran ikon
local function bulat(w, x, y, l, t, warna, tembus, putar, z)
	return kotak({ BackgroundColor3 = warna, BackgroundTransparency = tembus or 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(l, t), Rotation = putar or 0, ZIndex = z or 1, Parent = w }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }) })
end
local G = {}
local function gulungan(w, isi, warna) -- tiga jendela mesin slot
	kotak({ BackgroundColor3 = rgb(64, 18, 86), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.04, 0.66), Parent = w }, { buat("UICorner", { CornerRadius = UDim.new(0.14, 0) }), buat("UIStroke", { Color = EMAS, Thickness = 1.5 }) })
	for i = 1, 3 do
		buat("TextLabel", { BackgroundColor3 = rgb(250, 240, 214), BorderSizePixel = 0, Text = isi, TextColor3 = warna, TextScaled = true, Font = Enum.Font.Bangers, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + (i - 2) * 0.32, 0.5), Size = UDim2.fromScale(0.28, 0.5), ZIndex = 2, Parent = w })
	end
end
function G.gulungan(w) gulungan(w, "7", rgb(214, 24, 36)) end
function G.zonk(w) gulungan(w, "💀", rgb(255, 255, 255)) end
function G.koin(w) -- koin berlubang yang sedang berputar: dua sisi terlihat
	bulat(w, 0.60, 0.5, 0.72, 0.84, TUA)
	bulat(w, 0.46, 0.5, 0.72, 0.84, EMAS)
	bulat(w, 0.46, 0.5, 0.54, 0.64, rgb(226, 150, 40))
	kotak({ BackgroundColor3 = rgb(84, 48, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.46, 0.5), Size = UDim2.fromScale(0.18, 0.21), Parent = w })
	bulat(w, 0.30, 0.27, 0.13, 0.07, C.putih, 0.15, -42)
end
local function telapak(w, x, y, k, warna, tembus, kiri)
	bulat(w, x, y + 0.10 * k, 0.24 * k, 0.40 * k, warna, tembus, kiri and -8 or 8)
	bulat(w, x + (kiri and 0.03 or -0.03) * k, y - 0.06 * k, 0.32 * k, 0.28 * k, warna, tembus)
	for i = 1, 4 do
		local d = kiri and i or 5 - i
		bulat(w, x + (i - 2.5) * 0.105 * k, y - (0.24 + (d == 1 and 0.02 or d == 4 and -0.04 or 0.03)) * k, 0.09 * k, 0.11 * k, warna, tembus)
	end
end
function G.jejak(w) -- jejak kaki kecil dengan bayangan yang tertinggal
	telapak(w, 0.24, 0.72, 0.62, HIJAU, 0.72, true)
	telapak(w, 0.42, 0.42, 0.74, HIJAU, 0.45, false)
	telapak(w, 0.72, 0.40, 1, HIJAU, 0, true)
end
local function sosok(w, x, warna, tembus, mata)
	bulat(w, x - 0.21, 0.32, 0.20, 0.12, warna, tembus, 32)
	bulat(w, x + 0.21, 0.32, 0.20, 0.12, warna, tembus, -32)
	bulat(w, x, 0.33, 0.40, 0.42, warna, tembus)
	bulat(w, x, 0.72, 0.34, 0.44, warna, tembus)
	if mata then
		bulat(w, x - 0.08, 0.34, 0.085, 0.10, rgb(120, 66, 0), 0)
		bulat(w, x + 0.08, 0.34, 0.085, 0.10, rgb(120, 66, 0), 0)
	end
end
function G.kembar(w) -- dua siluet bertumpuk
	sosok(w, 0.68, EMAS, 0.45)
	sosok(w, 0.38, HIJAU, 0, true)
end
function G.kantong(w) -- kantong koin terbuka, jejak merah menyabet di belakangnya
	for i = 1, 9 do
		local a = math.rad(-200 + i * 22)
		bulat(w, 0.5 + math.cos(a) * 0.46, 0.52 + math.sin(a) * 0.44, 0.19, 0.03 + 0.012 * i, MERAH, 0.55 - 0.055 * i, math.deg(a) + 90)
	end
	bulat(w, 0.5, 0.68, 0.66, 0.56, rgb(140, 86, 48))
	bulat(w, 0.5, 0.45, 0.42, 0.15, rgb(92, 52, 28))
	for _, k in { { 0.38, 0.38 }, { 0.62, 0.37 }, { 0.5, 0.31 } } do
		bulat(w, k[1], k[2], 0.19, 0.19, EMAS)
	end
	bulat(w, 0.36, 0.62, 0.09, 0.22, rgb(196, 134, 84), 0.3, 18)
end

local TOSKA, LANGIT = rgb(150, 240, 210), rgb(130, 196, 255)
local function gambar(w, nama, warna, skala)
	buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(skala, skala), Image = Gambar.id(nama), ImageColor3 = warna, Parent = w })
end
function G.maung(w) gambar(w, "Maung", TOSKA, 1.2) end
function G.cakar(w) gambar(w, "Cakar", TOSKA, 1.05) end
function G.telapak(w) -- telapak terbuka dengan gelombang tenaga
	for i = 1, 2 do
		local o = bulat(w, 0.5, 0.5, 0.62 + i * 0.2, 0.62 + i * 0.2, TOSKA, 1)
		buat("UIStroke", { Color = TOSKA, Thickness = 1.5, Transparency = 0.25 * i, Parent = o })
	end
	bulat(w, 0.5, 0.60, 0.34, 0.32, C.tulang)
	for i, y in { 0.34, 0.27, 0.26, 0.32 } do
		bulat(w, 0.33 + i * 0.068 * 1.0, y + 0.10, 0.075, 0.30, C.tulang, 0, (i - 2.5) * 6)
	end
	bulat(w, 0.70, 0.56, 0.09, 0.26, C.tulang, 0, 42)
end
local function zigzag(w, titik, tebal, warna)
	for i = 1, #titik - 1 do
		local a, b = titik[i], titik[i + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		bulat(w, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, math.sqrt(dx * dx + dy * dy) + tebal * 0.6, tebal, warna, 0, math.deg(math.atan2(dy, dx)))
	end
end
function G.petir(w)
	local t = { { 0.62, 0.06 }, { 0.36, 0.48 }, { 0.62, 0.48 }, { 0.36, 0.95 } }
	zigzag(w, t, 0.19, LANGIT)
	zigzag(w, t, 0.09, C.putih)
end
function G.lembing(w)
	local t = { { 0.92, 0.08 }, { 0.62, 0.32 }, { 0.68, 0.40 }, { 0.36, 0.60 }, { 0.42, 0.68 }, { 0.08, 0.92 } }
	zigzag(w, t, 0.13, LANGIT)
	zigzag(w, t, 0.06, C.putih)
end
local function petak(w, x, y, l, t, warna, putar, z)
	return kotak({ BackgroundColor3 = warna, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(l, t), Rotation = putar or 0, ZIndex = z or 1, Parent = w }, { buat("UICorner", { CornerRadius = UDim.new(0.12, 0) }) })
end
local DASTER, DAGING = rgb(226, 108, 150), rgb(126, 184, 84)
function G.guling(w) -- kaki menendang keluar dari putaran
	for i = 1, 8 do
		local a = math.rad(-30 + i * 30)
		bulat(w, 0.42 + math.cos(a) * 0.34, 0.46 + math.sin(a) * 0.34, 0.20, 0.05 + 0.012 * i, DASTER, 0.72 - 0.08 * i, math.deg(a) + 90)
	end
	petak(w, 0.60, 0.44, 0.52, 0.20, C.tulang, -24)
	petak(w, 0.86, 0.30, 0.17, 0.36, DASTER, -24)
end
function G.sandal(w) -- sandal jepit yang melesat
	for i = 1, 3 do
		petak(w, 0.16 + (i % 2) * 0.05, 0.30 + i * 0.16, 0.24, 0.045, rgb(190, 120, 236), 0)
	end
	bulat(w, 0.62, 0.5, 0.46, 0.82, rgb(66, 108, 196), 0, 38)
	bulat(w, 0.62, 0.5, 0.38, 0.72, C.tulang, 0, 38)
	petak(w, 0.60, 0.40, 0.075, 0.34, rgb(66, 108, 196), 8, 2)
	petak(w, 0.74, 0.50, 0.075, 0.34, rgb(66, 108, 196), 68, 2)
end
function G.sapu(w) -- sapu lidi raksasa dan sepasang mata merah
	petak(w, 0.66, 0.30, 0.10, 0.60, rgb(150, 104, 58), 40)
	petak(w, 0.46, 0.53, 0.22, 0.10, MERAH, 40, 3)
	for i = -3, 3 do
		petak(w, 0.30 + i * 0.045, 0.73 + i * 0.038, 0.05, 0.44, i % 2 == 0 and rgb(222, 184, 108) or rgb(190, 148, 78), 40 + i * 5, 2)
	end
end
function G.bahu(w) -- badan besar menabrak ke kanan
	for i = 1, 3 do
		petak(w, 0.13, 0.28 + i * 0.16, 0.20 + (i % 2) * 0.06, 0.05, C.tulang, 0)
	end
	bulat(w, 0.44, 0.66, 0.46, 0.50, DAGING)
	bulat(w, 0.60, 0.46, 0.42, 0.40, DAGING)
	bulat(w, 0.50, 0.26, 0.28, 0.28, DAGING)
	petak(w, 0.90, 0.46, 0.05, 0.56, EMAS, 0)
	petak(w, 0.94, 0.24, 0.05, 0.22, EMAS, 40)
	petak(w, 0.94, 0.68, 0.05, 0.22, EMAS, -40)
end
function G.belah(w) -- tinju menghantam, tanah terbelah lurus ke depan
	petak(w, 0.24, 0.34, 0.30, 0.34, DAGING, 0)
	petak(w, 0.24, 0.16, 0.22, 0.20, DAGING, 0)
	zigzag(w, { { 0.10, 0.66 }, { 0.34, 0.60 }, { 0.52, 0.70 }, { 0.74, 0.60 }, { 0.94, 0.68 } }, 0.075, EMAS)
	for i = 0, 2 do
		petak(w, 0.46 + i * 0.21, 0.50 - i * 0.07, 0.13, 0.22 + i * 0.09, rgb(150, 128, 100), 16)
	end
	petak(w, 0.5, 0.86, 0.92, 0.13, rgb(120, 100, 78), 0)
end
function G.remuk(w) -- lawan dijunjung di atas kepala
	petak(w, 0.5, 0.18, 0.86, 0.15, C.tulang, 0)
	bulat(w, 0.90, 0.18, 0.19, 0.19, C.tulang)
	petak(w, 0.28, 0.40, 0.11, 0.40, DAGING, -10)
	petak(w, 0.72, 0.40, 0.11, 0.40, DAGING, 10)
	bulat(w, 0.5, 0.47, 0.25, 0.27, DAGING)
	petak(w, 0.5, 0.76, 0.48, 0.36, DAGING, 0)
	petak(w, 0.5, 0.90, 0.50, 0.11, EMAS, 0)
end
function G.sleding(w) -- sepatu meluncur dengan garis gerak
	petak(w, 0.60, 0.30, 0.24, 0.5, C.tulang, 24)
	petak(w, 0.42, 0.66, 0.66, 0.24, C.tulang, 6)
	petak(w, 0.42, 0.81, 0.74, 0.07, rgb(120, 120, 120), 6)
	for i = 0, 2 do
		petak(w, 0.88, 0.5 + i * 0.16, 0.22, 0.05, rgb(170, 170, 170))
	end
end
function G.tinta(w) -- tetes besar dan cipratannya
	petak(w, 0.5, 0.40, 0.40, 0.40, C.tulang, 45)
	bulat(w, 0.5, 0.58, 0.60, 0.60, C.tulang)
	bulat(w, 0.39, 0.60, 0.12, 0.22, rgb(130, 130, 130), 0, 20, 2)
	bulat(w, 0.14, 0.30, 0.15, 0.15, C.tulang)
	bulat(w, 0.87, 0.36, 0.12, 0.12, C.tulang)
	bulat(w, 0.88, 0.84, 0.16, 0.16, C.tulang)
end
function G.ranjau(w)
	petak(w, 0.5, 0.70, 0.92, 0.20, C.tulang)
	petak(w, 0.5, 0.50, 0.60, 0.20, rgb(170, 170, 170))
	bulat(w, 0.5, 0.34, 0.22, 0.22, C.tulang)
	for i, x in { -1, 0, 1 } do
		petak(w, 0.5 + x * 0.26, 0.11 + math.abs(x) * 0.07, 0.05, 0.17, C.tulang, x * 34)
	end
end
function G.roket(w)
	petak(w, 0.44, 0.56, 0.62, 0.15, C.tulang, -45)
	petak(w, 0.70, 0.30, 0.34, 0.27, C.tulang, -45)
	bulat(w, 0.80, 0.20, 0.27, 0.27, C.tulang)
	petak(w, 0.21, 0.79, 0.08, 0.40, rgb(150, 150, 150), -45)
end
function G.rudal(w) -- rudal menukik
	petak(w, 0.5, 0.42, 0.32, 0.50, C.tulang)
	bulat(w, 0.5, 0.68, 0.32, 0.50, C.tulang)
	petak(w, 0.5, 0.60, 0.34, 0.06, rgb(110, 110, 110), 0, 2)
	petak(w, 0.29, 0.20, 0.10, 0.32, rgb(170, 170, 170), 28)
	petak(w, 0.71, 0.20, 0.10, 0.32, rgb(170, 170, 170), -28)
end
function G.badai(w)
	for _, k in { { 0.28, 0.36, 0.38 }, { 0.52, 0.26, 0.46 }, { 0.75, 0.37, 0.36 }, { 0.5, 0.42, 0.7 } } do
		bulat(w, k[1], k[2], k[3], k[3] * 0.72, rgb(112, 128, 170))
	end
	for _, x in { 0.26, 0.50, 0.74 } do
		zigzag(w, { { x + 0.05, 0.58 }, { x - 0.04, 0.74 }, { x + 0.05, 0.74 }, { x - 0.05, 0.95 } }, 0.06, rgb(255, 226, 130))
	end
end

local function balok(w, x, y, l, t, warna, tembus, putar, sudut)
	return kotak({ BackgroundColor3 = warna, BackgroundTransparency = tembus or 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(l, t), Rotation = putar or 0, Parent = w }, { buat("UICorner", { CornerRadius = UDim.new(sudut or 0.25, 0) }) })
end
local function cincin(w, x, y, d, warna, tebal, tembus)
	local o = bulat(w, x, y, d, d, warna, 1)
	buat("UIStroke", { Color = warna, Thickness = tebal, Transparency = tembus or 0, Parent = o })
end
local JINGGA, BATU, DARAH, UNGU = rgb(255, 150, 60), rgb(176, 174, 184), rgb(236, 74, 62), rgb(206, 140, 255)
local GELAP = rgb(30, 24, 30)
local function kepalan(w, x, y, k, warna) -- kepalan tangan menghadap depan
	balok(w, x, y + 0.12 * k, 0.66 * k, 0.46 * k, warna, 0, 0, 0.3)
	for i = 1, 4 do
		balok(w, x + (i - 2.5) * 0.17 * k, y - 0.10 * k, 0.15 * k, 0.34 * k, warna, 0, 0, 0.4)
	end
	balok(w, x + 0.02 * k, y + 0.13 * k, 0.50 * k, 0.14 * k, warna:Lerp(GELAP, 0.28), 0, -8, 0.5)
end
local function tangan(w, x, y, k, warna) -- telapak tangan terbuka
	bulat(w, x, y + 0.16 * k, 0.42 * k, 0.40 * k, warna)
	for i, t in { 0.02, -0.05, -0.05, 0.0 } do
		bulat(w, x + (i - 2.5) * 0.115 * k, y + (t - 0.14) * k, 0.095 * k, 0.42 * k, warna, 0, (i - 2.5) * 9)
	end
	bulat(w, x + 0.27 * k, y + 0.10 * k, 0.10 * k, 0.32 * k, warna, 0, 42)
end
function G.tinju(w)
	kepalan(w, 0.5, 0.5, 1.05, C.tulang)
end
function G.hantam(w) -- kepalan dengan percikan benturan
	for i = 1, 6 do
		local a = math.rad(i * 60 - 30)
		balok(w, 0.5 + math.cos(a) * 0.46, 0.5 + math.sin(a) * 0.46, 0.2, 0.07, JINGGA, 0, math.deg(a), 0.5)
	end
	kepalan(w, 0.5, 0.5, 0.72, C.tulang)
end
function G.elak(w) -- dua panah melesat
	for k, x in { 0.36, 0.68 } do
		balok(w, x, 0.36, 0.38, 0.12, C.tulang, k == 1 and 0.5 or 0, 45, 0.5)
		balok(w, x, 0.60, 0.38, 0.12, C.tulang, k == 1 and 0.5 or 0, -45, 0.5)
	end
end
function G.bidik(w)
	cincin(w, 0.5, 0.5, 0.62, C.tulang, 2)
	bulat(w, 0.5, 0.5, 0.16, 0.16, EMAS)
	for i = 0, 3 do
		local a = math.rad(i * 90)
		balok(w, 0.5 + math.cos(a) * 0.38, 0.5 + math.sin(a) * 0.38, 0.22, 0.08, C.tulang, 0, i * 90, 0.5)
	end
end
local function batuNisan(w, x, y, k, warna)
	bulat(w, x, y - 0.18 * k, 0.5 * k, 0.5 * k, warna)
	balok(w, x, y + 0.10 * k, 0.5 * k, 0.58 * k, warna, 0, 0, 0)
	balok(w, x, y - 0.08 * k, 0.26 * k, 0.06 * k, GELAP, 0.2, 0, 0.5)
	balok(w, x, y + 0.06 * k, 0.26 * k, 0.06 * k, GELAP, 0.2, 0, 0.5)
end
function G.nisan(w)
	batuNisan(w, 0.5, 0.5, 1, BATU)
	bulat(w, 0.5, 0.88, 0.94, 0.2, rgb(132, 96, 66))
end
function G.liang(w) -- tangan keluar dari tanah
	tangan(w, 0.5, 0.42, 0.95, rgb(190, 210, 190))
	bulat(w, 0.5, 0.84, 1, 0.26, rgb(112, 80, 56))
	bulat(w, 0.5, 0.78, 0.6, 0.12, rgb(44, 30, 26))
end
function G.kuku(w)
	for i, x in { 0.28, 0.5, 0.72 } do
		balok(w, x, 0.5, 0.11, i == 2 and 0.94 or 0.76, UNGU:Lerp(C.putih, 0.4), 0, 24, 0.5)
	end
end
function G.jerit(w) -- gelombang suara
	bulat(w, 0.26, 0.5, 0.34, 0.52, C.tulang)
	bulat(w, 0.26, 0.53, 0.18, 0.32, GELAP)
	for i = 1, 3 do
		balok(w, 0.44 + i * 0.15, 0.5, 0.075, 0.18 + i * 0.22, UNGU:Lerp(C.putih, 0.25), i * 0.17, 0, 0.5)
	end
end
function G.bulan(w)
	bulat(w, 0.46, 0.52, 0.78, 0.78, rgb(255, 232, 168))
	bulat(w, 0.62, 0.42, 0.66, 0.66, rgb(24, 22, 28))
	bulat(w, 0.72, 0.36, 0.11, 0.11, rgb(255, 232, 168))
	bulat(w, 0.86, 0.62, 0.07, 0.07, rgb(255, 232, 168))
end
function G.gempa(w) -- tanah terbelah
	balok(w, 0.5, 0.74, 0.98, 0.13, BATU, 0, 0, 0.5)
	zigzag(w, { { 0.52, 0.70 }, { 0.44, 0.80 }, { 0.58, 0.88 }, { 0.48, 0.98 } }, 0.09, JINGGA)
	for i, x in { 0.18, 0.5, 0.82 } do
		balok(w, x, i == 2 and 0.36 or 0.46, 0.13, i == 2 and 0.5 or 0.32, JINGGA, 0.1, (i - 2) * 18, 0.5)
	end
end
function G.amuk(w)
	gambar(w, "Cakar", DARAH, 1.1)
end
function G.pentung(w)
	balok(w, 0.62, 0.38, 0.62, 0.27, rgb(206, 150, 88), 0, -45, 0.5)
	balok(w, 0.30, 0.70, 0.46, 0.13, rgb(150, 98, 54), 0, -45, 0.5)
	bulat(w, 0.76, 0.24, 0.17, 0.17, rgb(240, 196, 132))
end
function G.irama(w) -- tiga ketukan
	for i, t in { 0.42, 0.66, 0.92 } do
		balok(w, 0.2 + (i - 1) * 0.3, 0.96 - t / 2, 0.19, t, JINGGA:Lerp(EMAS, i / 3), 0, 0, 0.5)
	end
end
function G.telapakCahaya(w)
	cincin(w, 0.5, 0.5, 0.96, EMAS, 1.5, 0.35)
	tangan(w, 0.5, 0.54, 0.86, C.tulang)
end
function G.api(w)
	bulat(w, 0.5, 0.64, 0.66, 0.64, JINGGA)
	balok(w, 0.5, 0.36, 0.44, 0.44, JINGGA, 0, 45, 0.2)
	bulat(w, 0.5, 0.72, 0.38, 0.42, rgb(255, 226, 120))
end
function G.fajar(w) -- matahari terbit
	for i = 1, 5 do
		local a = math.rad(180 + i * 30)
		balok(w, 0.5 + math.cos(a) * 0.44, 0.70 + math.sin(a) * 0.52, 0.2, 0.07, EMAS, 0, math.deg(a), 0.5)
	end
	bulat(w, 0.5, 0.66, 0.48, 0.48, rgb(255, 232, 150))
	balok(w, 0.5, 0.84, 1, 0.1, C.tulang, 0, 0, 0.5)
end
function G.tetes(w)
	for _, k in { { 0.34, 0.60, 0.40 }, { 0.70, 0.40, 0.30 }, { 0.72, 0.80, 0.20 } } do
		bulat(w, k[1], k[2], k[3], k[3], LANGIT)
		balok(w, k[1], k[2] - k[3] * 0.40, k[3] * 0.62, k[3] * 0.62, LANGIT, 0, 45, 0.15)
	end
end
function G.mata(w)
	bulat(w, 0.5, 0.5, 1, 0.58, C.tulang)
	bulat(w, 0.5, 0.5, 0.46, 0.46, UNGU)
	bulat(w, 0.5, 0.5, 0.13, 0.36, GELAP)
end
function G.keris(w)
	zigzag(w, { { 0.90, 0.06 }, { 0.74, 0.18 }, { 0.70, 0.34 }, { 0.54, 0.42 }, { 0.50, 0.56 }, { 0.36, 0.64 } }, 0.13, BATU:Lerp(C.putih, 0.4))
	balok(w, 0.33, 0.68, 0.36, 0.10, EMAS, 0, 45, 0.5)
	balok(w, 0.18, 0.83, 0.30, 0.13, rgb(150, 92, 50), 0, -45, 0.5)
end

function Ikon.buat(induk, nama, ukuran)
	local w = kotak({ Name = "Ikon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(ukuran, ukuran), Parent = induk })
	G[nama](w)
	return w
end

return Ikon
