--!nonstrict
--[[
	LOBI (client) — tampilan selama berada di lobi: tombol bawah, koin, layar mencari lawan, "Lawan ditemukan",
	papan nama di atas kepala, altar arwah, dan gerbang. Papan juara ada di Podium.luau. Keputusannya tetap di server.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Kilau = require(script.Parent.Kilau)
local Efek = require(script.Parent.Efek)
local Peta = require(script.Parent.Peta)
local Wujud = require(script.Parent.Wujud)
local Gambar = require(script.Parent.Gambar)
local Toko = require(script.Parent.Toko)
local Profil = require(script.Parent.Profil)
local Podium = require(script.Parent.Podium)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local Lemari = require(script.Parent.Lemari)
local Legenda = require(script.Parent.Legenda)
local Penunggu = require(Shared.ConfigPenunggu)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween, sudut = A.buat, A.kotak, A.teks, A.garis, A.tween, A.sudut
local V2, NS, NK = Vector2.new, NumberSequence.new, NumberSequenceKeypoint.new
local KIRI, KANAN = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local EMAS = C.putih
local saya = Players.LocalPlayer
local lokasi = Peta.semua.Lobi.model
local status = ReplicatedStorage:WaitForChild("StatusLobi", 30)
local Lobi = { aktif = false, hp = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled }
local aksi = {} -- { kirim, main, lemari, toko, profil, setelan, bukaMenu, pilihan, sibuk }

------------------------------------------------------------------ tombol bawah & koin
local hud = A.layar("SetanLobi", 4)
hud.Enabled = false
local bawah = A.wadah(hud, 0.5, 1, 0.5, 1, 900, 118)
local gerak = kotak({ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = bawah })
-- HP: hanya MAIN CEPAT di bawah tengah (lebih besar, di antara stik dan tombol lompat); tombol lain berderet di tepi kanan
-- di bawah tombol Pengaturan, seukuran jari, jadi tidak menutupi pandangan dan tidak terpencet jempol yang sedang berjalan
local HP = Lobi.hp
local samping, skalaBawah, skalaSamping
if HP then
	skalaBawah = table.remove(A.semuaSkala)
	skalaSamping = buat("UIScale", {})
	samping = kotak({ Name = "TombolSamping", BackgroundTransparency = 1, AnchorPoint = V2(1, 0), Position = UDim2.new(1, -14, 0, 58), Size = UDim2.fromOffset(92, 240), Parent = hud }, { skalaSamping })
end
-- tombol dok: ikon 3D yang menonjol di atas papan namanya. PC: berderet di kiri kanan PLAY. HP: berderet di tepi kanan
local ikonDok = {}
local function dok(nama, tulisan, gambarnya, x, warna, fn)
	local px = HP and 58 or 92
	local skala = buat("UIScale", {})
	local b = buat("TextButton", { Name = nama, Text = "", BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = V2(0.5, 1), Position = UDim2.fromOffset(x, 104), Size = UDim2.fromOffset(116, 112), Parent = gerak }, { skala })
	local papan = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, 0, 0, HP and 48 or 58), Parent = b })
	local alasDok = Panel.kuas(papan, "tombol", C.malam, { z = 1, lebih = 20, tembus = 0.2 })
	local label = teks({ Text = tulisan, FontFace = ISIB, TextSize = HP and 14 or 18, AnchorPoint = V2(0, 1), Position = UDim2.new(0, 0, 1, HP and -2 or -4), Size = UDim2.new(1, 0, 0, HP and 18 or 24), ZIndex = 3, Parent = b }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.2 }) })
	local ikon = buat("ImageLabel", { Name = "Ikon", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, HP and -16 or -24), Size = UDim2.fromOffset(px, px), ZIndex = 2, Parent = b })
	Potret.ikon(ikon, gambarnya)
	ikonDok[nama] = ikon
	if HP then
		local urut = #samping:GetChildren() - 1
		b.Position, b.Size = UDim2.fromOffset(46, 72 + urut * 78), UDim2.fromOffset(92, 72)
		b.Parent = samping
	end
	local diam = ikon.Position
	local nomorSorot = 0
	local sorot2
	local function sorot(ya, sendiri)
		if not sendiri then
			b:SetAttribute("Disorot", ya)
		end
		tween(skala, 0.16, { Scale = ya and 1.06 or 1 }, Enum.EasingStyle.Back)
		tween(alasDok, 0.16, { ImageColor3 = ya and Color3.fromRGB(110, 110, 113) or C.malam })
		tween(ikon, 0.25, { Rotation = ya and -9 or 0, Position = diam + UDim2.fromOffset(0, ya and -7 or 0) }, Enum.EasingStyle.Back)
		if Potret.BINGKAI[gambarnya] then -- pintu lemari dan tutup peti sedikit terbuka; alis topeng naik
			nomorSorot += 1
			local n, maks = nomorSorot, gambarnya == "profil" and 3 or 1
			task.spawn(function()
				for i = ya and 1 or maks - 1, ya and maks or 0, ya and 1 or -1 do
					if n ~= nomorSorot then
						return
					end
					Potret.ikon(ikon, gambarnya, i)
					task.wait(0.045)
				end
			end)
		end
	end
	function sorot2(ya)
		sorot(ya, true)
	end
	if gambarnya == "profil" then -- sesekali melirik sendiri: alisnya naik sebentar
		task.spawn(function()
			while b.Parent do
				task.wait(5 + math.random() * 6)
				if hud.Enabled and not b:GetAttribute("Disorot") and not Panel.ringan() then
					sorot2(true)
					task.wait(0.7)
					sorot2(false)
				end
			end
		end)
	end
	b.MouseEnter:Connect(function()
		if UserInputService.MouseEnabled then
			sorot(true)
			Efek.suara("Sorot")
		end
	end)
	b.MouseLeave:Connect(function()
		sorot(false)
	end)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			tween(skala, 0.07, { Scale = 0.92 })
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			tween(skala, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end)
	b.Activated:Connect(function()
		if aksi.sibuk() then
			return
		end
		Efek.suara("Klik")
		Panel.terbang(gambarnya, ikon, warna, fn)
	end)
	return b
end
local mencari = nil -- { sejak, peta }
local titikBaru, balon
local cepat = Panel.tombol(gerak, { nama = "Play", teks = "PLAY", gaya = "utama", huruf = 34, sudut = 12, fn = function()
	if mencari and not mencari.peta then
		aksi.kirim("Batal", {})
		Lobi.berhentiCari()
	elseif not aksi.sibuk() then
		aksi.main()
	end
end })
cepat.taruh(338, 22, 224, 78)
Panel.tombolCat(cepat)
dok("Wardrobe", "WARDROBE", "lemari", 64, C.putih, function()
	balon.Visible = false
	aksi.lemari()
end)
dok("Shop", "SHOP", "peti", 200, C.putih, function()
	aksi.toko()
end)
local bProfil = dok("Profile", "PROFILE", "profil", 700, C.putih, function()
	titikBaru.Visible = false
	aksi.profil(Profil.bukuSiap and "Penunggu" or nil)
end)
if not HP then
	dok("Settings", "SETTINGS", "atur", 836, C.putih, function()
		aksi.setelan()
	end)
