--!nonstrict
--[[
	HADIAH — login harian, misi harian, redeem code, dan Buku Penunggu. Memakai kerangka jendela yang sama dengan Shop dan Profile.
	Isinya dari atribut "Hadiah" yang ditulis server; di sini hanya tampilan.
]]
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Isi = require(Shared.ConfigHadiah)
local Penunggu = require(Shared.ConfigPenunggu)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Kilau = require(script.Parent.Kilau)
local Milik = require(script.Parent.Milik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, tween, sudut = A.buat, A.kotak, A.teks, A.tween, A.sudut
local V2, KIRI, KANAN = Vector2.new, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local TERANG = Panel.TERANG
local saya = Players.LocalPlayer
local kirim = function(_, _) end
local Hadiah = Panel.baru({ nama = "SetanHadiah", judul = "HADIAH", ikon = "hadiah", tutup = "Tutup hadiah", usang = "Kuburan", tab = { { "Harian", "HARIAN" }, { "Misi", "MISI" }, { "Kode", "KODE" }, { "Buku", "PENUNGGU" } } })
local hal = Hadiah.halaman
Hadiah.saatRayakan = function(_) end -- karakter baru: Shop yang menampilkan perayaannya
Hadiah.saatTanda = function(_) end -- ada yang bisa diambil: titik di tombol lobi

local data = { hari = 1, boleh = false, misi = {}, buku = {}, bukuAmbil = {}, ganti = 0 }
local function baca()
	local ok, t = pcall(function()
		return HttpService:JSONDecode(saya:GetAttribute("Hadiah") or "")
	end)
	if ok and type(t) == "table" then
		data = t
	end
end
local function minta(isi)
	kirim("Hadiah", { isi = isi })
end
local function jumlahBuku()
	local n = 0
	for _, id in Penunggu.Urutan do
		n += (data.buku[id] or 0) > 0 and 1 or 0
	end
	return n
end
local pesan = teks({ Name = "PesanHadiah", Text = "", FontFace = ISIB, TextSize = 18, TextColor3 = C.kunyit, TextWrapped = true, AnchorPoint = V2(0.5, 1), ZIndex = 6, Parent = Hadiah.papan }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.2 }) })

------------------------------------------------------------------ HARIAN: 14 kotak, hari terakhir karakter
local kotakHari = {}
for i, h in Isi.Login do
	local f = kotak({ Name = "Hari" .. i, BackgroundTransparency = 1, Parent = hal.Harian }, { buat("UIScale", {}) })
	local alas = Panel.kuas(f, "kartu", nil, { z = 0 })
	local judul = teks({ Text = "HARI " .. i, FontFace = ISIB, TextColor3 = TERANG, ZIndex = 2, Parent = f })
	local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ZIndex = 1, Parent = f })
	local nilai = teks({ Text = h.Koin and tostring(h.Koin) or "", FontFace = JUDULB, ZIndex = 2, Parent = f }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.3 }) })
	local tanda = teks({ Text = "", FontFace = ISIB, TextColor3 = C.putih, ZIndex = 3, Parent = f })
	if h.Karakter and not Config.Karakter[h.Karakter] then
		h = { Koin = h.Ganti }
		nilai.Text = tostring(h.Koin)
	end
	if h.Karakter then
		nilai.Text = Config.Karakter[h.Karakter].Nama
	else
		Potret.ikon(g, "koin")
	end
	kotakHari[i] = { f = f, h = h, alas = alas, judul = judul, g = g, nilai = nilai, tanda = tanda }
end
local bAmbil = Panel.tombol(hal.Harian, { nama = "AmbilHarian", teks = "AMBIL", gaya = "utama", huruf = 22, fn = function()
	minta({ aksi = "Login" })
end })
local tHarian = teks({ Text = "", TextColor3 = TERANG, TextXAlignment = KIRI, TextWrapped = true, Parent = hal.Harian })

