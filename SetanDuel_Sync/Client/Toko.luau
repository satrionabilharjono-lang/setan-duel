--!nonstrict
--[[
	SHOP — etalase yang berganti tiap 12 jam, koleksi permanen semua skin, karakter berbayar, dan paket koin.
	Semua keputusan (boleh beli atau tidak, koin berkurang berapa) ada di server; di sini hanya tampilan.
	Isi etalase dihitung modul Shared/Rotasi dari jam server, jadi sama untuk semua pemain di semua server.
	Harga Robux diambil langsung dari Roblox, jadi selalu sama dengan yang kamu pasang di Creator Dashboard.
]]
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Rotasi = require(Shared.Rotasi)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Gambar = require(script.Parent.Gambar)
local Galeri = require(script.Parent.Galeri)
local Pajang = require(script.Parent.Pajang)
local Kilau = require(script.Parent.Kilau)
local Milik = require(script.Parent.Milik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, tween, sudut, garis = A.buat, A.kotak, A.teks, A.tween, A.sudut, A.garis
local V2, KIRI, TENGAH, ATAS = Vector2.new, Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextYAlignment.Top
local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
local ROBUX, ribuan = utf8.char(0xE002), Milik.ribuan
local saya = Players.LocalPlayer
local kirim, keLemari = function(_, _) end, function(_) end
local function jam() -- jam dunia menurut server, bukan jam HP pemain
	return workspace:GetServerTimeNow()
end

local Toko = Panel.baru({ nama = "SetanToko", judul = "SHOP", ikon = "peti", tutup = "Tutup toko", latar = "PanelToko", usang = "Pasar", urut = 12, tab = { { "Unggulan", "FEATURED" }, { "Koleksi", "ALL SKINS" }, { "Karakter", "CHARACTERS" }, { "Koin", "COINS" }, { "Kode", "CODE" } } })
Toko.ribuan = ribuan
local hal = Toko.halaman
local detail = nil -- id yang sedang dibuka di jendela detail
local function pakai(id) -- memakai skin sekaligus memilih karakternya, sama seperti di Wardrobe
	kirim("Toko", { id = id, mau = "pakai" })
	local dasar = Config.dasar(id)
	if dasar ~= id and Milik.punya(dasar) then
		kirim("Karakter", { karakter = dasar })
	end
end
local function aksiUtama(id) -- tombol utama di kartu: pakai kalau punya, kalau belum buka detailnya dulu
	if Milik.punya(id) then
		pakai(id)
	else
		Toko.detail(id)
	end
end
local function lihat(id)
	Toko.detail(id)
end

------------------------------------------------------------------ FEATURED: spotlight pekan ini + 4 skin yang berganti tiap 12 jam
local U = hal.Unggulan
local spot = buat("TextButton", { Name = "Spotlight", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = U }, { buat("UIScale", {}) })
local tepiSpot = Panel.kuas(spot, "kartu", nil, { z = 1, lebih = 8 })
local cahayaSpot = Panel.kuas(spot, "cahaya", C.putih, { z = 1, tembus = 0.8 })
cahayaSpot.Position, cahayaSpot.Size = UDim2.fromScale(0.5, 0.42), UDim2.fromScale(1, 0.72)
local sinarSpot = Panel.kuas(spot, "asap", C.putih, { z = 1, tembus = 0.7 })
sinarSpot.Position, sinarSpot.Size, sinarSpot.SizeConstraint = UDim2.fromScale(0.5, 0.4), UDim2.fromScale(1.05, 1.05), Enum.SizeConstraint.RelativeXX
local gSpot = buat("ImageLabel", { Name = "Gambar", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), ZIndex = 2, Parent = spot })
local kakiSpot = kotak({ BackgroundColor3 = C.malam, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), ZIndex = 3, Parent = spot }, { buat("UIGradient", { Rotation = -90, Transparency = NS({ NK(0, 1), NK(0.1, 0.2), NK(0.7, 0.2), NK(1, 1) }) }) })
local labelSpot = kotak({ BackgroundTransparency = 1, ZIndex = 4, Position = UDim2.fromOffset(18, 14), Size = UDim2.fromOffset(170, 28), Parent = spot })
teks({ Text = "WEEKLY SPOTLIGHT", FontFace = ISIB, TextSize = 15, TextColor3 = C.putih, TextXAlignment = KIRI, ZIndex = 4, Size = UDim2.fromScale(1, 1), Parent = labelSpot })
local sisaSpot = teks({ FontFace = ISIB, TextSize = 14, TextXAlignment = KIRI, ZIndex = 4, Position = UDim2.fromOffset(18, 44), Size = UDim2.fromOffset(220, 18), Parent = spot }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.4 }) })
local namaSpot = teks({ FontFace = JUDULB, ZIndex = 4, Parent = spot }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.4 }) })
local lencanaSpot, aturLencanaSpot = Galeri.lencana(spot, 4)
local idSpot
local bSpot = Panel.tombol(spot, { nama = "BeliSpotlight", teks = "", gaya = "utama", huruf = 19, z = 5, fn = function()
	aksiUtama(idSpot)
end })
spot.Activated:Connect(function()
	Efek.suara("Klik")
	lihat(idSpot)
end)
local jamPanel = kotak({ Name = "HitungMundur", BackgroundTransparency = 1, Parent = U })
local jamJudul = teks({ Text = "NEXT ROTATION IN", FontFace = ISIB, TextColor3 = Panel.TERANG, TextXAlignment = KIRI, Parent = jamPanel })
local jamAngka = teks({ Name = "Sisa", Text = "00:00:00", FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold), TextColor3 = C.putih, TextXAlignment = KIRI, Parent = jamPanel })
local jamKet = teks({ Text = "Berganti tiap 00.00 & 12.00 WIB", TextColor3 = Panel.TERANG, TextXAlignment = Enum.TextXAlignment.Right, Parent = jamPanel })
local kartuUnggulan, rotasi = {}, nil
local function tataUnggulan(W, H, kecil)
	local ls = kecil and math.min(236, W * 0.27) or 326
	spot.AnchorPoint, spot.Position, spot.Size = V2(0.5, 0.5), UDim2.fromOffset(ls / 2 + 2, H / 2), UDim2.fromOffset(ls, H - 4)
	kakiSpot.Size = UDim2.new(1, -20, 0, kecil and 150 or 210)
	local ty = kecil and 46 or 54
	gSpot.Position, gSpot.Size = UDim2.fromOffset(ls / 2, H - (kecil and 74 or 96)), UDim2.fromOffset(ls - 12, H - (kecil and 114 or 160))
	if idSpot then
		Potret.pasang(gSpot, idSpot, ls - 12, H - (kecil and 114 or 160))
	end
	bSpot.taruh(20, H - ty - 20, ls - 40, ty)
	namaSpot.Position, namaSpot.Size, namaSpot.TextSize = UDim2.fromOffset(6, H - ty - (kecil and 48 or 62)), UDim2.fromOffset(ls - 12, kecil and 30 or 42), kecil and 22 or 32
	lencanaSpot.AnchorPoint, lencanaSpot.Position = V2(0.5, 0), UDim2.fromOffset(ls / 2 + 4, H - ty - (kecil and 72 or 90))
	local x = ls + (kecil and 12 or 20)
	local w = W - x
	local tj = kecil and 44 or 58
	jamPanel.Position, jamPanel.Size = UDim2.fromOffset(x, 2), UDim2.fromOffset(w - 2, tj)
	local lj = kecil and 134 or 176
	jamJudul.Position, jamJudul.Size, jamJudul.TextSize = UDim2.fromOffset(14, 0), UDim2.fromOffset(lj, tj), kecil and 15 or 19
	jamAngka.Position, jamAngka.Size, jamAngka.TextSize = UDim2.fromOffset(14 + lj, 0), UDim2.fromOffset(190, tj), kecil and 23 or 32
	jamKet.Position, jamKet.Size, jamKet.TextSize = UDim2.fromOffset(w - 266, 0), UDim2.fromOffset(250, tj), kecil and 13 or 16
	jamKet.Text = w > 520 and "Berganti tiap 00.00 & 12.00 WIB" or "00.00 & 12.00 WIB"
	local n = Config.Shop.Unggulan
	local l, t = (w - 2 - (n - 1) * 10) / n, math.min(H - tj - (kecil and 12 or 20), (w / n) * 2.15)
	for i, k in kartuUnggulan do
		k.ukur(l, t, kecil)
		k.f.AnchorPoint, k.f.Position = V2(0.5, 0.5), UDim2.fromOffset(x + (i - 1) * (l + 10) + l / 2, tj + (kecil and 9 or 14) + math.max(H - tj - 20 - t, 0) * 0.3 + t / 2)
	end
