--!nonstrict
-- UTAMA — menyatukan input, badan pemain, wujud, kamera, efek, dan layar.
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Pose = require(Shared.Pose)
local Aturan = require(Shared.Aturan)
local Penggerak = require(Shared.Penggerak)
local Wujud = require(script.Parent.Wujud)
local Kamera = require(script.Parent.Kamera)
local Efek = require(script.Parent.Efek)
local Layar = require(script.Parent.Layar)
local Hemat = require(script.Parent.Hemat)
local Skill = require(script.Parent.Skill)
local Slot = require(script.Parent.Slot)
local Kilau = require(script.Parent.Kilau)
local Intro = require(script.Parent.Intro)
local Sinema = require(script.Parent.Sinema)
local Hasil = require(script.Parent.Hasil)
local Pembuka = require(script.Parent.Pembuka)
local Adegan = require(script.Parent.Adegan)
local Suara = require(script.Parent.Suara)
local Setelan = require(script.Parent.Setelan)
local Grafik = require(script.Parent.Grafik)
local Pengaturan = require(script.Parent.Pengaturan)
local Peta = require(script.Parent.Peta)
local Lobi = require(script.Parent.Lobi)
local Toko = require(script.Parent.Toko)
local Profil = require(script.Parent.Profil)
local Play = require(script.Parent.MenuPlay)
local Tutorial = require(script.Parent.Tutorial)
local Hadiah = require(script.Parent.Hadiah)
local Misi = require(script.Parent.Misi)
local Panel = require(script.Parent.Panel)
local Lemari = require(script.Parent.Lemari)
local Potret = require(script.Parent.Potret)
local Suasana = require(script.Parent.Suasana)
local Gerakan = require(script.Parent.Gerakan)
local Perisai = require(script.Parent.Perisai)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Kabar, Minta, Menu = Remotes:WaitForChild("Kabar"), Remotes:WaitForChild("Minta"), Remotes:WaitForChild("Menu")
local pemain = Players.LocalPlayer
local GuiService = game:GetService("GuiService")
local jendelaAktif = true
UserInputService.WindowFocusReleased:Connect(function()
	jendelaAktif = false
end)
UserInputService.WindowFocused:Connect(function()
	jendelaAktif = true
end)

local tempat = "Lobi" -- "Lobi" / "Menu"; selama duel, laga ~= nil
for _, t in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.PlayerList } do
	pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, false)
end
task.spawn(function()
	for _ = 1, 8 do
		if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", false) then
			break
		end
		task.wait(1)
	end
end)

local function jamServer()
	return workspace:GetServerTimeNow()
end

------------------------------------------------------------------ keadaan
local laga = nil -- { saya, badan, wujud, f (keadaan 2 petarung), gerak, habis }
local tahanF = false
local kursorBebas = false -- Ctrl: kursor dibebaskan selama duel
local kontrol = nil
--[[ Selama duel hanya Penggerak yang boleh menggerakkan badan. Kontrol bawaan Roblox tetap membaca tombol dan stik, tapi perintah
	jalannya dimatikan: kalau dibiarkan, badan ikut didorong searah tombol dengan laju hitungan game, sehingga di tepi arena
	ia meluncur cepat sepanjang dinding dan saat terpental arahnya meleset. ]]
local gerakBawaan, moveAsli = true, nil
local function aturGerakBawaan(ya)
	gerakBawaan = ya
	if kontrol and type(kontrol.moveFunction) == "function" then
		moveAsli = moveAsli or kontrol.moveFunction
		kontrol.moveFunction = ya and moveAsli or function() end
	end
end
task.spawn(function()
	local ok, m = pcall(function()
		return require(pemain:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 15))
	end)
	if ok and m then
		pcall(function()
			kontrol = m:GetControls()
			aturGerakBawaan(gerakBawaan)
		end)
	end
	-- kamera bawaan Roblox hanya dipakai di lobi. Saat duel dan menu, CameraType = Scriptable membuatnya diam sendiri
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end)

local function arahInput()
	local v
	if kontrol then
		local ok, h = pcall(function()
			return kontrol:GetMoveVector()
		end)
		v = ok and h or nil
	end
	if not v or v.Magnitude < 0.01 then
		local x, z = 0, 0
		if not UserInputService:GetFocusedTextBox() then
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then z -= 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then z += 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then x -= 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then x += 1 end
		end
		v = Vector3.new(x, 0, z)
	end
	if v.Magnitude > 1 then
		v = v.Unit
	end
	local l = workspace.CurrentCamera.CFrame.LookVector
	if laga and Kamera.kunci then -- saat mengunci: W selalu ke arah lawan walau kamera menyerong
		l = Vector3.new(-math.sin(Kamera.yaw), 0, -math.cos(Kamera.yaw))
	end
	local depan = Vector3.new(l.X, 0, l.Z)
	depan = depan.Magnitude > 0.01 and depan.Unit or Vector3.new(0, 0, -1)
	local kanan = Vector3.new(-depan.Z, 0, depan.X)
	return kanan * v.X + depan * -v.Z
end

