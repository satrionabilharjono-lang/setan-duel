--!nonstrict
--[[
	PANEL — kerangka bersama jendela Shop, Profil, dan Play: ukuran yang menyesuaikan layar, tombol, dan gerakan buka-tutup.
	Layar pendek (HP) memakai rancangan sendiri setinggi 430 satuan: tulisannya lebih besar dan tombolnya selebar jari.
	Layar komputer dan tablet memakai rancangan setinggi 720 satuan. Setiap jendela menata isinya lewat P.saatTata(lebar, tinggi, kecil).
	Tidak memakai CanvasGroup: lapisan itu berat di HP karena menggambar seluruh jendela dua kali.
	Gaya: hitam putih, tanpa garis tepi. Latar jendela, kartu, dan tombol selalu memudar halus (Panel.kuas).
]]
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Gambar = require(script.Parent.Gambar)
local Hemat = require(script.Parent.Hemat)
local Kilau = require(script.Parent.Kilau)
local Potret = require(script.Parent.Potret)
local Setelan = require(script.Parent.Setelan)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween, sudut = A.buat, A.kotak, A.teks, A.garis, A.tween, A.sudut
local V2, KIRI = Vector2.new, Enum.TextXAlignment.Left
local KEMBANG = Enum.EasingStyle.Back
local Panel = {}
-- tiga nada tulisan: penting, biasa, redup. Tidak ada warna lain di tampilan 2D
Panel.EMAS, Panel.HIJAU, Panel.MERAH = C.tulang, C.tulang, Color3.fromRGB(176, 176, 178)
Panel.TERANG = C.tulang:Lerp(C.abu, 0.35)

function Panel.ringan() -- efek "Sedikit": gerakan UI dibuat singkat
	return Setelan.nilai.Efek == "Sedikit"
end
function Panel.mewah() -- pembukaan besar-besaran hanya di PC dengan efek "Penuh". HP selalu memakai yang ringan
	return Setelan.nilai.Efek == "Penuh" and UserInputService.KeyboardEnabled and not Hemat.aktif
end

------------------------------------------------------------------ latar halus: hitam atau abu-abu yang memudar ke segala arah, tanpa garis tepi
-- semuanya dari satu lembar gambar putih (Halus) yang diwarnai lewat ImageColor3
local HALUS = {
	jendela = { 4, 4, 300, 300, 100 }, kartu = { 724, 312, 280, 420, 60 }, kotak = { 724, 312, 280, 420, 60 }, -- angka kelima: lebar tepi yang memudar (tidak ikut melar)
	tombol = { 312, 4, 700, 120 }, garis = { 312, 132, 700, 24 }, sisi = { 312, 164, 700, 120 },
	cahaya = { 4, 312, 300, 300 }, asap = { 312, 312, 400, 400 }, sinar = { 4, 720, 290, 290 },
}
-- sapuan cat hitam (lembar Cat): empat kartu PLAY dan tombol PLAY. Tanda silang memakai lembar yang sama
local CAT = { kartu1 = { 0, 0, 400, 600 }, kartu2 = { 408, 0, 400, 600 }, pita1 = { 0, 612, 508, 200 }, pita2 = { 514, 612, 508, 200 }, pita3 = { 0, 820, 508, 200 }, silang = { 816, 0, 200, 200 } }
function Panel.cat(induk, jenis, o) -- o = { z, warna, balik (cermin kiri-kanan), nama } -> ImageLabel
	o = o or {}
	local i = buat("ImageLabel", { Name = o.nama or "Cat", BackgroundTransparency = 1, Image = Gambar.id("Cat"), ImageColor3 = o.warna or C.putih, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = o.z or 0, Parent = induk })
	Panel.gantiCat(i, jenis, o.balik)
	return i
end
function Panel.gantiCat(i, jenis, balik)
	local k = CAT[jenis]
	i.ImageRectOffset, i.ImageRectSize = V2(balik and k[1] + k[3] or k[1], k[2]), V2(balik and -k[3] or k[3], k[4])
