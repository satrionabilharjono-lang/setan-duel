--!nonstrict
--[[
	WARDROBE — memilih karakter dan mengganti skin. Tidak ada tombol duel di sini: mencari lawan hanya lewat PLAY.
	Kiri: tab CHARACTERS dan SKINS berisi kartu bergambar. Kanan: karakternya berdiri sungguhan di panggung dan bisa diputar.
	Yang memutuskan boleh dipakai atau tidak tetap server.
]]
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Galeri = require(script.Parent.Galeri)
local Kilau = require(script.Parent.Kilau)
local Milik = require(script.Parent.Milik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local Toko = require(script.Parent.Toko)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween, sudut = A.buat, A.kotak, A.teks, A.garis, A.tween, A.sudut
local V2, KIRI, TENGAH = Vector2.new, Enum.TextXAlignment.Left, Enum.TextXAlignment.Center
local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
local Lemari = { aktif = false, dilihat = Config.Urutan[1], putar = 0, tengah = 0.75, kecil = false }
local kirim, saatGanti, keluar = function(_, _) end, function() end, function() end

local layar = A.layar("SetanWardrobe", 5)
layar.ScreenInsets = Enum.ScreenInsets.None
layar.Enabled = false
buat("TextButton", { Name = "LepasMouse", Text = "", Modal = true, AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(1, 1), Parent = layar })
local skala = buat("UIScale", {})
local isi = kotak({ Name = "Isi", BackgroundTransparency = 1, Parent = layar }, { skala })

------------------------------------------------------------------ kiri: tab dan rak
local kiri = buat("TextButton", { Name = "Kiri", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = isi })
local lukis = Panel.kuas(kiri, "jendela", Panel.DEBU, { z = -5 }) -- tepi kirinya di luar layar, tepi kanannya memudar ke arah panggung
lukis.AnchorPoint, lukis.Position, lukis.Size = V2(1, 0.5), UDim2.new(1, 90, 0.5, 0), UDim2.new(1.3, 90, 1.4, 0)
Panel.usang(kiri, "Sakit", 0.8, -4)
local ikon = buat("ImageLabel", { BackgroundTransparency = 1, Parent = kiri })
Potret.ikon(ikon, "lemari", 3)
local judul = teks({ Text = "WARDROBE", FontFace = JUDULB, TextXAlignment = KIRI, Parent = kiri })
Kilau.logam(judul, C.tulang)
local tab, kini = {}, "Skins"
local jumlah = teks({ Name = "Koleksi", FontFace = ISIB, TextColor3 = Panel.EMAS, TextXAlignment = Enum.TextXAlignment.Right, Parent = kiri })
local pesanKosong = teks({ Name = "BelumAda", TextColor3 = Panel.TERANG, TextWrapped = true, TextXAlignment = KIRI, Visible = false, Parent = kiri })

------------------------------------------------------------------ kanan: karakter, namanya, dan tombol pakai
local kanan = kotak({ Name = "Kanan", BackgroundTransparency = 1, Parent = isi })
local usap = buat("TextButton", { Name = "PutarKarakter", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Parent = kanan })
local bayang = kotak({ BackgroundColor3 = C.malam, AnchorPoint = V2(0, 1), Position = UDim2.fromScale(0, 1), Parent = kanan }, { buat("UIGradient", { Rotation = -90, Transparency = NS({ NK(0, 0.08), NK(0.62, 0.35), NK(1, 1) }) }) })
local memuat = kotak({ Name = "Memuat", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Visible = false, Parent = kanan })
local gambarMuat = buat("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ImageTransparency = 0.1, Parent = memuat })
local tMuat = teks({ Text = "Memuat model 3D…", FontFace = ISIB, TextSize = 15, AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(240, 24), Parent = memuat }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.3 }) })
local nama = teks({ Name = "NamaTampilan", FontFace = JUDULB, TextXAlignment = TENGAH, Parent = kanan }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.35 }) })
local lencana, aturLencana = Galeri.lencana(kanan, 3)
local status = teks({ Name = "StatusMilik", FontFace = ISIB, TextXAlignment = KIRI, Parent = kanan }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.4 }) })
local cerita = teks({ Name = "Cerita", TextColor3 = Panel.TERANG, TextWrapped = true, TextXAlignment = TENGAH, TextYAlignment = Enum.TextYAlignment.Top, Parent = kanan }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.5 }) })
local petunjuk = teks({ Text = UserInputService.TouchEnabled and "Usap karakternya untuk memutar" or "Tarik karakternya untuk memutar", TextColor3 = Panel.TERANG, TextXAlignment = TENGAH, Parent = kanan }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.4 }) })
local pesan = teks({ Name = "Pesan", FontFace = ISIB, TextSize = 17, TextTransparency = 1, TextXAlignment = TENGAH, Parent = kanan }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 1 }) })
local bPakai = Panel.tombol(kanan, { nama = "PakaiTampilan", teks = "EQUIP", huruf = 22, gaya = "hijau", fn = function()
	Lemari.utama(Lemari.dilihat)
end })
local bShop = Panel.tombol(kanan, { nama = "KeShop", teks = "SHOP", ikon = "peti", huruf = 17, fn = function()
	Toko.buka("Koleksi", Config.dasar(Lemari.dilihat))
end })
local bKeluar = Panel.silang(kanan, "KeluarWardrobe", 46, function()
	keluar()
end)