------------------------------------------------------------------ gerakan sesuai keadaan
local function mainkan(i, f, lewat)
	local w = laga.wujud[i]
	local s, id = f.state, f.id
	local B = Config.Rasa.BlendAksi
	lewat = math.clamp(lewat or 0, 0, 0.35)
	local lokal
	if f.arah then
		lokal = laga.badan[i].HumanoidRootPart.CFrame:VectorToObjectSpace(f.arah)
	end
	if s == "Serang" then
		local g = Aturan.gerak(f.karakter, id)
		w:main(id, { Kena = g.Kena, Selesai = g.Selesai, Lewat = lewat, Blend = B * 0.8 })
		Efek.suara(id, laga.badan[i].HumanoidRootPart.Position, nil, f.karakter)
		if i == laga.saya then
			Layar.kartuDipakai(id)
		end
		if id == "Ultimate" then
			-- ancang-ancang: tanda bahaya merah yang jelas bagi kedua pemain. Judul besarnya baru muncul kalau kena
			local merah = Config.Ultimate.Jejak.Warna
			w:kilat(merah, 0.7, g.Kena[1])
			Kilau.tepi(merah, i == laga.saya and 0.35 or 0.6)
			Kilau.sentak(0.16, -0.25, Color3.new(1, 1, 1):Lerp(merah, 0.2), 0.6)
			if i ~= laga.saya then
				Layar.catat("Awas ultimate!", Color3.fromRGB(255, 84, 72))
			end
			Efek.zoom(-6)
			local l = laga
			task.delay(math.max(g.Kena[1] - 0.16 - lewat, 0), function()
				if laga == l and f.state == "Serang" and f.id == "Ultimate" then
					Efek.suara("UltimateLepas", l.badan[i].HumanoidRootPart.Position, nil, f.karakter)
				end
			end)
		elseif id == "Jurus" then
			w:kilat(Config.Karakter[f.karakter].Aura, 0.5, 0.4)
		end
	elseif s == "Tangkis" then
		w:main("Tangkis", { Selesai = 0.11, Tahan = true, Blend = 0.07 })
	elseif s == "Elak" then
		w:main("Elak", { Selesai = Aturan.elak(f.karakter).Lama, Arah = lokal, Lewat = lewat, Blend = 0.07 })
		Efek.suara("Elak", laga.badan[i].HumanoidRootPart.Position, nil, f.karakter)
		w.efek:elak(f.arah)
		if Config.Karakter[f.karakter].Gaya == "Melayang" then
			w.tuTransparan = 0.65
			task.delay(Aturan.elak(f.karakter).KebalSelesai, function()
				w.tuTransparan = 0
			end)
		end
	elseif s == "Kena" then
		w:main(id .. (f.varian == 2 and "2" or ""), { Selesai = math.max(0.2, f.sampai - f.t0), Arah = lokal, Blend = 0.08 })
	elseif s == "Terpental" then
		w:main("Terpental", { Selesai = Config.Tangkis.StunParry, Blend = 0.05 })
		Efek.suara("Diparry", laga.badan[i].HumanoidRootPart.Position, nil, f.karakter)
	elseif s == "Pecah" then
		w:main("Pecah", { Selesai = Config.Postur.LamaPecah, Tahan = true, Blend = 0.07 })
		Efek.suara("Lelah", laga.badan[i].HumanoidRootPart.Position, nil, f.karakter)
	elseif s == "Eksekusi" or s == "Dieksekusi" then
		Efek.suara(s, laga.badan[i].HumanoidRootPart.Position, nil, f.karakter)
		w:main(s, { Kena = Config.Eksekusi.Kena, Selesai = Config.Eksekusi.Lama, Blend = 0.16 })
	elseif s == "Sinema" or s == "Korban" then -- adegan penutup ultimate; keduanya memakai garis waktu penyerang
		local penyerang = laga.karakter[s == "Sinema" and i or 3 - i]
		local S = Config.Karakter[penyerang].Serangan.Sinema
		w:main(s == "Sinema" and s or Pose.korban(Config.dasar(penyerang), #S.Kena), { Kena = S.Kena, Selesai = S.Lama, Lewat = lewat, Blend = 0.1, Tahan = true })
	elseif s == "Bangun" then
		w:main("Bangun", { Selesai = 0.75, Blend = 0.05 })
	elseif s == "Kalah" then
		if id == "Kalah" then
			w:main("Kalah", { Selesai = 1.5, Tahan = true, Blend = 0.06 })
			Efek.suara("Kalah", laga.badan[i].HumanoidRootPart.Position, nil, f.karakter)
		end
	elseif s == "Menang" then
		if id then
			w:main("Menang", { Selesai = 2.8, Tahan = true, Blend = 0.35 })
			Efek.suara("Menang", laga.badan[i].HumanoidRootPart.Position, nil, f.karakter)
		else
			w:berhenti()
		end
	elseif s == "Beku" then
		if id == "Masuk" then
			w:sembunyi(true) -- ronde 1: modul Intro yang menampilkan
		elseif id == "Siap" then -- ronde berikutnya: hanya bagian akhir gerakan masuk
			local lama = Config.Masuk.Lama[f.karakter]
			w:main("Masuk", { Selesai = lama, Lewat = lama * 0.62, Blend = 0.01 })
			task.delay(i == laga.saya and 0.6 or 1, Efek.suara, "Masuk", laga.badan[i].HumanoidRootPart.Position, 0.7, f.karakter)
		else
			w:berhenti()
		end
	elseif s == "Bebas" then
		if id == "Parry" then
			w:main("Parry", { Selesai = 0.42, Blend = 0.05 })
		elseif w.id and w.id ~= "Parry" then
			w:berhenti(Config.Rasa.BlendBebas)
		end
	end
end

------------------------------------------------------------------ aksi pemain (langsung tampil, server menyusul)
local function lakukan(aksi, arah)
	if not laga or laga.selesai or laga.nonton then
		return
	end
	local f = laga.f[laga.saya]
	local lawan = laga.f[3 - laga.saya]
	local now = jamServer()
	if aksi == "Elak" and not arah then
		arah = arahInput()
		if arah.Magnitude < 0.1 then
			arah = -laga.gerak.hadap
		end
		arah = arah.Unit
	end
	Minta:FireServer(aksi, arah)
	if laga.fase == "Main" and ((aksi == "Jurus" and now < (f.jurusSiap or 0) and f.id ~= "Jurus") or (aksi == "Ultimate" and f.state ~= "Sinema" and (f.meter or 0) < Config.Umum.MeterMaks and f.id ~= "Ultimate")) then
		if now - (laga.belumSiap or 0) > 0.35 then
			laga.belumSiap = now
			Efek.suara("BelumSiap")
			if aksi == "Ultimate" and (f.ultiPakai or 0) >= Config.Ultimate.MaksPerRonde then
				Layar.catat("Ultimate sudah dipakai ronde ini", Color3.fromRGB(214, 206, 192))
			end
		end
	end
	if laga.fase ~= "Main" or not Aturan.boleh(f, aksi, now) then
		return
	end
	-- prediksi
	if aksi == "Tangkis" then
		if f.state ~= "Tangkis" then
			f.state, f.id, f.t0, f.sampai = "Tangkis", "Tangkis", now, math.huge
			f.tangkisLalu = now
			mainkan(laga.saya, f)
		end
	elseif aksi == "Elak" then
		Aturan.mulaiElak(f, now)
		f.arah = arah
		mainkan(laga.saya, f)
	else
		if lawan.state == "Pecah" and (aksi == "Ringan" or aksi == "Berat") then
			return -- finisher: tunggu server
		end
		local id, n = Aturan.pilih(f, aksi, now)
		Aturan.mulaiSerang(f, id, n, now)
		f.arah = nil
		mainkan(laga.saya, f)
	end
	laga.prediksi = { state = f.state, id = f.id, t = now }
end

local function tekan(id)
	if id == "Kunci" then
		Kamera.kunci = not Kamera.kunci
		Efek.suara(Kamera.kunci and "KunciLawan" or "LepasKunci")
	elseif id == "Tangkis" then
		tahanF = true
		lakukan("Tangkis")
	else
		lakukan(id)
	end
end
local function lepas(id)
	if id == "Tangkis" and tahanF then
		tahanF = false
		if laga then
			Minta:FireServer("Lepas")
		end
	end
end
Layar.siapkanSentuh(tekan, lepas)

local TOMBOL = {
	[Enum.KeyCode.F] = "Tangkis", [Enum.KeyCode.Q] = "Elak", [Enum.KeyCode.LeftShift] = "Elak", [Enum.KeyCode.T] = "Kunci", [Enum.KeyCode.E] = "Jurus", [Enum.KeyCode.R] = "Ultimate",
	[Enum.KeyCode.ButtonX] = "Ringan", [Enum.KeyCode.ButtonY] = "Berat", [Enum.KeyCode.ButtonL1] = "Tangkis", [Enum.KeyCode.ButtonB] = "Elak", [Enum.KeyCode.ButtonR1] = "Jurus", [Enum.KeyCode.ButtonR2] = "Ultimate", [Enum.KeyCode.ButtonR3] = "Kunci",
}
UserInputService.InputBegan:Connect(function(input, dipakai)
	local tuts = input.KeyCode
	if (tuts == Enum.KeyCode.LeftControl or tuts == Enum.KeyCode.RightControl) and laga and not laga.nonton and not laga.pemenang and not Pengaturan.terbuka and not UserInputService:GetFocusedTextBox() then
		kursorBebas = not kursorBebas
		Efek.suara(kursorBebas and "MouseBebas" or "MouseTerkunci")
		return
	elseif tuts == Enum.KeyCode.P and not dipakai and not UserInputService:GetFocusedTextBox() and Pembuka.selesai then
		Pengaturan.saklar()
		return
	end
	if dipakai or not laga or laga.nonton or Pengaturan.terbuka then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		tekan("Ringan")
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		tekan("Berat")
	elseif TOMBOL[input.KeyCode] then
		tekan(TOMBOL[input.KeyCode])
	end
end)
UserInputService.InputEnded:Connect(function(input)
	local id = TOMBOL[input.KeyCode]
	if id then
		lepas(id)
	end
end)
UserInputService.InputChanged:Connect(function(input, dipakai)
	if not laga or laga.nonton or Kamera.kunci or Pengaturan.terbuka then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		if kursorBebas then
			return
		end
		local peka = Config.Kamera.KepekaanMouse * Setelan.nilai.KepekaanMouse / 100
		Kamera.putar(input.Delta.X * peka, input.Delta.Y * peka)
	elseif input.UserInputType == Enum.UserInputType.Touch and not dipakai then
		local v = workspace.CurrentCamera.ViewportSize
		if input.Position.X > v.X * 0.45 then
			Kamera.putar(input.Delta.X * Config.Kamera.KepekaanSentuh, input.Delta.Y * Config.Kamera.KepekaanSentuh)
		end
	end
end)
local function cekSentuh()
	Layar.sentuh(UserInputService.TouchEnabled and (not UserInputService.KeyboardEnabled or UserInputService:GetLastInputType() == Enum.UserInputType.Touch))
end
UserInputService.LastInputTypeChanged:Connect(cekSentuh)
cekSentuh()

------------------------------------------------------------------ panggung menu
-- menu "Ganti arwah" memakai arena Candi yang sama dengan duel, jadi tidak ada salinan arena di memori
local dasarMenu = Peta.semua.Candi.pusat
for _, q in Peta.semua do
	if q.model then
		Grafik.arena(q.model)
	end
end
Peta.dengar(function(_, model, pusat, isi)
	Suasana.siapkan(model, pusat, isi)
end)
Grafik.suasana(Suasana.nyala)
Grafik.terapkan()
Grafik.terapkanSuara()
local function buatTiang(x, z, hadap)
	local t = Instance.new("Part")
	t.Anchored, t.CanCollide, t.CanQuery, t.CanTouch, t.Transparency = true, false, false, false, 1
	t.Size = Vector3.new(1, 1, 1)
	t.CFrame = CFrame.new(dasarMenu + Vector3.new(x, Config.Badan.UkuranRoot.Y / 2 + Config.Badan.TinggiPinggul, z)) * CFrame.Angles(0, math.rad(hadap), 0)
	t.Parent = workspace
	return t
end
local tiang = { lemari = buatTiang(0, 0, 180), saya = buatTiang(0, 0, 194), duelSaya = buatTiang(-1.4, 0.6, 232), duelLawan = buatTiang(5.4, -2.2, 140) }
local tampil = {} -- wujud yang berdiri di menu
local function buangTampil(k)
	if tampil[k] then
		tampil[k].wujud:hancur()
		tampil[k] = nil
	end
end
local function pajang(k, nama, letak)
	local t = tampil[k]
	if not nama then
		buangTampil(k)
	elseif not t or t.nama ~= nama then
		buangTampil(k)
		local w = Wujud.baru(nama, letak)
		if k == "saya" then
			dekat = 1
		end
		tampil[k] = { nama = nama, wujud = w }
		if Pembuka.selesai and Layar.pilihan.halaman ~= "Lemari" then
			w:main("Masuk", { Selesai = Config.Masuk.Lama[nama], Blend = 0.01, Adegan = "Menu" })
		end
	elseif t.wujud.root ~= letak then
		t.wujud.root = letak
		t.wujud.posLama = letak.Position
	end
end
-- lingkaran cahaya di kaki karakter terpilih
local alas = {}
do
	local p = Instance.new("Part")
	p.Name = "AlasMenu"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	p.Size = Vector3.new(8, 0.05, 8)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Top
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = Vector2.new(512, 512)
	g.LightInfluence, g.Brightness = 0, 1.8
	local garisan = {}
	for _, r in { { 236, 5, 0.25 }, { 214, 2, 0.55 }, { 120, 2, 0.7 } } do
		local f = Adegan.bulatan(g, r[1], r[2], Color3.new(1, 1, 1), r[3])
		table.insert(garisan, { f:FindFirstChildOfClass("UIStroke"), "Color" })
	end
	for i = 1, 24 do
		local a = i / 24 * 2 * math.pi
		local d = i % 6 == 0 and 34 or 12
		local f = Adegan.garis(g, 256 + math.cos(a) * 208, 256 + math.sin(a) * 208, 256 + math.cos(a) * (208 - d), 256 + math.sin(a) * (208 - d), 4, Color3.new(1, 1, 1))
		f.BackgroundTransparency = 0.3
		table.insert(garisan, { f, "BackgroundColor3" })
	end
	g.Parent = p
	local sorot = Instance.new("SpotLight")
	sorot.Face, sorot.Angle, sorot.Range, sorot.Brightness, sorot.Shadows = Enum.NormalId.Bottom, 46, 26, 2.2, false
	local atas = Instance.new("Part")
	atas.Name = "SorotMenu"
	atas.Anchored, atas.CanCollide, atas.CanQuery, atas.CanTouch, atas.Transparency = true, false, false, false, 1
	atas.Size = Vector3.new(1, 1, 1)
	sorot.Parent = atas
	-- cahaya dari depan, setinggi dada: tanpa ini wajah di bawah peci dan blangkon gelap pada grafik tinggi
	local depan = Instance.new("Part")
	depan.Name = "TerangMenu"
	depan.Anchored, depan.CanCollide, depan.CanQuery, depan.CanTouch, depan.Transparency = true, false, false, false, 1
	depan.Size = Vector3.new(0.2, 0.2, 0.2)
	local muka = Instance.new("PointLight")
	muka.Color, muka.Range, muka.Brightness, muka.Shadows = Color3.fromRGB(255, 236, 214), 16, 2.1, false
	muka.Parent = depan
	local letak, tujuan, t = dasarMenu, dasarMenu, 0
	function alas.tuju(warna, tiangnya)
		tujuan = Vector3.new(tiangnya.Position.X, dasarMenu.Y, tiangnya.Position.Z)
		sorot.Color = warna:Lerp(Color3.new(1, 1, 1), 0.4)
		for _, d in garisan do
			TweenService:Create(d[1], TweenInfo.new(0.5), { [d[2]] = warna }):Play()
		end
	end
	function alas.langkah(dt)
		t += dt
		letak = letak:Lerp(tujuan, 1 - math.exp(-dt * 5))
		p.CFrame = CFrame.new(letak + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, t * 0.25, 0)
		atas.CFrame = CFrame.new(letak + Vector3.new(0, 15, -1))
		depan.CFrame = CFrame.new(letak + Vector3.new(-2, 4.2, 7.5))
	end
	function alas.nyala(ya)
		p.Parent = ya and workspace or nil
		atas.Parent = ya and workspace or nil
		depan.Parent = ya and workspace or nil
	end
end
local geserKamera, geserTikus, dekat = 0, Vector2.zero, 0
local nomorLemari = 0
local function pamerLemari() -- Wardrobe: tampilan yang sedang dilihat, sudah dimiliki atau belum
	local id = Lemari.dilihat
	if tampil.saya and tampil.saya.nama == id then
		return
	end
	nomorLemari += 1
	local n = nomorLemari
	alas.tuju(Config.Karakter[id].Aura, tiang.lemari)
	if Wujud.sudahTampil[id] then
		Lemari.memuat(false)
		pajang("saya", id, tiang.lemari)
		return
	end
	-- belum pernah digambar: tampilkan gambarnya dulu, model 3D menyusul begitu teksturnya selesai
	buangTampil("saya")
	Lemari.memuat(true)
	task.spawn(function()
		local siap = false
		task.spawn(function()
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync({ Wujud.muatAwal(id) })
			end)
			siap = true
		end)
		local t0 = os.clock()
		repeat
			task.wait(0.05)
		until siap or os.clock() - t0 > 4 or n ~= nomorLemari
		if n == nomorLemari and tempat == "Menu" and Lemari.aktif and not laga then
			Lemari.memuat(false)
			pajang("saya", id, tiang.lemari)
		end
	end)
end
local function pamer() -- sesuaikan isi panggung dengan pilihan di menu
	if laga then
		return
	end
	local p = Layar.pilihan
	if p.halaman == "Lemari" then
		pajang("lawan", nil)
		pamerLemari()
		return
	end
	local berdua = p.halaman == "Lawan"
	local rupa = Layar.menuUtama.rupa(p.karakter)
	pajang("saya", rupa, berdua and tiang.duelSaya or tiang.saya)
	pajang("lawan", berdua and p.lawan ~= "Acak" and p.lawan or nil, tiang.duelLawan)
	alas.tuju(Config.Karakter[rupa].Aura, berdua and tiang.duelSaya or tiang.saya)
end
Kamera.menu = function(t, dt)
	local tuju = Layar.pilihan.halaman == "Lawan" and 1 or 0
	geserKamera += (tuju - geserKamera) * (1 - math.exp(-(dt or 0.016) * 4))
	local g = geserKamera
	alas.langkah(dt or 0.016)
	if Layar.pilihan.halaman == "Lemari" then -- karakter tepat di tengah bagian kanan layar, seluruh badannya terlihat
		Lemari.langkah(dt or 0.016)
		tiang.lemari.CFrame = CFrame.new(tiang.lemari.Position) * CFrame.Angles(0, math.pi + math.rad(12) + Lemari.putar, 0)
		dekat *= math.exp(-(dt or 0.016) * 3)
		local cam = workspace.CurrentCamera
		local v = cam.ViewportSize
		local ty = math.tan(math.rad(cam.FieldOfView) / 2)
		local tx = ty * v.X / math.max(v.Y, 1)
		local jarak = 6.2 / ty + 1.2 * dekat
		local mata = dasarMenu + Vector3.new(0, 3.6, jarak)
		-- tx, ty: berapa jauh titik tengah pandangan harus digeser supaya karakternya jatuh di tempat yang diminta
		return mata, mata + Vector3.new(-(2 * Lemari.tengah - 1) * tx, -0.33 * ty, -1)
	end
	-- kamera sedikit mengikuti mouse, dan mendekat halus tiap berganti karakter
	local cam = workspace.CurrentCamera
	if UserInputService.MouseEnabled and cam then
		local m, v = UserInputService:GetMouseLocation(), cam.ViewportSize
		local ke = Vector2.new(math.clamp(m.X / v.X, 0, 1) - 0.5, math.clamp(m.Y / v.Y, 0, 1) - 0.5)
		geserTikus = geserTikus:Lerp(ke, 1 - math.exp(-(dt or 0.016) * 3))
	end
	dekat *= math.exp(-(dt or 0.016) * 2.2)
	local tikus = Vector3.new(geserTikus.X * 1.5, -geserTikus.Y * 0.7, 0)
	local p = dasarMenu + tikus + Vector3.new(0, 0, 2.2 * dekat) + Vector3.new(math.sin(t * 0.18) * 0.5 + 1.2 * g, 3.4 + math.sin(t * 0.31) * 0.15 + 0.3 * g, 15.5 + 2.2 * g)
	return p, dasarMenu + Vector3.new(-3.6 + 1.2 * g, 3.5 - 0.2 * g, 0)
end
-- jendela chat: di menu ada di kanan supaya tidak menimpa judul, dan disembunyikan selama duel
local chatTampil = true
local function aturChat()
	local c = game:GetService("TextChatService"):FindFirstChildOfClass("ChatWindowConfiguration")
	if c then
		c.HorizontalAlignment = tempat == "Lobi" and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right -- di lobi, kanan atas dipakai daftar pemain
		c.Enabled = chatTampil
	end
	local kotak = game:GetService("TextChatService"):FindFirstChildOfClass("ChatInputBarConfiguration")
	if kotak then
		kotak.Enabled = chatTampil
	end
end
local function chat(tampil)
	chatTampil = tampil
	pcall(aturChat)
end
task.spawn(function() -- pengaturan chat kadang baru muncul (atau dikembalikan Roblox) setelah game berjalan
	for _ = 1, 24 do
		pcall(aturChat)
		task.wait(0.5)
	end
end)
local function kendali(ya) -- avatar hanya boleh digerakkan di lobi (dan badan petarung saat duel)
	if kontrol then
		pcall(function()
			if ya then
				kontrol:Enable()
			else
				kontrol:Disable()
			end
		end)
	end
	Layar.stik(ya)
end
local daftar = { boleh = false, tampil = false }
local function coreLobi(ya) -- daftar pemain dan emote bawaan Roblox: hanya di lobi
	daftar.boleh, daftar.tampil = ya, ya
	for _, t in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.EmotesMenu } do
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, ya)
	end