end
local function isiUnggulan() -- pasang isi etalase sesuai jam sekarang
	local r = Rotasi.kini(jam())
	if rotasi and rotasi.nomor == r.nomor then
		rotasi = r
		return false
	end
	rotasi = r
	for _, k in kartuUnggulan do
		k.f:Destroy()
	end
	table.clear(kartuUnggulan)
	for i, id in r.unggulan do
		kartuUnggulan[i] = Galeri.kartu(U, { id = id, cara = "jual", saatLihat = lihat, saatUtama = aksiUtama })
		kartuUnggulan[i].f:SetAttribute("Unggulan", i)
	end
	idSpot = r.spotlight
	local K = Config.Karakter[idSpot]
	namaSpot.Text = K.Nama
	namaSpot.TextScaled = false
	aturLencanaSpot(idSpot)
	return true
end

------------------------------------------------------------------ ALL SKINS: koleksi permanen
local rak = Galeri.rak(hal.Koleksi, { cara = "jual", saatLihat = lihat, saatUtama = aksiUtama })
local saring
local function isiKoleksi(siapa)
	saring.pilih(siapa)
	local daftar = {}
	for _, id in Config.UrutanSkin do
		if (siapa == "Semua" or Config.Skin[id].Untuk == siapa) and (Config.Skin[id].Permanen ~= false or Milik.punya(id)) then
			table.insert(daftar, id)
		end
	end
	rak.isi(daftar)
end
saring = Galeri.saring(hal.Koleksi, isiKoleksi)