------------------------------------------------------------------ MISI
local barisMisi = {}
for i = 1, 3 do
	local f = kotak({ Name = "Misi" .. i, BackgroundTransparency = 1, Parent = hal.Misi }, { buat("UIScale", {}) })
	Panel.kuas(f, "kotak", nil, { z = 0 })
	local judul = teks({ Text = "", FontFace = ISIB, TextXAlignment = KIRI, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2, Parent = f })
	local rel = kotak({ BackgroundColor3 = C.arang, ZIndex = 2, Parent = f }, { sudut(3) })
	local isi = kotak({ BackgroundColor3 = C.tulang, Size = UDim2.fromScale(0, 1), ZIndex = 2, Parent = rel }, { sudut(3) })
	local maju = teks({ Text = "", TextColor3 = TERANG, TextXAlignment = KIRI, ZIndex = 2, Parent = f })
	local koin = buat("ImageLabel", { BackgroundTransparency = 1, ZIndex = 2, AnchorPoint = V2(0, 0.5), Parent = f })
	Potret.ikon(koin, "koin")
	local nilai = teks({ Text = "", FontFace = JUDULB, TextXAlignment = KIRI, ZIndex = 2, Parent = f })
	local b = Panel.tombol(f, { nama = "AmbilMisi" .. i, teks = "AMBIL", z = 3, huruf = 18, fn = function()
		minta({ aksi = "Misi", n = i })
	end })
	barisMisi[i] = { f = f, judul = judul, rel = rel, isi = isi, maju = maju, koin = koin, nilai = nilai, b = b }
end
local tMisi = teks({ Text = "", TextColor3 = TERANG, TextXAlignment = KIRI, TextWrapped = true, Parent = hal.Misi })

------------------------------------------------------------------ KODE
local kotakKode = kotak({ Name = "IsianKode", BackgroundTransparency = 1, Parent = hal.Kode })
Panel.kuas(kotakKode, "kotak", nil, { z = 0 })
local tKode = teks({ Text = "MASUKKAN KODE", FontFace = JUDULB, TextXAlignment = KIRI, ZIndex = 2, Parent = kotakKode })
local isian = buat("TextBox", { Name = "Kode", Text = "", PlaceholderText = "ketik di sini", PlaceholderColor3 = C.abu, ClearTextOnFocus = false, FontFace = ISIB, TextColor3 = C.putih, BackgroundColor3 = C.arang, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 2, Parent = kotakKode }, { sudut(4) })
local function pakaiKode()
	isian:ReleaseFocus()
	minta({ aksi = "Kode", kode = string.sub(isian.Text, 1, 40) })
end
isian.FocusLost:Connect(function(enter)
	if enter then
		pakaiKode()
	end
end)
local bKode = Panel.tombol(kotakKode, { nama = "PakaiKode", teks = "PAKAI", gaya = "utama", huruf = 20, z = 3, fn = pakaiKode })
local tKodeKet = teks({ Text = "Kode baru dibagikan lewat video Setan Duel. Huruf besar atau kecil sama saja, dan tiap kode hanya bisa dipakai satu kali.", TextColor3 = TERANG, TextXAlignment = KIRI, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 2, Parent = kotakKode })

------------------------------------------------------------------ BUKU PENUNGGU
local lembar, dilihat = {}, nil
local rinci = kotak({ Name = "RincianPenunggu", BackgroundTransparency = 1, Parent = hal.Buku })
Panel.kuas(rinci, "kotak", nil, { z = 0 })
local tRinci = teks({ Text = "", FontFace = JUDULB, TextXAlignment = KIRI, ZIndex = 2, Parent = rinci })
local tKisah = teks({ Text = "", TextColor3 = TERANG, TextXAlignment = KIRI, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 2, Parent = rinci })
local bBuku = {}
local segar
for i, id in Penunggu.Urutan do
	local P = Penunggu.Daftar[id]
	local b = buat("TextButton", { Name = "Penunggu" .. id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = Config.Karakter[P.Karakter] ~= nil, Parent = hal.Buku })
	local alas = Panel.kuas(b, "kartu", nil, { z = 0 })
	local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), ZIndex = 1, Parent = b })
	local t = teks({ Text = P.Nama, FontFace = ISIB, TextTruncate = Enum.TextTruncate.AtEnd, AnchorPoint = V2(0, 1), Position = UDim2.new(0, 4, 1, -2), ZIndex = 2, Parent = b })
	b.Activated:Connect(function()
		Efek.suara("Klik")
		dilihat = id
		segar()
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
		minta({ aksi = "Buku", n = i })
	end })
	bBuku[i].h = h
