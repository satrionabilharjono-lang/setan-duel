--!nonstrict
-- MENU UTAMA — dua halaman yang dibuka dari PLAY: pilih lawan bot, dan tantang teman. Karakter dan skin dipilih di Wardrobe (Lemari.luau).
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Kilau = require(script.Parent.Kilau)
local Gambar = require(script.Parent.Gambar)
local Panel = require(script.Parent.Panel)
local Milik = require(script.Parent.Milik)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween, sudut = A.buat, A.kotak, A.teks, A.garis, A.tween, A.sudut
local KIRI, TENGAH = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center
local saya = Players.LocalPlayer
local Menu = { keLobi = function() end, saatInfo = nil, menungguDiLobi = false }

local pilih = { karakter = "Pocong", lawan = "Acak", tingkat = "Sedang", halaman = "Lawan", peta = "Acak" }
Menu.pilihan = pilih
function Menu.punya(n) -- karakter gratis, atau berbayar yang sudah dibeli
	return Milik.punya(n)
end
function Menu.rupa(n) -- karakter beserta skin yang sedang kamu pakai
	return Milik.rupa(n)
end
local saatGanti, kirim = function() end, function(_, _) end
local TERANG = C.tulang:Lerp(C.abu, 0.35)
local MERAH = Panel.MERAH

local menu = A.layar("SetanMenu", 4)
-- tombol Modal: selama menu terlihat, Roblox wajib melepas kunci mouse (tanpa ini kursor bisa tertahan di tengah setelah duel)
buat("TextButton", { Name = "LepasMouse", Text = "", Modal = true, AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(1, 1), Parent = menu })
local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
kotak({ BackgroundColor3 = C.malam, Position = UDim2.fromOffset(-200, -50), Size = UDim2.new(0.56, 200, 1, 100), Parent = menu }, {
	buat("UIGradient", { Transparency = NS({ NK(0, 0.04), NK(0.5, 0.34), NK(1, 1) }) }),
})
kotak({ BackgroundColor3 = C.malam, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -200, 1, 60), Size = UDim2.new(1, 400, 0.34, 0), Parent = menu }, { -- tepi bawah lebih gelap, seperti lensa film
	buat("UIGradient", { Rotation = -90, Transparency = NS({ NK(0, 0.2), NK(1, 1) }) }),
})
-- cahaya aura karakter terpilih, menyapu dari kiri
local auraLatar = kotak({ BackgroundColor3 = C.kunyit, BackgroundTransparency = 0, Position = UDim2.fromOffset(-200, -50), Size = UDim2.new(0.42, 200, 1, 100), Parent = menu }, {
	buat("UIGradient", { Rotation = 12, Transparency = NS({ NK(0, 0.93), NK(0.6, 0.985), NK(1, 1) }) }),
})
local bara = Kilau.bara(menu, Config.Tampilan.Bara, C.kunyit)

------------------------------------------------------------------ kolom kiri (skala sendiri supaya tidak tertimpa tombol Roblox)
local skala = buat("UIScale", {})
local kolom = kotak({ BackgroundTransparency = 1, Size = UDim2.fromOffset(720, 720), Parent = menu }, { skala })
local kecil = false
local function aturKolom()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local s = math.clamp(math.min(v.X / 1280, (v.Y - 74) / 612), 0.4, 1.6)
	local sisa = v.Y - 74 - 612 * s
	skala.Scale = s
	kolom.Position = UDim2.fromOffset(0, 64 - 44 * s + math.max(sisa, 0) * 0.35)
	kecil = s < 0.62
	for _, d in kolom:GetDescendants() do -- HP: teks kecil dibesarkan
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local asli = d:GetAttribute("Teks")
			if not asli then
				asli = d.TextSize
				d:SetAttribute("Teks", asli)
			end
			d.TextSize = asli <= 24 and math.floor(asli * (kecil and 1.3 or 1) + 0.5) or asli
		end
	end
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(aturKolom)
end