end
-- hadiah login dan misi harian: kiri atas, di bawah tombol Roblox (seberang deretan tombol kanan di HP)
local titikHadiah, titikMisi
do
	local b = dok("Hadiah", "HADIAH", "hadiah", 0, C.putih, function()
		aksi.hadiah()
	end)
	local wadahKiri = A.wadah(hud, 0, 0, 0, 0, 130, 130)
	wadahKiri.Name = "TombolKiri"
	wadahKiri.Position = UDim2.fromOffset(HP and 12 or 16, HP and 62 or 70)
	if HP then
		local s = table.remove(A.semuaSkala)
		local function ikut()
			s.Scale = skalaSamping.Scale
		end
		skalaSamping:GetPropertyChangedSignal("Scale"):Connect(ikut)
		ikut()
	end
	local m = dok("Misi", "MISI", "misi", 0, C.putih, function()
		aksi.misi()
	end)
	local function taruh(o, y)
		o.Parent = wadahKiri
		o.AnchorPoint, o.Position = V2(0, 0), UDim2.fromOffset(0, y)
		return kotak({ Name = "Baru", BackgroundColor3 = C.putih, Visible = false, AnchorPoint = V2(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(14, 14), ZIndex = 4, Parent = o }, { sudut(7) })
	end
	titikHadiah, titikMisi = taruh(b, 0), taruh(m, HP and 76 or 120)
end
function Lobi.tandaHadiah(ya)
	titikHadiah.Visible = ya
end
function Lobi.tandaMisi(ya)
	titikMisi.Visible = ya
end
local bukuSiap = false -- hadiah Penunggu Arena di Profile bisa diambil
function Lobi.tandaProfil(ya)
	bukuSiap = ya
	titikBaru.Visible = ya or Profil.adaBaru == true
end
titikBaru = kotak({ Name = "Baru", BackgroundColor3 = C.putih, Visible = false, AnchorPoint = V2(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(14, 14), ZIndex = 4, Parent = bProfil }, { sudut(7) })
-- balon petunjuk: pemain baru sering tidak tahu skin bisa diganti. Hilang begitu Wardrobe pernah dibuka
balon = kotak({ Name = "PetunjukSkin", BackgroundColor3 = C.tulang, Visible = false, AnchorPoint = HP and V2(1, 0.5) or V2(0.5, 1), Position = HP and UDim2.new(0, -8, 0, 40) or UDim2.fromOffset(64, -22), Size = UDim2.fromOffset(188, 34), ZIndex = 6, Parent = HP and samping or gerak }, { sudut(3) })
teks({ Text = "Ganti karakter & skin di sini", FontFace = ISIB, TextSize = 14, TextColor3 = C.malam, ZIndex = 7, Size = UDim2.fromScale(1, 1), Parent = balon })
kotak({ BackgroundColor3 = C.tulang, Rotation = 45, AnchorPoint = V2(0.5, 0.5), Position = HP and UDim2.new(1, 0, 0.5, 0) or UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(12, 12), ZIndex = 6, Parent = balon })
local petunjuk = teks({ Text = "", TextSize = 16, TextColor3 = C.tulang, Position = UDim2.fromOffset(0, -6), Size = UDim2.new(1, 0, 0, 22), Parent = gerak }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.35 }) })

local atas = A.wadah(hud, 0.5, 0, 0.5, 0, 620, 210)
if HP then
	local skalaAtas = table.remove(A.semuaSkala)
	local function aturHP()
		local cam = workspace.CurrentCamera
		local v = cam and cam.ViewportSize or V2(896, 414)
		skalaBawah.Scale = math.clamp(math.min(v.Y / 440, v.X / 860), 0.75, 1.2)
		skalaSamping.Scale = math.clamp(v.Y / 414, 0.75, 1.25)
		skalaAtas.Scale = math.clamp(math.min(v.Y / 510, (v.X / 2 - 212) / 165), 0.55, 1.1) -- tidak menyentuh tombol Roblox di kiri atas
	end
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(aturHP)
	end
	aturHP()
end
local pil = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(330, 40), Parent = atas })
Panel.kuas(pil, "tombol", C.malam, { z = 0, lebih = 26, tembus = 0.2 })
local tKoin = teks({ Text = "0 koin", FontFace = ISIB, TextSize = 19, TextColor3 = EMAS, Size = UDim2.fromScale(0.5, 1), Parent = pil })
local tMenang = teks({ Text = "0 menang", FontFace = ISIB, TextSize = 19, Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1), Parent = pil })
kotak({ BackgroundColor3 = C.kunyit, BackgroundTransparency = 0.5, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1, 22), Parent = pil })
local function segarKoin()
	tKoin.Text = Toko.ribuan(saya:GetAttribute("Koin") or 0) .. " koin"
	tMenang.Text = (saya:GetAttribute("Menang") or 0) .. " menang"
end
saya:GetAttributeChangedSignal("Koin"):Connect(segarKoin)
saya:GetAttributeChangedSignal("Menang"):Connect(segarKoin)
segarKoin()

------------------------------------------------------------------ layar mencari lawan
local panel = kotak({ Name = "MencariLawan", BackgroundColor3 = C.malam, BackgroundTransparency = 0.12, Visible = false, AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(560, 96), Parent = atas })
panel.BackgroundTransparency = 1
Panel.kuas(panel, "jendela", nil, { z = -2, lebih = 10 })
local sapuan = kotak({ BackgroundColor3 = C.kunyit, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(1, -60, 0, 2), Parent = panel }) -- cahaya yang terus berjalan: tanda masih mencari
local gSapuan = buat("UIGradient", { Transparency = NS({ NK(0, 1), NK(0.4, 1), NK(0.5, 0), NK(0.6, 1), NK(1, 1) }), Parent = sapuan })
local cincin = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(50, 48), Size = UDim2.fromOffset(50, 50), Parent = panel }, { sudut(25) })
local gCincin = buat("UIGradient", { Transparency = NS({ NK(0, 0), NK(0.45, 0.25), NK(0.75, 1), NK(1, 1) }) })
do
	local g = garis(C.putih, 2.5, 0)
	gCincin.Parent = g
	g.Parent = cincin
