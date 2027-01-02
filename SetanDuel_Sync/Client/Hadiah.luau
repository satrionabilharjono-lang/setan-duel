--!nonstrict
--[[
	HADIAH — hadiah login 14 hari. Kerangka jendelanya sama dengan Shop dan Profile.
	Isinya dari atribut "Hadiah" yang ditulis server; di sini hanya tampilan. Misi ada di Misi.luau, kode di Toko (tab CODE), Penunggu di Profil.
]]
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Isi = require(Shared.ConfigHadiah)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Kilau = require(script.Parent.Kilau)
local Milik = require(script.Parent.Milik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, tween = A.buat, A.kotak, A.teks, A.tween
local V2, KIRI = Vector2.new, Enum.TextXAlignment.Left
local TERANG = Panel.TERANG
local KUNING = Color3.fromRGB(255, 214, 120)
local kirim = function(_, _) end
local Hadiah = Panel.baru({ nama = "SetanHadiah", judul = "HADIAH HARIAN", ikon = "hadiah", tutup = "Tutup hadiah", usang = "Kuburan" })
Hadiah.saatRayakan = function(_) end -- karakter baru: Shop yang menampilkan perayaannya
Hadiah.saatTanda = function(_) end -- ada yang bisa diambil: titik di tombol lobi
local data = Milik.harian()
local pesan = teks({ Name = "PesanHadiah", Text = "", FontFace = ISIB, TextSize = 18, TextColor3 = C.kunyit, TextWrapped = true, AnchorPoint = V2(0.5, 1), ZIndex = 6, Parent = Hadiah.papan }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.2 }) })

local function gambarKoin(h) -- makin besar hadiahnya, makin ramai gambarnya
	local n = h.Koin
	return h.Gambar or n >= 300 and "petiharta" or n >= 150 and "petiisi" or n >= 125 and "petikoin" or n >= 100 and "kantong1" or n >= 75 and "tumpuk1" or "koin2"
end
local kotakHari = {}
local BARIS = 7
for i, h in Isi.Login do
	if h.Karakter and not Config.Karakter[h.Karakter] then
		h = { Koin = h.Ganti }
	end
	local besar = i % BARIS == 0 -- hadiah puncak tiap pekan
	local f = buat("TextButton", { Name = "Hari" .. i, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = Hadiah.badan }, { buat("UIScale", {}) })
	local alas = Panel.kuas(f, "kartu", nil, { z = 0, lebih = besar and 8 or 0 })
	local k = { i = i, f = f, h = h, alas = alas, besar = besar, fase = i * 0.9 }
	k.pendar = Panel.kuas(f, "cahaya", besar and KUNING or C.putih, { z = 1, tembus = 1 })
	k.sinar = Panel.kuas(f, "sinar", besar and KUNING or C.putih, { z = 1, tembus = 1 })
	k.sinar.SizeConstraint = Enum.SizeConstraint.RelativeXX
	k.judul = teks({ Text = "HARI " .. i, FontFace = ISIB, TextColor3 = TERANG, ZIndex = 4, Parent = f })
	k.g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), ZIndex = 3, Parent = f })
	k.nilai = teks({ Text = h.Karakter and Config.Karakter[h.Karakter].Nama or "+" .. h.Koin, FontFace = JUDULB, TextColor3 = besar and KUNING or C.putih, ZIndex = 4, Parent = f }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.15 }) })
	k.cap = teks({ Name = "Diambil", Text = "DIAMBIL", FontFace = JUDULB, TextColor3 = C.putih, Rotation = -12, ZIndex = 5, Visible = false, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = f }, { buat("UIStroke", { Color = C.malam, Thickness = 2.5, Transparency = 0 }) })
	if not h.Karakter then
		Potret.ikon(k.g, gambarKoin(h))
	end
	kotakHari[i] = k
	f.Activated:Connect(function()
		if data.boleh and data.hari == i then
			kirim("Hadiah", { isi = { aksi = "Login" } })
		else
			Efek.suara("Klik")
			tween(k.g, 0.1, { Rotation = -7 })
			task.delay(0.1, tween, k.g, 0.35, { Rotation = 0 }, Enum.EasingStyle.Back)
		end
	end)
