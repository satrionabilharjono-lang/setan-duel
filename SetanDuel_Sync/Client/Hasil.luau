--!nonstrict
-- HASIL — layar akhir duel: MENANG / KALAH, pemenang, dan ringkasan pertarungan.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Kilau = require(script.Parent.Kilau)
local Efek = require(script.Parent.Efek)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, tween = A.buat, A.kotak, A.teks, A.tween
local V2 = Vector2.new
local Hasil = {}
local KIRI = Enum.TextXAlignment.Left

local layar = A.layar("SetanHasil", 8)
layar.Enabled = false
local tabirGelap = kotak({ BackgroundColor3 = C.malam, BackgroundTransparency = 1, Position = UDim2.fromOffset(-200, -80), Size = UDim2.new(0.62, 200, 1, 160), Parent = layar }, { buat("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.55, 0.35), NumberSequenceKeypoint.new(1, 1) }) }) })
local bara = Kilau.bara(layar, Config.Tampilan.Bara, C.kunyit)
bara.nyala = false
local w = A.wadah(layar, 0, 0.5, 0.06, 0.5, 700, 540)
local grupJudul, bukaJudul = Kilau.tabir(w, { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(700, 124) })
local judul = A.teksBesar({ Text = "", FontFace = JUDULB, TextSize = 116, TextXAlignment = KIRI, Position = UDim2.fromOffset(4, 0), Size = UDim2.fromScale(1, 1), Parent = grupJudul })
local garis = kotak({ BackgroundColor3 = C.kunyit, Position = UDim2.fromOffset(8, 128), Size = UDim2.fromOffset(0, 2), Parent = w }, { buat("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
local grupNama, bukaNama = Kilau.tabir(w, { Position = UDim2.fromOffset(0, 138), Size = UDim2.fromOffset(700, 46) })
local pemenang = teks({ Text = "", FontFace = JUDULB, TextSize = 30, TextXAlignment = KIRI, Position = UDim2.fromOffset(8, 0), Size = UDim2.fromScale(1, 1), Parent = grupNama })
local baris = {}
for i, n in { "Pukulan masuk", "Damage", "Rangkaian terpanjang", "Parry" } do
	local b = kotak({ BackgroundColor3 = C.tulang, BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 194 + (i - 1) * 45), Size = UDim2.fromOffset(430, 40), Parent = w }, { buat("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	baris[i] = {
		b = b,
		l = teks({ Text = n, TextSize = 20, TextColor3 = C.tulang, TextTransparency = 1, TextXAlignment = KIRI, Position = UDim2.fromOffset(14, 0), Size = UDim2.fromScale(0.7, 1), Parent = b }),
		a = teks({ Text = "0", FontFace = JUDULB, TextSize = 30, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = V2(1, 0), Position = UDim2.new(1, -14, 0, 0), Size = UDim2.fromScale(0.3, 1), Parent = b }),
	}
end

-- koin: angka naik pelan, lalu tombol langsung muncul
local papanKoin = kotak({ BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 382), Size = UDim2.fromOffset(430, 66), Visible = false, Parent = w })
Panel.kuas(papanKoin, "sisi", Color3.fromRGB(44, 44, 46), { z = 0 })
do
	local koin = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(38, 33), Size = UDim2.fromOffset(46, 46), Parent = papanKoin })
	Potret.ikon(koin, "koin")
end
local angkaKoin = teks({ Text = "0", FontFace = JUDULB, TextSize = 38, TextColor3 = C.emas, TextXAlignment = KIRI, Position = UDim2.fromOffset(70, 0), Size = UDim2.new(0, 170, 1, 0), Parent = papanKoin })
local tambahKoin = teks({ Text = "", FontFace = ISIB, TextSize = 24, TextColor3 = C.tulang, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(236, 6), Size = UDim2.fromOffset(180, 28), Parent = papanKoin })
local rincianKoin = teks({ Text = "", TextSize = 15, TextColor3 = C.tulang:Lerp(C.abu, 0.3), TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Center, Position = UDim2.fromOffset(164, 32), Size = UDim2.fromOffset(254, 32), Parent = papanKoin })
local RINGKAS = { ["Menang duel"] = "Menang", ["Menang lawan bot"] = "Menang", ["Ronde dimenangkan"] = "Ronde", ["Menang beruntun"] = "Beruntun", ["Menang pertama hari ini"] = "Pertama hari ini", ["Bonus 2x Koin"] = "2x Koin" }
local skalaKoin = buat("UIScale", { Parent = angkaKoin })

local TERANG, KELABU = Color3.fromRGB(124, 124, 127), Color3.fromRGB(56, 56, 58)
local function tombolHasil(nama, tulisan, x, lebar, penuh)
	local b = buat("TextButton", { Name = nama, Text = "", AutoButtonColor = false, Active = true, BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = V2(0, 0.5), Position = UDim2.fromOffset(x, 490), Size = UDim2.fromOffset(lebar, 58), ClipsDescendants = true, Visible = false, Parent = w })
	local skala = buat("UIScale", { Parent = b })
	Panel.kuas(b, "tombol", penuh and TERANG or KELABU, { z = 1 })
	local t = teks({ Text = tulisan, FontFace = ISIB, TextSize = 21, ZIndex = 2, Size = UDim2.fromScale(1, 1), Parent = b })
	return b, skala, t, Kilau.lintas(b, C.putih, 0.3)
end
local tombolPulang, skalaPulang, _, lintasPulang = tombolHasil("KembaliLobi", "Kembali ke lobi", 8, 210, true)
local tombolUlang, skalaUlang, tulisUlang, lintasUlang = tombolHasil("TandingUlang", "Tanding ulang", 228, 210, false)
local ketUlang = teks({ Text = "", TextSize = 18, TextColor3 = C.tulang:Lerp(C.abu, 0.35), TextXAlignment = KIRI, Position = UDim2.fromOffset(10, 522), Size = UDim2.fromOffset(560, 26), Parent = w })
local mauUlang, duaPemain = false, false
local saatUlang, saatPulang = function() end, function() end
local lompati = nil -- menekan layar saat koin menghitung: langsung ke hasilnya
function Hasil.pasang(ulang, pulang)
	saatUlang, saatPulang = ulang, pulang
end
local sudahPulang = false
tombolPulang.MouseEnter:Connect(function()
	tween(skalaPulang, 0.18, { Scale = 1.04 }, Enum.EasingStyle.Back)
	lintasPulang(0.55)
	Efek.suara("Sorot")
end)
tombolPulang.MouseLeave:Connect(function()
	tween(skalaPulang, 0.18, { Scale = 1 })
end)
tombolPulang.Activated:Connect(function()
	if layar.Enabled and not sudahPulang then
		sudahPulang = true
		Efek.suara("Klik")
		saatPulang()
	end
end)
game:GetService("UserInputService").InputBegan:Connect(function(input)
	if lompati and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		lompati()
	end
end)
tombolUlang.MouseEnter:Connect(function()
	if not mauUlang then
		tween(skalaUlang, 0.18, { Scale = 1.04 }, Enum.EasingStyle.Back)
		lintasUlang(0.55)
		Efek.suara("Sorot")
	end
end)
tombolUlang.MouseLeave:Connect(function()
	tween(skalaUlang, 0.18, { Scale = 1 })
end)
tombolUlang.Activated:Connect(function()
	if not mauUlang and layar.Enabled then
		mauUlang = true
		Efek.suara("Klik")
		tulisUlang.Text = "Siap"
		tombolUlang.Kuas.ImageColor3 = TERANG
		ketUlang.Text = duaPemain and "Menunggu jawaban lawan…" or ""
		tombolTawaran.Visible = false
		saatUlang()
	end
end)
function Hasil.mauUlang(saya) -- kabar dari server: seseorang setuju tanding ulang
	if not saya and layar.Enabled then
		Efek.suara("Tantangan")
		ketUlang.Text = mauUlang and "" or "Lawanmu mau tanding ulang"
		ketUlang.TextColor3 = C.kunyit
	end
end

-- setelah melawan Penunggu Arena: ada pemain asli yang sedang mencari lawan
local tombolTawaran, skalaTawaran, tulisTawaran, lintasTawaran = tombolHasil("LawanPemain", "", 448, 246, true)
local saatTawaran, tawaran = function() end, nil
tombolTawaran.MouseEnter:Connect(function()
	tween(skalaTawaran, 0.18, { Scale = 1.04 }, Enum.EasingStyle.Back)
	lintasTawaran(0.55)
	Efek.suara("Sorot")
end)
tombolTawaran.MouseLeave:Connect(function()
	tween(skalaTawaran, 0.18, { Scale = 1 })
end)
tombolTawaran.Activated:Connect(function()
	if tawaran and layar.Enabled and not sudahPulang then
		sudahPulang, tawaran = true, nil
		Efek.suara("Klik")
		tulisTawaran.Text = "Siap"
		saatTawaran()
	end
end)
local function tampilTawaran() -- tidak muncul sebelum tombol lainnya
	local ya = tawaran ~= nil and tombolPulang.Visible and not mauUlang
	if ya then
		tulisTawaran.Text = tawaran.jenis == "Lawan" and "Lawan " .. tawaran.nama or "Tunggu " .. tawaran.nama
		tulisTawaran.TextSize = math.min(21, 236 / #tulisTawaran.Text / 0.52)
		if not tombolTawaran.Visible then
			skalaTawaran.Scale = 0.7
			tween(skalaTawaran, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			Efek.suara("Tantangan")
		end
		ketUlang.Text, ketUlang.TextColor3 = tawaran.jenis == "Lawan" and tawaran.nama .. " sedang mencari lawan." or tawaran.nama .. " masih melawan Penunggu-nya. Tunggu di lobi lalu duel?", C.kunyit
	end
	tombolTawaran.Visible = ya
end
function Hasil.tawaran(d) -- kabar dari server: { nama, jenis }, atau kosong kalau sudah tidak ada
	tawaran = d.nama and d or nil
	if not sudahPulang then
		tampilTawaran()
	end
end
function Hasil.pasangTawaran(fn)
	saatTawaran = fn
end

function Hasil.lawanPulang()
	if layar.Enabled then
		tombolUlang.Visible = false
		mauUlang = true
		ketUlang.Text, ketUlang.TextColor3 = "Lawanmu sudah kembali ke lobi.", C.tulang:Lerp(C.abu, 0.35)
	end
end

local nomor = 0
local function munculkanTombol(n)
	if n ~= nomor or not layar.Enabled then
		return
	end
	lompati = nil
	for i, q in { { tombolPulang, skalaPulang }, { tombolUlang, skalaUlang } } do
		if i == 1 or not mauUlang then
			q[1].Visible = true
			q[2].Scale = 0.7
			tween(q[2], 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
	tampilTawaran()
end
local function hitungKoin(n, h)
	if n ~= nomor or not layar.Enabled then
		return
	end
	papanKoin.Visible = true
	papanKoin.Position = UDim2.fromOffset(-40, 382)
	tween(papanKoin, 0.35, { Position = UDim2.fromOffset(8, 382) })
	angkaKoin.Text, tambahKoin.Text = tostring(h.sebelum), h.jumlah > 0 and "+" .. h.jumlah or "+0"
	local r = {}
	for _, b in h.rincian do
		table.insert(r, `{RINGKAS[b[1]] or b[1]} +{b[2]}`)
	end
	rincianKoin.Text = #r > 0 and table.concat(r, " · ") or h.latihan and "Latihan tidak memberi koin" or h.habis and "Batas koin Penunggu hari ini sudah habis" or "Duel terlalu singkat, tidak ada koin"
	rincianKoin.TextSize = #rincianKoin.Text > 38 and 13 or 15
	if h.jumlah <= 0 then
		task.delay(0.3, munculkanTombol, n)
		return
	end
	local lama, t, bunyi, selesai = math.clamp(0.7 + h.jumlah * 0.016, 0.9, 2), -0.3, 0, false
	local function usai()
		if selesai then
			return
		end
		selesai = true
		angkaKoin.Text = tostring(h.sebelum + h.jumlah)
		skalaKoin.Scale = 1.25
		tween(skalaKoin, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		Efek.suara("KoinSelesai")
		munculkanTombol(n)
	end
	lompati = usai
	Kilau.tiapFrame(function(dt)
		if selesai or n ~= nomor or not layar.Enabled then
			return false
		end
		t += dt
		bunyi -= dt
		local u = math.clamp(t / lama, 0, 1)
		angkaKoin.Text = tostring(h.sebelum + math.floor(h.jumlah * (1 - (1 - u) ^ 2) + 0.5))
		if bunyi <= 0 and t > 0 then
			bunyi = 0.085
			Efek.suara("KoinNaik")
		end
		if u >= 1 then
			usai()
			return false
		end
		return true
	end)
end
function Hasil.tampil(d) -- { menang = bool, karakter, nama, angka = {..4}, hadiah = { jumlah, sebelum, rincian } }
	nomor += 1
	local n = nomor
	local K = Config.Karakter[d.karakter]
	local warna = d.menang and C.emas or C.tulang:Lerp(C.abu, 0.5)
	judul.Text = d.menang and "MENANG" or "KALAH"
	Kilau.logam(judul, warna)
	pemenang.Text = d.menang and `{K.Nama} berjaya` or `{K.Nama} mengalahkanmu`
	pemenang.TextColor3 = C.tulang
	bukaJudul(false, 0, true)
	bukaNama(false, 0, true)
	garis.Size = UDim2.fromOffset(0, 2)
	garis.BackgroundColor3 = d.menang and C.emas or K.Aura
	for _, r in baris do
		r.b.BackgroundTransparency, r.l.TextTransparency, r.a.TextTransparency = 1, 1, 1
		r.a.Text = "0"
	end
	mauUlang, duaPemain = false, d.duaPemain == true
	tombolPulang.Visible, papanKoin.Visible, sudahPulang, lompati = false, false, false, nil
	tombolTawaran.Visible, tawaran = false, nil
	tombolUlang.Visible, tombolUlang.Kuas.ImageColor3, tulisUlang.Text, ketUlang.Text = false, KELABU, "Tanding ulang", ""
	tulisUlang.TextColor3 = C.tulang
	ketUlang.TextColor3 = C.tulang:Lerp(C.abu, 0.35)
	if d.hadiah then
		task.delay(1.75, hitungKoin, n, d.hadiah)
	else
		task.delay(1.5, munculkanTombol, n)
	end
	task.delay(Config.Umum.JedaTamat - 11, function() -- hitungan mundur kembali otomatis
		for k = 9, 1, -1 do
			if n ~= nomor or not layar.Enabled then
				return
			end
			if not mauUlang and not tombolTawaran.Visible then
				ketUlang.Text = `Kembali otomatis dalam {k}`
			end
			task.wait(1)
		end
	end)
	layar.Enabled = true
	bara.warna, bara.nyala = d.menang and C.emas or K.Aura, true
	Kilau.bingkai(true, 0.6)
	tween(tabirGelap, 0.6, { BackgroundTransparency = 0 })
	tween(garis, 0.8, { Size = UDim2.fromOffset(520, 2) })
	bukaJudul(true, 0.7)
	if d.menang then
		Kilau.kilat(C.emas, 0.35, 0.6)
	end
	Efek.suara(d.menang and "Menang" or "Kalah")
	task.delay(0.35, bukaNama, true, 0.5)
	for i, r in baris do
		task.delay(0.7 + i * 0.14, function()
			if n ~= nomor or not layar.Enabled then
				return
			end
			r.b.Position = UDim2.fromOffset(-40, 194 + (i - 1) * 45)
			tween(r.b, 0.45, { Position = UDim2.fromOffset(8, 194 + (i - 1) * 45), BackgroundTransparency = 0.88 })
			tween(r.l, 0.4, { TextTransparency = 0.1 })
			tween(r.a, 0.4, { TextTransparency = 0 })
			Efek.suara("Statistik")
			Kilau.hitung(r.a, d.angka[i], 0.8)
		end)
	end
end
function Hasil.tutup()
	nomor += 1
	lompati = nil
	if layar.Enabled then
		layar.Enabled = false
		bara.nyala = false
		tabirGelap.BackgroundTransparency = 1
		Kilau.bingkai(false, 0.01)
	end
end

return Hasil