end
Panel.DEBU = C.malam -- latar jendela
Panel.KARTU, Panel.KARTU_SOROT, Panel.KARTU_PILIH = Color3.fromRGB(30, 30, 31), Color3.fromRGB(54, 54, 56), Color3.fromRGB(88, 88, 91)
function Panel.kuas(induk, jenis, warna, o) -- -> ImageLabel di belakang isi induk
	o = o or {}
	local k = HALUS[jenis]
	local lebih, tembus = o.lebih or 0, o.tembus or 0
	if jenis == "jendela" then
		warna, lebih, tembus = C.malam, lebih + 56, math.max(tembus, 0.05)
	elseif jenis == "kartu" or jenis == "kotak" then
		warna, lebih, tembus = Panel.KARTU, lebih + 10, math.max(tembus, 0.12)
	elseif jenis == "asap" or jenis == "sinar" then
		tembus = 1 - (1 - tembus) * 0.4 -- cahaya di belakang gambar cukup samar
	end
	local i = buat("ImageLabel", { Name = "Kuas", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, lebih, 1, lebih), ImageColor3 = warna, ImageTransparency = tembus, ZIndex = o.z or -4, Parent = induk })
	i.Image, i.ImageRectOffset, i.ImageRectSize = Gambar.id("Halus"), V2(k[1], k[2]), V2(k[3], k[4])
	if k[5] then
		i.ScaleType, i.SliceCenter, i.SliceScale = Enum.ScaleType.Slice, Rect.new(k[5], k[5], k[3] - k[5], k[4] - k[5]), jenis == "jendela" and 0.6 or 0.42
	end
	return i
end
-- foto arena yang sudah usang: hitam putih, tergores, pinggirnya hangus. Dipakai samar di belakang jendela
local USANG = { Pasar = { "Usang1", 0 }, Sakit = { "Usang1", 512 }, Kuburan = { "Usang2", 0 }, Stasiun = { "Usang2", 512 } }
function Panel.usang(induk, nama, tembus, z, milik) -- milik = nama gambar di Isian.Gambar yang menggantikannya kalau diisi
	local u, g = USANG[nama], milik and Gambar.milik(milik)
	if g then
		return buat("ImageLabel", { Name = "Usang", BackgroundTransparency = 1, Image = g.id, ImageColor3 = g.warna or C.putih, ScaleType = Enum.ScaleType.Crop, ImageTransparency = tembus or 0.7, Size = UDim2.fromScale(1, 1), ZIndex = z or 0, Parent = induk })
	end
	return buat("ImageLabel", { Name = "Usang", BackgroundTransparency = 1, Image = Gambar.id(u[1]), ImageRectOffset = V2(0, u[2]), ImageRectSize = V2(1024, 512), ScaleType = Enum.ScaleType.Crop, ImageTransparency = tembus or 0.7, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.04, 1.04), ZIndex = z or 0, Parent = induk })
end
-- ukuran layar yang sebenarnya diambil dari layar kosong ini. Camera.ViewportSize di HP berponi tidak menghitung tepi di sekitar poni
local ukur = A.layar("SetanUkur", 0)
ukur.ScreenInsets = Enum.ScreenInsets.None
function Panel.piksel()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or V2(1280, 720)
	local ok, a = pcall(function()
		return ukur.AbsoluteSize
	end)
	return ok and a and a.X >= v.X and a.Y >= v.Y and a or v
end
function Panel.berubah(fn) -- fn() tiap ukuran layar berubah
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fn)
	end
	ukur:GetPropertyChangedSignal("AbsoluteSize"):Connect(fn)
end
function Panel.layar() -- -> skala, lebar, tinggi (satuan rancangan), kecil
	local v = Panel.piksel()
	local kecil = v.Y < 560
	local s = kecil and math.clamp(math.min(v.Y / 430, v.X / 760), 0.55, 1.5) or math.clamp(math.min(v.Y / 720, v.X / 1160), 0.6, 2.4)
	return s, v.X / s, v.Y / s, kecil
end
function Panel.tepi() -- piksel layar yang harus dihindari: { kiri, kanan } karena kamera depan HP, dan batas kanan tombol Roblox di kiri atas
	local kiri, kanan, atas = 0, 0, UserInputService.TouchEnabled and 226 or 178
	pcall(function()
		local a, b = GuiService:GetInsetArea(Enum.ScreenInsets.None), GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets)
		kiri, kanan = math.max(b.Min.X - a.Min.X, 0), math.max(a.Max.X - b.Max.X, 0)
	end)
	pcall(function()
		local r = GuiService.TopbarInset
		if r.Width > 0 and r.Min.X > 60 then
			atas = r.Min.X + kiri
		end
	end)
	return kiri, kanan, atas
end