end
local function rapikanDaftar() -- daftar pemain menutupi tombol X panel, jadi disembunyikan selama Toko atau Pengaturan terbuka
	local mau = daftar.boleh and not Toko.terbuka and not Pengaturan.terbuka and not Profil.terbuka and not Play.terbuka
	if mau ~= daftar.tampil then
		daftar.tampil = mau
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, mau)
	end
end
local function bersihkan() -- dipakai sebelum masuk lobi atau menu
	kursorBebas = false
	Suara.redupkan(1)
	Pengaturan.keadaan(false, false)
	Hasil.tutup()
	Sinema.batal()
	Skill.bersih()
	Intro.batal()
	Lobi.tutupKetemu()
	Lobi.tonton(nil)
	Tutorial.selesai()
	Kamera.sinema = nil
	Kamera.reset()
	Kamera.mouse(false)
	Layar.akhiriLaga()
end
local function badanLobi()
	local b = pemain.Character
	return b and b.Parent and not b:GetAttribute("Karakter") and b:FindFirstChildOfClass("Humanoid") or nil
end
local function kameraLobi() -- serahkan kamera ke Roblox, mengikuti avatar sendiri
	local cam, h = workspace.CurrentCamera, badanLobi()
	if tempat ~= "Lobi" or laga or not cam or not h then
		return
	end
	pemain.CameraMinZoomDistance, pemain.CameraMaxZoomDistance = 5, 28
	local a = h.Parent:FindFirstChild("HumanoidRootPart")
	if a then -- mulai dari belakang avatar, menghadap gerbang arena
		cam.CFrame = CFrame.lookAt(a.Position - a.CFrame.LookVector * 13 + Vector3.new(0, 6, 0), a.Position + Vector3.new(0, 2, 0))
	end
	cam.CameraSubject = h
	cam.CameraType = Enum.CameraType.Custom
	cam.FieldOfView = 70
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
end
pemain.CharacterAdded:Connect(function(b)
	if not b:GetAttribute("Karakter") then
		b:WaitForChild("Humanoid", 10)
		b:WaitForChild("HumanoidRootPart", 10)
		kameraLobi()
	end
end)
local function keMenu(halaman, id)
	tempat = "Menu"
	bersihkan()
	chat(true)
	coreLobi(false)
	kendali(false)
	Lobi.tampil(false)
	Toko.tutup()
	Profil.tutup()
	Peta.tampil("Candi")
	Lobi.sembunyikanAvatar(true)
	Suara.musik("MusikMenu")
	alas.nyala(true)
	Kamera.mode = "Menu"
	if halaman == "Lemari" then
		Layar.pilihan.halaman = "Lemari"
		Layar.menu(false)
		Lemari.tampil(true, id)
	else
		Lemari.tampil(false)
		Layar.menu(true, halaman)
	end
	pamer()
end
local function keLobi()
	tempat = "Lobi"
	bersihkan()
	Layar.menu(false)
	Lemari.tampil(false)
	Play.tutup()
	Hadiah.tutup()
	Misi.tutup()
	Layar.menuUtama.diLobi = true
	buangTampil("saya")
	buangTampil("lawan")
	alas.nyala(false)
	Peta.tampil("Lobi")
	Lobi.sembunyikanAvatar(false)
	Suara.musik("MusikMenu")
	chat(true)
	coreLobi(true)
	local batas = os.clock() + 7
	while not badanLobi() and os.clock() < batas and tempat == "Lobi" do -- avatar dimuat server
		task.wait(0.05)
	end
	if tempat ~= "Lobi" or laga then
		return
	end
	kendali(true)
	aturGerakBawaan(true)
	kameraLobi()
	Lobi.tampil(true)
