--!nonstrict
--[[
	PROFIL — kartu pemain: catatan menang, gelar, dan aura. Gelar dan aura terbuka dari jumlah kemenangan (Config.Tingkat).
	Pemilik game juga melihat tab "Admin" untuk mengetes. Semua keputusan ada di server; di sini hanya tampilan.
]]
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Penunggu = require(Shared.ConfigPenunggu)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Gambar = require(script.Parent.Gambar)
local Kilau = require(script.Parent.Kilau)
local Milik = require(script.Parent.Milik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, tween, sudut, garis = A.buat, A.kotak, A.teks, A.tween, A.sudut, A.garis
local V2, KIRI, KANAN = Vector2.new, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local EMAS, MERAH, HIJAU = Panel.EMAS, Panel.MERAH, Panel.HIJAU
local TERANG = C.tulang:Lerp(C.abu, 0.35)
local saya = Players.LocalPlayer
local kirim, keLemari = function(_, _) end, function(_) end
local Profil = Panel.baru({ nama = "SetanProfil", judul = "PROFILE", ikon = "profil", tutup = "Tutup profil", latar = "PanelProfil", usang = "Kuburan", tab = { { "Hiasan", "TITLES & AURA" }, { "Koleksi", "COLLECTION" }, { "Penunggu", "PENUNGGU" }, { "Admin", "ADMIN" } } })
local papan, halaman = Profil.papan, Profil.halaman
local pesan = teks({ Name = "PesanProfil", Text = "", FontFace = ISIB, TextSize = 18, TextColor3 = C.kunyit, AnchorPoint = V2(0.5, 1), ZIndex = 6, Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.fromOffset(560, 24), Parent = papan }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.2 }) })
local function angka(n)
	return saya:GetAttribute(n) or 0
end
local ribuan = Milik.ribuan

------------------------------------------------------------------ kartu kiri: siapa kamu
local kiri = kotak({ Name = "Identitas", BackgroundTransparency = 1, Parent = papan })
Panel.kuas(kiri, "kartu", nil, { z = 0, lebih = 6 })
local foto = buat("ImageLabel", { BackgroundColor3 = C.malam, BorderSizePixel = 0, Image = `rbxthumb://type=AvatarHeadShot&id={math.max(saya.UserId, 1)}&w=150&h=150`, Parent = kiri }, { buat("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
local tGelar = teks({ Text = "", FontFace = JUDULB, Parent = kiri })
local tNama = teks({ Text = saya.DisplayName, FontFace = ISIB, TextTruncate = Enum.TextTruncate.AtEnd, Parent = kiri })
local catatan, barisCatatan = {}, {}
for i, n in { "Menang", "Kalah", "Rasio menang", "Beruntun", "Koleksi" } do
	local b = kotak({ BackgroundColor3 = C.tulang, BackgroundTransparency = i % 2 == 1 and 0.95 or 1, Parent = kiri }, { sudut(4) })
	local k = teks({ Text = n, TextColor3 = TERANG, TextXAlignment = KIRI, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.6, 0, 1, 0), Parent = b })
	catatan[n] = teks({ Text = "0", FontFace = ISIB, TextXAlignment = KANAN, Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, -10, 1, 0), Parent = b })
	barisCatatan[i] = { b = b, k = k, v = catatan[n] }
end
local titik = kotak({ BackgroundColor3 = HIJAU, Size = UDim2.fromOffset(9, 9), Parent = kiri }, { sudut(5) })
local tData = teks({ Text = "", FontFace = ISIB, TextSize = 14, TextXAlignment = KIRI, Parent = kiri })
local tDataKet = teks({ Text = "", TextSize = 14, TextColor3 = TERANG, TextXAlignment = KIRI, Parent = kiri })
local segar
do -- isi yang bisa digulir
	local function gulir(nama, tinggi)
		return buat("ScrollingFrame", { Name = "Gulir" .. nama, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.fromOffset(0, tinggi), ScrollBarThickness = 6, ScrollBarImageColor3 = Color3.fromRGB(110, 110, 112), ScrollingDirection = Enum.ScrollingDirection.Y, Parent = halaman[nama] })
	end
	halaman.Hiasan, halaman.Admin, halaman.Koleksi, halaman.Penunggu = gulir("Hiasan", #Config.Tingkat * 110 + 34), gulir("Admin", 470), gulir("Koleksi", 0), gulir("Penunggu", 0)
end
-- koleksi: semua karakter dan skin. Menekan satu gambar membukanya di Wardrobe
local koleksi = {}
for _, daftar in { Config.Urutan, Config.UrutanSkin } do
	for _, id in daftar do
		local q = Config.langka(id)
		local b = buat("TextButton", { Name = "Koleksi" .. id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = halaman.Koleksi })
		Panel.kuas(b, "kartu", nil, { z = 0 })
		local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Parent = b })
		local t = teks({ Text = Config.Karakter[id].Nama, FontFace = ISIB, TextTruncate = Enum.TextTruncate.AtEnd, AnchorPoint = V2(0, 1), Position = UDim2.new(0, 4, 1, -3), Parent = b })
		local gb = A.gembok(b, 18, MERAH)
		gb.Position = UDim2.new(1, -24, 0, 6)
		b.Activated:Connect(function()
			Efek.suara("Klik")
			keLemari(id)
		end)
		table.insert(koleksi, { id = id, b = b, g = g, t = t, gembok = gb })
	end