end
local tCari = teks({ Text = "", FontFace = JUDULB, TextSize = 26, TextXAlignment = KIRI, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(94, 14), Size = UDim2.fromOffset(300, 32), Parent = panel })
local tKet = teks({ Text = "", TextSize = 16, TextColor3 = C.tulang:Lerp(C.abu, 0.35), TextXAlignment = KIRI, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(94, 47), Size = UDim2.fromOffset(300, 40), Parent = panel })
local tWaktu = teks({ Text = "0:00", FontFace = ISIB, TextSize = 28, TextColor3 = EMAS, TextXAlignment = KANAN, Position = UDim2.fromOffset(384, 8), Size = UDim2.fromOffset(156, 34), Parent = panel })
local bBatal = Panel.tombol(panel, { nama = "BatalCari", teks = "Batal", huruf = 17, bunyi = "Kembali", fn = function()
	aksi.kirim("Batal", {})
	Lobi.berhentiCari()
end })
bBatal.taruh(438, 46, 100, 38)
local bBot = Panel.tombol(atas, { nama = "BotDulu", teks = "Belum ada lawan. Panggil Penunggu Arena", gaya = "utama", huruf = 17, fn = function()
	local p = mencari and mencari.peta
	aksi.kirim("Batal", {})
	Lobi.berhentiCari()
	aksi.kirim("Penunggu", { karakter = aksi.pilihan.karakter, peta = p })
end })
bBot.b.AnchorPoint, bBot.b.Position, bBot.b.Size = V2(0.5, 0.5), UDim2.new(0.5, 0, 0, 187), UDim2.fromOffset(350, 42)
bBot.b.Visible = false
function Lobi.mulaiCari(peta, sabar) -- peta kosong = "Main cepat" (arena acak)
	local P = peta and Config.Peta[peta]
	local w = P and A.netral(P.Aura) or C.kunyit
	mencari = { sejak = os.clock(), peta = peta, sabar = sabar }
	panel.Visible, bBot.b.Visible = true, false
	bBatal.b.Visible = peta == nil
	tCari.Text = P and P.Nama or "MENCARI LAWAN"
	sapuan.BackgroundColor3 = w
	panel.Position = UDim2.new(0.5, 0, 0, -120)
	tween(panel, 0.4, { Position = UDim2.new(0.5, 0, 0, 62) }, Enum.EasingStyle.Back)
	cepat.atur(peta and "PLAY" or "BATAL CARI", peta and "utama" or "biasa")
	cepat.label.TextSize = peta and 34 or 24
end
function Lobi.sedangMencari()
	return mencari ~= nil
end
function Lobi.berhentiCari()
	mencari = nil
	panel.Visible, bBot.b.Visible = false, false
	cepat.atur("PLAY", "utama")
	cepat.label.TextSize = 34
end
function Lobi.pijakan(d) -- server: kamu berdiri di / turun dari pijakan arena
	if d.peta then
		Efek.suara("CariLawan")
		Lobi.mulaiCari(d.peta)
	elseif mencari and mencari.peta then
		Lobi.berhentiCari()
	end
end

------------------------------------------------------------------ lawan ditemukan
local ketemu = A.layar("SetanKetemu", 9)
ketemu.Enabled = false
local gelap = kotak({ BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Position = UDim2.fromOffset(-100, -100), Size = UDim2.new(1, 200, 1, 200), Parent = ketemu })
local wk = A.wadah(ketemu, 0.5, 0.5, 0.5, 0.46, 1100, 380)
local pita = kotak({ BackgroundColor3 = C.malam, BackgroundTransparency = 0, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(3, 0, 0, 236), Parent = wk }, { buat("UIGradient", { Rotation = 90, Transparency = NS({ NK(0, 1), NK(0.28, 0.1), NK(0.72, 0.1), NK(1, 1) }) }) })
local tKetemu = teks({ Text = "LAWAN DITEMUKAN", FontFace = JUDULB, TextSize = 46, Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 56), Parent = wk }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.3 }) })
local tArena = teks({ Text = "", FontFace = ISIB, TextSize = 22, Position = UDim2.new(0, 0, 1, -58), Size = UDim2.new(1, 0, 0, 30), Parent = wk })
local tHitung = teks({ Text = "", FontFace = JUDULB, TextSize = 78, TextColor3 = EMAS, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(120, 100), Parent = wk })
local sisi = {}
for i, kiri in { true, false } do
	local g = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(kiri and 1 or 0, 0.5), Position = UDim2.new(0.5, kiri and -80 or 80, 0.5, 0), Size = UDim2.fromOffset(440, 170), Parent = wk })
	local foto = buat("ImageLabel", { BackgroundColor3 = C.arang, BorderSizePixel = 0, AnchorPoint = V2(kiri and 1 or 0, 0.5), Position = UDim2.fromScale(kiri and 1 or 0, 0.5), Size = UDim2.fromOffset(140, 140), Parent = g }, { sudut(2) })
	local x, rata = kiri and 0 or 160, kiri and KANAN or KIRI
	sisi[i] = {
		g = g, foto = foto, kiri = kiri,
		nama = teks({ Text = "", FontFace = ISIB, TextSize = 28, TextXAlignment = rata, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(x, 30), Size = UDim2.fromOffset(280, 34), Parent = g }),
		arwah = teks({ Text = "", FontFace = JUDULB, TextSize = 34, TextXAlignment = rata, Position = UDim2.fromOffset(x, 64), Size = UDim2.fromOffset(280, 40), Parent = g }),
		menang = teks({ Text = "", TextSize = 18, TextColor3 = C.abu, TextXAlignment = rata, Position = UDim2.fromOffset(x, 106), Size = UDim2.fromOffset(280, 24), Parent = g }),
	}
end
local nomorKetemu = 0
function Lobi.ketemu(d)
	nomorKetemu += 1
	local n = nomorKetemu
	Lobi.berhentiCari()
	local P = Config.Peta[d.peta]
	local function isi(s, id, nama, karakter, menang)
		local K = Config.Karakter[karakter]
		if id then
			s.foto.Image, s.foto.ImageRectOffset, s.foto.ImageRectSize = `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150`, V2(0, 0), V2(0, 0)
		else -- Penunggu Arena memakai gambar karakternya, bukan foto pemain
			Potret.pasang(s.foto, karakter, 1, 1)
		end
		s.nama.Text, s.arwah.Text, s.arwah.TextColor3, s.menang.Text = nama, K.Nama, A.netral(K.Aura):Lerp(C.putih, 0.25), type(menang) == "number" and menang .. " menang" or menang
		s.g.Position = UDim2.new(0.5, s.kiri and -900 or 900, 0.5, 0)
		tween(s.g, 0.5, { Position = UDim2.new(0.5, s.kiri and -80 or 80, 0.5, 0) })
	end
	tKetemu.Text = d.trial and Penunggu.Trial.Teks or d.penunggu and "PENUNGGU ARENA DATANG" or "LAWAN DITEMUKAN"
	isi(sisi[1], saya.UserId, saya.DisplayName, d.trial or Config.rupa(saya:GetAttribute("Karakter") or aksi.pilihan.karakter, saya:GetAttribute("Skin")), saya:GetAttribute("Menang") or 0)
	isi(sisi[2], d.id, d.nama, d.karakter, d.penunggu and Penunggu.Label or d.menang)
	tArena.Text = "Arena: " .. P.Nama
	tArena.TextColor3 = A.netral(P.Aura):Lerp(C.putih, 0.3)
	ketemu.Enabled = true
	pita.Size = UDim2.new(3, 0, 0, 0)
	tween(pita, 0.35, { Size = UDim2.new(3, 0, 0, 236) })
	gelap.BackgroundTransparency = 1
	tween(gelap, 0.3, { BackgroundTransparency = 0.35 })
	Efek.suara("LawanDitemukan")
	Kilau.kilat(A.netral(P.Aura), 0.35, 0.5)
	task.spawn(function()
		for k = math.floor(d.lama), 1, -1 do
			if n ~= nomorKetemu then
				return
			end
			tHitung.Text = tostring(k)
			Efek.suara("HitungMundur")
			task.wait(1)
		end
	end)