end
local pindah = false
local function bukaMenu(halaman, id)
	if laga or pindah or tempat ~= "Lobi" then
		return
	end
	pindah = true
	Menu:FireServer("Batal")
	Lobi.berhentiCari()
	Kilau.tirai(function()
		pindah = false
		if not laga then
			keMenu(halaman, id)
		end
	end)
end
Layar.menuUtama.keLobi = function()
	if laga or pindah or tempat ~= "Menu" then
		return
	end
	pindah = true
	Toko.tutup()
	Profil.tutup()
	if not Layar.menuUtama.punya(Layar.pilihan.karakter) then
		Layar.menuUtama.aturKarakter(pemain:GetAttribute("Karakter") or Config.Urutan[1])
	end
	Kilau.tirai(function()
		pindah = false
		if not laga then
			keLobi()
		end
	end)
end
Layar.menuUtama.saatInfo = Lobi.info
Layar.pasangMenu(function()
	if tempat == "Menu" then
		pamer()
	end
end, function(a, d)
	Menu:FireServer(a, d)
end)
local function keWardrobe(id) -- dari lobi, dari Shop, atau sudah di dalamnya
	Toko.tutup()
	if tempat == "Menu" then
		if Lemari.aktif and id then
			Lemari.tab("Skins", Config.dasar(id))
			Lemari.lihat(id)
		end
		return
	end
	bukaMenu("Lemari", id)
end
Lemari.pasang({
	kirim = function(a, d)
		Menu:FireServer(a, d)
	end,
	saatGanti = function()
		if tempat == "Menu" and Lemari.aktif then
			pamer()
		end
	end,
	keluar = Layar.menuUtama.keLobi,
})
Tutorial.pasang(function(mau)
	Menu:FireServer("Tutorial", { mau = mau, karakter = Layar.pilihan.karakter })
end, Layar.sorotTombol)
task.spawn(function() -- ditawarkan sekali, begitu pemain baru sampai di lobi dan layarnya kosong
	while not pemain:GetAttribute("DataSiap") do
		task.wait(0.5)
	end
	while pemain:GetAttribute("TawarTutorial") do
		if tempat == "Lobi" and Lobi.aktif and not laga and not pindah and Pembuka.selesai and not (Toko.terbuka or Profil.terbuka or Play.terbuka or Hadiah.terbuka or Misi.terbuka or Pengaturan.terbuka) then
			task.wait(0.8)
			if tempat == "Lobi" and not laga and pemain:GetAttribute("TawarTutorial") then
				Tutorial.tawarkan()
			end
			return
		end
		task.wait(0.4)
	end
end)
Play.pasang({
	tutorial = function()
		Menu:FireServer("Tutorial", { mau = true, karakter = Layar.pilihan.karakter })
	end,
	cepat = Lobi.cepat,
	bot = function()
		bukaMenu("Lawan")
	end,
	teman = function()
		bukaMenu("Teman")
	end,
	nonton = function(nomor)
		Menu:FireServer("Nonton", { nomor = nomor })
	end,
})
Lobi.pasang({
	pilihan = Layar.pilihan, bukaMenu = bukaMenu, toko = Toko.buka, profil = Profil.buka, main = Play.buka, hadiah = Hadiah.buka, misi = Misi.buka, lemari = keWardrobe, setelan = Pengaturan.buka,
	kirim = function(a, d)
		Menu:FireServer(a, d)
	end,
	sibuk = function()
		return pindah or laga ~= nil or Tutorial.terbuka or Toko.terbuka or Profil.terbuka or Play.terbuka or Hadiah.terbuka or Misi.terbuka or Pengaturan.terbuka
	end,
})
Toko.pasang(function(a, d)
	Menu:FireServer(a, d)
end, keWardrobe)
Profil.pasang(function(a, d)
	Menu:FireServer(a, d)
end, function(id)
	Profil.tutup()
	keWardrobe(id)
end)
Hadiah.saatTanda = Lobi.tandaHadiah
Hadiah.saatRayakan = function(id)
	Hadiah.tutup()
	Toko.rayakan(id)
end
Misi.saatTanda = Lobi.tandaMisi
Profil.saatTanda = Lobi.tandaProfil
Profil.segarBuku()
Toko.saatHadiah = function()
	Toko.tutup()
	if tempat == "Lobi" then
		Hadiah.buka()
	end
end
Misi.pasang(function(a, d)
	Menu:FireServer(a, d)
end)
Hadiah.pasang(function(a, d)
	Menu:FireServer(a, d)
end)
Hasil.pasangTawaran(function()
	Menu:FireServer("Tawaran")
end)
task.spawn(function() -- hadiah login yang belum diambil: jendelanya terbuka sendiri, sekali tiap masuk game
	while not (pemain:GetAttribute("DataSiap") and pemain:GetAttribute("Hadiah")) do
		task.wait(0.5)
	end
	while true do
		task.wait(0.6)
		if tempat == "Lobi" and Lobi.aktif and not laga and not pindah and Pembuka.selesai and not pemain:GetAttribute("TawarTutorial") and not (Tutorial.terbuka or Toko.terbuka or Profil.terbuka or Play.terbuka or Hadiah.terbuka or Misi.terbuka or Pengaturan.terbuka) then
			task.wait(1)
			if tempat == "Lobi" and Lobi.aktif and not laga and not pindah and Hadiah.bolehAmbil() and not Lobi.sedangMencari() then
				Hadiah.buka()
			end
			return
		end
	end
end)
Hasil.pasang(function()
	Menu:FireServer("Ulang")
end, function()
	Menu:FireServer("Pulang")
end)
do -- karakter dari kunjungan sebelumnya
	local function ambil()
		if not laga then
			Layar.menuUtama.aturKarakter(pemain:GetAttribute("Karakter"))
		end
	end
	pemain:GetAttributeChangedSignal("Karakter"):Connect(ambil)
	ambil()
end
Pengaturan.pasang(function() -- tombol "Keluar dari duel"
	if laga and not laga.selesai then
		laga.keluarSendiri = true
		Menu:FireServer("Keluar")
	end
end)

------------------------------------------------------------------ kabar dari server
local terima = {}
local wujudKembaran
local ulangMenunggu = false -- layar tertutup, menunggu pertandingan dari server
local nomorTunggu = 0
local function tungguLaga() -- layar sudah tertutup; kalau pertandingannya tidak pernah datang, kembali ke lobi
	ulangMenunggu = true
	nomorTunggu += 1
	local n = nomorTunggu
	task.delay(7, function()
		if n == nomorTunggu and ulangMenunggu then
			terima.UlangBatal()
		end
	end)
end
local PENONTON = setmetatable({ hadap = Vector3.new(0, 0, -1) }, { __index = function() -- pengganti penggerak badan saat menonton
	return function() end
end })
-- MENONTON dari sudut pandang pemain 1 atau 2: kamera, bar nyawa, dan nama ikut bertukar. Hanya di layar penonton ini
local function gantiPandangan(ke)
	local l = laga
	if not l or not l.nonton or Sinema.aktif then -- adegan ultimate punya kameranya sendiri
		return
	end
	ke = ke or 3 - l.saya
	if ke == l.saya then
		return
	end
	l.saya = ke
	Layar.gantiPandangan(ke, l.karakter, l.nama, l.f)
	Lobi.pandangan(ke)
	Kamera.lembut = 0.5
	Efek.suara("Sapu")
end
Lobi.saatPandangan(gantiPandangan)
do -- PC: A/D, panah, atau Q/E. HP: usap layar ke samping
	local PINDAH = { A = true, D = true, Left = true, Right = true, Q = true, E = true, Tab = true }
	UserInputService.InputBegan:Connect(function(input, dipakai)
		if laga and laga.nonton and input.UserInputType == Enum.UserInputType.Keyboard and PINDAH[input.KeyCode.Name] and not UserInputService:GetFocusedTextBox() then
			gantiPandangan()
		end
	end)
	UserInputService.TouchSwipe:Connect(function(arah)
		if laga and laga.nonton and (arah == Enum.SwipeDirection.Left or arah == Enum.SwipeDirection.Right) then
			gantiPandangan()
		end
	end)
end
function terima.Pijakan(d)
	Lobi.pijakan(d)
end
function terima.Toko(d)
	Toko.jawaban(d)
	if Lemari.aktif and not Toko.terbuka and d.teks then
		Lemari.kabar(d.teks, d.ok)
	end
end
function terima.Hadiah(d) -- jawaban kembali ke jendela yang memintanya
	local tujuan = { Login = Hadiah.jawaban, Misi = Misi.jawaban, Kode = Toko.jawabanKode, Buku = Profil.jawabanBuku }
	local fn = tujuan[d.aksi]
	if fn then
		fn(d)
	end
end
function terima.Tawaran(d)
	Hasil.tawaran(d)
end
function terima.Mencari(d) -- server memasukkan kembali ke antrean (menunggu pemain yang masih duel)
	task.spawn(function()
		local batas = os.clock() + 6
		while not Lobi.aktif and not laga and os.clock() < batas do
			task.wait(0.1)
		end
		if Lobi.aktif and not laga then
			Lobi.mulaiCari(nil, d.sabar)
		end
	end)
end
function terima.Profil(d)
	Profil.jawaban(d)
end
local sudahPanas = {}
local function panaskan(id) -- badan digambar sebentar di bawah lantai supaya teksturnya sudah termuat saat tampil
	if Wujud.sudahTampil[id] or sudahPanas[id] then
		return
	end
	sudahPanas[id] = true
	local ok, m = pcall(function()
		return Wujud.muatAwal(id):Clone()
	end)
	if not ok then
		return
	end
	m.Name = "Pemanasan"
	if Config.dasar(id) == "Jawara" and id ~= "Jawara" then -- mesin slotnya juga
		Slot.contoh(m)
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CastShadow = true, false
		end
	end
	m.Parent = workspace
	local t0 = os.clock()
	repeat
		local cam = workspace.CurrentCamera
		local l = cam.CFrame.Position + cam.CFrame.LookVector * 34
		m:PivotTo(CFrame.new(l.X, Peta.pusat.Y - 9, l.Z))
		task.wait()
	until os.clock() - t0 > (Hemat.aktif and 0.8 or 1.6)
	m:Destroy()