end

------------------------------------------------------------------ BUKU PENUNGGU: Penunggu Arena yang pernah dikalahkan, dan hadiahnya
local lembar, dilihat, bBuku = {}, nil, {}
local segarBuku
local rinci = kotak({ Name = "RincianPenunggu", BackgroundTransparency = 1, Parent = halaman.Penunggu })
Panel.kuas(rinci, "kotak", nil, { z = 0 })
local tRinci = teks({ Text = "", FontFace = JUDULB, TextXAlignment = KIRI, ZIndex = 2, Parent = rinci })
local tKisah = teks({ Text = "", TextColor3 = TERANG, TextXAlignment = KIRI, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 2, Parent = rinci })
for i, id in Penunggu.Urutan do
	local P = Penunggu.Daftar[id]
	local b = buat("TextButton", { Name = "Penunggu" .. id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = Config.Karakter[P.Karakter] ~= nil, Parent = halaman.Penunggu })
	local alas = Panel.kuas(b, "kartu", nil, { z = 0 })
	local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Parent = b })
	local t = teks({ Text = P.Nama, FontFace = ISIB, TextTruncate = Enum.TextTruncate.AtEnd, AnchorPoint = V2(0, 1), Position = UDim2.new(0, 4, 1, -3), ZIndex = 2, Parent = b })
	b.Activated:Connect(function()
		Efek.suara("Klik")
		dilihat = dilihat ~= id and id or nil
		segarBuku()
	end)
	b.MouseEnter:Connect(function()
		tween(alas, 0.12, { ImageColor3 = Panel.KARTU_SOROT })
	end)
	b.MouseLeave:Connect(function()
		tween(alas, 0.15, { ImageColor3 = dilihat == id and Panel.KARTU_PILIH or Panel.KARTU })
	end)
	lembar[i] = { id = id, P = P, b = b, alas = alas, g = g, t = t }
end
for i, h in Penunggu.Buku do
	bBuku[i] = Panel.tombol(rinci, { nama = "AmbilBuku" .. i, teks = "", z = 3, huruf = 15, fn = function()
		kirim("Hadiah", { isi = { aksi = "Buku", n = i } })
	end })
	bBuku[i].h = h