local grupJudul, bukaJudul = Kilau.tabir(kolom, { Position = UDim2.fromOffset(50, 34), Size = UDim2.fromOffset(620, 104) })
local judulBesar = teks({ Text = "SETAN DUEL", FontFace = JUDULB, TextSize = 84, TextXAlignment = KIRI, Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(610, 92), Parent = grupJudul })
Kilau.logam(judulBesar, C.tulang)
local lintasJudul = Kilau.lintasTeks(judulBesar)
bukaJudul(true, 0, true)
local sub = teks({ Text = "", TextSize = 20, TextColor3 = TERANG, TextXAlignment = KIRI, Position = UDim2.fromOffset(60, 126), Size = UDim2.fromOffset(600, 26), Parent = kolom })
local keterangan = teks({ Text = "", TextSize = 17, TextColor3 = C.kunyit, TextXAlignment = KIRI, Position = UDim2.fromOffset(60, 628), Size = UDim2.fromOffset(620, 26), Parent = kolom })

local halaman = {}
local SUB = { Lawan = "Pilih lawanmu.", Teman = "Tantang pemain di server ini, atau undang temanmu." }
for n in SUB do
	halaman[n] = buat("CanvasGroup", { Name = n, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false, Parent = kolom })
end

local auraKini = C.kunyit -- aura karakter yang sedang dipilih, dipakai tombol & garis
local tombolBeraura = {}
local function tombol(induk, label, x, y, lebar, penuh, saatKlik)
	local dasar = penuh and Color3.fromRGB(124, 124, 127) or Color3.fromRGB(56, 56, 58)
	local skalaT = buat("UIScale", {})
	local b = buat("TextButton", {
		Name = label, Text = label, TextTransparency = 1, BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, ClipsDescendants = true,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + lebar / 2, y + 30), Size = UDim2.fromOffset(lebar, 62), Parent = induk,
	}, { skalaT })
	local cat = Panel.kuas(b, "tombol", dasar, { z = 1 })
	local tulis = teks({ Text = label, FontFace = ISIB, TextSize = 20, ZIndex = 2, Size = UDim2.fromScale(1, 1), Parent = b })
	b:GetPropertyChangedSignal("Text"):Connect(function()
		tulis.Text = b.Text
	end)
	local lintas = Kilau.lintas(b, C.putih, 0.3)
	local function sorot(ya)
		tween(cat, 0.16, { ImageColor3 = ya and dasar:Lerp(C.putih, 0.2) or dasar })
		tween(skalaT, 0.18, { Scale = ya and 1.035 or 1 }, Enum.EasingStyle.Back)
	end
	b.MouseEnter:Connect(function()
		sorot(true)
		lintas(0.55)
		Efek.suara("Sorot")
	end)
	b.MouseLeave:Connect(function()
		sorot(false)
	end)
	menu:GetPropertyChangedSignal("Enabled"):Connect(function()
		sorot(false)
	end)
	b.Activated:Connect(function()
		Efek.suara((label == "Kembali" or label == "Tolak") and "Kembali" or "Klik")
		skalaT.Scale = 0.94
		tween(skalaT, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
		saatKlik(b)
	end)
	return b
end

-- daftar nama besar: dipakai untuk memilih arwah sendiri dan lawan
local function daftarNama(induk, isi, jarak, ukuran, kunci, saatPilih, perKolom)
	local baris = {}
	local function rupa(n, cepat)
		local k = baris[n]
		local aktif = n == pilih[kunci]
		local d = cepat and 0 or 0.28
		tween(k.nama, d, { TextTransparency = aktif and 0 or k.disorot and 0.12 or 0.52, Position = UDim2.fromOffset(aktif and 24 or k.disorot and 10 or 0, 0) })
		tween(k.garis, d, { Size = UDim2.new(0, 2, 0, aktif and ukuran - 4 or 0) })
		tween(k.pita, aktif and 0.4 or 0.2, { Size = UDim2.new(aktif and 1 or 0, 0, 0, ukuran + 10), BackgroundTransparency = aktif and 0 or 1 })
	end
	local function segarkan()
		for n in baris do
			rupa(n)
		end
	end
	for i, n in isi do
		local K = Config.Karakter[n]
		local warna = K and A.netral(K.Aura) or C.kunyit
		local b = buat("TextButton", { Name = n, Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Position = UDim2.fromOffset(60 + math.floor((i - 1) / perKolom) * 312, 176 + (i - 1) % perKolom * jarak), Size = UDim2.fromOffset(300, jarak - 4), Parent = induk })
		baris[n] = {
			pita = kotak({ BackgroundColor3 = warna, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 0, 0, ukuran + 10), Parent = b }, { buat("UIGradient", { Transparency = NS({ NK(0, 0.62), NK(0.5, 0.84), NK(1, 1) }) }) }),
			garis = kotak({ BackgroundColor3 = warna, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 4, 0, 0), Parent = b }),
			nama = teks({ Text = K and K.Nama or "ACAK", FontFace = JUDULB, TextSize = ukuran, TextXAlignment = KIRI, Size = UDim2.fromScale(1, 1), Parent = b }),
		}
		b.MouseEnter:Connect(function()
			baris[n].disorot = true
			rupa(n)
			if n ~= pilih[kunci] then
				Efek.suara("Sorot")
			end
		end)
		b.MouseLeave:Connect(function()
			baris[n].disorot = false
			rupa(n)
		end)
		b.Activated:Connect(function()
			if pilih[kunci] ~= n then
				pilih[kunci] = n
				Efek.suara("PilihKarakter")
				segarkan()
				saatPilih()
				saatGanti()
			end
		end)
	end
	segarkan()
	return segarkan