end
local nomorKetemu = 0
function terima.Ketemu(d)
	task.spawn(panaskan, d.karakter)
	nomorKetemu += 1
	local n = nomorKetemu
	Toko.tutup()
	Profil.tutup()
	Play.tutup()
	Hadiah.tutup()
	Misi.tutup()
	Pengaturan.tutup()
	Lobi.ketemu(d)
	task.delay(d.lama - 0.45, function()
		if n == nomorKetemu and not laga then
			Kilau.tutup(Config.Peta[d.peta].Aura)
			tungguLaga()
		end
	end)
end
function terima.KetemuBatal()
	nomorKetemu += 1
	Lobi.tutupKetemu()
	if ulangMenunggu then
		ulangMenunggu = false
		Kilau.buka()
	end
	Lobi.info({ teks = "Lawan keluar sebelum duel dimulai." })
end
function terima.LawanPulang()
	Hasil.lawanPulang()
end
function terima.Tantangan(d)
	Layar.tantangan(d)
end
function terima.TantanganBatal(d)
	Layar.tantanganBatal(d)
end
function terima.TantanganInfo(d)
	Layar.infoTantangan(d)
end
function terima.Laga(d)
	local function mulai()
		if laga then
			for _, w in laga.wujud do
				w:hancur()
			end
			for _, p in laga.perisai do
				p:hancur()
			end
			for _, k in laga.kembar or {} do
				k.wujud:hancur()
				k.part:Destroy()
			end
		end
		buangTampil("saya")
		buangTampil("lawan")
		chat(false)
		coreLobi(false)
		alas.nyala(false)
		Lobi.tutupKetemu()
		Lobi.tampil(false)
		Lobi.tonton(d.nonton and { nama = d.nama, karakter = d.karakter, saya = d.saya } or nil)
		Toko.tutup()
		Profil.tutup()
		Play.tutup()
		Hadiah.tutup()
		Misi.tutup()
		Lemari.tampil(false)
		Tutorial.batalTawar()
		kendali(not d.nonton)
		aturGerakBawaan(false)
		Layar.menuUtama.diLobi = false
		Peta.tampil(d.peta or "Candi")
		Lobi.sembunyikanAvatar(true)
		laga = { nonton = d.nonton == true, peta = d.peta, saya = d.saya, nama = d.nama, duaPemain = d.duaPemain, angka = { 0, 0, 0, 0 }, perisai = {}, badan = d.badan, pusat = d.pusat, karakter = d.karakter, wujud = {}, f = {}, fase = "Siap", antre = {} }
		for i = 1, 2 do
			laga.wujud[i] = Wujud.baru(d.karakter[i], d.badan[i]:WaitForChild("HumanoidRootPart"), d.nonton or i ~= d.saya)
			laga.perisai[i] = Perisai.dunia(Efek.wadah)
			laga.f[i] = { karakter = d.karakter[i], state = "Beku", t0 = 0, sampai = math.huge, meter = 0, hp = 100, postur = 0 }
		end
		laga.wujud[1].lawan, laga.wujud[2].lawan = laga.wujud[2], laga.wujud[1]
		for i = 1, 2 do
			if Config.dasar(d.karakter[i]) == "Tuyul" then
				wujudKembaran(i) -- disiapkan sekarang supaya tidak tersendat di tengah duel
			end
		end
		if d.nonton then
			laga.gerak = PENONTON
		else
			laga.gerak = Penggerak.baru(d.badan[d.saya], d.pusat)
			laga.gerak:aturRapat(d.badan[1]:GetAttribute("Karakter"), d.badan[2]:GetAttribute("Karakter"))
			local h = d.badan[d.saya]:WaitForChild("Humanoid")
			for _, s in { "FallingDown", "Ragdoll", "Climbing", "Swimming", "Seated", "Jumping", "Dead" } do
				h:SetStateEnabled(Enum.HumanoidStateType[s], false)
			end
		end
		Layar.menu(false)
		Layar.mulaiLaga(d)
		Kamera.kunci = true
		Kamera.mode = "Laga"
		local l = d.badan[d.saya].HumanoidRootPart.CFrame.LookVector
		Kamera.yaw = math.atan2(-l.X, -l.Z)
		Kamera.reset()
		Kamera.mouse(UserInputService.MouseEnabled and not d.nonton)
		cekSentuh()
		if d.nonton then -- masuk di tengah ronde: samakan keadaan kedua petarung
			laga.fase, laga.habis = "Main", d.habis
			for i, s in d.status do
				terima.Status(s)
				Layar.status(i, { menang = d.skor[i] })
			end
			Suara.musik("MusikDuel", 1)
		end
	end
	-- tirai menutup dulu; kabar lain dari server menunggu giliran di antrean
	if ulangMenunggu then
		ulangMenunggu = false
	else
		Kilau.tutup(Config.Karakter[d.karakter[d.saya]].Aura)
	end
	nomorKetemu += 1
	chat(false)
	kursorBebas = false
	Pengaturan.tutup()
	Suara.redupkan(1)
	Suara.musik(nil, 1)
	Efek.suara("LawanKetemu")
	task.wait(Kilau.LAMA_TUTUP + 0.02)
	mulai()
	if not d.masuk then
		Kilau.buka()
	end
end
function terima.Latihan(d)
	if laga then
		Tutorial.kabar(d)
	end
end
function terima.Lewati(d)
	Intro.lompat(d.mulai)
end
function terima.Setuju(d)
	Intro.setuju(d)
end

function terima.Status(s)
	if not laga then
		return
	end
	local f = laga.f[s.i]
	local baru = s.nomor ~= f.nomor
	local sayaSendiri = s.i == laga.saya
	local cocok = false
	if sayaSendiri and laga.prediksi then
		local p = laga.prediksi
		cocok = p.state == s.state and p.id == s.id and math.abs(s.t0 - p.t) < 0.6
		if baru then
			laga.prediksi = nil
		elseif jamServer() - p.t < 0.45 and f.state ~= s.state then
			-- status lama (mis. perubahan meter) datang saat prediksi berjalan: jangan mundurkan gerakan
			f.hp, f.postur = s.hp, s.postur
			Layar.status(s.i, s)
			return
		end
	end
	local t0Lokal = f.t0
	for k, v in s do
		if k ~= "i" then
			f[k] = v
		end
	end
	f.varian, f.arah = s.varian, s.arah
	f.id = s.id
	if cocok then
		f.t0 = t0Lokal -- gerakan sudah berjalan sejak tombol ditekan
	elseif baru then
		mainkan(s.i, f, jamServer() - s.t0)
		if s.state == "Tangkis" then
			f.tangkisLalu = s.t0
		end
	end
	Layar.status(s.i, s)
end

function terima.Postur(d)
	if laga then
		laga.f[d.i].postur = d.postur
		Layar.status(d.i, { postur = d.postur })
	end
end