end
Profil.saatTanda = function(_) end -- ada hadiah Penunggu yang bisa diambil: titik di tombol PROFILE
function segarBuku()
	local data = Milik.harian()
	local n, bisa = 0, false
	for _, k in lembar do
		local ada = (data.buku[k.id] or 0) > 0
		n += ada and 1 or 0
		k.g.ImageColor3 = ada and C.putih or Color3.fromRGB(34, 34, 36)
		k.t.Text, k.t.TextColor3 = ada and k.P.Nama or "???", ada and C.tulang or C.abu
		k.alas.ImageColor3 = dilihat == k.id and Panel.KARTU_PILIH or Panel.KARTU
	end
	local P = dilihat and Penunggu.Daftar[dilihat]
	local kali = dilihat and data.buku[dilihat] or 0
	tRinci.Text = not P and n .. " dari " .. #Penunggu.Urutan .. " Penunggu dikalahkan" or kali > 0 and P.Nama or "Belum dikalahkan"
	tKisah.Text = not P and "Penunggu Arena datang di Quick Play kalau belum ada pemain lain yang mencari lawan. Kemenangan berkoin hari ini: sisa " .. (data.sisa or 0) .. "." or kali > 0 and `{P.Kisah} Dikalahkan {kali} kali.` or "Kalahkan dia dulu untuk membuka ceritanya."
	for i, b in bBuku do
		local ambil = data.bukuAmbil[tostring(i)] == true
		local cukup = n >= b.h.Jumlah
		b.atur(ambil and `{b.h.Jumlah} PENUNGGU  DIAMBIL` or `{b.h.Jumlah} PENUNGGU  +{b.h.Koin}`, ambil and "pakai" or cukup and "utama" or "mati", ambil or not cukup)
		bisa = bisa or cukup and not ambil
	end
	Profil.bukuSiap = bisa
	Profil.saatTanda(bisa)
end
Profil.segarBuku = segarBuku
Milik.dengarHarian(segarBuku)

------------------------------------------------------------------ gelar & aura: satu baris tiap tingkat
local kartu, tingkat = {}, {}
local function kartuHias(induk, id, x)
	local h = Config.Hiasan[id]
	local b = buat("TextButton", { Name = id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(x, 2), Size = UDim2.fromOffset(242, 86), Parent = induk })
	local tepi = Panel.kuas(b, "kotak", nil, { z = 0 })
	local gambar
	local kiriTeks = 14
	if h.Jenis == "Aura" then
		kiriTeks = 92
		local g = Gambar.cari("Aura_" .. id)
		if g then
			gambar = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(46, 43), Size = UDim2.fromOffset(84, 84), Image = g.id, ImageTransparency = g.tembus, ImageColor3 = g.warna, Parent = b })
		else
			gambar = kotak({ BackgroundColor3 = A.netral(h.Warna), BackgroundTransparency = 0.35, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(46, 43), Size = UDim2.fromOffset(44, 44), Parent = b }, { sudut(22) })
		end
	end
	local nama = teks({ Text = h.Nama, FontFace = JUDULB, TextSize = h.Jenis == "Aura" and 20 or 23, TextColor3 = A.netral(h.Warna), TextXAlignment = KIRI, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(kiriTeks, 14), Size = UDim2.new(1, -kiriTeks - 8, 0, 30), Parent = b })
	local ket = teks({ Text = "", FontFace = ISIB, TextSize = 16, TextXAlignment = KIRI, Position = UDim2.fromOffset(kiriTeks, 46), Size = UDim2.new(1, -kiriTeks - 8, 0, 24), Parent = b })
	b.MouseEnter:Connect(function()
		tween(tepi, 0.15, { ImageTransparency = 0 })
		Efek.suara("Sorot")
	end)
	b.MouseLeave:Connect(function()
		tween(tepi, 0.15, { ImageTransparency = 0.12 })
	end)
	b.Activated:Connect(function()
		Efek.suara("Klik")
		kirim("Profil", { id = id })
	end)
	kartu[id] = { h = h, b = b, tepi = tepi, nama = nama, ket = ket, gambar = gambar }