end
local function keteranganKarakter(induk, y)
	local julukan = teks({ Text = "", FontFace = JUDULB, TextSize = 24, TextXAlignment = KIRI, Position = UDim2.fromOffset(60, y), Size = UDim2.fromOffset(600, 28), Parent = induk })
	local cerita = teks({ Text = "", TextSize = 18, TextColor3 = TERANG, TextXAlignment = KIRI, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Position = UDim2.fromOffset(60, y + 30), Size = UDim2.fromOffset(600, 48), Parent = induk })
	return function(a, b)
		julukan.Text, cerita.Text = a, b
		julukan.TextTransparency, cerita.TextTransparency = 1, 1
		julukan.Position, cerita.Position = UDim2.fromOffset(82, y), UDim2.fromOffset(82, y + 30)
		tween(julukan, 0.35, { TextTransparency = 0, Position = UDim2.fromOffset(60, y) })
		tween(cerita, 0.5, { TextTransparency = 0, Position = UDim2.fromOffset(60, y + 30) })
	end
end
local function gantiAura(karakter) -- seluruh menu ikut warna arwah terpilih
	local K = Config.Karakter[karakter]
	auraKini = K and A.netral(K.Aura) or C.kunyit
	tween(auraLatar, 0.6, { BackgroundColor3 = auraKini })
	bara.warna = auraKini
	for _, o in tombolBeraura do
		o.BackgroundColor3 = auraKini
	end
end

local buka -- pindah halaman

Menu.tombol = tombol