------------------------------------------------------------------ tombol: pita abu-abu yang memudar ke kiri dan kanan
local GAYA = { -- { pita, tulisan }
	utama = { Color3.fromRGB(124, 124, 127), C.putih },
	harga = { Color3.fromRGB(214, 150, 28), Color3.fromRGB(255, 246, 214) }, -- hanya untuk harga dan tombol beli
	hargaMati = { Color3.fromRGB(96, 68, 18), Color3.fromRGB(222, 184, 96) }, -- koinnya belum cukup
	hijau = { Color3.fromRGB(100, 100, 103), C.putih },
	biasa = { Color3.fromRGB(56, 56, 58), Color3.fromRGB(222, 222, 222) },
	mati = { Color3.fromRGB(30, 30, 31), Color3.fromRGB(120, 120, 122) },
	pakai = { Color3.fromRGB(36, 36, 37), Color3.fromRGB(176, 176, 178) },
}
-- o = { nama, teks, gaya, huruf, fn, ikon, bunyi }. Letak dan ukuran diatur lewat hasil.b
function Panel.tombol(induk, o)
	local skala = buat("UIScale", {})
	local b = buat("TextButton", { Name = o.nama, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = o.letak, Size = o.ukuran or UDim2.fromOffset(120, 44), ZIndex = o.z or 1, Parent = induk }, { skala })
	local alas = Panel.kuas(b, "tombol", C.malam, { z = 1, lebih = 14, tembus = 0.25 }) -- alas gelap: tulisan tetap terbaca di atas pemandangan terang
	alas.Name = "Alas"
	local muka = kotak({ Name = "Muka", BackgroundTransparency = 1, ZIndex = 2, Size = UDim2.new(1, 0, 1, -2), Parent = b })
	local cat = Panel.kuas(muka, "tombol", C.tulang, { z = 2 })
	local label = teks({ Name = "Tulisan", Text = o.teks or "", FontFace = ISIB, TextSize = o.huruf or 18, ZIndex = 3, Size = UDim2.fromScale(1, 1), Parent = muka })
	local gambar
	if o.ikon then
		gambar = buat("ImageLabel", { Name = "Ikon", BackgroundTransparency = 1, AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(30, 30), ZIndex = 3, Parent = muka })
		Potret.ikon(gambar, o.ikon)
		label.Position, label.Size = UDim2.fromOffset(36, 0), UDim2.new(1, -44, 1, 0)
	end
	local H = { b = b, label = label, skala = skala }
	local dasar = C.tulang
	local function turun(ya)
		tween(muka, 0.08, { Position = UDim2.fromOffset(0, ya and 2 or 0) })
	end
	b.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled and not H.mati then
			tween(skala, 0.16, { Scale = 1.03 })
			tween(cat, 0.16, { ImageColor3 = dasar:Lerp(C.putih, 0.24) })
			Efek.suara("Sorot")
		end
	end)
	b.MouseLeave:Connect(function()
		tween(skala, 0.14, { Scale = 1 })
		tween(cat, 0.2, { ImageColor3 = dasar })
		turun(false)
	end)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			turun(true)
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			turun(false)
		end
	end)
	b.Activated:Connect(function()
		if H.mati then
			return
		end
		Efek.suara(o.bunyi or "Klik")
		skala.Scale = 0.95
		tween(skala, 0.22, { Scale = 1 }, KEMBANG)
		H.fn(H)
	end)
	H.fn = o.fn or function() end
	function H.atur(tulisan, gaya, mati)
		local g = GAYA[gaya or "biasa"]
		dasar = g[1]
		label.Text, label.TextColor3 = tulisan, g[2]
		cat.ImageColor3 = g[1]
		tween(cat, 0.08, { ImageColor3 = g[1] }) -- menghentikan perubahan warna sorotan yang masih berjalan
		H.mati = mati == true
	end
	function H.taruh(x, y, l, t)
		b.Position, b.Size = UDim2.fromOffset(x + l / 2, y + t / 2), UDim2.fromOffset(l, t)
		b.AnchorPoint = V2(0.5, 0.5)
	end
	H.atur(o.teks or "", o.gaya)
	return H
end
function Panel.tombolCat(H) -- tombol PLAY: sapuan cat hitam, tulisan kuning. Disorot: catnya disapu ulang (tiga sapuan berganti) dan membesar
	local b, muka = H.b, H.b.Muka
	b.Alas.Visible, muka.Kuas.Visible = false, false
	local sinar = Panel.kuas(muka, "cahaya", C.emas, { z = 1, tembus = 1 }) -- pendar kuning di belakang cat saat disorot
	sinar.Size = UDim2.new(1.5, 0, 2.3, 0)
	local cat = Panel.cat(muka, "pita1", { z = 2 })
	cat.Size = UDim2.new(1.34, 0, 1.5, 0)
	local lembar, nomor = 1, 0
	local function sorot(ya)
		nomor += 1
		local n = nomor
		tween(sinar, 0.2, { ImageTransparency = ya and 0.62 or 1 })
		tween(cat, 0.22, { Size = ya and UDim2.new(1.5, 0, 1.68, 0) or UDim2.new(1.34, 0, 1.5, 0), Rotation = ya and -2 or 0 }, KEMBANG)
		tween(H.label, 0.18, { TextColor3 = ya and Color3.fromRGB(255, 232, 140) or C.emas })
		if ya and not Panel.ringan() then
			task.spawn(function()
				while n == nomor and b.Parent and b:IsDescendantOf(game) do
					lembar = lembar % 3 + 1
					Panel.gantiCat(cat, "pita" .. lembar)
					task.wait(0.16)
				end
			end)
		end
	end
	b.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled and not H.mati then
			sorot(true)
		end
	end)
	b.MouseLeave:Connect(function()
		sorot(false)
	end)
	local atur = H.atur
	function H.atur(...)
		atur(...)
		H.label.TextColor3 = C.emas
	end
	H.label.TextColor3 = C.emas
	H.sorot = sorot
	return H