end
for i, t in Config.Tingkat do
	local f = kotak({ Name = "Tingkat" .. i, BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 2 + (i - 1) * 110), Size = UDim2.fromOffset(596, 104), Parent = halaman.Hiasan }, { buat("UIScale", {}) })
	local warna = A.netral((t.Gelar or t.Aura).Warna)
	local nilai = teks({ Text = tostring(t.Menang), FontFace = JUDULB, TextSize = 38, TextColor3 = warna, Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(88, 42), Parent = f })
	teks({ Text = "menang", TextSize = 16, TextColor3 = TERANG, Position = UDim2.fromOffset(0, 48), Size = UDim2.fromOffset(88, 20), Parent = f })
	local gembok = A.gembok(f, 20, MERAH)
	gembok.Position = UDim2.fromOffset(34, 69)
	if t.Gelar then
		kartuHias(f, t.Gelar.Id, 94)
	end
	if t.Aura then
		kartuHias(f, t.Aura.Id, 346)
	end
	local rel = kotak({ BackgroundColor3 = C.arang, Position = UDim2.fromOffset(94, 94), Size = UDim2.fromOffset(494, 5), Parent = f }, { sudut(3) })
	local isi = kotak({ BackgroundColor3 = warna, Size = UDim2.fromScale(0, 1), Parent = rel }, { sudut(3) })
	tingkat[i] = { f = f, t = t, nilai = nilai, gembok = gembok, isi = isi }
end