------------------------------------------------------------------ halaman 2: pilih lawan bot
do
	local h = halaman.Lawan
	local isi = { "Acak" }
	for _, n in Config.Urutan do
		table.insert(isi, n)
	end
	local info = keteranganKarakter(h, 392)
	local function segar()
		local K = Config.Karakter[pilih.lawan]
		if K then
			info(K.Julukan, K.Cerita)
		else
			info("Siapa pun yang datang", "Lawan dipilih acak setiap duel.")
		end
	end
	local perKolom = math.max(6, math.ceil(#isi / 2))
	local jarak = math.min(35, 210 // perKolom) -- karakter bertambah: barisnya merapat, tidak menabrak keterangan di bawahnya
	daftarNama(h, isi, jarak, math.min(30, jarak - 4), "lawan", segar, perKolom)
	segar()
	local tk = {}
	teks({ Text = "Tingkat", FontFace = ISIB, TextSize = 17, TextColor3 = TERANG, TextXAlignment = KIRI, Position = UDim2.fromOffset(60, 484), Size = UDim2.fromOffset(80, 40), Parent = h })
	for i, t in { "Mudah", "Sedang", "Sulit" } do
		local b = buat("TextButton", { Name = t, Text = t, FontFace = ISIB, TextSize = 18, TextColor3 = C.tulang, BackgroundColor3 = C.arang, BackgroundTransparency = 1, AutoButtonColor = false, Position = UDim2.fromOffset(150 + (i - 1) * 104, 484), Size = UDim2.fromOffset(98, 40), Parent = h }, { sudut(20) })
		tk[t] = b
		b.Activated:Connect(function()
			pilih.tingkat = t
			Efek.suara("Klik")
			for n, o in tk do
				o.TextTransparency = n == t and 0 or 0.5
				o.BackgroundTransparency = n == t and 0.1 or 1
			end
		end)
		b.TextTransparency = t == pilih.tingkat and 0 or 0.5
		b.BackgroundTransparency = t == pilih.tingkat and 0.1 or 1
	end
	tombol(h, "Mulai duel", 60, 546, 230, true, function()
		kirim("Bot", { karakter = pilih.karakter, tingkat = pilih.tingkat, lawan = pilih.lawan, peta = pilih.peta })
	end)
	tombol(h, "Ke lobi", 302, 546, 150, false, function()
		Menu.keLobi()
	end)
end

------------------------------------------------------------------ halaman 3: lawan teman
do
	local h = halaman.Teman
	local daftar = buat("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(60, 176), Size = UDim2.fromOffset(600, 340), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5, ScrollBarImageColor3 = C.abu, Parent = h }, {
		buat("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local kosong = teks({ Text = "Belum ada pemain lain di server ini.\nTekan “Undang teman” supaya mereka masuk ke sini.", TextSize = 19, TextColor3 = TERANG, TextXAlignment = KIRI, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(60, 186), Size = UDim2.fromOffset(600, 80), Parent = h })
	local teman = {}
	local function segar()
		for _, d in daftar:GetChildren() do
			if d:IsA("Frame") then
				d:Destroy()
			end
		end
		local n = 0
		for _, p in Players:GetPlayers() do
			if p ~= saya then
				n += 1
				if teman[p.UserId] == nil then
					teman[p.UserId] = false
					task.spawn(function()
						local ok, ya = pcall(function()
							return saya:IsFriendsWith(p.UserId)
						end)
						if ok and ya then
							teman[p.UserId] = true
							if halaman.Teman.Visible then
								Menu._segarTeman()
							end
						end
					end)
				end
				local sibuk = p:GetAttribute("Duel") == true
				local b = kotak({ Name = p.Name, BackgroundColor3 = C.malam, BackgroundTransparency = 0.35, Size = UDim2.new(1, -10, 0, 62), LayoutOrder = teman[p.UserId] and 0 or 1, Parent = daftar }, { sudut(2) })
				teks({ Text = p.DisplayName, FontFace = ISIB, TextSize = 21, TextXAlignment = KIRI, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(18, 8), Size = UDim2.new(1, -190, 0, 26), Parent = b })
				teks({ Text = (teman[p.UserId] and "Teman · " or "") .. (sibuk and "sedang duel" or "siap duel"), TextSize = 16, TextColor3 = sibuk and C.abu or Color3.fromRGB(179, 179, 179), TextXAlignment = KIRI, Position = UDim2.fromOffset(18, 34), Size = UDim2.new(1, -190, 0, 20), Parent = b })
				local t = buat("TextButton", { Name = "Tantang", Text = sibuk and "Tunggu" or "Tantang", FontFace = ISIB, TextSize = 18, TextColor3 = C.malam, BackgroundColor3 = C.tulang, BackgroundTransparency = sibuk and 0.7 or 0, AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(140, 46), Parent = b }, { sudut(3) })
				t.Activated:Connect(function()
					if not sibuk then
						Efek.suara("Klik")
						kirim("Tantang", { target = p.UserId, karakter = pilih.karakter })
					end
				end)
			end
		end
		kosong.Visible = n == 0
		daftar.Visible = n > 0
		aturKolom()
	end
	Menu._segarTeman = segar
	local function nanti()
		if menu.Enabled and halaman.Teman.Visible then
			task.defer(segar)
		end
	end
	local function pantau(p)
		p:GetAttributeChangedSignal("Duel"):Connect(nanti)
	end
	for _, p in Players:GetPlayers() do
		pantau(p)
	end
	Players.PlayerAdded:Connect(function(p)
		pantau(p)
		nanti()
	end)
	Players.PlayerRemoving:Connect(nanti)
	tombol(h, "Undang teman", 60, 546, 230, true, function()
		local ok, hasil = pcall(function()
			local S = game:GetService("SocialService")
			if not S:CanSendGameInviteAsync(saya) then
				return false
			end
			S:PromptGameInvite(saya)
			return true
		end)
		if not ok or not hasil then
			keterangan.Text = "Undangan hanya jalan di game yang sudah dipublish."
		end
	end)
	tombol(h, "Lobi dari teman", 302, 546, 150, false, function()
		kirim("Batal", {})
		Menu.keLobi()
	end).Text = "Ke lobi"
end

function buka(n)
	pilih.halaman = n
	keterangan.Text = ""
	sub.Text = SUB[n]
	for k, h in halaman do
		h.Visible = k == n
	end
	if n == "Teman" then
		Menu._segarTeman()
	end
	if n == "Lawan" or n == "Teman" then -- karakter yang belum dibeli tidak bisa dibawa bertarung
		local punyaku = saya:GetAttribute("Karakter")
		if not Menu.punya(pilih.karakter) then
			Menu.aturKarakter(Menu.punya(punyaku or "") and punyaku or Config.Urutan[1])
		end
	end
	Menu._arena(n == "Lawan")
	gantiAura(Menu.rupa(pilih.karakter))
	if Menu._panduan then
		Menu._panduan.Visible = UserInputService.KeyboardEnabled and n ~= "Lawan"
	end
	local h = halaman[n]
	h.Position = UDim2.fromOffset(46, 0)
	h.GroupTransparency = 1
	tween(h, 0.42, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 })
	sub.TextTransparency = 1
	tween(sub, 0.5, { TextTransparency = 0 })
	saatGanti()
end

------------------------------------------------------------------ pilih arena: foto besar + deretan foto kecil (halaman lawan bot)
local panelArena
do
	local hp = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local FOTO, SELA, KECIL, TINGGI = hp and 64 or 58, 6, hp and 54 or 46, hp and 172 or 176
	local isi = { "Acak" }
	for _, n in Config.UrutanPeta do
		table.insert(isi, n)
	end
	local LEBAR = #isi * FOTO + (#isi - 1) * SELA
	local tempat = A.wadah(menu, 1, 1, 1, 1, LEBAR + 60, TINGGI + KECIL + 60)
	panelArena = kotak({ Name = "PilihArena", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -34, 1, -30), Size = UDim2.fromOffset(LEBAR, TINGGI + KECIL + 10), Visible = false, Parent = tempat })
	local besar = buat("TextButton", { Name = "ArenaBerikutnya", Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = C.malam, ClipsDescendants = true, Size = UDim2.fromOffset(LEBAR, TINGGI), Parent = panelArena }, { sudut(2) })
	local foto = {} -- dua lapis supaya pergantiannya memudar halus
	for i = 1, 2 do
		foto[i] = buat("ImageLabel", { BackgroundTransparency = 1, ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = i, Parent = besar }, { sudut(2) })
	end
	kotak({ BackgroundColor3 = C.malam, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.5, 0), ZIndex = 3, Parent = besar }, { sudut(2), buat("UIGradient", { Rotation = -90, Transparency = NS({ NK(0, 0.05), NK(1, 1) }) }) })
	local namaArena = teks({ Text = "", FontFace = JUDULB, TextSize = 30, TextXAlignment = KIRI, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20, 1, -32), Size = UDim2.new(1, -40, 0, 42), ZIndex = 4, Parent = besar }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.4 }) })
	local ketArena = teks({ Text = "", FontFace = ISIB, TextSize = 17, TextColor3 = TERANG, TextXAlignment = KIRI, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 22, 1, -12), Size = UDim2.new(1, -40, 0, 22), ZIndex = 4, Parent = besar })
	local lapis, putaran, kecil = 1, 0, {}
	local function ganti(n)
		lapis = 3 - lapis
		local baru, lama = foto[lapis], foto[3 - lapis]
		baru.Image = Gambar.id("Peta_" .. n)
		baru.ZIndex, lama.ZIndex = 2, 1
		baru.ImageTransparency = 1
		baru.Size = UDim2.fromScale(1.09, 1.09)
		tween(baru, 0.45, { ImageTransparency = 0 })
		tween(baru, 2.4, { Size = UDim2.fromScale(1, 1) })
	end
	local function segar()
		local P = Config.Peta[pilih.peta]
		namaArena.Text = P and P.Nama or "ARENA ACAK"
		ketArena.Text = P and "Tempat duelmu" or "Dipilih saat duel dimulai"
		for n, k in kecil do
			local aktif = n == pilih.peta
			tween(k.garis, 0.2, { BackgroundTransparency = aktif and 0 or 1 })
			tween(k.skala, 0.25, { Scale = aktif and 1.05 or 1 }, Enum.EasingStyle.Back)
			tween(k.gelap, 0.2, { BackgroundTransparency = aktif and 1 or 0.55 })
		end
		if P then
			ganti(pilih.peta)
		end
		putaran += 1
		local ku = putaran
		if not P then -- acak: fotonya bergantian
			task.spawn(function()
				local i = math.random(#Config.UrutanPeta)
				while ku == putaran and panelArena.Visible and menu.Enabled do
					i = i % #Config.UrutanPeta + 1
					ganti(Config.UrutanPeta[i])
					task.wait(1.5)
				end
			end)
		end
	end
	for i, n in isi do
		local P = Config.Peta[n]
		local skalaF, garisF = buat("UIScale", {}), kotak({ BackgroundColor3 = C.putih, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, 0, 0, 3), ZIndex = 4 }, { buat("UIGradient", { Transparency = Kilau.TEPI_HALUS }) })
		local b = buat("TextButton", { Name = "Arena" .. n, Text = "", AutoButtonColor = false, BackgroundColor3 = C.arang, ClipsDescendants = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((i - 1) * (FOTO + SELA) + FOTO / 2, TINGGI + 10 + KECIL / 2), Size = UDim2.fromOffset(FOTO, KECIL), Parent = panelArena }, { sudut(2), garisF, skalaF })
		if P then
			buat("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = Gambar.id("Peta_" .. n), ScaleType = Enum.ScaleType.Crop, Parent = b }, { sudut(2) })
		else
			teks({ Text = "?", FontFace = JUDULB, TextSize = 30, TextColor3 = C.kunyit, Position = UDim2.fromOffset(0, -7), Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = b })
			teks({ Text = "Acak", FontFace = ISIB, TextSize = 13, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 18), ZIndex = 3, Parent = b })
		end
		local gelapF = kotak({ BackgroundColor3 = C.malam, BackgroundTransparency = 0.55, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = b }, { sudut(2) })
		kecil[n] = { garis = garisF, skala = skalaF, gelap = gelapF }
		b.MouseEnter:Connect(function()
			if n ~= pilih.peta then
				tween(gelapF, 0.15, { BackgroundTransparency = 0.8 })
				Efek.suara("Sorot")
			end
		end)
		b.MouseLeave:Connect(function()
			if n ~= pilih.peta then
				tween(gelapF, 0.15, { BackgroundTransparency = 0.55 })
			end
		end)
		b.Activated:Connect(function()
			if n ~= pilih.peta then
				pilih.peta = n
				Efek.suara("Klik")
				segar()
			end
		end)
	end
	besar.Activated:Connect(function() -- menekan foto besar = arena berikutnya
		pilih.peta = isi[(table.find(isi, pilih.peta) or 0) % #isi + 1]
		Efek.suara("Klik")
		segar()
	end)
	function Menu._arena(ya)
		panelArena.Visible = ya
		putaran += 1
		if ya then
			segar()
			panelArena.Position = UDim2.new(1, 60, 1, -30)
			tween(panelArena, 0.45, { Position = UDim2.new(1, -34, 1, -30) })
		end
	end
end

------------------------------------------------------------------ panduan tombol (PC saja)
local pojok = A.wadah(menu, 1, 1, 1, 1, 380, 260)
local panduan = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -44, 1, -36), Size = UDim2.fromOffset(300, 246), Visible = UserInputService.KeyboardEnabled, Parent = pojok })
Menu._panduan = panduan
kotak({ BackgroundColor3 = C.malam, Position = UDim2.fromOffset(-60, -16), Size = UDim2.new(1, 104, 1, 32), ZIndex = 0, Parent = panduan }, { buat("UIGradient", { Transparency = NS({ NK(0, 1), NK(0.35, 0.45), NK(1, 0.35) }) }) })
for i, r in { { "Klik kiri", "pukulan ringan" }, { "Klik kanan", "pukulan berat" }, { "F", "parry, tahan untuk block" }, { "Q / Shift", "elak" }, { "E", "jurus" }, { "R", "ultimate" }, { "T", "kunci lawan" }, { "Ctrl", "bebaskan kursor" }, { "P", "pengaturan" } } do
	teks({ Text = r[1], FontFace = ISIB, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(0, (i - 1) * 27), Size = UDim2.fromOffset(96, 24), Parent = panduan })
	teks({ Text = r[2], TextSize = 16, TextColor3 = TERANG, TextXAlignment = KIRI, Position = UDim2.fromOffset(110, (i - 1) * 27), Size = UDim2.fromOffset(200, 24), Parent = panduan })