end
function Panel.silang(induk, nama, px, fn) -- tombol X
	local H = Panel.tombol(induk, { nama = nama, teks = "", fn = fn, bunyi = "Kembali" })
	H.b.Alas.Visible, H.b.Muka.Kuas.Visible = false, false
	-- dua sapuan cat merah. Disorot: membesar dan berputar sedikit
	local x = Panel.cat(H.b.Muka, "silang", { z = 4, warna = C.merah, nama = "Silang" })
	x.Size = UDim2.fromOffset(px * 0.88, px * 0.88)
	H.b.MouseEnter:Connect(function()
		tween(x, 0.18, { Size = UDim2.fromOffset(px * 1.06, px * 1.06), Rotation = 8, ImageColor3 = Color3.fromRGB(255, 58, 58) }, KEMBANG)
	end)
	H.b.MouseLeave:Connect(function()
		tween(x, 0.18, { Size = UDim2.fromOffset(px * 0.88, px * 0.88), Rotation = 0, ImageColor3 = C.merah })
	end)
	return H
end
function Panel.koin(induk) -- pil koin dengan ikon -> fungsi mengatur tulisan
	local pil = kotak({ Name = "Koin", BackgroundTransparency = 1, Parent = induk })
	local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0), Size = UDim2.fromOffset(32, 32), Parent = pil })
	Potret.ikon(g, "koin")
	local t = teks({ Text = "0", FontFace = ISIB, TextSize = 20, TextColor3 = Panel.EMAS, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -50, 1, 0), Parent = pil })
	return pil, t
end