end
local bAmbil = Panel.tombol(Hadiah.badan, { nama = "AmbilHarian", teks = "AMBIL", gaya = "utama", huruf = 22, fn = function()
	kirim("Hadiah", { isi = { aksi = "Login" } })
end })
local tHarian = teks({ Text = "", TextColor3 = TERANG, TextXAlignment = KIRI, TextWrapped = true, Parent = Hadiah.badan })

local function tulisWaktu()
	tHarian.Text = data.boleh and "Login tiap hari, hadiahnya makin besar. Bolos sehari, kembali ke hari 1." or "Hadiah berikutnya " .. Milik.sisaHari() .. " lagi. Bolos sehari, kembali ke hari 1."
end
local function segar()
	data = Milik.harian()
	for i, k in kotakHari do
		local kini = i == data.hari and data.boleh
		local sudah = i < data.hari or i == data.hari and not data.boleh
		k.kini, k.sudah = kini, sudah
		k.alas.ImageColor3 = kini and Panel.KARTU_PILIH or Panel.KARTU
		k.g.ImageColor3 = sudah and Color3.fromRGB(84, 84, 88) or C.putih
		k.g.ImageTransparency = sudah and 0.25 or 0
		k.nilai.TextTransparency = sudah and 0.55 or 0
		k.judul.TextColor3 = kini and C.putih or TERANG
		k.judul.Text = kini and "HARI INI" or "HARI " .. i
		k.cap.Visible = sudah
		k.pendar.ImageTransparency = sudah and 1 or kini and 0.62 or k.besar and 0.78 or 1
		k.sinar.ImageTransparency = sudah and 1 or kini and 0.66 or k.besar and 0.8 or 1
	end
	bAmbil.atur(data.boleh and "AMBIL HARI " .. data.hari or "SUDAH DIAMBIL", data.boleh and "utama" or "mati", not data.boleh)
	Hadiah.tKoin.Text = Milik.ribuan(Milik.koin())
	tulisWaktu()
	Hadiah.saatTanda(data.boleh == true)