------------------------------------------------------------------ isi rak
local rakSkin, rakKarakter, saring
local function lihat(id, diam)
	Lemari.dilihat = id
	Lemari.putar = 0
	if rakSkin then
		rakSkin.pilih(id)
		rakKarakter.pilih(Config.dasar(id))
	end
	Lemari.segar()
	saatGanti(diam)
end
Lemari.lihat = lihat
function Lemari.utama(id) -- tombol utama: pakai, atau tunjukkan di Shop
	if not Milik.punya(id) then
		Toko.detail(id)
		return
	end
	lihat(id, true)
	local dasar = Config.dasar(id)
	if Config.Skin[id] then
		kirim("Toko", { id = id, mau = "pakai" })
	elseif Milik.rupa(id) ~= id then
		kirim("Toko", { id = id, mau = "asli" })
	end
	if Milik.punya(dasar) then -- memakai skin sekaligus memilih karakternya
		kirim("Karakter", { karakter = dasar })
	end
	Efek.suara("Pasang")
	Kilau.kilat(A.netral(Config.Karakter[id].Aura), 0.14, 0.35)
end
local function tampilkanSkin(siapa, diam)
	saring.pilih(siapa)
	local daftar = siapa == "Semua" and table.clone(Config.UrutanSkin) or Config.koleksi(siapa)
	pesanKosong.Visible = #daftar == 1 and siapa ~= "Semua"
	pesanKosong.Text = "Skin tambahan untuk " .. (Config.Karakter[siapa] and Config.Karakter[siapa].Nama or "") .. " belum tersedia."
	rakSkin.isi(daftar, diam)
	rakSkin.pilih(Lemari.dilihat)
end
rakKarakter = Galeri.rak(kiri, { cara = "karakter", saatLihat = function(id)
	if Lemari.dilihat ~= id and Config.dasar(Lemari.dilihat) == id then
		return
	end
	lihat(Milik.rupa(id))
end, saatPakai = function(id)
	Lemari.utama(Milik.rupa(id))
end, saatUtama = function(id) -- SKINS, atau GET untuk karakter yang belum dimiliki
	if Milik.punya(id) then
		lihat(Milik.rupa(id))
		Lemari.tab("Skins", id)
	else
		Toko.detail(id)
	end
end })
rakSkin = Galeri.rak(kiri, { cara = "skin", saatLihat = lihat, saatUtama = Lemari.utama })
saring = Galeri.saring(kiri, function(id)
	tampilkanSkin(id)
	if id ~= "Semua" then
		lihat(Milik.rupa(id))
	end
end)
for _, u in { { "Characters", "CHARACTERS", "arwah" }, { "Skins", "SKINS", "skin" } } do
	local n = u[1]
	tab[n] = Panel.tombol(kiri, { nama = "Tab" .. n, teks = u[2], ikon = u[3], huruf = 19, fn = function()
		Lemari.tab(n)
	end })
end
function Lemari.tab(n, siapa, diam)
	kini = n
	for k, t in tab do
		t.atur(k == "Skins" and "SKINS" or "CHARACTERS", k == n and "utama" or "biasa")
	end
	local skin = n == "Skins"
	rakSkin.gulir.Visible, saring.gulir.Visible, rakKarakter.gulir.Visible = skin, skin, not skin
	pesanKosong.Visible = false
	if skin then
		tampilkanSkin(siapa or Config.dasar(Lemari.dilihat), diam)
	else
		rakKarakter.isi(Config.Urutan, diam)
		rakKarakter.pilih(Config.dasar(Lemari.dilihat))
	end
end