end

------------------------------------------------------------------ isi
local function sisaWaktu()
	local s = math.max(data.ganti - DateTime.now().UnixTimestamp, 0)
	return string.format("%02d:%02d:%02d", s // 3600, s % 3600 // 60, s % 60)
end
local function tulisWaktu()
	tHarian.Text = data.boleh and "Login tiap hari. Kalau bolos sehari, kembali ke hari 1." or "Hadiah berikutnya " .. sisaWaktu() .. " lagi. Kalau bolos sehari, kembali ke hari 1."
	tMisi.Text = "Misi baru " .. sisaWaktu() .. " lagi. Dihitung dari duel lawan pemain dan Penunggu Arena."
end
function segar()
	baca()
	local bisa = data.boleh == true
	for i, k in kotakHari do
		local sudah = i < data.hari or i == data.hari and not data.boleh
		local kini = i == data.hari and data.boleh
		k.alas.ImageColor3 = kini and Panel.KARTU_PILIH or Panel.KARTU
		k.g.ImageColor3 = sudah and Color3.fromRGB(96, 96, 98) or C.putih
		k.nilai.TextColor3 = sudah and C.abu or k.h.Koin and C.putih or Color3.fromRGB(255, 226, 140)
		k.judul.TextColor3 = kini and C.putih or TERANG
		k.tanda.Text = sudah and "DIAMBIL" or ""
	end
	bAmbil.atur(data.boleh and "AMBIL HARI " .. data.hari or "SUDAH DIAMBIL", data.boleh and "utama" or "mati", not data.boleh)
	for i, r in barisMisi do
		local m = data.misi[i]
		r.f.Visible = m ~= nil
		if m then
			local tuntas = m.m >= m.b
			r.judul.Text, r.nilai.Text, r.maju.Text = m.t, tostring(m.k), m.m .. " / " .. m.b
			r.isi.Size = UDim2.fromScale(math.clamp(m.m / m.b, 0, 1), 1)
			r.b.atur(m.a and "SELESAI" or "AMBIL", m.a and "pakai" or tuntas and "utama" or "mati", m.a or not tuntas)
			bisa = bisa or tuntas and not m.a
		end
	end
	local n = jumlahBuku()
	for _, k in lembar do
		local ada = (data.buku[k.id] or 0) > 0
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
		b.atur(`{b.h.Jumlah} PENUNGGU  +{b.h.Koin}`, ambil and "pakai" or cukup and "utama" or "mati", ambil or not cukup)
		if ambil then
			b.label.Text = `{b.h.Jumlah} PENUNGGU  DIAMBIL`
		end
		bisa = bisa or cukup and not ambil
	end
	Hadiah.tKoin.Text = Milik.ribuan(Milik.koin())
	tulisWaktu()
	Hadiah.saatTanda(bisa)
end
saya:GetAttributeChangedSignal("Hadiah"):Connect(function()
	segar()
end)
saya:GetAttributeChangedSignal("Koin"):Connect(function()
	Hadiah.tKoin.Text = Milik.ribuan(Milik.koin())
end)
task.spawn(function()
	while true do
		task.wait(1)
		if Hadiah.terbuka then
			tulisWaktu()
		end
	end
end)

------------------------------------------------------------------ tata letak
function Hadiah.saatTata(W, H, kecil)
	pesan.Position, pesan.Size, pesan.TextSize = UDim2.new(0.5, 0, 1, kecil and -2 or -6), UDim2.fromOffset(math.min(W - 20, 700), kecil and 22 or 26), kecil and 15 or 18
	local bawah = kecil and 46 or 62
	-- harian: dua baris berisi tujuh
	local jarak = kecil and 6 or 10
	local l = (W - jarak * 6) / 7
	local t = math.min((H - bawah - jarak * 2 - (kecil and 20 or 30)) / 2, l * 1.35)
	for i, k in kotakHari do
		k.f.AnchorPoint = V2(0.5, 0.5)
		k.f.Position, k.f.Size = UDim2.fromOffset((i - 1) % 7 * (l + jarak) + l / 2, (i - 1) // 7 * (t + jarak) + t / 2), UDim2.fromOffset(l, t)
		k.judul.Position, k.judul.Size, k.judul.TextSize = UDim2.fromOffset(0, 5), UDim2.new(1, 0, 0, kecil and 16 or 22), kecil and 13 or 17
		k.tanda.Position, k.tanda.Size, k.tanda.TextSize = UDim2.fromScale(0, 0.42), UDim2.fromScale(1, 0.2), kecil and 12 or 15
		k.nilai.AnchorPoint, k.nilai.Position, k.nilai.Size = V2(0, 1), UDim2.new(0, 0, 1, -4), UDim2.new(1, 0, 0, kecil and 24 or 34)
		if k.h.Karakter then
			local tg = t - (kecil and 22 or 30)
			k.g.Position, k.g.Size = UDim2.new(0.5, 0, 0.5, 4), UDim2.fromOffset(l - 8, tg)
			Potret.pasang(k.g, k.h.Karakter, l - 8, tg)
			k.nilai.TextSize = math.min(kecil and 16 or 22, l / #k.nilai.Text / 0.5)
		else
			local px = math.min(l, t) * 0.5
			k.g.Position, k.g.Size = UDim2.fromScale(0.5, 0.47), UDim2.fromOffset(px, px)
			k.nilai.TextSize = kecil and 20 or 30
		end
	end
	local y = H - bawah - (kecil and 14 or 22)
	local lb = kecil and 190 or 260
	bAmbil.taruh(W - lb - 2, y, lb, kecil and 40 or 50)
	tHarian.Position, tHarian.Size, tHarian.TextSize = UDim2.fromOffset(6, y), UDim2.fromOffset(W - lb - 22, kecil and 40 or 50), kecil and 14 or 18
	-- misi
	local tm = math.min((H - bawah - 16) / 3, kecil and 86 or 118)
	for i, r in barisMisi do
		r.f.AnchorPoint = V2(0.5, 0.5)
		r.f.Position, r.f.Size = UDim2.fromOffset(W / 2, (i - 1) * (tm + 8) + tm / 2), UDim2.fromOffset(W - 4, tm)
		local lt = kecil and 110 or 150
		local lk = kecil and 84 or 110
		r.judul.Position, r.judul.Size, r.judul.TextSize = UDim2.fromOffset(16, tm * 0.12), UDim2.fromOffset(W - lt - lk - 50, tm * 0.36), kecil and 17 or 24
		r.rel.Position, r.rel.Size = UDim2.fromOffset(16, tm * 0.56), UDim2.fromOffset(W - lt - lk - 50, kecil and 6 or 8)
		r.maju.Position, r.maju.Size, r.maju.TextSize = UDim2.fromOffset(16, tm * 0.66), UDim2.fromOffset(160, tm * 0.28), kecil and 14 or 17
		local px = kecil and 30 or 42
		r.koin.Position, r.koin.Size = UDim2.new(1, -lt - lk, 0.5, 0), UDim2.fromOffset(px, px)
		r.nilai.Position, r.nilai.Size, r.nilai.TextSize = UDim2.new(1, -lt - lk + px + 6, 0, 0), UDim2.new(0, lk - px, 1, 0), kecil and 22 or 30
		r.b.taruh(W - 4 - lt + 4, tm / 2 - (kecil and 19 or 24), lt - 16, kecil and 38 or 48)
	end
	tMisi.Position, tMisi.Size, tMisi.TextSize = UDim2.fromOffset(6, 3 * (tm + 8) + 2), UDim2.fromOffset(W - 20, 26), kecil and 14 or 18
	-- kode
	local wk, hk = math.min(W - 4, 620), math.min(H - 30, kecil and 190 or 260)
	kotakKode.Position, kotakKode.Size = UDim2.fromOffset((W - wk) / 2, kecil and 2 or 24), UDim2.fromOffset(wk, hk)
	tKode.Position, tKode.Size, tKode.TextSize = UDim2.fromOffset(22, kecil and 8 or 18), UDim2.fromOffset(wk - 44, kecil and 32 or 44), kecil and 24 or 34
	local yk, tk = kecil and 46 or 76, kecil and 46 or 56
	isian.Position, isian.Size, isian.TextSize = UDim2.fromOffset(22, yk), UDim2.fromOffset(wk - (kecil and 176 or 216), tk), kecil and 22 or 26
	bKode.taruh(wk - (kecil and 142 or 178), yk, kecil and 122 or 156, tk)
	tKodeKet.Position, tKodeKet.Size, tKodeKet.TextSize = UDim2.fromOffset(22, yk + tk + 12), UDim2.fromOffset(wk - 44, hk - yk - tk - 18), kecil and 15 or 18
	-- buku: dua baris berisi enam
	local tr = kecil and 92 or 128
	local lp = (W - 5 * jarak) / 6
	local tp = math.min((H - tr - jarak * 2 - 20) / 2, lp * 1.25)
	for i, k in lembar do
		k.b.Position, k.b.Size = UDim2.fromOffset((i - 1) % 6 * (lp + jarak), (i - 1) // 6 * (tp + jarak)), UDim2.fromOffset(lp, tp)
		local lg, tg = lp - 8, tp - (kecil and 20 or 26)
		k.g.Position, k.g.Size = UDim2.fromOffset(lp / 2, tp - (kecil and 18 or 22)), UDim2.fromOffset(lg, tg)
		Potret.pasang(k.g, k.P.Karakter, lg, tg)
		k.t.Size, k.t.TextSize = UDim2.new(1, -8, 0, kecil and 16 or 22), kecil and 12 or 16
	end
	rinci.Position, rinci.Size = UDim2.fromOffset(2, 2 * (tp + jarak)), UDim2.fromOffset(W - 4, tr)
	local lk = kecil and 196 or 250
	tRinci.Position, tRinci.Size, tRinci.TextSize = UDim2.fromOffset(16, 6), UDim2.fromOffset(W - lk - 40, kecil and 24 or 32), kecil and 18 or 26
	tKisah.Position, tKisah.Size, tKisah.TextSize = UDim2.fromOffset(16, kecil and 31 or 42), UDim2.fromOffset(W - lk - 40, tr - (kecil and 34 or 48)), kecil and 13 or 17
	for i, b in bBuku do
		local tt = (tr - 12) / 3
		b.taruh(W - lk - 10, 5 + (i - 1) * tt, lk, tt - 4)
		b.label.TextSize = kecil and 13 or 16
	end
	segar()
end
function Hadiah.saatTab()
	pesan.Text = ""
end
function Hadiah.saatBuka()
	pesan.Text, dilihat = "", nil
	segar()
	local t = {}
	for i, k in kotakHari do
		t[i] = k.f
	end
	Panel.bertahap(t)
end
function Hadiah.jawaban(d) -- kabar dari server
	pesan.Text, pesan.TextColor3 = d.teks or "", d.ok and C.putih or Panel.MERAH
	Efek.suara(d.ok and "Beli" or "Ditolak")
	if d.ok then
		isian.Text = ""
		if d.karakter then
			Hadiah.saatRayakan(d.karakter)
		elseif Hadiah.terbuka then
			Kilau.kilat(C.kunyit, 0.14, 0.4)
		end
	end
end
function Hadiah.bolehAmbil()
	return data.boleh == true
end
function Hadiah.pasang(fn)
	kirim = fn
	segar()
end

return Hadiah