end
function Lobi.tutupKetemu()
	nomorKetemu += 1
	ketemu.Enabled = false
end

------------------------------------------------------------------ pesan singkat
local pesan = teks({ Text = "", FontFace = ISIB, TextSize = 20, TextTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 0, -16), Size = UDim2.fromOffset(800, 28), Parent = gerak }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 1 }) })
local nomorPesan = 0
function Lobi.info(d)
	nomorPesan += 1
	local n = nomorPesan
	if not d.tunggu then
		Efek.suara("Ditolak")
	end
	pesan.Text = d.teks
	pesan.TextTransparency, pesan.UIStroke.Transparency = 0, 0.2
	task.delay(d.tunggu or 3, function()
		if n == nomorPesan then
			tween(pesan, 0.4, { TextTransparency = 1 })
			tween(pesan.UIStroke, 0.4, { Transparency = 1 }) -- garis luar tidak ikut hilang bersama tulisannya
		end
	end)
end

------------------------------------------------------------------ gelar baru: kartu singkat di atas layar begitu kembali ke lobi
local baru = kotak({ Name = "GelarBaru", BackgroundTransparency = 1, Visible = false, AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(470, 100), Parent = atas })
Panel.kuas(baru, "jendela", nil, { z = 0, lebih = 16 })
teks({ Text = "GELAR BARU TERBUKA", FontFace = ISIB, TextSize = 17, TextColor3 = EMAS, Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 22), Parent = baru })
local tBaru = teks({ Text = "", FontFace = JUDULB, TextSize = 32, Position = UDim2.fromOffset(0, 29), Size = UDim2.new(1, 0, 0, 38), Parent = baru })
local tBaruKet = teks({ Text = "", TextSize = 17, Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 0, 24), Parent = baru })
local lintasBaru = Kilau.lintas(baru, C.putih, 0.4)
local menangDilihat -- jumlah menang yang tingkatnya sudah dikabarkan
local function kabarGelar()
	if not saya:GetAttribute("DataSiap") then
		return
	end
	local kini, t = saya:GetAttribute("Menang") or 0, nil
	for _, q in Config.Tingkat do
		if menangDilihat and menangDilihat < q.Menang and kini >= q.Menang then
			t = q
		end
	end
	if not Lobi.aktif and t then
		return -- masih di duel atau menu: dikabarkan nanti
	end
	menangDilihat = kini
	if not t then
		return
	end
	Profil.adaBaru = true
	titikBaru.Visible = true
	tBaru.Text, tBaru.TextColor3 = (t.Gelar or t.Aura).Nama, A.netral((t.Gelar or t.Aura).Warna)
	tBaruKet.Text = (t.Gelar and t.Aura and "Dengan aura " .. t.Aura.Nama .. ". " or "") .. "Ganti di Profil."
	baru.Visible = true
	baru.Position = UDim2.new(0.5, 0, 0, -130)
	tween(baru, 0.5, { Position = UDim2.new(0.5, 0, 0, 62) }, Enum.EasingStyle.Back)
	lintasBaru(0.9)
	Efek.suara("KoinSelesai")
	Kilau.kilat(EMAS, 0.25, 0.5)
	task.delay(5.5, function()
		tween(baru, 0.4, { Position = UDim2.new(0.5, 0, 0, -130) })
		task.wait(0.4)
		baru.Visible = false
	end)
end
saya:GetAttributeChangedSignal("Menang"):Connect(kabarGelar)
saya:GetAttributeChangedSignal("DataSiap"):Connect(kabarGelar)

------------------------------------------------------------------ berhenti menonton
local tonton = A.layar("SetanTonton", 9)
tonton.Enabled = false
local wt = A.wadah(tonton, 0.5, 1, 0.5, 1, 620, 132)
local bTonton = Panel.tombol(wt, { nama = "BerhentiNonton", teks = "Berhenti menonton", huruf = 18, bunyi = "Kembali", fn = function()
	aksi.kirim("Keluar", {})
end })
bTonton.taruh(205, 86, 210, 42)
local saatPandangan = function(_) end
local sudutPandang = {} -- dua papan nama: yang sedang diikuti menyala
kotak({ Name = "Pandangan", BackgroundTransparency = 1, Size = UDim2.fromOffset(620, 80), Parent = wt })
for i = 1, 2 do
	local H = Panel.tombol(wt.Pandangan, { nama = "Pandangan" .. i, teks = "", huruf = 18, fn = function()
		saatPandangan(i)
	end })
	H.taruh(i == 1 and 62 or 316, 26, 242, 50)
	local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0, 30, 1, -3), Size = UDim2.fromOffset(50, 56), ZIndex = 3, Parent = H.b.Muka })
	H.label.Position, H.label.Size, H.label.TextTruncate = UDim2.fromOffset(56, 0), UDim2.new(1, -66, 1, 0), Enum.TextTruncate.AtEnd
	sudutPandang[i] = { H = H, g = g }
	local panah = Panel.tombol(wt.Pandangan, { nama = i == 1 and "PandanganKiri" or "PandanganKanan", teks = i == 1 and "<" or ">", huruf = 28, fn = function()
		saatPandangan(nil)
	end })
	panah.taruh(i == 1 and 4 or 566, 26, 50, 50)
end
teks({ Text = HP and "Usap layar untuk ganti sudut pandang" or "Sudut pandang  ·  A / D untuk ganti", TextSize = 16, Size = UDim2.fromOffset(620, 22), Parent = wt.Pandangan }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.2 }) })
local namaTonton
function Lobi.pandangan(saya)
	for i, s in sudutPandang do
		s.H.atur(namaTonton[i], i == saya and "utama" or "biasa")
	end
end
function Lobi.saatPandangan(fn)
	saatPandangan = fn
end
function Lobi.tonton(d) -- d = { nama, karakter, saya } atau nil
	tonton.Enabled = d ~= nil
	if d then
		namaTonton = d.nama
		for i, s in sudutPandang do
			Potret.pasang(s.g, d.karakter[i], 0.9, 1)
		end
		Lobi.pandangan(d.saya)
	end
end

------------------------------------------------------------------ papan nama & aura tiap avatar
local AURA = Config.Hiasan
local function partikel(id, warna)
	local e = Instance.new("ParticleEmitter")
	e.Name = "AuraLobi"
	local asap = id == "a_kabut" or id == "a_gaib"
	e.Texture = asap and "rbxasset://textures/particles/smoke_main.dds" or "rbxasset://textures/particles/sparkles_main.dds"
	e.Rate = asap and 14 or 18
	e.Lifetime = NumberRange.new(0.9, asap and 1.8 or 1.6)
	e.Speed = NumberRange.new(id == "a_kabut" and 0.4 or 1.4, id == "a_kabut" and 1 or 3)
	e.SpreadAngle = V2(asap and 40 or 60, 60)
	e.EmissionDirection = Enum.NormalId.Top
	e.Size = asap and NS({ NK(0, 0.9), NK(1, 2.3) }) or NS({ NK(0, 0.2), NK(1, 0) })
	e.Transparency = NS({ NK(0, 1), NK(0.25, asap and 0.72 or 0.1), NK(1, 1) })
	e.Color = ColorSequence.new(warna, warna:Lerp(id == "a_bara" and Color3.fromRGB(255, 40, 20) or Color3.new(1, 1, 1), 0.35))
	e.LightEmission = id == "a_kabut" and 0.1 or 0.9
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-40, 40)
	e.LockedToPart = false
	return e