function Lemari.segar()
	if not Lemari.aktif then
		return
	end
	local id = Lemari.dilihat
	local K, S, dasar = Config.Karakter[id], Config.Skin[id], Config.dasar(id)
	local punya, dipakai = Milik.punya(id), Milik.dipakai(id) and Milik.karakter() == dasar
	nama.Text = S and K.Nama or K.Nama .. (#Config.koleksi(id) > 1 and "  ·  DEFAULT" or "")
	nama.TextColor3 = A.netral(K.Aura):Lerp(C.putih, 0.55)
	aturLencana(id)
	status.Text = punya and (dipakai and "EQUIPPED" or "OWNED") or "NOT OWNED"
	status.TextColor3 = punya and Panel.HIJAU or Panel.MERAH
	cerita.Text = K.Cerita
	bPakai.atur(not punya and "VIEW IN SHOP" or dipakai and "EQUIPPED" or "EQUIP", not punya and "utama" or dipakai and "pakai" or "hijau", punya and dipakai)
	if S and punya and not Milik.punya(dasar) then
		status.Text = "OWNED · BUTUH " .. Config.Karakter[dasar].Nama
	end
	local n, m = Milik.jumlah()
	jumlah.Text = n .. " / " .. m
	rakSkin.segar()
	rakKarakter.segar()
	-- letak label kelangkaan dan status: berdampingan di tengah
	local ls = #status.Text * (Lemari.kecil and 8.6 or 9.6)
	local total = lencana.Size.X.Offset + 10 + ls
	local w, y = kanan.Size.X.Offset, nama.Position.Y.Offset + nama.Size.Y.Offset + 2
	lencana.Position = UDim2.fromOffset((w - total) / 2, y)
	status.Position, status.Size = UDim2.fromOffset((w - total) / 2 + lencana.Size.X.Offset + 10, y), UDim2.fromOffset(ls + 30, 21)
end
Milik.dengar(function()
	Lemari.segar()
	saatGanti(true)
end)

------------------------------------------------------------------ tata letak
local function tata()
	local s, W, H, kecil = Panel.layar()
	local tepiKiri, tepiKanan, batas = Panel.tepi()
	Lemari.kecil = kecil
	skala.Scale = s
	isi.Size = UDim2.fromOffset(W, H)
	local a, b = tepiKiri / s, tepiKanan / s
	local lk = kecil and math.floor((W - a - b) * 0.57) or math.clamp(W * 0.5, 610, 820)
	kiri.Position, kiri.Size = UDim2.fromOffset(0, 0), UDim2.fromOffset(a + lk, H)
	local x, pad = a + (kecil and 10 or 24), kecil and 10 or 24
	local w = lk - pad * 2
	local y
	if kecil then -- judul tidak perlu di HP: tabnya sudah jelas, dan tempatnya dipakai untuk kartu
		ikon.Visible, judul.Visible = false, false
		local x0 = math.max(batas / s + 8, x)
		local lt = (a + lk - 10 - x0 - 8) / 2
		tab.Characters.taruh(x0, 8, lt, 46)
		tab.Skins.taruh(x0 + lt + 8, 8, lt, 46)
		tab.Characters.label.TextSize, tab.Skins.label.TextSize = math.min(17, lt / 8.6), 17
		jumlah.Visible = false
		y = tepiKiri > 0 and 82 or 62 -- di HP berponi tombol Roblox turun lebih jauh
	else
		ikon.Visible, judul.Visible, jumlah.Visible = true, true, true
		local y0 = 66 / s
		ikon.Position, ikon.Size = UDim2.fromOffset(x - 4, y0), UDim2.fromOffset(66, 66)
		judul.Position, judul.Size, judul.TextSize = UDim2.fromOffset(x + 68, y0 + 6), UDim2.fromOffset(330, 54), 48
		jumlah.Position, jumlah.Size, jumlah.TextSize = UDim2.fromOffset(x + w - 160, y0 + 18), UDim2.fromOffset(156, 34), 24
		tab.Characters.taruh(x, y0 + 76, (w - 12) / 2, 58)
		tab.Skins.taruh(x + (w - 12) / 2 + 12, y0 + 76, (w - 12) / 2, 58)
		y = y0 + 146
	end
	local ps = kecil and 46 or 60
	saring.ukur(x, y, w, ps)
	rakSkin.ukur(x, y + ps + 12, w + 6, H - y - ps - (kecil and 14 or 24), kecil)
	rakKarakter.ukur(x, y, w + 6, H - y - (kecil and 6 or 12), kecil)
	local lk1 = rakSkin.lebar + (kecil and 18 or 24) -- di kanan kartu pertama
	pesanKosong.Position, pesanKosong.Size, pesanKosong.TextSize = UDim2.fromOffset(x + lk1, y + ps + 24), UDim2.fromOffset(w - lk1 - 8, 60), kecil and 16 or 19
	-- kanan
	local xr = a + lk
	local wr = W - xr - b
	kanan.Position, kanan.Size = UDim2.fromOffset(xr, 0), UDim2.fromOffset(wr, H)
	local lebarKamera = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or W * s
	Lemari.tengah = ((xr + wr / 2) * s - (W * s - lebarKamera) / 2) / lebarKamera -- terhadap bidang kamera, yang di HP berponi lebih sempit dari layarnya
	usap.Size = UDim2.new(1, 0, 1, -(kecil and 130 or 200))
	bayang.Size = UDim2.new(1, b + 4, 0, kecil and 170 or 260)
	bKeluar.taruh(wr - (kecil and 56 or 74), kecil and 8 or 24, kecil and 46 or 50, kecil and 46 or 50)
	bShop.taruh(kecil and 10 or 24, kecil and 8 or 24, kecil and 108 or 128, kecil and 46 or 50)
	memuat.Position, memuat.Size = UDim2.new(0.5, 0, 0.44, 0), UDim2.fromOffset(H * 0.4, H * 0.6)
	Potret.pasang(gambarMuat, Lemari.dilihat, 2, 3)
	if kecil then
		nama.Position, nama.Size, nama.TextSize = UDim2.fromOffset(4, H - 122), UDim2.fromOffset(wr - 8, 32), 25
		cerita.Visible = false
		status.TextSize = 17
		petunjuk.Position, petunjuk.Size, petunjuk.TextSize = UDim2.fromOffset(0, H - 144), UDim2.fromOffset(wr, 20), 14
		bPakai.taruh(24, H - 62, wr - 48, 52)
		pesan.Position, pesan.Size = UDim2.fromOffset(0, 60), UDim2.fromOffset(wr, 24)
	else
		nama.Position, nama.Size, nama.TextSize = UDim2.fromOffset(4, H - 212), UDim2.fromOffset(wr - 8, 44), 36
		cerita.Visible = true
		status.TextSize = 19
		cerita.Position, cerita.Size, cerita.TextSize = UDim2.fromOffset(wr / 2 - 230, H - 136), UDim2.fromOffset(460, 44), 17
		petunjuk.Position, petunjuk.Size, petunjuk.TextSize = UDim2.fromOffset(0, H - 240), UDim2.fromOffset(wr, 22), 15
		bPakai.taruh(wr / 2 - 160, H - 84, 320, 60)
		pesan.Position, pesan.Size = UDim2.fromOffset(0, 84), UDim2.fromOffset(wr, 26)
	end
	Lemari.segar()
end
Panel.berubah(function()
	if Lemari.aktif then
		tata()
	end
end)

------------------------------------------------------------------ memutar karakter dengan jari atau mouse
local pegang, laju = nil, 0
usap.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		pegang, laju = i.Position.X, 0
		petunjuk.Visible = false
	end
end)
UserInputService.InputChanged:Connect(function(i)
	if pegang and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position.X - pegang
		pegang = i.Position.X
		laju = d * 0.55
		Lemari.putar += d * 0.012
	end
end)
UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		pegang = nil
	end