end

------------------------------------------------------------------ tantangan masuk
local undangan = A.layar("SetanTantangan", 8)
undangan.Enabled = false
local wadah = A.wadah(undangan, 0.5, 0, 0.5, 0, 620, 260)
local surat = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 78), Size = UDim2.fromOffset(560, 164), Parent = wadah })
Panel.kuas(surat, "jendela", Panel.DEBU, { z = -6, lebih = 40 })
local jSurat = teks({ Text = "", FontFace = JUDULB, TextSize = 28, TextXAlignment = TENGAH, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 34), Parent = surat })
local iSurat = teks({ Text = "", TextSize = 18, TextColor3 = TERANG, TextXAlignment = TENGAH, Position = UDim2.fromOffset(16, 48), Size = UDim2.new(1, -32, 0, 24), Parent = surat })
local waktu = kotak({ BackgroundColor3 = C.kunyit, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2), Parent = surat })
local dari, nomor = nil, 0
local function jawab(ya)
	if dari then
		kirim("Jawab", { dari = dari, terima = ya, karakter = pilih.karakter })
	end
	dari = nil
	undangan.Enabled = false
end
tombol(surat, "Terima", 80, 86, 194, true, function()
	jawab(true)
end)
tombol(surat, "Tolak", 286, 86, 194, false, function()
	jawab(false)
end)
function Menu.tantangan(d)
	if not menu.Enabled and not Menu.diLobi then
		return
	end
	nomor += 1
	local n = nomor
	dari = d.dari
	local K = Config.Karakter[d.karakter]
	jSurat.Text = d.nama .. " menantangmu"
	iSurat.Text = "Dia memakai " .. K.Nama .. ". Kamu memakai " .. Config.Karakter[pilih.karakter].Nama .. "."
	undangan.Enabled = true
	Efek.suara("Tantangan")
	surat.Position = UDim2.new(0.5, 0, 0, -120)
	tween(surat, 0.4, { Position = UDim2.new(0.5, 0, 0, 78) }, Enum.EasingStyle.Back)
	waktu.Size = UDim2.new(1, 0, 0, 2)
	tween(waktu, d.lama, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
	task.delay(d.lama, function()
		if nomor == n then
			dari = nil
			undangan.Enabled = false
		end
	end)
end
function Menu.tantanganBatal(d)
	if dari == d.dari then
		dari = nil
		undangan.Enabled = false
	end
end
function Menu.info(d)
	if Menu.diLobi and Menu.saatInfo then
		Menu.saatInfo(d)
	elseif menu.Enabled then
		if not d.tunggu then
			Efek.suara("Ditolak")
		end
		keterangan.Text = d.teks
	end
end

------------------------------------------------------------------ pintu keluar-masuk
local nomorTampil = 0
function Menu.kilauJudul() -- judul terbuka tersapu cahaya, lalu berkilau tiap beberapa detik
	nomorTampil += 1
	local n = nomorTampil
	bukaJudul(false, 0, true)
	bukaJudul(true, 0.9)
	task.spawn(function()
		task.wait(1)
		while n == nomorTampil and menu.Enabled do
			lintasJudul(1.1)
			task.wait(6)
		end
	end)
end
function Menu.tampil(nyala, halamanAwal)
	menu.Enabled = nyala
	bara.nyala = nyala
	nomorTampil += 1
	undangan.Enabled = false
	dari = nil
	if nyala then
		Menu.diLobi = false
		buka(halamanAwal or "Lawan")
		Menu.kilauJudul()
	end
	aturKolom()
end
function Menu.aturKarakter(n) -- pilihan dari kunjungan sebelumnya, atau yang baru dibeli
	if table.find(Config.Urutan, n) and n ~= pilih.karakter then
		pilih.karakter = n
		if menu.Enabled then
			saatGanti()
		end
	end
end
function Menu.pasang(gantiFn, kirimFn)
	saatGanti, kirim = gantiFn, kirimFn
end
aturKolom()

return Menu