------------------------------------------------------------------ CHARACTERS: karakter berbayar
local besar = {}
local gulirKarakter = buat("ScrollingFrame", { Name = "Gulir", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), ScrollBarThickness = 6, ScrollBarImageColor3 = Color3.fromRGB(110, 110, 112), ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, Parent = hal.Karakter })
for n = #Config.Urutan, 1, -1 do -- yang terbaru paling depan
	local id = Config.Urutan[n]
	local K = Config.Karakter[id]
	if K.Harga or K.Khusus then
		local f = buat("TextButton", { Name = "Karakter" .. id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = gulirKarakter }, { buat("UIScale", {}) })
		Panel.kuas(f, "kotak", nil, { z = 0, lebih = 6 })
		local asap = Panel.kuas(f, "cahaya", C.putih, { z = 1, tembus = 0.84 })
		asap.Position, asap.Size = UDim2.fromScale(0.24, 0.5), UDim2.fromScale(0.56, 1)
		local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), ZIndex = 2, Parent = f })
		local k = { id = id, f = f, g = g, baris = {} }
		k.nama = teks({ Text = K.Nama, FontFace = JUDULB, TextXAlignment = KIRI, ZIndex = 3, Parent = f })
		k.julukan = teks({ Text = K.Julukan, FontFace = ISIB, TextColor3 = A.netral(K.Aura):Lerp(C.putih, 0.35), TextXAlignment = KIRI, ZIndex = 3, Parent = f })
		for i, gerak in { "Berat", "Jurus", "Ultimate" } do
			local S = K.Serangan[gerak]
			k.baris[i] = teks({ Text = `<b>{S.Judul}</b>  {S.Info}`, RichText = true, TextColor3 = Panel.TERANG, TextXAlignment = KIRI, TextWrapped = true, ZIndex = 3, Parent = f })
		end
		if K.Slogan then -- hanya di Shop: tidak pernah muncul saat bertarung
			k.slogan = teks({ Name = "Slogan", Text = K.Slogan, FontFace = JUDULB, TextColor3 = A.netral(K.Aura):Lerp(C.putih, 0.25), Rotation = -7, ZIndex = 5, Parent = f }, { buat("UIStroke", { Color = Color3.fromRGB(12, 12, 12), Thickness = 3 }), buat("UIScale", {}) })
		end
		k.lihat = Panel.tombol(f, { nama = "Preview" .. id, teks = "PREVIEW", z = 4, huruf = 17, fn = function()
			lihat(id)
		end })
		k.beli = Panel.tombol(f, { nama = "Utama" .. id, teks = "", z = 4, huruf = 18, fn = function()
			aksiUtama(id)
		end })
		f.Activated:Connect(function()
			Efek.suara("Klik")
			lihat(id)
		end)
		table.insert(besar, k)
	end