end)
function Lemari.langkah(dt) -- dipanggil kamera menu tiap frame selama Wardrobe terbuka
	if not pegang and math.abs(laju) > 0.01 then
		Lemari.putar += laju * dt
		laju *= math.exp(-dt * 4)
	end
end
function Lemari.memuat(ya) -- model 3D yang belum pernah dimuat: gambarnya ditampilkan dulu
	memuat.Visible = ya
	if ya then
		Potret.pasang(gambarMuat, Lemari.dilihat, 2, 3)
	end
end

local nomorPesan = 0
function Lemari.kabar(tulisan, ok)
	nomorPesan += 1
	local n = nomorPesan
	pesan.Text, pesan.TextColor3 = tulisan, ok and Panel.HIJAU or Panel.MERAH
	pesan.TextTransparency, pesan.UIStroke.Transparency = 0, 0.2
	task.delay(2.4, function()
		if n == nomorPesan then
			tween(pesan, 0.4, { TextTransparency = 1 })
			tween(pesan.UIStroke, 0.4, { Transparency = 1 })
		end
	end)
end

function Lemari.tampil(ya, id)
	if Lemari.aktif == ya then
		return
	end
	Lemari.aktif = ya
	layar.Enabled = ya
	if ya then
		Lemari.pernah = true
		petunjuk.Visible = true
		memuat.Visible = false
		Lemari.dilihat = id or Milik.rupa(Milik.karakter())
		Lemari.putar, laju = 0, 0
		tata()
		Lemari.tab("Skins")
		lihat(Lemari.dilihat, true)
		if not Panel.ringan() then
			isi.Position = UDim2.fromOffset(-40, 0)
			tween(isi, 0.35, { Position = UDim2.fromOffset(0, 0) })
		end
	end
end
function Lemari.pasang(o) -- { kirim, saatGanti, keluar }
	kirim, saatGanti, keluar = o.kirim, o.saatGanti, o.keluar
end

return Lemari
