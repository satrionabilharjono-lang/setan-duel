--!nonstrict
--[[
	GALERI — kartu bergambar untuk karakter dan skin, dan rak yang bisa digulir. Dipakai Shop dan Wardrobe, jadi tampilannya selalu sama.
	Tiap kartu menampilkan: gambar asli, nama, kelangkaan, dimiliki atau terkunci, sedang dipakai, tombol PREVIEW, dan tombol utama.
]]
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Milik = require(script.Parent.Milik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween, sudut = A.buat, A.kotak, A.teks, A.garis, A.tween, A.sudut
local V2, KIRI = Vector2.new, Enum.TextXAlignment.Left
local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
local MALAM = Color3.fromRGB(20, 20, 20)
local Galeri = {}

local TERANG = { EPIK = Color3.fromRGB(206, 206, 208), LEGENDARIS = C.putih }
function Galeri.lencana(induk, z) -- label kelangkaan -> fungsi(id)
	local f = kotak({ Name = "Kelangkaan", BackgroundTransparency = 1, ZIndex = z or 4, Parent = induk })
	local t = teks({ FontFace = ISIB, TextSize = 13, ZIndex = z or 4, TextXAlignment = KIRI, Size = UDim2.fromScale(1, 1), Parent = f }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.5 }) })
	return f, function(id)
		local q = Config.langka(id)
		t.Text, t.TextColor3 = string.upper(q.Nama), TERANG[q.Nama] or C.abu -- makin langka makin putih
		f.Size = UDim2.fromOffset(#q.Nama * 9 + 8, 21)
	end
end

--[[ satu kartu. o = { id, cara, saatLihat(id), saatUtama(id), saatPakai(id) }
	cara: "skin" (Wardrobe), "karakter" (Wardrobe), "jual" (Shop) ]]
function Galeri.kartu(induk, o)
	local id = o.id
	local K, S = Config.Karakter[id], Config.Skin[id]
	local q = Config.langka(id)
	local skala = buat("UIScale", {})
	local f = buat("TextButton", { Name = "Kartu" .. id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = induk }, { skala })
	local tepi = Panel.kuas(f, "kartu", nil, { z = 1, lebih = 4 })
	local cahaya = Panel.kuas(f, "cahaya", C.putih, { z = 1, tembus = 0.86 })
	cahaya.AnchorPoint = V2(0.5, 0.5)
	local img = buat("ImageLabel", { Name = "Gambar", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), ZIndex = 2, Parent = f })
	local kaki = kotak({ Name = "Kaki", BackgroundColor3 = C.malam, ZIndex = 3, Parent = f }, { buat("UIGradient", { Rotation = 90, Transparency = NS({ NK(0, 1), NK(0.16, 0.12), NK(0.86, 0.2), NK(1, 1) }) }) })
	local nama = teks({ Name = "Nama", Text = S == nil and o.cara == "skin" and "DEFAULT" or K.Nama, FontFace = ISIB, ZIndex = 4, TextTruncate = Enum.TextTruncate.AtEnd, Parent = kaki })
	local ket = teks({ Name = "Ket", ZIndex = 4, TextColor3 = Panel.TERANG, TextTruncate = Enum.TextTruncate.AtEnd, Parent = kaki })
	local lencana, atur = Galeri.lencana(f)
	atur(id)
	-- tanda kanan atas: gembok, atau centang kalau sedang dipakai
	local tanda = kotak({ Name = "Tanda", AnchorPoint = V2(1, 0), ZIndex = 4, BackgroundTransparency = 1, Parent = f })
	local gembok = A.gembok(tanda, 18, C.abu)
	gembok.AnchorPoint, gembok.Position = V2(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	for _, d in gembok:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex += 4
		end
	end
	local pakai = teks({ Text = "EQUIPPED", FontFace = ISIB, TextSize = 13, TextColor3 = C.putih, ZIndex = 5, Size = UDim2.fromScale(1, 1), Parent = tanda })
	local bLihat = Panel.tombol(f, { nama = "Preview" .. id, teks = "PREVIEW", z = 5, fn = function()
		if o.cara == "karakter" and Milik.punya(id) then
			o.saatPakai(id)
		else
			o.saatLihat(id)
		end
	end })
	local bUtama = Panel.tombol(f, { nama = "Utama" .. id, teks = "", z = 5, fn = function()
		o.saatUtama(id)
	end })
	local kartu = { f = f, id = id }
	f.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled then
			tween(skala, 0.16, { Scale = 1.03 }, Enum.EasingStyle.Back)
			tween(tepi, 0.16, { ImageColor3 = kartu.dilihat and Panel.KARTU_PILIH or Panel.KARTU_SOROT })
		end
	end)
	f.MouseLeave:Connect(function()
		tween(skala, 0.16, { Scale = 1 })
		tween(tepi, 0.16, { ImageColor3 = kartu.dilihat and Panel.KARTU_PILIH or Panel.KARTU })
	end)
	f.Activated:Connect(function()
		Efek.suara("PilihKarakter")
		skala.Scale = 0.96
		tween(skala, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		o.saatLihat(id)
	end)
	function kartu.ukur(l, t, kecil) -- l x t dalam satuan rancangan
		f.Size = UDim2.fromOffset(l, t)
		local tumpuk = l < 150 -- kartu sempit: kedua tombolnya ditumpuk supaya tetap mudah ditekan
		local tk = tumpuk and 128 or kecil and 88 or 100 -- kaki: nama, keterangan, dua tombol
		kaki.Position, kaki.Size = UDim2.fromOffset(9, t - tk - 6), UDim2.new(1, -18, 0, tk + 2)
		cahaya.Position, cahaya.Size = UDim2.fromOffset(l / 2, (t - tk) * 0.56), UDim2.fromOffset(l * 0.98, (t - tk) * 1.02)
		local lg, tg = l - 22, t - tk - 12
		img.Position, img.Size = UDim2.fromOffset(l / 2, t - tk), UDim2.fromOffset(lg, tg)
		Potret.pasang(img, id, lg, tg)
		nama.Position, nama.Size, nama.TextSize = UDim2.fromOffset(2, 7), UDim2.new(1, -4, 0, 20), math.min(kecil and 16 or 18, (l - 14) / math.max(#nama.Text, 1) / 0.56)
		ket.Position, ket.Size, ket.TextSize = UDim2.fromOffset(2, 26), UDim2.new(1, -4, 0, 17), kecil and 14 or 15
		lencana.Position = UDim2.fromOffset(11, 11)
		tanda.Position = UDim2.new(1, -11, 0, tumpuk and 36 or 11)
		local lt, tt = (l - 18) / 2, kecil and 42 or 44
		if tumpuk then
			lt, tt = l - 12, 40
			bLihat.taruh(9, t - 86, lt - 6, 38)
			bUtama.taruh(9, t - 47, lt - 6, 40)
		else
			bLihat.taruh(10, t - tt - 9, lt - 4, tt)
			bUtama.taruh(12 + lt, t - tt - 9, lt - 4, tt)
		end
		local h = math.min(kecil and 14 or 16, lt / 5.3)
		bLihat.label.TextSize, bUtama.label.TextSize = h, h
	end
	function kartu.segar()
		local punya, dipakai = Milik.punya(id), Milik.dibawa(id)
		if o.cara == "karakter" then
			dipakai = Milik.karakter() == id
		end
		gembok.Visible, pakai.Visible = not punya, punya and dipakai
		tanda.Visible = not punya or dipakai
		tanda.Size = punya and UDim2.fromOffset(72, 21) or UDim2.fromOffset(30, 28)
		img.ImageColor3 = (punya or o.cara == "jual") and Color3.new(1, 1, 1) or Color3.fromRGB(175, 175, 175)
		ket.TextColor3 = punya and Panel.TERANG or C.abu
		if o.cara == "karakter" then
			local n = #Config.koleksi(id)
			ket.Text = (n - 1) .. " skin tambahan"
			bUtama.atur(punya and "SKINS" or "GET", "utama")
			bLihat.atur(punya and (dipakai and "EQUIPPED" or "EQUIP") or "PREVIEW", punya and (dipakai and "pakai" or "hijau") or "biasa", punya and dipakai)
		else
			ket.Text = punya and "OWNED" or o.cara == "jual" and Config.Karakter[Config.dasar(id)].Nama or "NOT OWNED"
			if punya then
				bUtama.atur(dipakai and "EQUIPPED" or "EQUIP", dipakai and "pakai" or "hijau", dipakai)
			elseif o.cara == "jual" then
				bUtama.atur(Milik.ribuan(K.Harga), Milik.koin() >= K.Harga and "harga" or "hargaMati")
			else
				bUtama.atur("GET", "utama")
			end
		end
	end
	function kartu.pilih(ya) -- kartu yang sedang dilihat menyala
		kartu.dilihat = ya
		tepi.ImageColor3 = ya and Panel.KARTU_PILIH or Panel.KARTU
	end
	kartu.segar()
	return kartu
end

-- rak yang digulir ke bawah. isi(daftarId) mengganti kartunya; kartu yang sudah pernah dibuat dipakai lagi
function Galeri.rak(induk, o)
	local gulir = buat("ScrollingFrame", { Name = "Rak", BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), ScrollBarThickness = 6, ScrollBarImageColor3 = Color3.fromRGB(110, 110, 112), ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, Parent = induk })
	local R = { gulir = gulir, semua = {}, tampil = {} }
	local W, H, kecil = 600, 400, false
	local function susun()
		local ideal = kecil and 150 or 190
		local kolom = math.max(math.floor((W - 10 + 10) / (ideal + 10)), 2)
		local l = (W - 14 - (kolom - 1) * 10) / kolom
		local t = kecil and math.min(l * 1.5, 236) or l * 1.52
		R.lebar = l -- lebar satu kartu, dipakai Lemari untuk menaruh tulisan di sampingnya
		for i, id in R.tampil do
			local k = R.semua[id]
			k.ukur(l, t, kecil)
			k.f.AnchorPoint = V2(0.5, 0.5)
			k.f.Position = UDim2.fromOffset(3 + (i - 1) % kolom * (l + 10) + l / 2, 4 + (i - 1) // kolom * (t + 10) + t / 2)
		end
		gulir.CanvasSize = UDim2.fromOffset(0, math.ceil(#R.tampil / kolom) * (t + 10) + 6)
	end
	function R.isi(daftar, diam)
		R.tampil = daftar
		local muncul = {}
		for _, k in R.semua do
			k.f.Visible = false
		end
		for _, id in daftar do
			if not R.semua[id] then
				R.semua[id] = Galeri.kartu(gulir, { id = id, cara = o.cara, saatLihat = o.saatLihat, saatUtama = o.saatUtama, saatPakai = o.saatPakai })
			end
			R.semua[id].f.Visible = true
			R.semua[id].segar()
			table.insert(muncul, R.semua[id].f)
		end
		gulir.CanvasPosition = Vector2.zero
		susun()
		if not diam then
			Panel.bertahap(muncul)
		end
	end
	function R.ukur(x, y, w, h, k)
		W, H, kecil = w, h, k
		gulir.Position, gulir.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		susun()
	end
	function R.segar()
		for _, k in R.semua do
			k.segar()
		end
	end
	function R.pilih(id)
		for n, k in R.semua do
			k.pilih(n == id)
		end
	end
	return R
end

-- deretan wajah karakter untuk menyaring. pilih("Semua") atau nama karakter
function Galeri.saring(induk, saatPilih)
	local gulir = buat("ScrollingFrame", { Name = "Saring", BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), ScrollBarThickness = 0, ScrollBarImageTransparency = 1, ScrollingDirection = Enum.ScrollingDirection.X, Parent = induk })
	local F = { gulir = gulir, kini = "Semua" }
	local tombol, isi = {}, { "Semua" }
	for _, id in Config.Urutan do
		table.insert(isi, id)
	end
	for _, id in isi do
		local K = Config.Karakter[id]
		local b = buat("TextButton", { Name = "Saring" .. id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2, Parent = gulir })
		Panel.kuas(b, "kotak", nil, { z = 1 })
		if not K then
			teks({ Text = "SEMUA", FontFace = ISIB, TextSize = 14, ZIndex = 2, Size = UDim2.fromScale(1, 1), Parent = b })
		end
		local img = K and buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(0.9, 0.9), ZIndex = 2, Parent = b })
		if img then
			Potret.pasang(img, id, 100, 100)
		end
		tombol[id] = b
		b.Activated:Connect(function()
			Efek.suara("Klik")
			F.pilih(id)
			saatPilih(id)
		end)
	end
	function F.pilih(id)
		F.kini = id
		for n, b in tombol do
			b.Kuas.ImageColor3 = n == id and Panel.KARTU_PILIH or Panel.KARTU
		end
	end
	function F.ukur(x, y, w, px)
		gulir.Position, gulir.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, px + 6)
		local px2 = 3
		for _, id in isi do
			local l = id == "Semua" and px + 18 or px
			tombol[id].Position, tombol[id].Size = UDim2.fromOffset(px2, 3), UDim2.fromOffset(l, px)
			px2 += l + 8
		end
		gulir.CanvasSize = UDim2.fromOffset(px2, 0)
	end
	F.pilih("Semua")
	return F
end

return Galeri