end
local function tataKarakter(W, H, kecil)
	local kolom = math.min(#besar, 3) -- tiga sebaris; baris berikutnya mengintip di bawah supaya ketahuan bisa digeser
	local l, t = (W - 14 - (kolom - 1) * 12) / kolom, math.min(#besar > kolom and H * 0.9 or H - 4, 470)
	gulirKarakter.CanvasSize = UDim2.fromOffset(0, math.ceil(#besar / kolom) * (t + 12) + 2)
	for i, k in besar do
		k.f.AnchorPoint, k.f.Position, k.f.Size = V2(0.5, 0.5), UDim2.fromOffset(2 + (i - 1) % kolom * (l + 12) + l / 2, (i - 1) // kolom * (t + 12) + t / 2 + 2), UDim2.fromOffset(l, t)
		local lg = l * 0.42
		k.g.Position, k.g.Size = UDim2.fromOffset(lg / 2 + 4, t - 6), UDim2.fromOffset(lg, t - 16)
		Potret.pasang(k.g, k.id, lg, t - 16)
		local x, w = lg + 14, l - lg - 30
		if k.slogan then
			k.slogan.AnchorPoint, k.slogan.Position, k.slogan.Size, k.slogan.TextSize = V2(0.5, 0.5), UDim2.fromOffset(lg * 0.56, t * 0.8), UDim2.fromOffset(lg * 1.2, 50), math.min(kecil and 25 or 40, lg / 6.2)
		end
		k.nama.Position, k.nama.Size, k.nama.TextSize = UDim2.fromOffset(x, kecil and 8 or 22), UDim2.fromOffset(w, kecil and 32 or 48), math.min(kecil and 28 or 42, w / #k.nama.Text / 0.56)
		k.julukan.Position, k.julukan.Size, k.julukan.TextSize = UDim2.fromOffset(x, kecil and 40 or 70), UDim2.fromOffset(w, 22), math.min(kecil and 15 or 19, w / #k.julukan.Text / 0.52)
		local ty = kecil and 46 or 54
		for q, b in k.baris do
			local tb = (t - ty - (kecil and 88 or 126)) / 3
			b.Position, b.Size, b.TextSize = UDim2.fromOffset(x, (kecil and 66 or 102) + (q - 1) * tb), UDim2.fromOffset(w, tb), kecil and 15 or 18
		end
		k.lihat.taruh(x, t - ty - 12, w / 2 - 4, ty)
		k.beli.taruh(x + w / 2 + 4, t - ty - 12, w / 2 - 4, ty)
		k.lihat.label.TextSize = kecil and 14 or 16
		k.beli.label.TextSize = k.lihat.label.TextSize
	end
end

------------------------------------------------------------------ COINS: paket koin & gamepass (Robux)
local robux = {} -- { atur, jenis, kunci, data }
local pesan
local segar
local function harga(o) -- ambil harga asli dari Roblox sekali saja
	if o.diambil or o.data.Id <= 0 then
		return
	end
	o.diambil = true
	task.spawn(function()
		for k = 1, 3 do
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfoAsync(o.data.Id, o.jenis == "Produk" and Enum.InfoType.Product or Enum.InfoType.GamePass)
			end)
			if ok and type(info) == "table" then
				o.harga = info.PriceInRobux
				if Toko.terbuka then
					segar()
				end
				return
			end
			task.wait(k * 2)
		end
		o.diambil = false
	end)
end
local function beliRobux(o)
	if o.data.Id <= 0 then
		pesan("Segera hadir.", true)
		return
	end
	local ok = pcall(function()
		if o.jenis == "Produk" then
			MarketplaceService:PromptProductPurchase(saya, o.data.Id)
		elseif not saya:GetAttribute("GP_" .. o.kunci) then
			MarketplaceService:PromptGamePassPurchase(saya, o.data.Id)
		end
	end)
	if not ok then
		pesan("Pembelian belum bisa dibuka. Coba lagi sebentar.", false)
	end
end
for _, d in { { "Produk", Config.UrutanProduk, Config.Produk }, { "Gamepass", Config.UrutanGamepass, Config.Gamepass } } do
	for _, kunci in d[2] do
		local P = d[3][kunci]
		local produk = d[1] == "Produk"
		local f = kotak({ Name = "Kotak" .. kunci, BackgroundTransparency = 1, Parent = hal.Koin })
		Panel.kuas(f, "kotak", nil, { z = 0, lebih = 4 })
		local o = { jenis = d[1], kunci = kunci, data = P, f = f }
		o.g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Image = Gambar.id("Ikon_" .. kunci), Parent = f })
		o.nama = teks({ Text = produk and ribuan(P.Koin) .. " koin" or P.Nama, FontFace = JUDULB, TextColor3 = produk and Panel.EMAS or C.tulang, TextXAlignment = produk and TENGAH or KIRI, Parent = f })
		o.info = teks({ Text = produk and P.Nama or P.Info, TextColor3 = Panel.TERANG, TextWrapped = true, TextXAlignment = produk and TENGAH or KIRI, TextYAlignment = ATAS, Parent = f })
		if P.Label then
			o.label = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(128, 26), ZIndex = 3, Parent = f })
			Panel.kuas(o.label, "tombol", Color3.fromRGB(124, 124, 127), { z = 2 })
			teks({ Text = P.Label, FontFace = ISIB, TextSize = 15, ZIndex = 3, Size = UDim2.fromScale(1, 1), Parent = o.label })
		end
		o.tombol = Panel.tombol(f, { nama = "Beli" .. kunci, teks = "Beli", huruf = 19, fn = function()
			beliRobux(o)
		end })
		table.insert(robux, o)
	end
end
local function tataKoin(W, H, kecil)
	local np, ng = #Config.UrutanProduk, #Config.UrutanGamepass
	local t1 = kecil and (H - 10) * 0.56 or math.min((H - 14) * 0.58, 300)
	local t2 = kecil and (H - 10) - t1 or math.min(H - 14 - t1, 200)
	local a, b = 0, 0
	for _, o in robux do
		if o.jenis == "Produk" then
			local l = (W - 2 - (np - 1) * 10) / np
			o.f.Position, o.f.Size = UDim2.fromOffset(1 + a * (l + 10), 2), UDim2.fromOffset(l, t1)
			a += 1
			local ty = kecil and 42 or 50
			local tg = t1 - ty - (kecil and 58 or 74)
			o.g.Position, o.g.Size = UDim2.fromOffset(l / 2, tg / 2 + 10), UDim2.fromOffset(tg * 1.12, tg * 1.12)
			o.nama.Position, o.nama.Size, o.nama.TextSize = UDim2.fromOffset(4, tg + 10), UDim2.fromOffset(l - 8, kecil and 24 or 32), kecil and 21 or 28
			o.info.Position, o.info.Size, o.info.TextSize = UDim2.fromOffset(4, tg + (kecil and 33 or 42)), UDim2.fromOffset(l - 8, 18), kecil and 14 or 16
			o.tombol.taruh(10, t1 - ty - 7, l - 20, ty)
		else
			local l = (W - 2 - (ng - 1) * 10) / ng
			o.f.Position, o.f.Size = UDim2.fromOffset(1 + b * (l + 10), t1 + 10), UDim2.fromOffset(l, t2 - 2)
			b += 1
			local g = math.min(t2 - 14, 160)
			o.g.Position, o.g.Size = UDim2.fromOffset(g / 2 + 6, t2 / 2), UDim2.fromOffset(g, g)
			local ty = kecil and 42 or 48
			o.nama.Position, o.nama.Size, o.nama.TextSize = UDim2.fromOffset(g + 14, kecil and 6 or 14), UDim2.fromOffset(l - g - 22, kecil and 26 or 34), kecil and 22 or 30
			o.info.Position, o.info.Size, o.info.TextSize = UDim2.fromOffset(g + 14, kecil and 32 or 50), UDim2.fromOffset(l - g - 22, t2 - ty - (kecil and 44 or 66)), kecil and 14 or 17
			o.tombol.taruh(g + 14, t2 - ty - 10, math.min(l - g - 26, 240), ty)
		end
	end
end

------------------------------------------------------------------ CODE: redeem code. Yang memeriksa kodenya server
local kotakKode = kotak({ Name = "IsianKode", BackgroundTransparency = 1, Parent = hal.Kode })
Panel.kuas(kotakKode, "kotak", nil, { z = 0, lebih = 8 })
local gKode = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ZIndex = 2, Parent = kotakKode })
Potret.ikon(gKode, "petiharta")
local tKode = teks({ Text = "REDEEM CODE", FontFace = JUDULB, TextXAlignment = KIRI, ZIndex = 2, Parent = kotakKode })
local isian = buat("TextBox", { Name = "Kode", Text = "", PlaceholderText = "ketik kode di sini", PlaceholderColor3 = C.abu, ClearTextOnFocus = true, FontFace = ISIB, TextColor3 = C.putih, BackgroundColor3 = C.arang, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 2, Parent = kotakKode }, { buat("UICorner", { CornerRadius = UDim.new(0, 4) }) })
local function pakaiKode()
	isian:ReleaseFocus()
	kirim("Hadiah", { isi = { aksi = "Kode", kode = string.sub(isian.Text, 1, 40) } })