------------------------------------------------------------------ jendela
-- o = { nama, judul, ikon, urut, usang (nama foto arena), tab = { { id, tulisan }, ... } }
function Panel.baru(o)
	local P = { terbuka = false, kini = o.tab and o.tab[1][1], halaman = {}, bingkai = {}, tab = {} }
	local layar = A.layar(o.nama, o.urut or 10)
	layar.ScreenInsets = Enum.ScreenInsets.None
	layar.Enabled = false
	P.layar = layar
	-- satu layar penuh hitam, foto arena usang samar di belakangnya. Isinya langsung di atas hitam itu, tanpa bingkai jendela
	local gelap = buat("TextButton", { Name = "TutupGelap", Text = "", AutoButtonColor = false, Modal = true, BackgroundColor3 = Color3.fromRGB(4, 4, 5), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = layar })
	local usang = Panel.usang(layar, o.usang or "Pasar", 1, 1, o.latar)
	local skala = buat("UIScale", {})
	local papan = buat("TextButton", { Name = "Papan", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Parent = layar }, { skala })
	P.papan = papan
	local ikon = buat("ImageLabel", { Name = "Ikon", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Parent = papan })
	Potret.ikon(ikon, o.ikon, Potret.BINGKAI[o.ikon] and 3 or nil)
	local judul = teks({ Name = "Judul", Text = o.judul, FontFace = JUDULB, TextXAlignment = KIRI, Parent = papan })
	Kilau.logam(judul, C.tulang)
	local silang = Panel.silang(papan, o.tutup or "Tutup", 46, function()
		P.tutup()
	end)
	local pil, tKoin = Panel.koin(papan)
	pil.Visible = o.koin ~= false
	P.tKoin = tKoin
	P.badan = kotak({ Name = "Badan", BackgroundTransparency = 1, Parent = papan })
	local rel = o.tab and kotak({ Name = "Tab", BackgroundTransparency = 1, Parent = papan })
	for _, t in o.tab or {} do
		local n = t[1]
		local b = buat("TextButton", { Name = "Tab" .. n, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2, Parent = rel })
		P.tab[n] = b
		Panel.kuas(b, "tombol", GAYA.utama[1], { z = 1, tembus = 1 })
		teks({ Name = "Tulisan", Text = t[2], FontFace = ISIB, ZIndex = 2, Size = UDim2.fromScale(1, 1), Parent = b })
		P.halaman[n] = kotak({ Name = "Hal" .. n, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = P.badan })
		P.bingkai[n] = P.halaman[n]
		b.Activated:Connect(function()
			Efek.suara("Klik")
			P.bukaTab(n)
		end)
	end
	P.saatTata, P.saatBuka, P.saatTutup, P.saatTab = function() end, function() end, function() end, function() end
	local ukuran = 1
	function P.tata()
		local s, W, H, kecil = Panel.layar()
		local kiri, kanan, batas = Panel.tepi()
		ukuran = s
		local w, h, y
		if kecil then
			w, h, y = W - (kiri + kanan) / s - 12, H - 10, 0
		else
			w, h = math.min(W - 48, 1220), math.min(H - 62 / s - 26, 660)
			y = (62 / s + 26) / 2 - 13
		end
		skala.Scale = s
		papan.Size = UDim2.fromOffset(w, h)
		papan.Position = UDim2.new(0.5, (kiri - kanan) / 2, 0.5, y * s)
		P.letak = papan.Position
		local kiriPapan = (W * s + kiri - kanan) / 2 - w * s / 2
		local x = kecil and math.max(10, (batas - kiriPapan) / s + 8) or 22 -- judul mulai di kanan tombol Roblox
		local ti = kecil and 46 or 62
		ikon.Position, ikon.Size = UDim2.fromOffset(x + ti / 2, kecil and 29 or 40), UDim2.fromOffset(ti, ti)
		judul.Position, judul.Size, judul.TextSize = UDim2.fromOffset(x + ti + 8, kecil and 6 or 14), UDim2.fromOffset(260, kecil and 46 or 52), kecil and 30 or 44
		silang.taruh(w - (kecil and 56 or 66), kecil and 7 or 16, kecil and 46 or 48, kecil and 44 or 48)
		local lp = kecil and 116 or 140
		pil.Position, pil.Size = UDim2.fromOffset(w - (kecil and 64 or 78) - lp, kecil and 9 or 20), UDim2.fromOffset(lp, 38)
		local atas = kecil and (rel and 58 or kiri > 0 and 84 or 66) or 82 -- jendela tanpa tab di HP: isinya mulai di bawah tombol Roblox
		if rel then
			local n = #o.tab
			if kecil then -- tab sebaris dengan judul kalau muat, kalau tidak di bawahnya
				local lt = 0
				for _, t in o.tab do
					lt += #t[2] * 9.4 + 34
				end
				local mulai = x + ti + 8 + #o.judul * 18 + 14
				local muat = mulai + lt <= w - 64 - (o.koin ~= false and lp or 0) - 14
				rel.Position = muat and UDim2.fromOffset(mulai, 9) or UDim2.fromOffset(x, 56) -- mulai di kanan tombol Roblox: di HP berponi tombolnya turun sampai baris ini
				local px = 0
				for _, t in o.tab do
					local l = muat and #t[2] * 9.4 + 28 or (w - x - 12 - (n - 1) * 6) / n
					P.tab[t[1]].Position, P.tab[t[1]].Size, P.tab[t[1]].Tulisan.TextSize = UDim2.fromOffset(px, 0), UDim2.fromOffset(l, 40), math.min(16, (l - 8) / #t[2] * 1.7)
					px += l + 6
				end
				rel.Size = UDim2.fromOffset(px, 40)
				atas = muat and 58 or 102
			else
				rel.Position = UDim2.fromOffset(22, 84)
				local px = 0
				for _, t in o.tab do
					local l = #t[2] * 11 + 40
					P.tab[t[1]].Position, P.tab[t[1]].Size, P.tab[t[1]].Tulisan.TextSize = UDim2.fromOffset(px, 0), UDim2.fromOffset(l, 44), 19
					px += l + 8
				end
				rel.Size = UDim2.fromOffset(px, 44)
				atas = 138
			end
		end
		local pad = kecil and 10 or 22
		P.badan.Position, P.badan.Size = UDim2.fromOffset(pad, atas), UDim2.fromOffset(w - pad * 2, h - atas - (kecil and 8 or 18))
		P.W, P.H, P.kecil = w - pad * 2, h - atas - (kecil and 8 or 18), kecil
		P.saatTata(P.W, P.H, kecil)
	end
	Panel.berubah(function()
		if P.terbuka then
			P.tata()
		end
	end)
	function P.bukaTab(n, diam)
		P.kini = n
		for k, h in P.bingkai do
			h.Visible = k == n
			tween(P.tab[k].Tulisan, 0.18, { TextColor3 = k == n and C.putih or C.abu })
			tween(P.tab[k].Kuas, 0.18, { ImageTransparency = k == n and 0 or 1 })
		end
		if not diam and not Panel.ringan() then
			P.bingkai[n].Position = UDim2.fromOffset(26, 0)
			tween(P.bingkai[n], 0.25, { Position = UDim2.fromOffset(0, 0) })
		end
		P.saatTab(n)
	end
	local nomor = 0
	function P.buka(n)
		nomor += 1
		P.terbuka = true
		P.tata()
		layar.Enabled = true
		if o.tab then
			P.bukaTab(n and P.halaman[n] and n or P.kini, true)
		end
		P.saatBuka()
		Efek.suara("BukaPengaturan")
		gelap.BackgroundTransparency = 1
		usang.ImageTransparency = 1
		tween(gelap, 0.25, { BackgroundTransparency = 0.02 })
		tween(usang, 0.6, { ImageTransparency = o.tembus or 0.72 }, Enum.EasingStyle.Quad)
		skala.Scale = ukuran * 0.95
		tween(skala, Panel.ringan() and 0.12 or 0.3, { Scale = ukuran })
		if not Panel.ringan() then
			ikon.Rotation = -24
			tween(ikon, 0.6, { Rotation = 0 }, KEMBANG)
		end
	end
	function P.tutup()
		if not P.terbuka then
			return
		end
		nomor += 1
		local k = nomor
		P.terbuka = false
		Efek.suara("TutupPengaturan")
		tween(gelap, 0.14, { BackgroundTransparency = 1 })
		tween(usang, 0.12, { ImageTransparency = 1 })
		tween(skala, 0.14, { Scale = ukuran * 0.96 }, Enum.EasingStyle.Quad)
		task.delay(0.13, function()
			if k == nomor then
				layar.Enabled = false
			end
		end)
		P.saatTutup()
	end
	gelap.Activated:Connect(P.tutup)
	return P
end

function Panel.bertahap(daftar) -- isi jendela muncul bergantian
	if Panel.ringan() then
		return
	end
	for i, o in daftar do
		if i > 10 then
			break
		end
		local s = o:FindFirstChildOfClass("UIScale")
		if s then
			s.Scale = 0.72
			task.delay(0.05 + i * 0.035, tween, s, 0.3, { Scale = 1 }, KEMBANG)
		end
	end
end

------------------------------------------------------------------ PEMBUKAAN: ikon meloncat ke tengah layar, membuka, lalu jendelanya muncul
-- PC (efek Penuh): sinar berputar, asap, percikan, dunia mengabur. HP: hanya ikonnya, singkat dan ringan.
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local udara, besar
local nomorTerbang = 0
local pernah = {} -- jendela yang pembukaannya cukup sekali tiap sesi
local SEKALI = { atur = true }
local function siapkanUdara()
	if udara then
		return
	end
	udara = A.layar("SetanTerbang", 19)
	udara.Enabled = false -- tombol Tahan di dalamnya menutup seluruh layar: hanya boleh ada selama ikon terbang
	udara.ScreenInsets = Enum.ScreenInsets.None
	buat("TextButton", { Name = "Tahan", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(5, 5, 5), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = udara })
	buat("ImageLabel", { Name = "Ikon", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ZIndex = 5, Parent = udara })
	if not Panel.mewah() then
		return
	end
	besar = { asap = {}, sinar = {}, percik = {} }
	for k = 1, 2 do
		local im = Panel.kuas(udara, "asap", C.malam, { z = 2, tembus = 1 })
		besar.asap[k] = im
		local q = Panel.kuas(udara, "sinar", C.putih, { z = 3, tembus = 1 })
		besar.sinar[k] = q
	end
	for k = 1, 26 do
		besar.percik[k] = { o = kotak({ AnchorPoint = V2(0.5, 0.5), Rotation = 45, Visible = false, ZIndex = 4, Parent = udara }) }
	end
	besar.gores = Panel.kuas(udara, "garis", C.putih, { z = 6, tembus = 1 })
end
function Panel.panaskan() -- gambar pembukaan dimuat setelah pemain berada di lobi. Sebelum siap, ikon kecil dipakai sebagai pengganti
	local daftar = { Gambar.id("Halus"), Gambar.id("Cat"), Gambar.id("Usang1"), Gambar.id("Usang2"), Gambar.id("IkonMenu") }
	if Panel.mewah() then
		table.insert(daftar, Gambar.id("IkonBesar1"))
		table.insert(daftar, Gambar.id("IkonBesar2"))
	end
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(daftar)
		Potret.besarSiap = Panel.mewah()
	end)
	siapkanUdara()
	if Panel.mewah() then -- gambar baru benar-benar siap di kartu grafis setelah pernah digambar: ditaruh sekecil titik, hampir tembus
		local titik = A.layar("SetanHangat", 0)
		for i, id in daftar do
			buat("ImageLabel", { BackgroundTransparency = 1, Image = id, ImageTransparency = 0.985, Position = UDim2.fromOffset(i * 3, 1), Size = UDim2.fromOffset(2, 2), Parent = titik })
		end
	end