function terima.Pukulan(d)
	if not laga then
		return
	end
	local korban, oleh = laga.wujud[d.i], laga.wujud[d.oleh]
	local rk = laga.badan[d.i].HumanoidRootPart
	local ro = laga.badan[d.oleh].HumanoidRootPart
	local arah = d.arah.Magnitude > 0.01 and d.arah or ro.CFrame.LookVector
	local titik = rk.Position - arah * 1.1 + Vector3.new(0, 0.9 + math.random() * 0.7, 0)
	local R = Config.Rasa
	local kakiPenyerang = ro.Position - Vector3.new(0, Config.Badan.UkuranRoot.Y / 2 + Config.Badan.TinggiPinggul, 0)
	local K = Config.Karakter[laga.karakter[d.oleh]]
	local sinema = d.gerak == "Sinema"
	if sinema and Sinema.aktif then -- badannya sedang terbang atau terlempar: efeknya di letak yang terlihat
		titik = korban.dasar * (korban.gerak:pusat() + Vector3.new(0, 0.6 + math.random() * 0.7, 0)) - arah * 0.8
		kakiPenyerang = oleh.efek:kaki(true)
	end
	local besar = d.gerak == "Berat" or d.gerak == "Jurus" or d.gerak == "Ringan3" or d.gerak == "Eksekusi" or d.gerak == "Ultimate" or d.gerak == "Kembaran" or (sinema and d.akhir)
	local namaOleh, asal = laga.karakter[d.oleh], d.dari or ro.Position
	-- efek khas gerakan, muncul walau meleset
	if Skill.pukul(d, laga.karakter[d.oleh], oleh, kakiPenyerang, ro.CFrame.LookVector) then
		-- efeknya sudah diurus modul Skill
	elseif sinema and Config.dasar(namaOleh) ~= "Jawara" then
		-- tanah pecah, retakan, dan ledakannya sudah diatur koreografinya (Penutup.luau)
	elseif (d.gerak == "Jurus" or (sinema and d.akhir)) and K.Gaya ~= "Melayang" or (d.gerak == "Berat" and K.Gaya == "Berjalan") then
		Efek.tanah(kakiPenyerang + ro.CFrame.LookVector * (K.Gaya == "Berjalan" and 2.2 or 0), d.gerak == "Berat" and 5 or 10, K.Aura)
		if d.gerak == "Berat" then
			Efek.suara("JurusKena", kakiPenyerang, 0.45, laga.karakter[d.oleh])
		end
		Efek.getar(R.GuncangBerat)
	elseif d.gerak == "Jurus" then
		Efek.jeritan(ro.Position + Vector3.new(0, 1.8, 0), ro.CFrame.LookVector, K.Aura)
		Efek.getar(R.GuncangBerat)
	end
	if d.gerak == "Jurus" then
		Efek.suara("JurusKena", kakiPenyerang, nil, laga.karakter[d.oleh])
	elseif sinema then
		Efek.suara(d.akhir and "UltimateAkhir" or "UltimateKena", kakiPenyerang, nil, namaOleh)
	end
	if (d.gerak == "Berat" or d.gerak == "Jurus") and (Config.dasar(laga.karakter[d.oleh]) == "Genderuwo" or Config.dasar(laga.karakter[d.oleh]) == "TungTung" or (Config.dasar(laga.karakter[d.oleh]) == "Pocong" and d.gerak ~= "Berat")) then
		Gerakan.retak(kakiPenyerang + ro.CFrame.LookVector * (Config.dasar(laga.karakter[d.oleh]) == "Pocong" and 0 or 2.4), d.gerak == "Berat" and 4 or 6.5, 4, K.Aura:Lerp(Color3.fromRGB(255, 120, 40), 0.35))
	end
	if d.oleh == laga.saya and (d.hasil == "Kena" or d.hasil == "Armor") then
		local A = laga.angka
		A[1] += 1
		A[2] += d.damage or 0
		A[3] = math.max(A[3], Layar.kombo(d.damage or 0))
	elseif d.i == laga.saya and d.hasil == "Parry" then
		laga.angka[4] += 1
	elseif d.i == laga.saya and d.hasil == "Kena" then
		Layar.putusKombo()
	end
	if d.hasil == "Luput" then
		-- meleset pun harus terasa: suara angin, dan tulisan untuk serangan yang mahal
		if d.akhir and d.gerak ~= "Eksekusi" and not sinema then
			if d.gerak == "Ultimate" then
				Efek.suara("UltimateLuput", asal, nil, namaOleh)
				if namaOleh == "JawaraSlot" then
					Efek.suara("Zonk", asal, 0.8, namaOleh)
				end
				Efek.debu(kakiPenyerang + ro.CFrame.LookVector * 2.5, 1.4)
				if d.oleh == laga.saya then
					Layar.catat("Ultimate meleset", Color3.fromRGB(240, 92, 80))
				else
					Layar.catat("Lolos! Balas sekarang", Color3.fromRGB(255, 226, 140))
				end
			elseif d.gerak == "Jurus" then
				Efek.suara("JurusLuput", asal, nil, namaOleh)
				if d.oleh == laga.saya then
					Layar.catat("Meleset", Color3.fromRGB(214, 206, 192))
				end
			elseif d.gerak ~= "Kembaran" then
				Efek.suara("Luput", asal, d.gerak == "Berat" and 1.2 or 0.8, namaOleh)
			end
		end
		return
	elseif d.hasil == "Sempurna" then
		if d.i == laga.saya then
			Layar.catat("Elak sempurna")
			Efek.suara("ElakSempurna")
		end
		korban:kilat(Color3.fromRGB(190, 210, 255), 0.6, 0.3)
		return
	end
	local stop
	if d.hasil == "Parry" then
		stop = R.HitStopParry
		laga.f[d.i].tangkisLalu = nil -- parry berhasil: boleh langsung parry lagi
		laga.perisai[d.i]:kena(jamServer(), true)
		if d.i == laga.saya then
			Layar.perisaiKena(true)
		end
		Efek.parry(titik, arah)
		Efek.suara("Parry", titik, nil, laga.karakter[d.i])
		Efek.getar(R.GuncangParry)
		Kilau.sentak(0.3, -0.5, Color3.fromRGB(255, 240, 206), 0.32)
		if d.i == laga.saya then
			Kilau.kilat(Color3.fromRGB(255, 232, 180), 0.28, 0.22)
		end
		Efek.zoom(-6)
		if d.i == laga.saya then
			Layar.catat("Parry", Color3.fromRGB(255, 226, 140))
		elseif d.oleh == laga.saya then
			Layar.catat("Diparry", Color3.fromRGB(240, 92, 80))
		end
	elseif d.hasil == "Blok" then
		stop = R.HitStopRingan * 0.7
		laga.perisai[d.i]:kena(jamServer())
		if d.i == laga.saya then
			Layar.perisaiKena()
		end
		Efek.blok(titik, arah)
		Efek.suara("Tangkis", titik, nil, laga.karakter[d.i])
		Efek.getar(R.GuncangRingan * 0.6)
		korban.gerak:sentak(0.5)
	else
		stop = sinema and R.HitStopUltimate or besar and R.HitStopBerat or R.HitStopRingan
		if d.balas then -- memukul lawan yang sedang menyerang atau baru meleset
			stop *= 1.35
			Efek.suara("Balasan", titik)
			Efek.bintang(titik, Color3.fromRGB(255, 196, 92), 9, 0.26)
			if d.oleh == laga.saya then
				Layar.catat("Balasan!", Color3.fromRGB(255, 196, 92))
			end
		end
		Efek.kena(titik, arah, besar, K.Aura)
		Skill.kena(d, laga.karakter[d.oleh], titik, K.Aura)
		Efek.suara(besar and "KenaBerat" or "Kena", titik, nil, laga.karakter[d.i])
		Efek.getar(sinema and d.akhir and R.GuncangUltimate or besar and R.GuncangBerat or R.GuncangRingan)
		if besar then
			Efek.zoom(-5)
			Kilau.sentak(0.2, -0.15, nil, 0.22)
		end
		if d.i == laga.saya then
			Kilau.tepi(Color3.fromRGB(190, 24, 26), besar and 0.5 or 0.26)
		end
		if sinema and d.akhir then
			Kilau.kilat(K.Aura:Lerp(Color3.new(1, 1, 1), 0.6), 0.45, 0.4)
			Kilau.garisLaju(K.Aura, 0.5)
		end
		korban:kilat(d.hasil == "Armor" and Color3.fromRGB(255, 190, 90) or Color3.fromRGB(255, 240, 230), 0.65, 0.14)
		korban.gerak:sentak(besar and 1.2 or 0.7)
	end
	korban:beku(stop)
	if d.gerak == "Kembaran" then
		local k = laga.kembar and laga.kembar[d.oleh]
		if k then
			k.wujud:beku(stop)
		end
	elseif not d.dari then -- benda terbang: pelemparnya tidak ikut tertahan
		oleh:beku(stop)
	end
	-- terdorong
	if d.i == laga.saya and d.dorong ~= 0 and (d.hasil == "Kena" or d.hasil == "Blok") then
		laga.gerak:dorong(d.arah, d.dorong * R.JarakDorong * (d.hasil == "Blok" and 0.5 or 1), R.LamaDorong, jamServer() + stop)
	end
end

function terima.Lempar(d)
	if laga then
		local oleh = laga.wujud[d.i]
		d.rupa = oleh and oleh.nama -- warna benda terbangnya mengikuti skin
		Skill.lempar(d, 0.9)
	end
end
function terima.LemparHabis(d)
	Skill.lemparHabis(d)
end

-- KEMBARAN TUYUL: wujud kedua yang tembus pandang. Letaknya dihitung dengan rumus yang sama seperti di server
function wujudKembaran(i)
	laga.kembar = laga.kembar or {}
	local k = laga.kembar[i]
	if not k then
		local p = Instance.new("Part")
		p.Name = "BadanKembaran"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		p.Size = Config.Badan.UkuranRoot
		p.CFrame = laga.badan[i].HumanoidRootPart.CFrame
		p.Parent = workspace
		k = { part = p, wujud = Wujud.baru(laga.wujud[i] and laga.wujud[i].nama or "Tuyul", p) }
		k.wujud:pudar(0.32)
		k.wujud:sembunyi(true)
		laga.kembar[i] = k
	end
	return k
end
local function langkahKembaran(now, dt)
	for i, k in laga.kembar or {} do
		local d = k.data
		if d then
			local tuan, lawan = laga.badan[i]:FindFirstChild("HumanoidRootPart"), laga.badan[3 - i]:FindFirstChild("HumanoidRootPart")
			if now >= d.habis + 0.6 or not (tuan and lawan) then -- kabar buyarnya tidak pernah datang
				k.data = nil
				k.wujud:sembunyi(true)
				continue
			end
			if now < d.serang then
				d.maju = math.min((d.maju or 0) + dt, 0.5)
				while d.maju > 0 do
					local s = math.min(d.maju, 1 / 30)
					Aturan.langkahKembaran(d, tuan.Position, lawan.Position, s, d.jarak)
					d.maju -= s
				end
			end
			local ke = Vector3.new(lawan.Position.X, d.pos.Y, lawan.Position.Z)
			if (ke - d.pos).Magnitude > 0.1 then
				k.part.CFrame = CFrame.lookAt(d.pos, ke)
			end
			if not d.cakar and now >= d.serang - 0.21 then
				d.cakar = true
				k.wujud:main("Ringan1", { Kena = { 0.21 }, Selesai = 0.5, Blend = 0.08 })
				Efek.suara("Ringan1", d.pos, nil, "Tuyul")
			end
			k.wujud:langkah(dt)
		end
	end
end
function terima.Kembaran(d)
	if not laga then
		return
	end
	local k = wujudKembaran(d.i)
	if d.muncul then
		d.maju = math.clamp(jamServer() - d.t0, 0, 0.4)
		k.data = d
		k.part.CFrame = CFrame.lookAlong(d.pos, laga.badan[d.i].HumanoidRootPart.CFrame.LookVector)
		k.wujud:letakkan(k.part.CFrame)
		k.wujud:letakkan(nil)
		k.wujud:berhenti(0.01)
		k.wujud:sembunyi(false)
		k.wujud:pudar(0.32)
		k.wujud:kilat(Config.Karakter.Tuyul.Emas, 0.7, 0.35)
		Skill.kepul(d.pos)
		Efek.suara("JurusKena", d.pos, nil, "Tuyul")
	elseif k.data and k.data.nomor == d.nomor then
		local pos = k.data.pos
		k.data = nil
		k.wujud:sembunyi(true)
		Skill.kepul(pos)
		Skill.koin(pos, d.sebab == "Dipukul" and 8 or 4, 0.8)
		Efek.suara("KembaranBuyar", pos, d.sebab == "Habis" and 0.6 or 1, "Tuyul")
		if d.sebab == "Dipukul" and d.i ~= laga.saya then
			Layar.catat("Kembaran buyar", Config.Karakter.Tuyul.Emas)
		end
	end
end

-- hanya datang kalau server sudah memastikan ultimate-nya masuk
function terima.Sinema(d)
	if not laga then
		return
	end
	laga.habis = d.habis
	laga.prediksi = nil
	Sinema.mulai({ saya = laga.saya, oleh = d.oleh, t0 = d.t0, sampai = d.sampai, cf = d.cf, jatuh = d.jatuh, karakter = laga.karakter, wujud = laga.wujud, pusat = laga.pusat, gerak = laga.gerak }, jamServer())
end

function terima.Ulang(d)
	Hasil.mauUlang(d.oleh == pemain.UserId)