end
local function hias(p, badan)
	if badan:GetAttribute("Karakter") then
		return -- badan petarung
	end
	local kepala, akar = badan:WaitForChild("Head", 10), badan:WaitForChild("HumanoidRootPart", 10)
	if not kepala or not akar then
		return
	end
	local g = buat("BillboardGui", { Name = "PapanNama", Adornee = kepala, Size = UDim2.fromScale(8, 2.5), StudsOffsetWorldSpace = Vector3.new(0, 2.7, 0), MaxDistance = 80, LightInfluence = 0, AlwaysOnTop = false, Parent = badan })
	local gelar = buat("TextLabel", { BackgroundTransparency = 1, FontFace = JUDULB, TextScaled = true, Text = "", Size = UDim2.fromScale(1, 0.3), Parent = g }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.3 }) })
	buat("TextLabel", { BackgroundTransparency = 1, FontFace = ISIB, TextScaled = true, Text = p.DisplayName, TextColor3 = p == saya and EMAS or C.putih, Position = UDim2.fromScale(0, 0.3), Size = UDim2.fromScale(1, 0.38), Parent = g }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.2 }) })
	local info = buat("TextLabel", { BackgroundTransparency = 1, FontFace = ISIB, TextScaled = true, Text = "", Position = UDim2.fromScale(0, 0.7), Size = UDim2.fromScale(1, 0.26), Parent = g }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.3 }) })
	local tanda
	if p ~= saya then
		tanda = buat("ProximityPrompt", { Name = "Tantang", ActionText = "Tantang duel", ObjectText = p.DisplayName, KeyboardKeyCode = Enum.KeyCode.E, HoldDuration = 0.25, MaxActivationDistance = 9, RequiresLineOfSight = false, Parent = akar })
		tanda.Triggered:Connect(function()
			aksi.kirim("Tantang", { target = p.UserId, karakter = aksi.pilihan.karakter })
		end)
	end
	local aura
	local function segar()
		local K = Config.Karakter[Config.rupa(p:GetAttribute("Karakter") or "", p:GetAttribute("Skin"))] or Config.Karakter[Config.Urutan[1]]
		info.Text = K.Nama .. "  ·  " .. (p:GetAttribute("Menang") or 0) .. " menang"
		info.TextColor3 = A.netral(K.Aura):Lerp(C.putih, 0.35)
		local b = AURA[p:GetAttribute("Gelar") or ""]
		gelar.Text = b and b.Nama or ""
		gelar.TextColor3 = b and A.netral(b.Warna) or C.putih
		local a = AURA[p:GetAttribute("Aura") or ""]
		if aura and (not a or aura:GetAttribute("Id") ~= a.Id) then
			aura:Destroy()
			aura = nil
		end
		if a and not aura then
			aura = partikel(a.Id, a.Warna)
			aura:SetAttribute("Id", a.Id)
			aura.Parent = akar
		end
		if tanda then
			tanda.Enabled = p:GetAttribute("Duel") ~= true and not Lobi.avatarHilang
		end
	end
	local sambungan = {}
	for _, n in { "Karakter", "Skin", "Menang", "Gelar", "Aura", "Duel" } do
		table.insert(sambungan, p:GetAttributeChangedSignal(n):Connect(segar))
	end
	badan.Destroying:Once(function()
		for _, c in sambungan do
			c:Disconnect()
		end
	end)
	segar()
end
local function pantau(p)
	p.CharacterAdded:Connect(function(b)
		hias(p, b)
	end)
	if p.Character then
		task.spawn(hias, p, p.Character)
	end
end
Players.PlayerAdded:Connect(pantau)
for _, p in Players:GetPlayers() do
	task.spawn(pantau, p)
end

-- lobi dan arena berada di titik yang sama, jadi selama tidak di lobi semua avatar disembunyikan dari layar ini
local tersembunyi = false
local function aturAvatar()
	for _, p in Players:GetPlayers() do
		local b = p.Character
		if b and not b:GetAttribute("Karakter") then
			for _, d in b:GetDescendants() do
				if d:IsA("BasePart") or d:IsA("Decal") then
					pcall(function()
						d.LocalTransparencyModifier = tersembunyi and 1 or 0
					end)
				elseif d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Highlight") then
					if tersembunyi and d.Enabled then
						d:SetAttribute("Nyala", true)
						d.Enabled = false
					elseif not tersembunyi and d:GetAttribute("Nyala") then
						d:SetAttribute("Nyala", nil)
						d.Enabled = true
					end
				elseif d.Name == "Tantang" and d:IsA("ProximityPrompt") then
					d.Enabled = not tersembunyi and p:GetAttribute("Duel") ~= true
				end
			end
		end
	end
end
task.spawn(function()
	while true do
		task.wait(0.4) -- pemain baru dan aksesori yang terlambat dimuat ikut disembunyikan
		if tersembunyi then
			aturAvatar()
		end
	end
end)
function Lobi.sembunyikanAvatar(ya)
	tersembunyi, Lobi.avatarHilang = ya, ya
	local b = saya.Character -- avatar sendiri diam di tempat selama pemiliknya tidak di lobi
	local a = b and not b:GetAttribute("Karakter") and b:FindFirstChild("HumanoidRootPart")
	if a then
		a.Anchored = ya
	end
	aturAvatar()
end

------------------------------------------------------------------ altar: arwah pilihanmu berdiri di tengah lobi
local altar, letakAltar
if lokasi then
	local atasAltar = lokasi:FindFirstChild("AltarAtas", true)
	letakAltar = Instance.new("Part")
	letakAltar.Name = "TiangAltar"
	letakAltar.Anchored, letakAltar.CanCollide, letakAltar.CanQuery, letakAltar.CanTouch, letakAltar.Transparency = true, false, false, false, 1
	letakAltar.Size = Vector3.new(1, 1, 1)
	local dasar = atasAltar and atasAltar.Position + Vector3.new(0, 0.05, 0) or Peta.semua.Lobi.pusat
	letakAltar.CFrame = CFrame.new(dasar + Vector3.new(0, Config.Badan.UkuranRoot.Y / 2 + Config.Badan.TinggiPinggul, 0)) * CFrame.Angles(0, math.pi, 0)
	letakAltar.Parent = lokasi
	local terang = letakAltar:Clone() -- cahaya depan supaya wajahnya terbaca
	terang.Name = "TerangAltar"
	terang.CFrame = CFrame.new(dasar + Vector3.new(-1.5, 4, 7))
	buat("PointLight", { Color = Color3.fromRGB(255, 236, 214), Range = 14, Brightness = 1.7, Shadows = false, Parent = terang })
	terang.Parent = lokasi
	local t = buat("ProximityPrompt", { Name = "GantiArwah", ActionText = "Buka Wardrobe", ObjectText = "Altar Arwah", HoldDuration = 0, MaxActivationDistance = 15, RequiresLineOfSight = false, Parent = letakAltar })
	t.Triggered:Connect(function()
		aksi.lemari()
	end)
	local g = buat("BillboardGui", { Name = "NamaAltar", Adornee = letakAltar, Size = UDim2.fromScale(9, 1.7), StudsOffsetWorldSpace = Vector3.new(0, 5.4, 0), MaxDistance = 34, LightInfluence = 0, Parent = letakAltar })
	buat("TextLabel", { Name = "Nama", BackgroundTransparency = 1, FontFace = JUDULB, TextScaled = true, TextColor3 = C.tulang, Size = UDim2.fromScale(1, 1), Text = "", Parent = g }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.3 }) })