end
Milik.dengarHarian(segar)
Milik.dengar(function()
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
-- hadiah hari ini dan hadiah puncak bergerak pelan; yang lain diam supaya mata langsung tahu harus menekan yang mana
local jalan = 0
RunService.PreRender:Connect(function(dt)
	if not Hadiah.terbuka then
		return
	end
	jalan += dt
	for _, k in kotakHari do
		if (k.kini or k.besar) and not k.sudah and k.y then
			k.sinar.Rotation = jalan * (k.kini and 26 or 14)
			k.g.Position = UDim2.new(0.5, 0, 0, k.y + math.sin(jalan * (k.kini and 3.2 or 1.8) + k.fase) * k.ayun)
		end
	end
end)

-- koin berhamburan dari kotak yang baru diambil
local function hamburkan(k)
	local n = Panel.ringan() and 6 or k.besar and 20 or 12
	for j = 1, n do
		local px = k.px * (0.16 + math.random() * 0.1)
		local o = buat("ImageLabel", { Name = "Hambur", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, k.y), Size = UDim2.fromOffset(px, px), Rotation = math.random(0, 360), ZIndex = 6, Parent = k.f })
		Potret.ikon(o, "koin")
		local a = j / n * math.pi * 2 + math.random() * 0.4
		local r = k.px * (0.7 + math.random() * 0.7)
		local lama = 0.45 + math.random() * 0.25
		tween(o, lama, { Position = UDim2.new(0.5, math.cos(a) * r, 0, k.y + math.sin(a) * r * 0.8), Rotation = o.Rotation + math.random(-220, 220) }, Enum.EasingStyle.Quint)
		task.delay(lama * 0.55, tween, o, 0.3, { ImageTransparency = 1 })
		task.delay(lama + 0.5, o.Destroy, o)
	end
	local s = k.f:FindFirstChildOfClass("UIScale")
	s.Scale = 1.16
	tween(s, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
end

function Hadiah.saatTata(W, H, kecil)
	pesan.Position, pesan.Size, pesan.TextSize = UDim2.new(0.5, 0, 1, kecil and -2 or -6), UDim2.fromOffset(math.min(W - 20, 700), kecil and 22 or 26), kecil and 15 or 18
	local bawah = kecil and 62 or 86 -- tombol ambil dan baris pesan
	local jarak = kecil and 6 or 10
	local baris = math.ceil(#kotakHari / BARIS)
	local LEBAR = 1.42 -- kotak puncak lebih lebar dari kotak biasa
	local l = (W - jarak * (BARIS - 1)) / (BARIS - 1 + LEBAR)
	local t = math.min((H - bawah - jarak * baris) / baris, l * 1.5)
	for i, k in kotakHari do
		local kolom, b = (i - 1) % BARIS, (i - 1) // BARIS
		local lk = k.besar and l * LEBAR or l
		k.f.AnchorPoint = V2(0.5, 0.5)
		k.f.Position, k.f.Size = UDim2.fromOffset(kolom * (l + jarak) + lk / 2, b * (t + jarak) + t / 2), UDim2.fromOffset(lk, t)
		k.judul.Position, k.judul.Size, k.judul.TextSize = UDim2.fromOffset(0, kecil and 4 or 7), UDim2.new(1, 0, 0, kecil and 16 or 22), kecil and 13 or 17
		local tn = kecil and (k.besar and 26 or 22) or (k.besar and 42 or 36)
		k.nilai.AnchorPoint, k.nilai.Position, k.nilai.Size = V2(0, 1), UDim2.new(0, 0, 1, kecil and -3 or -6), UDim2.new(1, 0, 0, tn)
		k.nilai.TextSize = k.h.Karakter and math.min(tn - 2, lk / #k.nilai.Text / 0.5) or tn - (kecil and 2 or 4)
		k.cap.Size, k.cap.TextSize = UDim2.fromOffset(lk, 30), kecil and 15 or 22
		local atas = kecil and 20 or 30
		local ruang = t - atas - tn - 4
		if k.h.Karakter then
			local tg = t - atas
			k.px, k.y, k.ayun = math.min(lk, tg) * 0.9, atas + tg / 2 - 2, kecil and 1.5 or 2.5
			k.g.Size = UDim2.fromOffset(lk - 8, tg)
			Potret.pasang(k.g, k.h.Karakter, lk - 8, tg)
		else
			k.px = math.min(lk * 0.98, ruang * 1.24)
			k.y, k.ayun = atas + ruang / 2, kecil and 2 or 4
			k.g.Size = UDim2.fromOffset(k.px, k.px)
		end
		k.g.Position = UDim2.new(0.5, 0, 0, k.y)
		k.pendar.Position, k.pendar.Size = UDim2.new(0.5, 0, 0, k.y), UDim2.fromScale(1.1, 0.95)
		k.sinar.Position, k.sinar.Size = UDim2.new(0.5, 0, 0, k.y), UDim2.fromOffset(k.px * 1.25, k.px * 1.25)
	end
	local y = baris * (t + jarak) + (kecil and 0 or 4)
	local lb = kecil and 200 or 270
	local tb = kecil and 38 or 50
	bAmbil.taruh(W - lb - 2, y, lb, tb)
	tHarian.Position, tHarian.Size, tHarian.TextSize = UDim2.fromOffset(6, y), UDim2.fromOffset(W - lb - 22, tb), kecil and 14 or 18
	segar()
end
function Hadiah.saatBuka()
	pesan.Text = ""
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
		if d.karakter then
			Hadiah.saatRayakan(d.karakter)
		elseif Hadiah.terbuka then
			Kilau.kilat(C.kunyit, 0.14, 0.4)
			local k = kotakHari[Milik.harian().hari]
			if k and k.y then
				hamburkan(k)
			end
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