end
local function sederhana(n, nama, dari, fn) -- HP dan efek "Sedang": 0,35 detik
	local ikon, tahan = udara.Ikon, udara.Tahan
	local v = udara.AbsoluteSize
	local asal = dari.AbsolutePosition + dari.AbsoluteSize / 2 - udara.AbsolutePosition
	local px = math.min(v.Y * 0.44, 340)
	Potret.ikon(ikon, nama, 0)
	ikon.Position, ikon.Size, ikon.Rotation, ikon.ImageTransparency = UDim2.fromOffset(asal.X, asal.Y), UDim2.fromOffset(dari.AbsoluteSize.X, dari.AbsoluteSize.X), 0, 0
	tahan.BackgroundTransparency = 1
	tween(tahan, 0.22, { BackgroundTransparency = 0.45 })
	tween(ikon, 0.22, { Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(px, px) }, Enum.EasingStyle.Quart)
	task.wait(0.18)
	for i = 1, (Potret.BINGKAI[nama] or 1) - 1 do
		if n ~= nomorTerbang then
			return
		end
		Potret.ikon(ikon, nama, i)
		task.wait(0.035)
	end
	fn()
	tween(ikon, 0.16, { Size = UDim2.fromOffset(px * 1.5, px * 1.5), ImageTransparency = 1 }, Enum.EasingStyle.Quad)
	tween(tahan, 0.16, { BackgroundTransparency = 1 })
	task.wait(0.17)