------------------------------------------------------------------ admin
local sasaran = saya
local tSasaran
do
	local h = halaman.Admin
	teks({ Text = "Cuma pemilik game yang melihat tab ini. Dipakai untuk mengetes.", TextSize = 16, TextColor3 = TERANG, TextXAlignment = KIRI, Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(590, 24), Parent = h })
	local function tombol(nama, tulisan, x, y, l, bahaya, fn)
		local b = buat("TextButton", { Name = nama, Text = tulisan, FontFace = ISIB, TextSize = 18, TextColor3 = C.tulang, BackgroundColor3 = C.arang, AutoButtonColor = false, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(l, 50), Parent = h }, { sudut(3) })
		b.MouseEnter:Connect(function()
			tween(b, 0.12, { BackgroundTransparency = 0.25 })
			Efek.suara("Sorot")
		end)
		b.MouseLeave:Connect(function()
			tween(b, 0.12, { BackgroundTransparency = 0 })
		end)
		b.Activated:Connect(function()
			Efek.suara("Klik")
			fn(b)
		end)
		return b
	end
	local function kelompok(tulisan, y)
		teks({ Text = tulisan, FontFace = ISIB, TextSize = 17, TextColor3 = EMAS, TextXAlignment = KIRI, Position = UDim2.fromOffset(2, y), Size = UDim2.fromOffset(300, 24), Parent = h })
	end
	local function minta(aksi, n)
		return function()
			kirim("Admin", { aksi = aksi, n = n, target = sasaran.UserId })
		end
	end
	tSasaran = tombol("AdminSasaran", "Untuk: kamu", 0, 34, 590, false, function() -- berputar ke pemain berikutnya
		local semua = Players:GetPlayers()
		sasaran = semua[(table.find(semua, sasaran) or 0) % #semua + 1] or saya
		segar()
	end)
	kelompok("Koin", 96)
	for i, n in Config.Admin.Koin do
		tombol("AdminKoin" .. n, "+" .. ribuan(n), (i - 1) * 150, 122, 140, false, minta("Koin", n))
	end
	tombol("AdminKoinNol", "Jadikan 0", 450, 122, 140, true, minta("KoinNol"))
	kelompok("Kemenangan (untuk mencoba gelar dan aura)", 184)
	tombol("AdminMenang1", "+1 menang", 0, 210, 140, false, minta("Menang", 1))
	tombol("AdminMenang10", "+10 menang", 150, 210, 140, false, minta("Menang", 10))
	tombol("AdminMenangNol", "Jadikan 0", 450, 210, 140, true, minta("MenangNol"))
	kelompok("Karakter dan skin", 272)
	tombol("AdminBuka", "Buka semua", 0, 298, 140, false, minta("Buka"))
	tombol("AdminKunci", "Kunci lagi", 150, 298, 140, true, minta("Kunci"))
	if game:GetService("RunService"):IsStudio() then
		tombol("AdminBelanja", "+100 belanja (tes papan)", 330, 298, 260, false, minta("Belanja"))
	end
	kelompok("Data", 360)
	tombol("AdminSimpan", "Simpan sekarang", 0, 386, 190, false, minta("Simpan"))
	teks({ Text = "Keluar lalu masuk lagi untuk memastikan angkanya tetap.", TextSize = 16, TextColor3 = TERANG, TextXAlignment = KIRI, TextWrapped = true, Position = UDim2.fromOffset(206, 386), Size = UDim2.fromOffset(384, 50), Parent = h })
end

------------------------------------------------------------------ menyegarkan isi
local function segarData()
	local mode, t = saya:GetAttribute("ModeData"), saya:GetAttribute("Tersimpan")
	local warna = mode == "Sementara" and MERAH or mode and HIJAU or C.abu
	titik.BackgroundColor3, tData.TextColor3 = warna, warna
	tData.Text = not mode and "Memuat data…" or mode == "Sementara" and "Data TIDAK disimpan" or "Data tersimpan otomatis"
	if mode == "Sementara" then
		tDataKet.Text = "Mode tes di Studio"
	elseif t then
		local d = math.max(os.time() - t, 0)
		tDataKet.Text = (mode == "Terpisah" and "Studio · " or "") .. (d < 60 and d .. " detik lalu" or math.floor(d / 60) .. " menit lalu")
	else
		tDataKet.Text = mode == "Terpisah" and "Studio, terpisah dari pemain asli" or ""
	end
end
function segar()
	if not Profil.terbuka then
		return
	end
	local menang, kalah = angka("Menang"), angka("Kalah")
	local punya = "," .. (saya:GetAttribute("Punya") or "") .. ","
	local g = Config.Hiasan[saya:GetAttribute("Gelar") or ""]
	tGelar.Text, tGelar.TextColor3 = g and g.Nama or "Belum bergelar", g and A.netral(g.Warna) or C.abu
	local n, m = Milik.jumlah()
	catatan.Menang.Text, catatan.Kalah.Text = tostring(menang), tostring(kalah)
	catatan["Rasio menang"].Text = menang + kalah > 0 and math.floor(menang / (menang + kalah) * 100 + 0.5) .. "%" or "-"
	catatan.Beruntun.Text, Profil.tKoin.Text, catatan.Koleksi.Text = tostring(angka("Runtun")), ribuan(angka("Koin")), n .. " / " .. m
	for _, k in koleksi do
		local ada = Milik.punya(k.id)
		k.gembok.Visible = not ada
		k.g.ImageColor3 = ada and C.putih or Color3.fromRGB(109, 109, 109)
		k.t.TextColor3 = ada and C.tulang or C.abu
	end
	for _, r in tingkat do
		local buka = menang >= r.t.Menang
		r.gembok.Visible = not buka
		r.nilai.TextTransparency = buka and 0 or 0.45
		r.isi.Size = UDim2.fromScale(math.clamp(menang / r.t.Menang, 0, 1), 1)
	end
	for id, k in kartu do
		local buka = menang >= k.h.Menang or string.find(punya, "," .. id .. ",", 1, true) ~= nil
		local pakai = saya:GetAttribute(k.h.Jenis) == id
		k.tepi.ImageColor3 = pakai and Panel.KARTU_PILIH or buka and Panel.KARTU_SOROT or Panel.KARTU
		k.nama.TextTransparency = buka and 0 or 0.45
		if k.gambar and k.gambar:IsA("ImageLabel") then
			k.gambar.ImageTransparency = buka and 0 or 0.6
		end
		k.ket.Text = pakai and "Dipakai · lepas" or buka and "Pakai" or "Menang " .. (k.h.Menang - menang) .. " lagi"
		k.ket.TextColor3 = pakai and HIJAU or buka and C.tulang or MERAH
	end
	if sasaran.Parent == nil then
		sasaran = saya
	end
	tSasaran.Text = "Untuk: " .. (sasaran == saya and "kamu" or sasaran.DisplayName) .. (#Players:GetPlayers() > 1 and "   (tekan untuk ganti pemain)" or "")
	Profil.tab.Admin.Visible = saya:GetAttribute("Admin") == true
	segarData()
end
for _, n in { "Menang", "Kalah", "Runtun", "Koin", "Punya", "Gelar", "Aura", "Admin", "ModeData", "Tersimpan" } do
	saya:GetAttributeChangedSignal(n):Connect(function()
		segar()
	end)
end
task.spawn(function()
	while true do
		task.wait(1)
		if Profil.terbuka then
			segarData()
		end
	end
end)

------------------------------------------------------------------ tata letak, buka & tutup
function Profil.saatTata(W, H, kecil)
	local atas = Profil.badan.Position.Y.Offset
	local pad = Profil.badan.Position.X.Offset
	local lk = kecil and 214 or 262
	if not kecil then -- tab ikut bergeser ke kanan kartu identitas
		papan.Tab.Position = UDim2.fromOffset(pad + lk + 18, 84)
	end
	local y0 = kecil and atas or 88
	local tk = kecil and H or H + atas - 88
	kiri.Position, kiri.Size = UDim2.fromOffset(pad, y0), UDim2.fromOffset(lk, tk)
	local pf = kecil and 74 or 132
	if kecil then -- foto di kiri, nama di sebelahnya
		foto.Position = UDim2.fromOffset(12, 10)
		tGelar.Position, tGelar.Size, tGelar.TextXAlignment = UDim2.fromOffset(96, 20), UDim2.fromOffset(lk - 102, 24), KIRI
		tNama.Position, tNama.Size, tNama.TextXAlignment = UDim2.fromOffset(96, 44), UDim2.fromOffset(lk - 102, 26), KIRI
	else
		foto.Position = UDim2.fromOffset((lk - pf) / 2, 18)
		tGelar.Position, tGelar.Size = UDim2.fromOffset(6, 158), UDim2.fromOffset(lk - 12, 28)
		tNama.Position, tNama.Size = UDim2.fromOffset(10, 186), UDim2.fromOffset(lk - 20, 32)
	end
	foto.Size = UDim2.fromOffset(pf, pf)
	tGelar.TextSize, tNama.TextSize = kecil and 16 or 23, kecil and 19 or 26
	local yb, tb = kecil and 94 or 232, kecil and math.min(36, (tk - 144) / 5) or 42
	for i, b in barisCatatan do
		b.b.Position, b.b.Size = UDim2.fromOffset(kecil and 8 or 16, yb + (i - 1) * tb), UDim2.fromOffset(lk - (kecil and 16 or 32), tb - 2)
		b.k.TextSize, b.v.TextSize = kecil and 16 or 19, kecil and 17 or 21
	end
	titik.Position = UDim2.fromOffset(24, tk - 46)
	tData.Position, tData.Size = UDim2.fromOffset(40, tk - 53), UDim2.fromOffset(lk - 40, 22)
	tDataKet.Position, tDataKet.Size = UDim2.fromOffset(40, tk - 33), UDim2.fromOffset(lk - 40, 18)
	Profil.badan.Position = UDim2.fromOffset(pad + lk + (kecil and 10 or 18), atas)
	Profil.badan.Size = UDim2.fromOffset(W - lk - (kecil and 10 or 18), H)
	local w = W - lk - (kecil and 10 or 18) - 12
	local muat = math.min(1, w / 598) -- HP kecil: barisnya dikecilkan secukupnya supaya tidak terpotong
	for i, r in tingkat do
		r.f.UIScale.Scale = muat
		r.f.Position = UDim2.fromOffset(2, 2 + (i - 1) * 110 * muat)
	end
	halaman.Hiasan.CanvasSize = UDim2.fromOffset(0, #tingkat * 110 * muat + 34)
	local kolom = math.max(math.floor((w + 8) / (kecil and 104 or 130)), 3)
	local l = (w - (kolom - 1) * 8) / kolom
	local t = l * 1.22
	for i, k in koleksi do
		k.b.Position, k.b.Size = UDim2.fromOffset(2 + (i - 1) % kolom * (l + 8), 2 + (i - 1) // kolom * (t + 8)), UDim2.fromOffset(l, t)
		k.g.Position, k.g.Size = UDim2.fromOffset(l / 2, t - 22), UDim2.fromOffset(l - 8, t - 28)
		Potret.pasang(k.g, k.id, l - 8, t - 28)
		k.t.Size = UDim2.new(1, -8, 0, 18)
		k.t.TextSize = math.min(14, (l - 10) / #k.t.Text / 0.54)
	end
	halaman.Koleksi.CanvasSize = UDim2.fromOffset(0, math.ceil(#koleksi / kolom) * (t + 8) + 30)
	-- Penunggu: enam sebaris, rinciannya di atas supaya terlihat di HP tanpa menggulir
	local tr = kecil and 84 or 128
	local lb = kecil and 176 or 250
	rinci.Position, rinci.Size = UDim2.fromOffset(2, 2), UDim2.fromOffset(w - 2, tr)
	tRinci.Position, tRinci.Size, tRinci.TextSize = UDim2.fromOffset(12, 5), UDim2.fromOffset(w - lb - 34, kecil and 24 or 34), math.min(kecil and 18 or 27, (w - lb - 34) / 15)
	tKisah.Position, tKisah.Size, tKisah.TextSize = UDim2.fromOffset(12, kecil and 29 or 42), UDim2.fromOffset(w - lb - 34, tr - (kecil and 31 or 48)), kecil and 12 or 17
	for i, b in bBuku do
		local tt = (tr - 8) / #bBuku
		b.taruh(w - lb - 8, 4 + (i - 1) * tt, lb, tt - 3)
		b.label.TextSize = kecil and 12 or 16
	end
	local lp = (w - 5 * 8) / 6
	local tp = lp * 1.16
	for i, k in lembar do
		k.b.Position, k.b.Size = UDim2.fromOffset(2 + (i - 1) % 6 * (lp + 8), tr + 12 + (i - 1) // 6 * (tp + 8)), UDim2.fromOffset(lp, tp)
		k.g.Position, k.g.Size = UDim2.fromOffset(lp / 2, tp - (kecil and 17 or 22)), UDim2.fromOffset(lp - 8, tp - (kecil and 20 or 28))
		Potret.pasang(k.g, k.P.Karakter, lp - 8, tp - (kecil and 20 or 28))
		k.t.Size, k.t.TextSize = UDim2.new(1, -8, 0, kecil and 15 or 20), kecil and 11 or 15
	end
	halaman.Penunggu.CanvasSize = UDim2.fromOffset(0, tr + 12 + math.ceil(#lembar / 6) * (tp + 8) + 26)
end
function Profil.saatTab()
	pesan.Text = ""
	segar()
end
function Profil.saatBuka()
	Profil.adaBaru, dilihat = false, nil
	segarBuku()
	if Profil.kini == "Admin" and not saya:GetAttribute("Admin") then
		Profil.bukaTab("Hiasan", true)
	end
	segar()
end
function Profil.jawaban(d)
	pesan.Text, pesan.TextColor3 = d.teks or "", d.ok and HIJAU or MERAH
	if d.ok then
		if Profil.terbuka then
			Kilau.kilat(C.kunyit, 0.12, 0.35)
		end
		Efek.suara("Pasang")
	else
		Efek.suara("Ditolak")
	end
end
function Profil.jawabanBuku(d)
	Profil.jawaban(d)
	if d.ok then
		Efek.suara("Beli")
	end
end
function Profil.pasang(fn, lemari)
	kirim, keLemari = fn, lemari
end

return Profil