end
isian.FocusLost:Connect(function(enter)
	if enter then
		pakaiKode()
	end
end)
local bKode = Panel.tombol(kotakKode, { nama = "PakaiKode", teks = "REDEEM", gaya = "utama", huruf = 20, z = 3, fn = pakaiKode })
local tKodeKet = teks({ Text = "Kode baru dibagikan lewat video Setan Duel. Huruf besar atau kecil sama saja, dan tiap kode hanya bisa dipakai satu kali.", TextColor3 = Panel.TERANG, TextXAlignment = KIRI, TextYAlignment = ATAS, TextWrapped = true, ZIndex = 2, Parent = kotakKode })
local function tataKode(W, H, kecil)
	local w, h = math.min(W - 4, 860), math.min(H - 4, kecil and 220 or 330)
	kotakKode.Position, kotakKode.Size = UDim2.fromOffset((W - w) / 2, kecil and 2 or math.max((H - h) * 0.3, 0)), UDim2.fromOffset(w, h)
	local px = math.min(h * 0.92, w * 0.32)
	gKode.Position, gKode.Size = UDim2.fromOffset(px / 2 + 8, h / 2), UDim2.fromOffset(px, px)
	local x = px + (kecil and 18 or 30)
	local l = w - x - (kecil and 16 or 28)
	tKode.Position, tKode.Size, tKode.TextSize = UDim2.fromOffset(x, kecil and 14 or 30), UDim2.fromOffset(l, kecil and 34 or 48), kecil and 27 or 40
	local y, t, lb = kecil and 58 or 98, kecil and 48 or 62, kecil and 118 or 166
	isian.Position, isian.Size, isian.TextSize = UDim2.fromOffset(x, y), UDim2.fromOffset(l - lb - 12, t), kecil and 20 or 26
	bKode.taruh(x + l - lb, y, lb, t)
	tKodeKet.Position, tKodeKet.Size, tKodeKet.TextSize = UDim2.fromOffset(x, y + t + (kecil and 10 or 18)), UDim2.fromOffset(l, h - y - t - (kecil and 14 or 30)), kecil and 15 or 19
end

------------------------------------------------------------------ DETAIL: satu skin atau karakter, model 3D yang bisa diputar
local lapis = buat("TextButton", { Name = "Detail", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 20, Parent = Toko.papan }, { buat("UIScale", {}) })
local dasarD = kotak({ Name = "Hitam", BackgroundColor3 = Color3.fromRGB(4, 4, 5), AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 600, 1, 300), ZIndex = -6, Parent = lapis }) -- menutup daftar di belakangnya sampai ke tepi layar
Panel.usang(dasarD, "Kuburan", 0.72)
local cahaya = Panel.kuas(lapis, "cahaya", C.putih, { z = -4, tembus = 0.82 })
cahaya.Position, cahaya.Size = UDim2.fromScale(0.23, 0.5), UDim2.fromScale(0.5, 1)
local sinarD = Panel.kuas(lapis, "asap", C.putih, { z = -3, tembus = 0.75 })
sinarD.Position, sinarD.Size, sinarD.SizeConstraint = UDim2.fromScale(0.23, 0.5), UDim2.fromScale(1, 1), Enum.SizeConstraint.RelativeYY
local vp = buat("ViewportFrame", { Name = "Model", BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 150, 164), LightColor = Color3.fromRGB(255, 244, 228), LightDirection = Vector3.new(-0.5, -0.8, -1), ZIndex = 2, Parent = lapis })
local gMuat = buat("ImageLabel", { Name = "GambarSementara", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ZIndex = 2, Parent = lapis })
local usap = buat("TextButton", { Name = "Putar", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 3, Parent = lapis })
local kananD = kotak({ BackgroundTransparency = 1, ZIndex = 3, Parent = lapis })
local dLencana, aturD = Galeri.lencana(kananD, 4)
local dUntuk = teks({ FontFace = ISIB, TextColor3 = Panel.TERANG, TextXAlignment = KIRI, Parent = kananD })
local dNama = teks({ FontFace = JUDULB, TextXAlignment = KIRI, Parent = kananD })
local dSlogan = teks({ Name = "Slogan", Text = "", FontFace = JUDULB, TextSize = 46, TextColor3 = C.putih, Rotation = -7, ZIndex = 6, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.23, 0.84), Size = UDim2.fromOffset(420, 60), Parent = lapis }, { buat("UIStroke", { Color = Color3.fromRGB(12, 12, 12), Thickness = 3 }) })
local dIsi = teks({ RichText = true, TextColor3 = Panel.TERANG, TextWrapped = true, TextXAlignment = KIRI, TextYAlignment = ATAS, LineHeight = 1.12, Parent = kananD })
local dStatus = teks({ Name = "StatusMilik", FontFace = ISIB, TextWrapped = true, TextXAlignment = KIRI, Parent = kananD })
local dUtama = Panel.tombol(kananD, { nama = "DetailUtama", teks = "", gaya = "utama", huruf = 21, fn = function()
	if Milik.punya(detail) then
		pakai(detail)
	elseif Config.caraDapat(detail, os.time()) then
		if Config.Karakter[detail].Khusus then
			Toko.saatHadiah()
		else
			Toko.tutupDetail()
			Toko.bukaTab("Kode")
		end
	elseif Milik.koin() < Config.Karakter[detail].Harga then
		Toko.tutupDetail()
		Toko.bukaTab("Koin")
	else
		kirim("Toko", { id = detail, mau = "beli" })
	end
end })
local dLemari = Panel.tombol(kananD, { nama = "KeWardrobe", teks = "WARDROBE", ikon = "lemari", huruf = 17, fn = function()
	keLemari(detail)
end })
local dTutup = Panel.tombol(lapis, { nama = "TutupDetail", teks = "‹ BACK", huruf = 17, z = 5, bunyi = "Kembali", fn = function()
	Toko.tutupDetail()
end })
local langkah, putar, pegang = nil, 0.25, nil
usap.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		pegang = i.Position.X
	end