end
local function wow(n, nama, dari, warna, fn)
	warna = A.netral(warna)
	local ikon, tahan, B = udara.Ikon, udara.Tahan, besar
	local v = udara.AbsoluteSize
	local asal = dari.AbsolutePosition + dari.AbsoluteSize / 2 - udara.AbsolutePosition
	local px = math.min(v.Y * 0.56, 560)
	local pusat = V2(v.X * 0.5, v.Y * 0.47)
	local kabur = Instance.new("BlurEffect")
	kabur.Name, kabur.Size, kabur.Parent = "KaburMenu", 0, Lighting
	TweenService:Create(kabur, TweenInfo.new(0.35), { Size = 16 }):Play()
	Potret.ikon(ikon, nama, 0, true)
	ikon.ImageTransparency = 0
	tahan.BackgroundTransparency = 1
	tween(tahan, 0.35, { BackgroundTransparency = 0.28 })
	for k, a in B.asap do
		a.Position, a.Size, a.Rotation, a.ImageTransparency, a.ImageColor3 = UDim2.fromOffset(pusat.X, pusat.Y), UDim2.fromOffset(px * 0.4, px * 0.4), k * 70, 1, k == 1 and C.malam or Color3.fromRGB(58, 58, 60)
	end
	for k, a in B.sinar do
		a.Position, a.Size, a.ImageTransparency, a.ImageColor3 = UDim2.fromOffset(pusat.X, pusat.Y), UDim2.fromOffset(px * 0.6, px * 0.6), 1, k == 1 and warna or warna:Lerp(C.putih, 0.5)
	end
	Efek.suara("Sapu")
	-- satu putaran waktu untuk semuanya, jadi geraknya menyatu dan mudah dihentikan
	local t, terbuka, bingkai, mekar = 0, false, 0, nil
	local jumlah = Potret.BINGKAI[nama] or 1
	local LOMPAT, GETAR, BUKA = 0.34, 0.24, 0.26
	local kendali = V2((asal.X + pusat.X) / 2, math.min(asal.Y, pusat.Y) - v.Y * 0.16)
	local function letak(u) -- lompatan melengkung
		return asal:Lerp(kendali, u):Lerp(kendali:Lerp(pusat, u), u)
	end
	local sambung
	sambung = RunService.PreRender:Connect(function(dt)
		dt = math.min(dt, 0.05)
		t += dt
		if n ~= nomorTerbang then
			sambung:Disconnect()
			return
		end
		if t < LOMPAT then
			local u = 1 - (1 - t / LOMPAT) ^ 3
			local p = letak(u)
			local s = dari.AbsoluteSize.X + (px - dari.AbsoluteSize.X) * u
			ikon.Position, ikon.Size, ikon.Rotation = UDim2.fromOffset(p.X, p.Y), UDim2.fromOffset(s * (1 - 0.14 * math.sin(u * math.pi)), s * (1 + 0.14 * math.sin(u * math.pi))), 360 * u * (asal.X < pusat.X and 1 or -1)
		elseif t < LOMPAT + GETAR then -- menegang: gemetar makin kencang sebelum terbuka
			local u = (t - LOMPAT) / GETAR
			local s = px * (1 + 0.05 * math.sin(u * math.pi) - 0.08 * u)
			ikon.Position = UDim2.fromOffset(pusat.X + math.sin(t * 90) * 7 * u, pusat.Y + math.cos(t * 77) * 5 * u)
			ikon.Size, ikon.Rotation = UDim2.fromOffset(s, s), math.sin(t * 60) * 4 * u
		else
			local w = t - LOMPAT - GETAR
			if not mekar then
				mekar = true
				Efek.suara("BukaMenu")
				for k, q in B.percik do
					local a = k / #B.percik * 2 * math.pi + math.random() * 0.3
					local l = px * (1.3 + math.random() * 1.7)
					q.p, q.v, q.s = pusat, V2(math.cos(a), math.sin(a) - 0.35) * l, 5 + math.random() * 9
					q.o.BackgroundColor3, q.o.Visible = math.random() < 0.4 and C.putih or warna:Lerp(C.putih, 0.2), true
				end
			end
			local u = math.clamp(w / BUKA, 0, 1)
			local f = math.min(math.floor(u * jumlah), jumlah - 1)
			if f ~= bingkai then
				bingkai = f
				Potret.ikon(ikon, nama, f, true)
			end
			local pantul = 1 + 0.26 * math.exp(-w * 9) * math.cos(w * 30)
			ikon.Position, ikon.Rotation = UDim2.fromOffset(pusat.X, pusat.Y), nama == "atur" and 260 * (1 - (1 - u) ^ 2) or 5 * math.exp(-w * 8) * math.sin(w * 34)
			ikon.Size = UDim2.fromOffset(px * pantul * (2 - pantul) ^ 0.5, px * pantul)
			for _, q in B.percik do
				q.v = q.v * math.exp(-dt * 3.2) + V2(0, v.Y * 1.1 * dt)
				q.p += q.v * dt
				q.o.Position, q.o.Size, q.o.BackgroundTransparency = UDim2.fromOffset(q.p.X, q.p.Y), UDim2.fromOffset(q.s, q.s), math.clamp(w / 0.65, 0, 1)
			end
			for k, a in B.sinar do
				local l = px * (1.5 + k * 0.45) * (1 - math.exp(-w * 9))
				a.Size, a.Rotation = UDim2.fromOffset(l, l), (k == 1 and 1 or -1) * t * 46 + k * 40
				a.ImageTransparency = math.clamp((k == 1 and 0.35 or 0.55) + math.max(w - 0.3, 0) * 2.4, 0, 1)
			end
		end
		for k, a in B.asap do
			local l = px * (0.5 + 1.7 * (1 - math.exp(-t * (k == 1 and 4 or 3))))
			a.Size, a.Rotation = UDim2.fromOffset(l * 1.25, l), a.Rotation + dt * (k == 1 and 22 or -30)
			a.ImageTransparency = math.clamp(1 - math.min(t * 3, 0.78) + math.max(t - 0.95, 0) * 3, 0, 1)
		end
		if not terbuka and t >= LOMPAT + GETAR + BUKA + 0.05 then
			terbuka = true
			fn()
			tween(ikon, 0.26, { ImageTransparency = 1 }, Enum.EasingStyle.Quad)
			tween(tahan, 0.26, { BackgroundTransparency = 1 })
			TweenService:Create(kabur, TweenInfo.new(0.4), { Size = 0 }):Play()
			B.gores.Position, B.gores.Size, B.gores.ImageTransparency, B.gores.ImageColor3 = UDim2.fromOffset(pusat.X, pusat.Y), UDim2.fromOffset(px * 0.6, 40), 0.1, warna:Lerp(C.putih, 0.4)
			tween(B.gores, 0.32, { Size = UDim2.fromOffset(v.X * 1.2, 90), ImageTransparency = 1 })
		end
	end)
	task.wait(LOMPAT + GETAR + BUKA + 0.05 + 0.55)
	sambung:Disconnect()
	kabur:Destroy()
	for _, q in B.percik do
		q.o.Visible = false
	end
end
function Panel.terbang(nama, dari, warna, fn) -- dari = GuiObject ikon di tombol
	nomorTerbang += 1
	local n = nomorTerbang
	if Panel.ringan() or not dari or dari.AbsoluteSize.X < 1 or SEKALI[nama] and pernah[nama] then
		fn()
		return
	end
	pernah[nama] = true
	siapkanUdara()
	udara.Enabled = true
	task.spawn(function()
		if Panel.mewah() and besar then
			wow(n, nama, dari, warna, fn)
		else
			sederhana(n, nama, dari, fn)
		end
		if n == nomorTerbang then
			udara.Enabled = false
		end
	end)
end

return Panel