end
function terima.UlangBatal()
	if ulangMenunggu then
		ulangMenunggu = false
		keLobi()
		Kilau.buka()
	end
end

function terima.Efek(d)
	if not laga then
		return
	end
	local r = laga.badan[d.i].HumanoidRootPart
	if d.jenis == "Pecah" then
		Efek.suara("PosturPecah", r.Position)
		Efek.kena(r.Position + Vector3.new(0, 1, 0), Vector3.yAxis, true, Color3.fromRGB(255, 200, 90))
		Efek.getar(Config.Rasa.GuncangBerat)
		laga.wujud[d.i]:kilat(Color3.fromRGB(255, 190, 80), 0.8, 0.5)
		if d.i ~= laga.saya then
			Layar.umumkan("", "Perisai lawan pecah, serang sekarang!", 1.8, nil)
			Kilau.kilat(Color3.fromRGB(255, 206, 110), 0.3, 0.3)
		else
			Layar.catat("Perisaimu pecah!", Color3.fromRGB(240, 92, 80))
		end
	elseif d.jenis == "Luka" then
		Skill.tikLuka(r.Position + Vector3.new(0, 0.8, 0))
		laga.wujud[d.i]:kilat(Color3.fromRGB(190, 60, 200), 0.4, 0.22)
		if d.i == laga.saya and not laga.nonton then
			Kilau.tepi(Color3.fromRGB(96, 16, 110), 0.55)
		end
	elseif d.jenis == "Tinta" then
		if d.i == laga.saya and not laga.nonton then
			Layar.tinta(d.lama)
		end
	elseif d.jenis == "Bakar" then
		Skill.tikBakar(r.Position + Vector3.new(0, 0.6, 0))
		laga.wujud[d.i]:kilat(Color3.fromRGB(255, 150, 60), 0.35, 0.2)
	elseif d.jenis == "Eksekusi" then
		Efek.zoom(-14)
		if d.tamat then
			Layar.umumkan("", "EKSEKUSI", 1.6, Color3.fromRGB(214, 56, 48))
			Kilau.sentak(0.35, -0.8, nil, 1.6)
			Kilau.tepi(Color3.fromRGB(150, 12, 16), 0.9)
		end
	end
end

function terima.Muncul(d)
	if not laga then
		return
	end
	local r = laga.badan[d.i].HumanoidRootPart
	local warna = Config.Karakter[laga.karakter[d.i]].Aura
	if d.i == laga.saya then
		laga.gerak:pindah(d.cf)
	end
	task.delay(0.12, function()
		if r.Parent then
			Efek.asap(d.cf.Position, warna)
			if laga and Config.dasar(laga.karakter[d.i]) == "Pocong" then
				Efek.suara("MunculTanah", d.cf.Position, nil, "Pocong")
			end
		end
	end)
end

function terima.Ronde(d)
	if not laga then
		return
	end
	if d.fase == "Siap" then
		Sinema.batal()
		Skill.bersih()
		laga.fase = "Siap"
		laga.habis = nil
		for i, p in laga.perisai do
			p:utuh()
			laga.f[i].tangkisLalu = nil
		end
		Layar.perisaiUtuh()
		if d.masuk then
			local l = laga
			Intro.mulai({
				saya = l.saya, karakter = l.karakter, nama = l.nama, wujud = l.wujud, pusat = l.pusat, mulai = d.mulai, bot = not l.duaPemain,
				turun = function() -- kamera mulai turun ke belakang pemain
					if laga ~= l then
						return
					end
					Layar.hudMasuk()
					Suara.musik("MusikDuel", 2.5)
					cekSentuh()
					task.delay(0.3, function()
						if laga == l and l.fase == "Siap" then
							Layar.umumkan("RONDE 1", "", 0.95)
							Efek.suara("Ronde")
						end
					end)
				end,
			})
			return
		end
		if d.awal then
			Layar.tirai(function()
				if laga then
					laga.gerak:pindah(d.awal[laga.saya])
					Kamera.mode = "Laga"
					local l = d.awal[laga.saya].LookVector
					Kamera.yaw = math.atan2(-l.X, -l.Z)
					Kamera.reset()
				end
			end)
		end
		task.delay(1.5, function()
			if laga and laga.fase == "Siap" then
				local akhir = d.ronde >= Config.Umum.RondeMenang * 2 - 1
				Layar.umumkan(akhir and "RONDE PENENTU" or "RONDE " .. d.ronde, "", 1.1, akhir and Color3.fromRGB(214, 62, 50) or nil)
				Efek.suara(akhir and "RondePenentu" or "Ronde")
			end
		end)
		Suara.redupkan(1, 1.2)
		Suara.musik(d.ronde >= Config.Umum.RondeMenang * 2 - 1 and "MusikPenentu" or "MusikDuel", 2)
	elseif d.fase == "Main" then
		laga.fase = "Main"
		laga.habis = d.habis
		Intro.selesai()
		Layar.umumkan("MULAI", "", 0.6, Color3.fromRGB(226, 160, 54), true)
		Kilau.kilat(Color3.fromRGB(255, 214, 140), 0.3, 0.35)
		Kilau.garisLaju(Color3.fromRGB(226, 160, 54), 0.5)
		Efek.suara("Mulai")
		if tahanF then
			Minta:FireServer("Tangkis")
		end
	elseif d.fase == "Akhir" then
		laga.fase = "Akhir"
		laga.habis = nil
		if laga.f[1].hp > 0 and laga.f[2].hp > 0 then -- tidak ada yang tumbang: waktunya habis
			Efek.suara("WaktuHabis")
		else
			Efek.suara("PukulanTerakhir")
			Suasana.sorak()
		end
		Suara.redupkan(0.35, 0.3)
		if d.pemenang then -- pukulan penutup: dunia memucat sesaat
			Kilau.sentak(0.35, -0.85, nil, d.tamat and 1.1 or 0.7)
			Kilau.kilat(Color3.new(1, 1, 1), d.tamat and 0.55 or 0.35, 0.35)
			Efek.zoom(-9)
			Efek.getar(d.tamat and 1.2 or 0.8)
		end
		local menang = d.pemenang == laga.saya
		for k = 1, 2 do
			Layar.status(k, { menang = d.skor[k] })
		end
		task.delay(0.5, function()
			if laga and not d.tamat then
				local judul = d.pemenang == nil and "Seri" or menang and (d.tamat and "Kamu menang" or "Ronde dimenangkan") or (d.tamat and "Kamu kalah" or "Ronde hilang")
				Efek.suara(d.pemenang == nil and "RondeSeri" or menang and "RondeMenang" or "RondeKalah")
				if laga.nonton then
					judul = d.pemenang and laga.nama[d.pemenang] .. " menang" or "Seri"
				end
				Layar.umumkan(judul, d.skor[laga.saya] .. " – " .. d.skor[3 - laga.saya], 2.6, menang and Color3.fromRGB(218, 160, 62) or nil)
			end
		end)
		if d.tamat then
			if laga.nonton then
				Layar.umumkan(string.upper(laga.nama[d.pemenang]) .. " MENANG", "", 4, Color3.fromRGB(218, 160, 62))
				local l = laga
				task.delay(5, function()
					if laga == l then
						Menu:FireServer("Keluar")
					end
				end)
				return
			end
			task.delay(1.1, function()
				if laga and laga.fase == "Akhir" then
					Sinema.batal()
					Kamera.mode = "Akhir"
					laga.pemenang = d.pemenang -- mouse dilepas sejak layar hasil
					Kamera.hadap = laga.wujud[d.pemenang].dasar.LookVector
					Kamera.lembut = 1
					-- cahaya pengisi di depan pemenang supaya wajahnya terbaca di malam gelap
					local terang = Efek.titik(laga.wujud[d.pemenang].dasar.Position + Kamera.hadap * 6 + Vector3.new(0, 3.4, 0))
					terang.Name = "CahayaPemenang"
					local lp = Instance.new("PointLight")
					lp.Color, lp.Range, lp.Brightness, lp.Shadows = Color3.fromRGB(255, 232, 206), 17, 0, false
					lp.Parent = terang
					TweenService:Create(lp, TweenInfo.new(0.9), { Brightness = 1.9 }):Play()
					laga.terang = terang
					Kamera.naikAkhir = Config.Karakter[laga.karakter[d.pemenang]].Gaya == "Melayang" and 1.3 or 0
					Layar.tutupHud()
					Suara.redupkan(1)
					Suara.musik(menang and "MusikMenang" or "MusikKalah", 1.2)
					Hasil.tampil({ menang = menang, karakter = laga.karakter[d.pemenang], angka = laga.angka, duaPemain = laga.duaPemain, hadiah = d.hadiah })
				end
			end)
		end
	end
end

function terima.Tamat(d)
	if not laga then
		return
	end
	local l = laga
	l.selesai = true
	Intro.selesai()
	Sinema.batal()
	if d.keluar and not l.keluarSendiri then
		Efek.suara("LawanKeluar")
		local h = d.hadiah
		Layar.umumkan("LAWAN KELUAR", h and h.jumlah > 0 and "+" .. h.jumlah .. " koin" or "", 2)
		task.wait(1.9)
	end
	Efek.suara("Sapu")
	local function bereskan()
		for _, w in l.wujud do
			w:hancur()
		end
		for _, p in l.perisai do
			p:hancur()
		end
		for _, k in l.kembar or {} do
			k.wujud:hancur()
			k.part:Destroy()
		end
		if l.terang then
			l.terang:Destroy()
		end
		if laga == l then
			laga = nil
		end
	end
	if d.ulang then -- tanding ulang: tirai tetap tertutup sampai pertandingan barunya datang
		Kilau.tutup()
		tungguLaga()
		task.wait(Kilau.LAMA_TUTUP + 0.02)
		bereskan()
		Hasil.tutup()
		Skill.bersih()
		return
	end
	Kilau.tirai(function()
		bereskan()
		keLobi()
	end)
end

-- kabar bisa datang sebelum Laga siap; proses berurutan
local antreKabar, sedang = {}, false
Kabar.OnClientEvent:Connect(function(nama, d)
	table.insert(antreKabar, { nama, d })
	if sedang then
		return
	end
	sedang = true
	while #antreKabar > 0 do
		local k = table.remove(antreKabar, 1)
		local fn = terima[k[1]]
		if fn then
			local ok, galat = xpcall(fn, debug.traceback, k[2])
			if not ok then
				warn("[SetanDuel] " .. k[1] .. ": " .. tostring(galat))
			end
		end
	end
	sedang = false
end)