end
local function pasangAltar()
	local nama = Config.rupa(aksi.pilihan.karakter, saya:GetAttribute("Skin"))
	if not letakAltar or (altar and altar.nama == nama) then
		return
	end
	if altar then
		altar.wujud:hancur()
		altar = nil
	end
	local w = Wujud.baru(nama, letakAltar)
	altar = { nama = nama, wujud = w }
	local l = letakAltar.NamaAltar.Nama
	l.Text, l.TextColor3 = Config.Karakter[nama].Nama, A.netral(Config.Karakter[nama].Aura):Lerp(C.putih, 0.4)
end
for _, n in { "Skin", "Karakter" } do -- baru membeli atau mengganti di Toko lobi
	saya:GetAttributeChangedSignal(n):Connect(function()
		if Lobi.aktif then
			task.defer(pasangAltar)
		end
	end)
end
local function lepasAltar()
	if altar then
		altar.wujud:hancur()
		altar = nil
	end
end

------------------------------------------------------------------ panggung Paket Legenda
local panggung = Legenda.pasang(lokasi, HP, function()
	aksi.lemari()
end, function()
	return aksi.sibuk()
end)

------------------------------------------------------------------ lingkaran cahaya yang naik dari bawah saat pijakan diinjak
local lingkarHidup = {}
local function lingkarInjak(pijakan, warna)
	if not pijakan then
		return function() end
	end
	local pusat = Vector3.new(pijakan.Position.X, pijakan.Position.Y + pijakan.Size.X / 2, pijakan.Position.Z)
	local lebar = pijakan.Size.Y -- silinder rebah: sumbu X tegak
	local o
	local function bangun()
		o = { t = 0, u = 0, tuju = 0, lapis = {}, warna = warna, pusat = pusat, lebar = lebar }
		local id = Gambar.id("Pijakan")
		for i = 1, 4 do -- lapis 1 menetap di lantai, 2-4 naik bergantian lalu memudar
			local p = Instance.new("Part")
			p.Name = "LingkarInjak"
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
			p.Size = Vector3.new(lebar, 0.05, lebar)
			local gambar = {}
			for _, sisiG in { Enum.NormalId.Top, Enum.NormalId.Bottom } do
				local g = Instance.new("SurfaceGui")
				g.Face = sisiG
				g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
				g.CanvasSize = Vector2.new(512, 512)
				g.LightInfluence, g.Brightness = 0, 2.6
				local l = Instance.new("ImageLabel")
				l.BackgroundTransparency = 1
				l.Size = UDim2.fromScale(1, 1)
				l.Image, l.ImageColor3, l.ImageTransparency = id, warna:Lerp(C.putih, i == 1 and 0.2 or 0), 1
				l.Parent = g
				g.Parent = p
				table.insert(gambar, l)
				if i == 1 then
					break
				end
			end
			p.Parent = lokasi
			o.lapis[i] = { p = p, gambar = gambar }
		end
		local dasar = Instance.new("Part")
		dasar.Name = "CahayaInjak"
		dasar.Anchored, dasar.CanCollide, dasar.CanQuery, dasar.CanTouch, dasar.Transparency = true, false, false, false, 1
		dasar.Size = Vector3.new(lebar * 0.75, 0.1, lebar * 0.75)
		dasar.CFrame = CFrame.new(pusat)
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Rate, e.Lifetime, e.Speed = 26, NumberRange.new(0.8, 1.5), NumberRange.new(3, 6)
		e.EmissionDirection, e.SpreadAngle = Enum.NormalId.Top, V2(4, 4)
		e.Size = NS({ NK(0, 0.26), NK(1, 0) })
		e.Transparency = NS({ NK(0, 1), NK(0.2, 0.1), NK(1, 1) })
		e.Color = ColorSequence.new(warna:Lerp(C.putih, 0.4), warna)
		e.LightEmission, e.LightInfluence = 1, 0
		e.Enabled = false
		e.Parent = dasar
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = warna, 13, 0, false
		l.Parent = dasar
		dasar.Parent = lokasi
		o.partikel, o.lampu = e, l
	end
	return function(ya)
		if not o then
			if not ya then
				return
			end
			bangun()
		end
		if (o.tuju == 1) ~= ya then
			o.tuju = ya and 1 or 0
			o.partikel.Enabled = ya
			if ya then
				o.t = 0
				Efek.gelombang(pusat + Vector3.new(0, 0.1, 0), lebar * 0.8, warna, 0.7, 0.35)
				lingkarHidup[o] = true
			end
		end
	end
end
RunService.PreRender:Connect(function(dt)
	for o in lingkarHidup do
		o.t += dt
		o.u += (o.tuju - o.u) * (1 - math.exp(-dt * (o.tuju == 1 and 5 or 9)))
		if o.tuju == 0 and o.u < 0.01 then
			o.u = 0
			lingkarHidup[o] = nil
		end
		for i, k in o.lapis do
			local tinggi, besar, tembus
			if i == 1 then
				tinggi = -0.9 + 0.98 * o.u -- terbit dari dalam tanah
				besar, tembus = 1.06 + 0.03 * math.sin(o.t * 3), 1 - 0.95 * o.u
			else
				local v = (o.t * 0.62 + (i - 2) / 3) % 1
				tinggi = 0.1 + 3.6 * v
				besar, tembus = 0.98 - 0.22 * v, 1 - o.u * (1 - v) * math.min(v * 7, 1) * 0.75
			end
			k.p.Size = Vector3.new(o.lebar * besar, 0.05, o.lebar * besar)
			k.p.CFrame = CFrame.new(o.pusat + Vector3.new(0, tinggi, 0)) * CFrame.Angles(0, o.t * (i % 2 == 0 and 0.9 or -0.6), 0)
			for _, g in k.gambar do
				g.ImageTransparency = tembus
			end
		end
		o.lampu.Brightness = 2.4 * o.u * (0.85 + 0.15 * math.sin(o.t * 5))
	end
end)
local function pendek(n) -- nama panjang dipotong rapi untuk papan gerbang
	if utf8.len(n) and utf8.len(n) > 12 then
		return string.sub(n, 1, utf8.offset(n, 12) - 1) .. "…"
	end
	return n