end)
UserInputService.InputChanged:Connect(function(i)
	if pegang and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		putar += (i.Position.X - pegang) * 0.012
		pegang = i.Position.X
	end
end)
UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		pegang = nil
	end
end)
local function tataDetail()
	local w, h, kecil = Toko.papan.Size.X.Offset, Toko.papan.Size.Y.Offset, Toko.kecil
	lapis.AnchorPoint, lapis.Position, lapis.Size = V2(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(w, h)
	local lm = w * (kecil and 0.44 or 0.46)
	vp.Position, vp.Size = UDim2.fromOffset(0, kecil and 40 or 20), UDim2.fromOffset(lm, h - (kecil and 46 or 34)) -- HP: tidak tertutup tombol Roblox di kiri atas
	usap.Position, usap.Size = vp.Position, vp.Size
	gMuat.Position, gMuat.Size = UDim2.fromOffset(lm / 2, h / 2), UDim2.fromOffset(h * 0.6, h * 0.9)
	local wr = w - lm - (kecil and 14 or 40)
	kananD.Position, kananD.Size = UDim2.fromOffset(lm, 0), UDim2.fromOffset(wr, h)
	dTutup.taruh(wr + lm - (kecil and 96 or 80), kecil and 8 or 20, kecil and 100 or 110, kecil and 44 or 46)
	local y = kecil and 14 or 76
	dLencana.Position = UDim2.fromOffset(0, y)
	dUntuk.Position, dUntuk.Size, dUntuk.TextSize = UDim2.fromOffset(110, y), UDim2.fromOffset(wr - 220, 21), kecil and 15 or 18
	dNama.Position, dNama.Size = UDim2.fromOffset(0, y + 24), UDim2.fromOffset(wr, kecil and 42 or 60)
	dNama.TextSize = math.min(kecil and 34 or 54, wr / math.max(#dNama.Text, 1) / 0.6)
	local tb = kecil and 52 or 62
	dStatus.Position, dStatus.Size, dStatus.TextSize = UDim2.fromOffset(0, h - tb - (kecil and 46 or 72)), UDim2.fromOffset(wr, kecil and 34 or 42), kecil and 15 or 19
	dIsi.Position, dIsi.Size, dIsi.TextSize = UDim2.fromOffset(0, y + (kecil and 70 or 94)), UDim2.fromOffset(wr, h - tb - y - (kecil and 118 or 176)), kecil and 16 or 20
	local lb = (wr - 12) * 0.58
	dUtama.taruh(0, h - tb - (kecil and 10 or 24), lb, tb)
	dLemari.taruh(lb + 12, h - tb - (kecil and 10 or 24), wr - lb - 12, tb)
end
local function segarDetail()
	if not detail then
		return
	end
	local K, S = Config.Karakter[detail], Config.Skin[detail]
	local punya, dipakai = Milik.punya(detail), Milik.dibawa(detail)
	if not S then
		dipakai = Milik.karakter() == detail
	end
	local kurang = K.Harga and K.Harga - Milik.koin() or 0
	if punya then
		dUtama.atur(dipakai and "EQUIPPED" or "EQUIP", dipakai and "pakai" or "hijau", dipakai)
		dStatus.Text, dStatus.TextColor3 = dipakai and "OWNED · sedang dipakai" or "OWNED", Panel.HIJAU
		if S and not Milik.punya(S.Untuk) then
			dStatus.Text = "OWNED · butuh karakter " .. Config.Karakter[S.Untuk].Nama .. " untuk memakainya di duel"
		end
	elseif Config.caraDapat(detail, os.time()) then -- dari hadiah login atau redeem code
		local tombolnya, ketnya = Config.caraDapat(detail, os.time())
		dUtama.atur(tombolnya, "utama")
		dStatus.Text, dStatus.TextColor3 = "NOT OWNED · " .. ketnya, Panel.EMAS
	elseif kurang > 0 then
		dUtama.atur("TAMBAH KOIN", "utama")
		dStatus.Text, dStatus.TextColor3 = "NOT OWNED · harga " .. ribuan(K.Harga) .. " koin, kurang " .. ribuan(kurang) .. ". Koin didapat dari duel.", Panel.MERAH
	else
		dUtama.atur("BELI  " .. ribuan(K.Harga) .. " KOIN", "harga")
		dStatus.Text, dStatus.TextColor3 = "NOT OWNED · koinmu cukup", Panel.EMAS
	end
end
local function bersihModel()
	langkah = nil
	vp:ClearAllChildren()
	vp.CurrentCamera = nil
end
local nomorDetail = 0
function Toko.detail(id)
	if not Toko.terbuka then
		Toko.buka(Config.Skin[id] and "Koleksi" or "Karakter")
	end
	detail = id
	nomorDetail += 1
	local n = nomorDetail
	local K, S = Config.Karakter[id], Config.Skin[id]
	aturD(id)
	dSlogan.Text = K.Slogan or ""
	dNama.Text = K.Nama
	dUntuk.Text = S and "Skin untuk " .. Config.Karakter[S.Untuk].Nama or K.Julukan
	local baris = {}
	if S then
		for _, t in S.Isi or {} do
			table.insert(baris, `<b><font color="#FFFFFF">{t[1]}.</font></b> {t[2]}`)
		end
		table.insert(baris, `<i>{S.Cerita}</i>`)
		table.insert(baris, S.Beda and "Cara mainnya beda, kekuatannya disetarakan." or "Kekuatannya sama persis dengan aslinya.")
	else
		for _, g in { "Berat", "Jurus", "Ultimate" } do
			table.insert(baris, `<b><font color="#FFFFFF">{K.Serangan[g].Judul}.</font></b> {K.Serangan[g].Info}`)
		end
		table.insert(baris, `<i>{K.Cerita}</i>`)
	end
	dIsi.Text = table.concat(baris, "\n")
	tataDetail()
	segarDetail()
	bersihModel()
	putar = 0.25
	Potret.pasang(gMuat, id, 2, 3)
	gMuat.ImageTransparency = 0
	lapis.Visible = true
	local s = lapis:FindFirstChildOfClass("UIScale")
	s.Scale = 0.94
	tween(s, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
	task.spawn(function() -- satu jendela 3D saja, dibuat saat dilihat dan dibuang saat ditutup
		task.wait(0.12)
		if n ~= nomorDetail then
			return
		end
		local l, siap = Pajang.baru(vp, id)
		if n ~= nomorDetail then
			return
		end
		langkah = l
		siap(function()
			if n == nomorDetail then
				tween(gMuat, 0.3, { ImageTransparency = 1 })
			end
		end)
	end)
end
function Toko.tutupDetail()
	if detail then
		detail = nil
		nomorDetail += 1
		lapis.Visible = false
		bersihModel()
	end
end

------------------------------------------------------------------ setelah membeli: langsung pakai atau ke Wardrobe
local jadi = kotak({ Name = "BerhasilBeli", BackgroundTransparency = 1, Visible = false, ZIndex = 30, Active = true, Size = UDim2.fromScale(1, 1), Parent = Toko.papan })
kotak({ Name = "Hitam", BackgroundColor3 = Color3.fromRGB(4, 4, 5), AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 600, 1, 300), ZIndex = -5, Parent = jadi })
local sinarJ = Panel.kuas(jadi, "sinar", C.putih, { z = -4, tembus = 0.4 })
sinarJ.Position, sinarJ.Size, sinarJ.SizeConstraint = UDim2.fromScale(0.27, 0.5), UDim2.fromScale(1.1, 1.1), Enum.SizeConstraint.RelativeYY
local jGambar = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Parent = jadi }, { buat("UIScale", {}) })
local jJudul = teks({ Text = "BERHASIL!", FontFace = JUDULB, TextColor3 = Panel.EMAS, TextXAlignment = KIRI, Parent = jadi })
local jNama = teks({ FontFace = ISIB, TextXAlignment = KIRI, Parent = jadi })
local idJadi
local jPakai = Panel.tombol(jadi, { nama = "PakaiSekarang", teks = "EQUIP SEKARANG", gaya = "hijau", huruf = 20, fn = function()
	pakai(idJadi)
	jadi.Visible = false
end })
local jLemari = Panel.tombol(jadi, { nama = "JadiKeWardrobe", teks = "BUKA WARDROBE", ikon = "lemari", huruf = 18, fn = function()
	jadi.Visible = false
	keLemari(idJadi)
end })
local jNanti = Panel.tombol(jadi, { nama = "Nanti", teks = "NANTI SAJA", huruf = 18, bunyi = "Kembali", fn = function()
	jadi.Visible = false
end })
local function berhasil(id)
	idJadi = id
	local w, h, kecil = Toko.papan.Size.X.Offset, Toko.papan.Size.Y.Offset, Toko.kecil
	local tg = h * 0.86
	jGambar.Position, jGambar.Size = UDim2.fromOffset(w * 0.27, h * 0.94), UDim2.fromOffset(tg * 0.666, tg)
	Potret.pasang(jGambar, id, 2, 3)
	local x, l = w * 0.5, math.min(w * 0.44, 420)
	local y, t = h * (kecil and 0.1 or 0.2), kecil and 50 or 60
	jJudul.Position, jJudul.Size, jJudul.TextSize = UDim2.fromOffset(x, y), UDim2.fromOffset(l, 54), kecil and 40 or 54
	jNama.Position, jNama.Size, jNama.TextSize, jNama.Text = UDim2.fromOffset(x, y + 54), UDim2.fromOffset(l, 32), kecil and 19 or 24, Config.Karakter[id].Nama .. " sekarang milikmu."
	for i, b in { jPakai, jLemari, jNanti } do
		b.taruh(x, y + 100 + (i - 1) * (t + 10), l, t)
	end
	jadi.Visible = true
	local s = jGambar:FindFirstChildOfClass("UIScale")
	s.Scale = 0.6
	tween(s, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	Kilau.kilat(Panel.EMAS, 0.25, 0.5)
end

------------------------------------------------------------------ pesan singkat di bawah jendela
local pita = kotak({ Name = "PesanToko", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Visible = false, ZIndex = 40, Size = UDim2.fromOffset(480, 46), Parent = Toko.papan })
Panel.kuas(pita, "tombol", C.malam, { z = 0, lebih = 24 })
local tPita = teks({ FontFace = ISIB, TextSize = 18, TextScaled = false, TextWrapped = true, Size = UDim2.fromScale(1, 1), Parent = pita })
local nomorPita = 0
function pesan(tulisan, ok)
	nomorPita += 1
	local n = nomorPita
	tPita.Text, tPita.TextColor3 = tulisan, ok and Panel.EMAS or Panel.MERAH
	pita.Visible = true
	pita.Position = UDim2.new(0.5, 0, 1, 40)
	tween(pita, 0.25, { Position = UDim2.new(0.5, 0, 1, -10) }, Enum.EasingStyle.Back)
	task.delay(2.6, function()
		if n == nomorPita then
			pita.Visible = false
		end
	end)
end

------------------------------------------------------------------ menyegarkan isi
function segar()
	if not Toko.terbuka then
		return
	end
	Toko.tKoin.Text = ribuan(Milik.koin())
	if idSpot then
		local punya, dipakai = Milik.punya(idSpot), Milik.dibawa(idSpot)
		bSpot.atur(punya and (dipakai and "EQUIPPED" or "EQUIP") or ribuan(Config.Skin[idSpot].Harga) .. " KOIN", punya and (dipakai and "pakai" or "hijau") or "harga", punya and dipakai)
	end
	for _, k in kartuUnggulan do
		k.segar()
	end
	rak.segar()
	for _, k in besar do
		local punya = Milik.punya(k.id)
		local dipakai = Milik.karakter() == k.id
		local khusus = not punya and Config.caraDapat(k.id, os.time())
		if khusus then
			k.beli.atur("GET", "utama") -- cara mendapatkannya dijelaskan di jendela PREVIEW
		else
			k.beli.atur(punya and (dipakai and "EQUIPPED" or "EQUIP") or ribuan(Config.Karakter[k.id].Harga) .. " KOIN", punya and (dipakai and "pakai" or "hijau") or "harga", punya and dipakai)
		end
	end
	for _, o in robux do
		if Toko.kini == "Koin" then
			harga(o)
		end
		if o.jenis == "Gamepass" and saya:GetAttribute("GP_" .. o.kunci) then
			o.tombol.atur("OWNED", "pakai", true)
		elseif o.data.Id <= 0 then
			o.tombol.atur("Segera", "mati")
		else
			o.tombol.atur(o.harga and ROBUX .. " " .. ribuan(o.harga) or "Beli", "harga")
		end
	end
	segarDetail()
end
Milik.dengar(segar)
for kunci in Config.Gamepass do
	saya:GetAttributeChangedSignal("GP_" .. kunci):Connect(segar)
end
local function hitungMundur() -- sekali tiap detik selama Shop terbuka
	if isiUnggulan() then
		tataUnggulan(Toko.W, Toko.H, Toko.kecil)
		segar()
		pesan("Etalase baru saja berganti!", true)
	end
	jamAngka.Text = Rotasi.jam(rotasi.habis)
	local d = rotasi.habisPekan
	sisaSpot.Text = d > 86400 and `Sisa {d // 86400} hari {d % 86400 // 3600} jam` or "Sisa " .. Rotasi.jam(d)
end
task.spawn(function()
	while true do
		task.wait(1)
		if Toko.terbuka then
			hitungMundur()
		end
	end
end)
RunService.PreRender:Connect(function(dt)
	if Toko.terbuka then
		sinarSpot.Rotation += dt * 7
		sinarD.Rotation += dt * 9
		sinarJ.Rotation += dt * 16
	end
	if langkah and lapis.Visible and Toko.terbuka then
		langkah(math.min(dt, 0.05), putar)
	end
end)

function Toko.saatTata(W, H, kecil)
	isiUnggulan()
	tataUnggulan(W, H, kecil)
	saring.ukur(0, 0, W, kecil and 44 or 58)
	rak.ukur(0, kecil and 54 or 74, W, H - (kecil and 54 or 74), kecil)
	tataKarakter(W, H, kecil)
	tataKoin(W, H, kecil)
	tataKode(W, H, kecil)
	if detail then
		tataDetail()
	end
end
function Toko.saatTab()
	segar()
end
local bukaPanel = Toko.buka
function Toko.buka(n, karakter) -- karakter = langsung menyaring koleksi karakter itu
	isiKoleksi(karakter or "Semua")
	bukaPanel(n)
	segar()
	hitungMundur()
	local muncul = { spot }
	for _, k in kartuUnggulan do
		table.insert(muncul, k.f)
	end
	Panel.bertahap(muncul)
end
function Toko.saatTutup()
	Toko.tutupDetail()
	jadi.Visible, pita.Visible = false, false
end
function Toko.jawaban(d) -- kabar dari server
	if not d.teks then
		return
	end
	if d.ok and d.mau == "beli" and Toko.terbuka then
		Efek.suara("Beli")
		berhasil(d.id)
		return
	end
	if d.mau ~= "asli" or not d.ok then
		Efek.suara(not d.ok and "Ditolak" or d.mau == "pakai" and "Pasang" or "Beli")
	end
	if Toko.terbuka then
		pesan(d.teks, d.ok)
	end
end
Toko.saatHadiah = function() end -- tombol karakter yang didapat dari hadiah login
function Toko.jawabanKode(d) -- hasil redeem code
	Efek.suara(d.ok and "Beli" or "Ditolak")
	if d.ok then
		isian.Text = ""
	end
	if not Toko.terbuka then
		return
	elseif d.ok and d.karakter then
		berhasil(d.karakter)
	else
		pesan(d.teks, d.ok)
		if d.ok then
			Kilau.kilat(C.kunyit, 0.14, 0.4)
		end
	end
end
function Toko.rayakan(id) -- karakter dari hadiah login atau kode: layar "BERHASIL!" yang sama dengan pembelian
	Toko.buka("Karakter")
	berhasil(id)
end
function Toko.pasang(fn, lemari)
	kirim, keLemari = fn, lemari
end

return Toko