------------------------------------------------------------------ tiap frame
RunService.PreSimulation:Connect(function(dt)
	for _, t in tampil do
		t.wujud:langkah(dt)
	end
	if not laga then
		return
	end
	local now = jamServer()
	local f = laga.f[laga.saya]
	local lawanBadan = laga.badan[3 - laga.saya]:FindFirstChild("HumanoidRootPart")
	local sayaBadan = laga.badan[laga.saya]:FindFirstChild("HumanoidRootPart")
	if not (lawanBadan and sayaBadan) then
		return
	end
	-- keadaan yang selesai sendiri tidak perlu menunggu server
	if (f.state == "Serang" or f.state == "Elak") and now >= f.sampai then
		f.state, f.id, f.sampai = "Bebas", nil, math.huge
	end
	local arah = laga.fase == "Main" and not laga.nonton and arahInput() or Vector3.zero
	if f.state ~= "Bebas" and f.state ~= "Tangkis" then
		arah = Vector3.zero
	end
	-- lompatan Pocong: melaju saat di udara, tertahan saat menapak
	local w = laga.wujud[laga.saya]
	laga.gerak.denyut = Config.Karakter[f.karakter].Gaya == "Lompat" and (w.gerak.menapak and 0.72 or 1.2) or 1
	laga.gerak:langkah(dt, now, f, arah, lawanBadan.Position, Kamera.kunci or f.state ~= "Bebas")
	-- suara khas sesekali, dan detak jantung saat nyawamu tipis
	if laga.fase == "Main" then
		for i in laga.wujud do
			laga.diam = laga.diam or { now + 5 + math.random() * 5, now + 9 + math.random() * 6 }
			if now >= laga.diam[i] then
				laga.diam[i] = now + 10 + math.random() * 9
				if laga.f[i].state == "Bebas" then
					Efek.suara("Diam", laga.badan[i].HumanoidRootPart.Position, nil, laga.karakter[i])
				end
			end
		end
		if f.hp > 0 and f.hp <= 30 and now >= (laga.detak or 0) then
			laga.detak = now + 0.62 + 0.4 * f.hp / 30
			Efek.suara("NyawaTipis")
		end
	end
	langkahKembaran(now, dt)
	for i, wj in laga.wujud do
		local fi = laga.f[i]
		local hidup = laga.fase == "Main" and fi.state ~= "Kalah"
		wj.skill:tanda(hidup and now < (fi.bakarSampai or 0), hidup and now < (fi.lambatSampai or 0))
		wj:langkah(dt)
		laga.perisai[i]:langkah(dt, now, fi, wj.dasar, hidup and not Sinema.aktif)
		for _, j in wj.gerak:ambilJejak() do
			local r = laga.badan[i]:FindFirstChild("HumanoidRootPart")
			if r and laga.f[i].state == "Bebas" then
				local kaki = r.Position - Vector3.new(0, Config.Badan.UkuranRoot.Y / 2 + Config.Badan.TinggiPinggul, 0)
				if j.sisi == "Lepas" then
					Efek.suara("Lompat", kaki, j.kuat, laga.karakter[i])
				else
					wj.efek:jejak(kaki, j.kuat)
					Efek.suara("Langkah", kaki, j.kuat, laga.karakter[i])
				end
			end
		end
		if Config.Karakter[laga.karakter[i]].Gaya == "Melayang" and fi.state == "Bebas" and hidup and wj.v.Magnitude > 4 and now >= (laga.melayang or 0) then
			laga.melayang = now + 0.34
			local kaki = wj.efek:kaki()
			wj.efek:jejak(kaki, 0.7)
			Efek.suara("Langkah", kaki, 1, laga.karakter[i])
		end
	end
end)

RunService:BindToRenderStep("SetanKamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if laga then
		Intro.langkah(jamServer())
		Sinema.langkah(jamServer())
		Kamera.mouse(UserInputService.MouseEnabled and jendelaAktif and not kursorBebas and not Pengaturan.terbuka and not laga.selesai and not laga.pemenang and not laga.nonton and not GuiService.MenuIsOpen)
		Pengaturan.keadaan(laga.fase ~= "Akhir" and not Intro.aktif and not laga.nonton, kursorBebas)
		Grafik.awas = jendelaAktif and laga.fase == "Main"
		local a = laga.wujud[laga.saya].dasar
		local b = laga.wujud[3 - laga.saya].dasar
		local pa = Vector3.new(a.Position.X, laga.pusat.Y + 3.15, a.Position.Z)
		local pb = Vector3.new(b.Position.X, laga.pusat.Y + 3.15, b.Position.Z)
		if Kamera.mode == "Akhir" and laga.pemenang and laga.pemenang ~= laga.saya then
			pa, pb = pb, pa
		end
		Kamera.langkah(dt, pa, pb, laga.pusat)
		Layar.tiapFrame(jamServer(), laga.f[laga.saya], laga.habis, dt)
		Layar.kunci(Kamera.kunci and laga.fase == "Main" and not Sinema.aktif and laga.wujud[3 - laga.saya]:bagianSendi("UpperTorso") or nil)
	else
		Grafik.awas = false
		rapikanDaftar()
		Pengaturan.keadaan(false, false, not pindah and not ulangMenunggu and not Lemari.aktif and (tempat == "Menu" or Lobi.hp)) -- PC di lobi sudah punya tombol SETTINGS; di Wardrobe tempatnya dipakai tombol keluar
		if tempat == "Menu" then
			Kamera.mouse(false) -- tiap frame: di menu kursor harus selalu bebas
			Kamera.langkah(dt)
		elseif UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			Kamera.mouse(false) -- lobi: kunci tengah sisa duel tidak boleh tertinggal. Geser kamera klik kanan memakai mode lain, jadi tetap jalan
		end
	end
end)

Intro.pasang(function()
	Minta:FireServer("Lewati")
end)
Pembuka.mulai(function() -- menu terbuka: karakter tampil dengan adegan masuknya
	if laga then
		return
	end
	Kilau.kilat(Color3.fromRGB(255, 190, 120), 0.18, 0.7)
end)
task.spawn(keLobi)
-- muat model & suara di latar belakang supaya tidak ada bagian badan yang telat muncul
task.spawn(function()
	task.spawn(Suara.siapkan)
	Suara.alam(function()
		return Peta.pusat
	end)
	local w = ReplicatedStorage:WaitForChild("ModelKarakter", 15)
	if w then
		local perlu = {}
		for _, d in w:GetDescendants() do
			if d:IsA("MeshPart") or d:IsA("SurfaceAppearance") then
				table.insert(perlu, d)
			end
		end
		local n = 0
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(perlu, function()
				n += 1
				Pembuka.maju(n / math.max(#perlu, 1))
			end)
		end)
	end
	Pembuka.maju(1)
	task.spawn(Panel.panaskan)
	-- gambar efek dan toko, lalu badan ber-skin: supaya sudah siap saat pertama kali muncul
	pcall(function()
		local Gambar = require(script.Parent.Gambar)
		local daftar = {}
		for _, nama in { "Maung", "Cakar", "Pijakan", "PanelToko" } do
			table.insert(daftar, Gambar.id(nama))
		end
		for nama in Config.GambarBawaan do
			if string.sub(nama, 1, 9) ~= "IkonBesar" then -- hanya untuk pembukaan di PC, dimuat oleh Panel.panaskan
				table.insert(daftar, Gambar.id(nama))
			end
		end
		game:GetService("ContentProvider"):PreloadAsync(daftar)
	end)
	-- PEMANASAN TEKSTUR: tekstur badan baru benar-benar dimuat saat badannya digambar. Tanpa ini, karakter yang pertama kali muncul
	-- di adegan masuk tampak putih polos beberapa detik. Tiap karakter ditaruh sebentar di bawah lantai, tepat di arah pandang kamera.
	-- Skin: hanya yang sedang dipakai pemain ini. Skin lain dimuat saat dilihat di Wardrobe, skin lawan saat lawannya ditemukan (lihat panaskan).
	local semua = {}
	for _, id in Config.Urutan do
		local r = Config.rupa(id, pemain:GetAttribute("Skin"))
		table.insert(semua, id)
		if r ~= id then
			table.insert(semua, r)
		end
	end
	for _, id in semua do
		panaskan(id)
	end
	Potret.panaskan() -- gambar kartu untuk Shop dan Wardrobe: terakhir, supaya tidak berebut dengan tekstur duel
	-- TEKSTUR GAGAL DIMUAT (koneksi ke Roblox sempat putus): diminta ulang beberapa kali, lalu dipasang lagi ke badan yang sedang tampil
	local CP = game:GetService("ContentProvider")
	local gambar = {}
	for _, d in w and w:GetDescendants() or {} do
		local ok, id = pcall(function()
			return d:IsA("SurfaceAppearance") and d.ColorMap or d:IsA("StringValue") and d.Value or nil
		end)
		if ok and type(id) == "string" and id:find("%d") then
			gambar[id] = true
		end
	end
	for putaran = 1, 8 do
		local gagal, ada = {}, false
		for id in gambar do
			local ok, st = pcall(function()
				return CP:GetAssetFetchStatus(id)
			end)
			if ok and (st == Enum.AssetFetchStatus.Failure or st == Enum.AssetFetchStatus.TimedOut) then
				gagal[id], ada = true, true
			end
		end
		if ada then
			local daftar = {}
			for id in gagal do
				table.insert(daftar, id)
			end
			pcall(function()
				CP:PreloadAsync(daftar)
			end)
			for _, tempat in { w, workspace, pemain:WaitForChild("PlayerGui") } do
				for _, d in tempat:GetDescendants() do
					if d:IsA("MeshPart") and gagal[d.TextureID] then -- versi HP dan potret kecil
						local id = d.TextureID
						d.TextureID = ""
						d.TextureID = id
					elseif d:IsA("SurfaceAppearance") then
						local ok, id = pcall(function()
							return d.ColorMap
						end)
						if ok and gagal[id] then
							local baru = d:Clone()
							baru.Parent = d.Parent
							d:Destroy()
						end
					end
				end
			end
		end
		task.wait(putaran < 4 and 5 or 15)
	end
end)