end

------------------------------------------------------------------ papan gerbang, juara, dan duel
-- di balik tiap gerbang terlihat arenanya. Gambarnya lebih besar dari bingkai dan bergeser berlawanan dengan kamera,
-- jadi terasa seperti jendela ke tempat lain, bukan poster
local portal = {}
local function pasangPortal(m, k, P)
	local dalam, luar = m:FindFirstChild("SelaputDalam"), m:FindFirstChild("Selaput")
	local id = Gambar.id("Peta_" .. k)
	if not dalam or id == "" then
		return
	end
	local p = Instance.new("Part")
	p.Name = "IsiPortal"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	p.Size = Vector3.new(9, 8, 0.05)
	p.CFrame = dalam.CFrame * CFrame.new(0, 0.1, -0.12)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.CanvasSize = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize, V2(720, 640)
	g.LightInfluence, g.Brightness, g.MaxDistance, g.ClipsDescendants = 0, 1.5, 140, true
	local gambar = buat("ImageLabel", { Name = "Arena", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.5, 1.35), Image = id, ScaleType = Enum.ScaleType.Crop, Parent = g })
	-- tepi menggelap ke warna arena, supaya menyatu dengan gerbang
	for _, q in { { 0, 0, 1, 0.3, 90 }, { 0, 0.62, 1, 0.38, -90 }, { 0, 0, 0.2, 1, 0 }, { 0.8, 0, 0.2, 1, 180 } } do
		kotak({ BackgroundColor3 = P.Aura:Lerp(C.malam, 0.72), Position = UDim2.fromScale(q[1], q[2]), Size = UDim2.fromScale(q[3], q[4]), ZIndex = 2, Parent = g }, { buat("UIGradient", { Rotation = q[5], Transparency = NS({ NK(0, 0.1), NK(1, 1) }) }) })
	end
	local kabut = kotak({ BackgroundColor3 = P.Aura, BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = g })
	local gKabut = buat("UIGradient", { Rotation = 25, Transparency = NS({ NK(0, 1), NK(0.4, 0.94), NK(0.5, 0.8), NK(0.6, 0.94), NK(1, 1) }), Parent = kabut })
	g.Parent = p
	p.Parent = lokasi
	dalam.Transparency = 1
	if luar then
		luar.Transparency = 1
	end
	table.insert(portal, { cf = p.CFrame, gambar = gambar, kabut = gKabut, mulai = #portal * 0.37 })
end
RunService.PreRender:Connect(function()
	local cam = workspace.CurrentCamera
	if not Lobi.aktif or not cam then
		return
	end
	local mata, t = cam.CFrame.Position, os.clock()
	for _, o in portal do
		local d = o.cf:PointToObjectSpace(mata)
		local jauh = math.max(-d.Z, 4)
		if d.Z < 0 and jauh < 90 then
			o.gambar.Position = UDim2.fromScale(0.5 - math.clamp(d.X / jauh, -1, 1) * 0.2, 0.5 + math.clamp(d.Y / jauh, -1, 1) * 0.12)
			o.kabut.Offset = V2(((t * 0.16 + o.mulai) % 1) * 2.4 - 1.2, 0)
		end
	end
end)
local gerbang = {}
local stasiun = lokasi and lokasi:FindFirstChild("Stasiun")
for _, k in Config.UrutanPeta do
	local m = stasiun and stasiun:FindFirstChild(k)
	local p = m and m:FindFirstChild("PapanNama")
	local c = status and status:FindFirstChild(k)
	if p and c then
		local t = p.Papan.Status
		-- tulisan status selalu satu baris: kalau kepanjangan hurufnya mengecil, tidak turun ke baris kedua dan tidak terpotong
		t.Position, t.Size = UDim2.fromOffset(20, 146), UDim2.fromOffset(716, 58)
		local j = p.Papan:FindFirstChild("Judul")
		if j then
			j.Position, j.Size = UDim2.fromOffset(28, 22), UDim2.fromOffset(700, 84) -- tidak menyentuh bingkai emas
			buat("UITextSizeConstraint", { MaxTextSize = 74, MinTextSize = 1, Parent = j })
		end
		buat("UITextSizeConstraint", { MaxTextSize = 44, MinTextSize = 1, Parent = t })
		local P = Config.Peta[k]
		pasangPortal(m, k, P)
		local lingkar = { lingkarInjak(m:FindFirstChild("Pijakan1"), P.Aura), lingkarInjak(m:FindFirstChild("Pijakan2"), P.Aura) }
		local function segar()
			local n, d = c:GetAttribute("Tunggu") or 0, c:GetAttribute("Duel") or 0
			if n >= 2 then
				t.Text, t.TextColor3 = "MULAI", Color3.fromRGB(158, 158, 158)
			elseif n == 1 then
				t.Text, t.TextColor3 = string.upper(pendek(c:GetAttribute("Penunggu") or "Pemain")) .. " MENUNGGU LAWAN", EMAS
			elseif d > 0 then
				t.Text, t.TextColor3 = d .. " DUEL BERLANGSUNG", Color3.fromRGB(191, 191, 191)
			else
				t.Text, t.TextColor3 = "KOSONG, AYO MASUK", Color3.fromRGB(188, 188, 188)
			end
			for i = 1, 2 do
				local isi = c:GetAttribute("Isi" .. i) == true
				m["Pijakan" .. i].Transparency = isi and 0.05 or n >= 1 and 0.25 or 0.45
				lingkar[i](isi)
			end
		end
		c:GetAttributeChangedSignal("Tunggu"):Connect(segar)
		c:GetAttributeChangedSignal("Duel"):Connect(segar)
		c:GetAttributeChangedSignal("Penunggu"):Connect(segar)
		c:GetAttributeChangedSignal("Isi1"):Connect(segar)
		c:GetAttributeChangedSignal("Isi2"):Connect(segar)
		segar()
		gerbang[k] = m
	end
end
------------------------------------------------------------------ papan juara, dan menonton duel dari gerbangnya
local function ringkas(n) -- 12.345 -> 12,3rb
	if n >= 1e6 then
		return string.format("%.1fjt", n / 1e6):gsub("%.0", ""):gsub("%.", ",")
	elseif n >= 1e4 then
		return string.format("%.1frb", n / 1e3):gsub("%.0", ""):gsub("%.", ",")
	end
	return tostring(n)
end
if status and lokasi then
	for _, o in {
		{ papan = "PapanJuara", nama = "Juara", judul = "TOP MENANG", satuan = "menang", warna = Color3.fromRGB(102, 102, 102), kosong = "Belum ada juara.\nJadilah yang pertama menang duel!", angka = function(n)
			return (ringkas(n))
		end },
		{ papan = "PapanDuel", nama = "Belanja", judul = "TOP BELANJA", satuan = "Robux", warna = Color3.fromRGB(80, 80, 80), kosong = "Belum ada di papan ini.\nTerima kasih untuk yang mendukung game ini!", angka = function(n)
			return utf8.char(0xE002) .. (ringkas(n))
		end },
	} do
		local p = lokasi:FindFirstChild(o.papan, true)
		if p then
			Podium.pasang(lokasi, status, p, o)
		end
	end
	Podium.mulai(function()
		return Lobi.aktif
	end)
	-- arena yang sedang dipakai bisa ditonton dari depan gerbangnya
	local tanda = {}
	for k, m in gerbang do
		local dalam = m:FindFirstChild("SelaputDalam") or m:FindFirstChild("PapanNama")
		local letak = buat("Attachment", { Name = "Nonton", Parent = dalam })
		local t = buat("ProximityPrompt", { Name = "Nonton", ActionText = "Nonton duel", ObjectText = "", HoldDuration = 0, MaxActivationDistance = 15, RequiresLineOfSight = false, Enabled = false, Parent = letak })
		tanda[k] = { t = t }
		t.Triggered:Connect(function()
			if tanda[k].id then
				aksi.kirim("Nonton", { nomor = tanda[k].id })
			end
		end)
	end
	local function segarDuel()
		for k, o in tanda do
			local baru
			for _, c in status.Duel:GetChildren() do
				if c:GetAttribute("Peta") == k and (not baru or (c:GetAttribute("Id") or 0) > baru:GetAttribute("Id")) then
					baru = c
				end
			end
			o.id = baru and baru:GetAttribute("Id")
			o.t.ObjectText = baru and `{pendek(baru:GetAttribute("Nama1") or "?")} vs {pendek(baru:GetAttribute("Nama2") or "?")}` or ""
			o.t.Enabled = baru ~= nil
		end
	end
	status.Duel.ChildAdded:Connect(function()
		task.defer(segarDuel)
	end)
	status.Duel.ChildRemoved:Connect(function()
		task.defer(segarDuel)
	end)
	segarDuel()
end

------------------------------------------------------------------ tiap frame
local latihan = stasiun and stasiun:FindFirstChild("Latihan") and stasiun.Latihan:FindFirstChild("Pijakan1")
local lingkarLatihan = lingkarInjak(latihan, Color3.fromRGB(198, 198, 198))
local diLatihan = true -- harus turun dulu sebelum menunya terbuka lagi
local dorong, langkahLalu, jarakKaki = 0, nil, 0
RunService.PreSimulation:Connect(function(dt)
	if not Lobi.aktif then
		return
	end
	if altar then
		altar.wujud:langkah(dt)
	end
	panggung.langkah(dt)
	local b = saya.Character
	local h = b and not b:GetAttribute("Karakter") and b:FindFirstChildOfClass("Humanoid")
	local a = h and b:FindFirstChild("HumanoidRootPart")
	if not a then
		return
	end
	-- lari: Shift di PC, stik didorong penuh sebentar di HP
	local penuh = h.MoveDirection.Magnitude > 0.92
	dorong = penuh and dorong + dt or 0
	local lari = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.ButtonL3) or (not UserInputService.KeyboardEnabled and dorong > 0.7)
	local tuju = lari and Config.Lobi.Lari or Config.Lobi.Jalan
	h.WalkSpeed += (tuju - h.WalkSpeed) * (1 - math.exp(-dt * 8))
	-- langkah kaki
	local pos = a.Position
	if langkahLalu then
		local d = Vector3.new(pos.X - langkahLalu.X, 0, pos.Z - langkahLalu.Z).Magnitude
		jarakKaki += d < 5 and d or 0
		if jarakKaki > (lari and 7.5 or 6) and h.FloorMaterial ~= Enum.Material.Air then
			jarakKaki = 0
			Efek.suara("Langkah", pos - Vector3.new(0, 2.8, 0), lari and 0.8 or 0.5, "Ustadz")
		end
	end
	langkahLalu = pos
	if latihan then
		local d = pos - latihan.Position
		local di = d.X * d.X + d.Z * d.Z < 12
		lingkarLatihan(di)
		if di and not diLatihan and not aksi.sibuk() then
			diLatihan = true
			aksi.bukaMenu("Lawan")
		elseif not di then
			diLatihan = false
		end
	end
end)
local tPutar, lambat = 0, 1
RunService.PreRender:Connect(function(dt)
	if not mencari or not hud.Enabled then
		return
	end
	tPutar += dt
	gCincin.Rotation = tPutar * 260 % 360
	gSapuan.Offset = V2((tPutar * 0.55 % 1) * 2 - 1, 0)
	lambat += dt
	if lambat < 0.2 then
		return
	end
	lambat = 0
	local lama = os.clock() - mencari.sejak
	tWaktu.Text = string.format("%d:%02d", math.floor(lama / 60), math.floor(lama) % 60)
	local titik = string.rep(".", math.floor(lama * 2) % 4)
	local lain = #Players:GetPlayers() - 1
	if mencari.peta then
		tKet.Text = "Menunggu lawan" .. titik .. "\nTurun dari lingkaran untuk batal."
	else
		local sisa = math.ceil((mencari.sabar or lain == 0 and Penunggu.Tunggu.Sendiri or Penunggu.Tunggu.Ramai) - lama)
		tKet.Text = (lain == 0 and "Belum ada pemain lain di server ini" or lain .. " pemain lain di server ini") .. titik .. (sisa > 0 and "\nKalau kosong, Penunggu Arena datang dalam " .. sisa .. "." or "\nPenunggu Arena sedang menuju ke sini.")
	end
	bBot.b.Visible = mencari.peta ~= nil and lama >= Config.Lobi.TawarBot
end)

------------------------------------------------------------------ keluar-masuk
function Lobi.tampil(ya)
	Lobi.aktif = ya
	hud.Enabled = ya
	if ya then
		nomorPesan += 1 -- buang pesan lama
		pesan.TextTransparency, pesan.UIStroke.Transparency = 1, 1
		diLatihan = true
		langkahLalu = nil
		titikBaru.Visible = Profil.adaBaru == true or bukuSiap
		balon.Visible = not Lemari.pernah and (saya:GetAttribute("Skin") or "") == ""
		if balon.Visible then
			balon.BackgroundTransparency = 1
			tween(balon, 0.6, { BackgroundTransparency = 0 })
		end
		task.delay(0.9, kabarGelar)
		pasangAltar()
		panggung.tampil(true)
		petunjuk.Text = not HP and UserInputService.KeyboardEnabled and "Berdiri di lingkaran gerbang untuk duel.  Shift: lari" or "Berdiri di lingkaran gerbang untuk duel."
		gerak.Position = UDim2.fromOffset(0, 130)
		tween(gerak, 0.5, { Position = UDim2.fromOffset(0, 0) })
		if samping then
			samping.Position = UDim2.new(1, 180, 0, 58)
			tween(samping, 0.5, { Position = UDim2.new(1, -14, 0, 58) })
		end
	else
		Lobi.berhentiCari()
		lepasAltar()
		panggung.tampil(false)
	end
end
function Lobi.pasang(a)
	aksi = a
end
function Lobi.cepat() -- "Quick Play" dari menu PLAY
	Efek.suara("CariLawan")
	aksi.kirim("Cari", { karakter = aksi.pilihan.karakter })
	Lobi.mulaiCari(nil)
end

return Lobi
