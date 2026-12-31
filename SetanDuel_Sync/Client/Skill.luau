--!nonstrict
--[[
	SKILL — senjata di tangan dan tampilan skill khas tiap karakter (dan skin yang punya efek sendiri),
	plus api dan santet yang menempel di badan korban. Semua hanya tampilan; kena atau tidak tetap diputuskan server.
	Waktu mengikuti gerakan: p = 1 tepat saat pukulan pertama, 2 pukulan kedua, dan seterusnya.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local AlatSpec = require(Shared.AlatSpec)
local RigSpec = require(Shared.RigSpec)
local Efek = require(script.Parent.Efek)
local Gambar = require(script.Parent.Gambar)
local Slot = require(script.Parent.Slot)
local Kantor = require(script.Parent.Kantor)
local Naga = require(script.Parent.Naga)
local Rudal = require(script.Parent.Rudal)
local Skill = {}
Skill.__index = Skill

local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local FAJAR = Color3.fromRGB(255, 196, 132) -- warna neon: lebih hangat supaya tidak tampak kehijauan
local EMAS, API, KEMBANG = Color3.fromRGB(255, 220, 140), Color3.fromRGB(255, 138, 48), Color3.fromRGB(236, 88, 142)
local PUTIH = Color3.new(1, 1, 1)
local JAUH = CF(0, -500, 0)
local ASAP, NYALA = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/fire_main.dds"

local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end

local function polos(induk, bentuk, ukuran, warna, bahan, tembus)
	local p = Instance.new("Part")
	p.Shape = bentuk
	p.Size = ukuran
	p.Color = warna
	p.Material = bahan or Enum.Material.Neon
	p.Transparency = tembus or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = JAUH
	p.Parent = induk
	return p
end

------------------------------------------------------------------ alat 3D (keris, boneka, jarum)
local GANTI = { Keris = Color3.fromRGB(150, 152, 162), Boneka = Color3.fromRGB(186, 150, 100), Jarum = Color3.fromRGB(210, 212, 222), Pentungan = Color3.fromRGB(158, 100, 56), Kentongan = Color3.fromRGB(190, 156, 92) }
local function alat(nama, induk, skala)
	local g = ReplicatedStorage:FindFirstChild("ModelKarakter")
	g = g and g:FindFirstChild("AlatSkill")
	local asal = g and g:FindFirstChild(nama, true)
	local sp = AlatSpec[nama]
	local p
	if asal and asal:IsA("MeshPart") then
		p = asal:Clone()
		p:ClearAllChildren()
		p.Color = nama == "Keris" and Color3.fromRGB(176, 176, 184) or PUTIH -- warnanya sudah ada di titik mesh
	else
		p = Instance.new("Part")
		p.Color = GANTI[nama] or PUTIH
	end
	p.Name = "Alat" .. nama
	p.Material = nama == "Boneka" and Enum.Material.Fabric or Enum.Material.SmoothPlastic
	p.Size = sp.Ukuran * skala
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CFrame = JAUH
	p.Parent = induk
	local geser = CF(sp.Pusat * skala)
	return function(cf, tembus)
		p.CFrame = cf and cf * geser or JAUH
		if tembus then
			p.Transparency = tembus
		end
	end, p
end
Skill.alat = alat

local function jejakPada(induk, a, b, warna, aura)
	local p = polos(induk, Enum.PartType.Block, V3(0.1, 0.1, 0.1), warna, Enum.Material.SmoothPlastic, 1)
	p.Name = "JejakSenjata"
	local x, y = Instance.new("Attachment"), Instance.new("Attachment")
	x.Position, y.Position = a, b
	x.Parent, y.Parent = p, p
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1 = x, y
	t.Lifetime = 0.1
	t.MinLength = 0.05
	t.LightEmission = 0.3
	t.Color = ColorSequence.new(warna:Lerp(PUTIH, 0.45), aura)
	t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.74), NumberSequenceKeypoint.new(1, 1) })
	t.WidthScale = NumberSequence.new(1, 0.5)
	t.Enabled = false
	t.Parent = p
	return p, t
end

------------------------------------------------------------------ pasang di satu wujud
function Skill.baru(w)
	local self = setmetatable({}, Skill)
	self.w = w
	self.nama = w.nama
	self.jejak = {}
	self.t = math.random() * 5
	self.lalu = 0
	self.K = Config.Karakter[w.nama]
	self.asli = Config.dasar(w.nama) -- skin memakai alat karakter aslinya
	local s = w.spec
	self.genggam = (s.Pusat.RightHand - s.Sendi.RightHand).Magnitude -- pergelangan -> tengah telapak
	if self.asli == "Dukun" then
		self.genggam *= 0.85
		self.keris, self.kerisPart = alat("Keris", w.model, 1.12)
		self.boneka = alat("Boneka", w.model, 1.05)
		self.jarum = alat("Jarum", w.model, 1.15)
		self.boneka(nil)
		self.jarum(nil)
		self.jejakPart, self.jejak[1] = jejakPada(w.model, V3(0, 0.5, 0), V3(0, 2.1, 0), Color3.fromRGB(226, 226, 240), self.K.Aura)
	elseif self.asli == "TungTung" then
		self.tulang = w.model:FindFirstChild("Bat", true)
		if self.tulang and self.tulang:IsA("Bone") then
			self.balik = self.tulang:GetAttribute("Letak"):Inverse()
		else -- model belum ada: pentungan pengganti
			self.tulang = nil
			self.pentung = polos(w.model, Enum.PartType.Block, V3(0.45, 2.7, 0.45), Color3.fromRGB(150, 92, 50), Enum.Material.Wood)
		end
		self.jejakPart, self.jejak[1] = jejakPada(w.model, V3(0, 0.6, 0), V3(0, 2.45, 0), Color3.fromRGB(235, 180, 120), self.K.Aura)
	end
	return self
end

-- letak sendi di dunia
function Skill:sendi(j)
	return self.w.dasar * self.w.gerak:letak(j)
end
function Skill:telapak(j)
	return self:sendi(j) * CF(0, -self.genggam, 0)
end
function Skill:mulut()
	return self:sendi("Head") * CF(0, 0.42, -0.5)
end
function Skill:depan()
	return self.w.dasar.LookVector
end
function Skill:lantai()
	return (self.w.dasar * CF(0, self.w.spec.Bawah + 0.08, 0)).Position
end
function Skill:sasaran() -- dada lawan (atau titik di depan kalau tidak ada lawan)
	local l = self.w.lawan
	if l and l.dasar and l.akar.Parent then
		return (l.dasar * CF(0, 1, 0)).Position
	end
	return (self.w.dasar * CF(0, 1, -7)).Position
end

------------------------------------------------------------------ potongan efek
local function gelombangMaju(asal, arah, jarak, warna, lama, besar) -- cincin tenaga yang melaju
	for i = 0, Efek.padat < 1 and 1 or 2 do
		task.delay(i * 0.06, function()
			Efek.cincin(CFrame.lookAlong(asal, arah), besar * (0.5 - i * 0.1), warna, lama, 0.25 + i * 0.2, arah * jarak * (1 - i * 0.12))
		end)
	end
end
local function lampu(pos, warna, kuat, jarak, lama)
	local p = Efek.titik(pos)
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range = warna, kuat, jarak
	l.Parent = p
	TweenService:Create(l, TweenInfo.new(lama), { Brightness = 0 }):Play()
	Debris:AddItem(p, lama + 0.05)
end
local function api(pos, jumlah)
	Efek.semburan(pos, { tekstur = NYALA, umur = 0.75, laju = 9, sebar = 60, arah = Vector3.yAxis, besar = 1.7, akhir = 0.3, tembus = 0.15, warna = API, jumlah = jumlah, jatuh = 9, hambat = 3 })
	Efek.semburan(pos, { umur = 0.8, laju = 17, sebar = 180, besar = 0.3, warna = EMAS, jumlah = jumlah, jatuh = 6, hambat = 3 })
end
local function asapGaib(pos, warna) -- asap tipis dan gelap, tidak menutupi petarung
	Efek.semburan(pos, { tekstur = ASAP, umur = 0.9, laju = 6, sebar = 180, besar = 0.8, akhir = 2.6, tembus = 0.66, warna = warna:Lerp(Color3.new(0.12, 0.04, 0.14), 0.55), jumlah = 10, jatuh = 2.5, terang = 0, pengaruh = 0.4 })
	Efek.semburan(pos, { umur = 0.6, laju = 9, sebar = 180, besar = 0.28, warna = warna, jumlah = 10, jatuh = 4 })
end
local function tiangCahaya(pos, warna, lama)
	-- sorot lembut: terang di tengah, memudar ke tepi, ke atas, dan ke lantai
	local TINGGI = 20
	local p = Efek.titik(pos + V3(0, TINGGI / 2 - 0.6, 0))
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(8, TINGGI)
	g.LightInfluence = 0
	g.Brightness = 1.6
	g.Adornee = p
	local grup = Instance.new("CanvasGroup")
	grup.BackgroundTransparency = 1
	grup.Size = UDim2.fromScale(1, 1)
	grup.GroupTransparency = 0.15
	local tegak = Instance.new("UIGradient")
	tegak.Rotation = 90
	tegak.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.55, 0.35), NumberSequenceKeypoint.new(0.93, 0), NumberSequenceKeypoint.new(1, 1) })
	tegak.Parent = grup
	for i, r in { 1, 0.34 } do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = warna:Lerp(Color3.new(1, 1, 1), i == 1 and 0.1 or 0.6)
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Position = UDim2.fromScale(0.5, 0)
		f.Size = UDim2.fromScale(r, 1)
		local datar = Instance.new("UIGradient")
		datar.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.9), NumberSequenceKeypoint.new(0.5, i == 1 and 0.62 or 0.6), NumberSequenceKeypoint.new(0.75, 0.9), NumberSequenceKeypoint.new(1, 1) })
		datar.Parent = f
		f.Parent = grup
		TweenService:Create(f, TweenInfo.new(lama, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromScale(r * 0.15, 1) }):Play()
	end
	TweenService:Create(grup, TweenInfo.new(lama, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { GroupTransparency = 1 }):Play()
	grup.Parent = g
	g.Parent = p
	Debris:AddItem(p, lama + 0.05)
	lampu(pos + V3(0, 4, 0), warna, 6, 26, lama)
end
Skill.tiangCahaya = tiangCahaya
local function cincinLantai(pos, r, warna, lama)
	Efek.gelombang(pos, r, warna, lama, 0.74)
end

------------------------------------------------------------------ koin gaib (Tuyul): kepingan emas yang memantul di tanah, dipakai ulang
local EMASKOIN = Color3.fromRGB(255, 196, 64)
local koinHidup, koinDiam, putarKoin = {}, {}, nil
local function langkahKoin(dt)
	for i = #koinHidup, 1, -1 do
		local k = koinHidup[i]
		k.t += dt
		if k.t >= k.umur then
			table.remove(koinHidup, i)
			k.p.CFrame = JAUH
			table.insert(koinDiam, k)
		else
			k.v += V3(0, -52 * dt, 0)
			k.pos += k.v * dt
			if k.pos.Y < k.lantai and k.v.Y < 0 then
				k.pos = V3(k.pos.X, k.lantai, k.pos.Z)
				k.v = V3(k.v.X * 0.55, -k.v.Y * 0.42, k.v.Z * 0.55)
				k.w *= 0.6
			end
			k.a += k.w * dt
			k.p.CFrame = CF(k.pos) * SUDUT(k.a, k.a * 0.7, 0)
			k.p.Transparency = math.clamp((k.t - k.umur + 0.35) / 0.35, 0, 1)
		end
	end
	if #koinHidup == 0 and putarKoin then
		putarKoin:Disconnect()
		putarKoin = nil
	end
end
function Skill.koin(pos, jumlah, kuat, arah, lantai)
	jumlah = math.max(1, math.floor(jumlah * math.clamp(Efek.padat, 0.4, 1) + 0.5))
	for i = 1, jumlah do
		if #koinHidup >= 70 then
			break
		end
		local k = table.remove(koinDiam)
		if not k then
			local p = polos(Efek.wadah, Enum.PartType.Cylinder, V3(0.07, 0.46, 0.46), EMASKOIN, Enum.Material.Metal)
			p.Name = "Koin"
			p.Reflectance = 0.25
			k = { p = p }
		end
		local a, naik = math.random() * 2 * pi, 0.5 + math.random()
		k.pos, k.t, k.umur, k.a, k.w = pos, 0, 1 + math.random() * 0.6, math.random() * 6, 14 + math.random() * 16
		k.v = V3(cos(a) * 9, 13 * naik, sin(a) * 9) * (kuat or 1) * (0.6 + 0.6 * math.random()) + (arah or Vector3.zero)
		k.lantai = lantai or pos.Y - 3
		table.insert(koinHidup, k)
	end
	if not putarKoin and #koinHidup > 0 then
		putarKoin = game:GetService("RunService").PreSimulation:Connect(langkahKoin)
	end
end
local function kilauEmas(pos, n, laju)
	Efek.semburan(pos, { umur = 0.5, laju = laju or 14, sebar = 180, besar = 0.34, warna = EMASKOIN, jumlah = n or 10, jatuh = -4, hambat = 3 })
end

------------------------------------------------------------------ Akang: tenaga macan putih
local MAUNG, CAKAR = Gambar.id("Maung"), Gambar.id("Cakar")
local DAUN = Color3.fromRGB(150, 214, 120)
local function daunBerputar(pos, n) -- daun bambu tersapu tenaga dalam
	Efek.semburan(pos, { umur = 0.9, laju = 13, sebar = 180, besar = 0.34, akhir = 0.2, warna = DAUN, jumlah = n, jatuh = -5, hambat = 3, terang = 0.25, pengaruh = 0.4 })
end
local function bekasCakar(pos, warna, besar, cerminkan)
	Efek.gambar(pos, CAKAR, { besar = besar * 0.7, akhir = besar, lama = 0.42, warna = warna, putar = cerminkan and 52 or -14, masuk = 0.1, terang = 2.6 })
end
local function rohMaung(dari, arah, warna, besar, lama) -- wajah macan muncul dari kabut lalu menerjang ke depan
	Efek.gambar(dari, MAUNG, { besar = besar * 0.55, akhir = besar, lama = lama, warna = warna, geser = arah, masuk = 0.25, terang = 2.4 })
	Efek.gambar(dari, MAUNG, { besar = besar * 0.6, akhir = besar * 1.35, lama = lama * 1.1, warna = warna, geser = arah * 1.15, tembus = 0.72, masuk = 0.25, terang = 2 })
	Efek.semburan(dari, { tekstur = ASAP, umur = 0.8, laju = 9, sebar = 180, besar = 1.4, akhir = 4, tembus = 0.66, warna = warna:Lerp(PUTIH, 0.5), jumlah = 10, jatuh = 2, terang = 0.4, pengaruh = 0.3 })
end

------------------------------------------------------------------ Zeus: petir
local LANGIT, KUNINGPETIR = Config.Karakter.Zeus.Aura, Config.Karakter.Zeus.Emas
local function percikPetir(pos, n, laju, w)
	Efek.semburan(pos, { umur = 0.35, laju = laju or 20, sebar = 180, besar = 0.34, warna = (w or LANGIT):Lerp(PUTIH, 0.35), jumlah = n, jatuh = -14, hambat = 3 })
end
local function sambar(titikKena, lantai, besar, K) -- petir jatuh dari langit
	local L, KP = K and K.Aura or LANGIT, K and K.Emas or KUNINGPETIR
	local atas = titikKena + V3((math.random() - 0.5) * 7, 24, (math.random() - 0.5) * 7)
	Efek.petir(atas, V3(titikKena.X, lantai, titikKena.Z), L, 0.24 * besar, 0.32, 3)
	if besar > 1.2 then
		Efek.petir(atas + V3(2, 0, 1), V3(titikKena.X + 0.4, lantai, titikKena.Z), KP, 0.14 * besar, 0.26, 2)
	end
	lampu(titikKena + V3(0, 2, 0), L:Lerp(PUTIH, 0.4), 9 * besar, 30, 0.35)
	percikPetir(V3(titikKena.X, lantai + 0.4, titikKena.Z), 18 * besar, 26, L)
	Efek.gelombang(V3(titikKena.X, lantai + 0.1, titikKena.Z), 5.5 * besar, L, 0.45, 0.35)
	Efek.semburan(V3(titikKena.X, lantai + 0.5, titikKena.Z), { tekstur = ASAP, umur = 0.9, laju = 7, sebar = 180, besar = 1, akhir = 3, tembus = 0.6, warna = Color3.fromRGB(120, 132, 160), jumlah = 7, jatuh = 4, terang = 0.1, pengaruh = 0.7 })
end
local function aliran(s, tangan, n) -- petir kecil merambat di lengan
	local a = s:telapak(tangan).Position
	for _ = 1, n or 1 do
		Efek.petir(a, a + V3(math.random() - 0.5, math.random() - 0.3, math.random() - 0.5) * 3.4, s.K.Aura, 0.07, 0.16, 0)
	end
	percikPetir(a, 4, 9, s.K.Aura)
end
local function awanBadai(pusat, lama) -- awan gelap berputar di atas arena, berkilat dari dalam
	for i = 1, Efek.padat < 0.6 and 4 or 8 do
		local a = i / 8 * 2 * pi
		Efek.semburan(pusat + V3(cos(a) * 5, 13 + (i % 3) * 0.7, sin(a) * 5), { tekstur = ASAP, umur = lama, laju = 1.5, sebar = 180, besar = 5, akhir = 8, tembus = 0.35, warna = Color3.fromRGB(58, 66, 92), jumlah = 3, jatuh = 0, terang = 0, pengaruh = 0.6 })
	end
end
-- naga petir: muncul dari awan di atas arena, berputar, lalu menukik tepat saat pukulannya mendarat
local function naga(s, lama, o)
	local pusat = s.w.dasar.Position:Lerp(s:sasaran(), o.tengah or 0.4)
	pusat = V3(pusat.X, s:lantai().Y, pusat.Z)
	local h = s:depan()
	Naga.terbang({
		jalur = Naga.menukik(pusat, function()
			return s:sasaran() - V3(0, 1.5, 0)
		end, o.tinggi, o.putaran, o.tukik, math.atan2(-h.Z, -h.X) + (o.geser or 0)),
		lama = lama, warna = s.K.Aura, inti = s.K.Emas and s.K.Emas:Lerp(PUTIH, 0.35) or nil, skala = o.skala,
		saat = { { o.tukik, function(pos)
			Efek.suara("Guntur", pos, 1.2, s.nama)
			Efek.getar(0.6)
			lampu(pos, s.K.Aura, 9, 40, 0.5)
		end } },
	})
end
local function lembing(induk, w) -- lembing petir: ruas neon berliku. w = warnanya
	local TITIK = { V3(0, -2.3, 0), V3(0.17, -1.2, 0), V3(-0.15, -0.75, 0), V3(0.14, 0.25, 0), V3(-0.13, 0.65, 0), V3(0.05, 1.7, 0), V3(0, 2.6, 0) }
	local ruas = {}
	for i = 1, #TITIK - 1 do
		local a, b = TITIK[i], TITIK[i + 1]
		local tebal = i == 1 and 0.10 or i == #TITIK - 1 and 0.09 or 0.17
		for q = 1, 2 do
			local p = polos(induk, Enum.PartType.Block, V3(tebal * (q == 1 and 1 or 2.3), tebal * (q == 1 and 1 or 2.3), (b - a).Magnitude + 0.06), q == 1 and Color3.fromRGB(255, 250, 220) or w or LANGIT, nil, 1)
			p.Name = "AlatLembing"
			table.insert(ruas, { p = p, cf = CFrame.lookAt((a + b) / 2, b, Vector3.zAxis), t = q == 1 and 0 or 0.62 })
		end
	end
	return function(cf, tembus)
		for _, r in ruas do
			r.p.CFrame = cf and cf * r.cf or JAUH
			r.p.Transparency = cf and 1 - (1 - r.t) * (1 - (tembus or 0)) or 1
		end
	end
end

------------------------------------------------------------------ Kunti Merah: kelopak mawar dan bara
local function mawar(pos, n, laju, arah)
	Efek.semburan(pos, { arah = arah, umur = 1.1, laju = laju or 15, sebar = arah and 38 or 180, besar = 0.44, akhir = 0.26, warna = Color3.fromRGB(226, 20, 44), jumlah = n, jatuh = -5, hambat = 2.6, terang = 0.35, pengaruh = 0.2 })
	Efek.semburan(pos, { arah = arah, umur = 0.6, laju = (laju or 15) * 1.3, sebar = arah and 30 or 180, besar = 0.24, warna = Color3.fromRGB(255, 150, 90), jumlah = math.ceil(n * 0.5), jatuh = 4, hambat = 3 })
end

------------------------------------------------------------------ benda terbang. Letaknya dihitung dari jam server, jadi sama dengan yang diperiksa server
local MERAH = Config.Ultimate.Jejak
local terbang, putarTerbang = {}, nil
local function langkahTerbang()
	local now = workspace:GetServerTimeNow()
	local ada = false
	for n, b in terbang do
		ada = true
		local t = now - b.t0
		if t > b.umur + 0.5 or not b.p.Parent then
			b.p:Destroy()
			terbang[n] = nil
		else
			local pos = b.pos + b.arah * (b.laju * math.clamp(t, 0, b.umur))
			b.gerak(pos, t)
		end
	end
	if not ada and putarTerbang then
		putarTerbang:Disconnect()
		putarTerbang = nil
	end
end
local function lantaiDari(pos) -- letak badan di server -> ketinggian lantai
	return pos.Y - Config.Badan.UkuranRoot.Y / 2 - Config.Badan.TinggiPinggul
end
function Skill.lempar(d, tinggi)
	if d.jenis == "Ranjau" then
		local p = Instance.new("Model")
		p.Name = "Lemparan"
		p.Parent = Efek.wadah
		p.Destroying:Once(Rudal.ranjau(d.pos, lantaiDari(d.pos), d.radius, d.siap, d.umur))
		terbang[d.nomor] = { p = p, gerak = function() end, pos = d.pos, arah = d.arah, laju = 0, umur = d.umur, t0 = d.t0, jenis = d.jenis, rupa = d.rupa }
		Efek.suara("Tanam", d.pos, 1, "MayorDauf")
		langkahTerbang()
		putarTerbang = putarTerbang or game:GetService("RunService").PreRender:Connect(langkahTerbang)
		return
	end
	local p = Instance.new("Model")
	p.Name = "Lemparan"
	p.Parent = Efek.wadah
	local arah = d.arah
	local asal = d.pos + V3(0, tinggi or 0.7, 0)
	local inti = polos(p, Enum.PartType.Ball, V3(0.2, 0.2, 0.2), PUTIH, nil, 1)
	local function ekor(warna, aura, tebal, lama, terang)
		local x, y = Instance.new("Attachment"), Instance.new("Attachment")
		x.Position, y.Position = V3(0, tebal, 0), V3(0, -tebal, 0)
		x.Parent, y.Parent = inti, inti
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = x, y
		t.FaceCamera = true
		t.Lifetime, t.MinLength, t.LightEmission, t.Brightness = lama, 0.05, terang or 0.8, 2
		t.Color = ColorSequence.new(warna, aura)
		t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
		t.WidthScale = NumberSequence.new(1, 0.1)
		t.Parent = inti
	end
	local l = Instance.new("PointLight")
	l.Range, l.Brightness = 12, 3
	l.Parent = inti
	local gerak
	if d.jenis == "KerisMerah" then
		l.Color = MERAH.Warna
		ekor(MERAH.Inti, MERAH.Warna, 0.5, 0.34, 1)
		ekor(MERAH.Warna, MERAH.Warna, 0.95, 0.42, 0.6)
		local atur = alat("Keris", p, 1.7)
		gerak = function(pos, t)
			inti.CFrame = CF(pos)
			atur(CFrame.lookAlong(pos, arah) * SUDUT(rad(-90), 0, 0) * SUDUT(0, t * 24, 0), 0)
		end
	elseif d.jenis == "Roket" then
		l.Color, l.Brightness, l.Range = Color3.fromRGB(255, 180, 100), 5, 18
		ekor(Color3.fromRGB(255, 214, 150), Color3.fromRGB(150, 146, 142), 0.34, 0.4, 0.3)
		local atur = Rudal.roket(p)
		local lalu = 0
		gerak = function(pos, t)
			inti.CFrame = CF(pos - arah)
			atur(CFrame.lookAlong(pos, arah) * SUDUT(0, 0, t * 14))
			if t - lalu > 0.03 then
				lalu = t
				Efek.semburan(pos - arah * 1.4, { tekstur = ASAP, umur = 0.7, laju = 3, sebar = 180, besar = 0.7, akhir = 2, tembus = 0.5, warna = Color3.fromRGB(170, 166, 162), jumlah = 2, jatuh = 1, terang = 0.1, pengaruh = 0.6 })
			end
		end
	elseif d.jenis == "Petir" then
		local L = Config.Karakter[d.rupa or "Zeus"].Aura
		l.Color, l.Brightness, l.Range = L, 6, 20
		ekor(PUTIH, L, 0.3, 0.24, 1)
		ekor(L, L, 0.5, 0.26, 0.9)
		local atur = lembing(p, L)
		local lalu = 0
		gerak = function(pos, t)
			inti.CFrame = CF(pos)
			atur(CFrame.lookAlong(pos, arah) * SUDUT(rad(-90), 0, 0) * SUDUT(0, t * 30, 0), 0)
			if t - lalu > 0.05 then
				lalu = t
				Efek.petir(pos, pos + V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 4 - arah * 2, L, 0.07, 0.14, 0)
			end
		end
	else -- koin besar berlubang, berputar cepat
		l.Color = EMASKOIN
		ekor(Color3.fromRGB(255, 240, 180), EMASKOIN, 0.34, 0.26)
		local luar = polos(p, Enum.PartType.Cylinder, V3(0.16, 1.25, 1.25), EMASKOIN, Enum.Material.Neon)
		local dalam = polos(p, Enum.PartType.Cylinder, V3(0.2, 0.95, 0.95), Color3.fromRGB(214, 138, 34), Enum.Material.Metal)
		local lubang = polos(p, Enum.PartType.Block, V3(0.24, 0.3, 0.3), Color3.fromRGB(70, 42, 12))
		local tegak = CFrame.lookAlong(Vector3.zero, arah)
		gerak = function(pos, t)
			inti.CFrame = CF(pos)
			local cf = CF(pos) * tegak * SUDUT(0, 0, rad(18)) * SUDUT(-t * 26, 0, 0)
			luar.CFrame, dalam.CFrame, lubang.CFrame = cf, cf, cf
		end
	end
	terbang[d.nomor] = { p = p, gerak = gerak, pos = asal, arah = arah, laju = d.laju, umur = d.umur, t0 = d.t0, jenis = d.jenis, rupa = d.rupa }
	langkahTerbang()
	putarTerbang = putarTerbang or game:GetService("RunService").PreRender:Connect(langkahTerbang)
end
function Skill.lemparHabis(d)
	local b = terbang[d.nomor]
	if not b then
		return
	end
	terbang[d.nomor] = nil
	local pos = V3(d.pos.X, b.pos.Y, d.pos.Z)
	b.p:Destroy()
	if b.jenis == "Ranjau" then
		if d.kena then
			Rudal.ledakanKecil(V3(d.pos.X, lantaiDari(d.pos) + 0.6, d.pos.Z))
			Efek.suara("Ledak", pos, 1.1, "MayorDauf")
		end
	elseif b.jenis == "Roket" then
		Rudal.ledakanKecil(pos)
		Efek.suara("Ledak", pos, d.kena and 1.2 or 0.9, "MayorDauf")
	elseif b.jenis == "KerisMerah" then
		Efek.semburan(pos, { umur = 0.4, laju = 18, sebar = 180, besar = 0.4, warna = MERAH.Warna, jumlah = d.kena and 16 or 8 })
	elseif b.jenis == "Petir" then
		local L = Config.Karakter[b.rupa or "Zeus"].Aura
		for _ = 1, d.kena and 5 or 3 do
			Efek.petir(pos, pos + V3(math.random() - 0.5, math.random() - 0.35, math.random() - 0.5) * (d.kena and 8 or 5), L, 0.11, 0.24, 1)
		end
		percikPetir(pos, d.kena and 20 or 9, 24, L)
		lampu(pos, L, 8, 22, 0.35)
		Efek.gelombang(V3(pos.X, d.pos.Y - Config.Badan.UkuranRoot.Y / 2 - Config.Badan.TinggiPinggul + 0.1, pos.Z), d.kena and 5 or 3, L, 0.4, 0.45)
		Efek.suara(d.kena and "Sambar" or "Setrum", pos, 0.8, "Zeus")
	else
		kilauEmas(pos, d.kena and 16 or 7)
		Skill.koin(pos, d.kena and 7 or 3, d.kena and 1 or 0.5, b.arah * (d.kena and 2 or 8))
		if not d.kena then -- jelas terdengar dan terlihat kalau meleset
			Efek.suara("KoinJatuh", pos, nil, "Tuyul")
		end
	end
end
function Skill.kepul(pos) -- kepulan kecil saat kembaran Tuyul muncul atau buyar; tidak menutupi petarung
	Efek.semburan(pos, { tekstur = ASAP, umur = 0.6, laju = 8, sebar = 180, besar = 0.9, akhir = 2.2, tembus = 0.6, warna = Color3.fromRGB(150, 164, 112), jumlah = 9, jatuh = 3, terang = 0, pengaruh = 0.9 })
end
function Skill.bersih() -- duel berganti atau bubar
	Slot.bersih()
	for n, b in terbang do
		b.p:Destroy()
		terbang[n] = nil
	end
end

------------------------------------------------------------------ kejadian yang ditembakkan sekali saat p melewati angka tertentu
local function ketuk(s) -- bunyi kentongan dari badannya
	local pos = (s.w.dasar * CF(0, 1.2, -0.4)).Position
	Efek.suara("Ketuk", pos, nil, s.nama)
	Efek.semburan(pos, { umur = 0.35, laju = 14, sebar = 180, besar = 0.35, warna = s.K.Aura, jumlah = 8 })
	cincinLantai(s:lantai(), 4.5, s.K.Aura, 0.4)
end
local function fajar(s) -- cahaya Pak Aji; skin memakai warnanya sendiri
	return s.nama == s.asli and FAJAR or s.K.Aura
end
local function emas(s)
	return s.nama == s.asli and EMAS or s.K.Aura:Lerp(PUTIH, 0.3)
end
local function kumpul(s) -- cahaya berkumpul di telapak
	Efek.suara("Cahaya", s:telapak("RightHand").Position, 0.7, s.nama)
	for _, j in { "RightHand", "LeftHand" } do
		Efek.semburan(s:telapak(j).Position, { umur = 0.4, laju = 5, sebar = 180, besar = 0.32, warna = emas(s), jumlah = 7, jatuh = 2 })
	end
end
local function sledingan(s) -- sol sepatu menggesek lantai
	local p = s:lantai() + s:depan() * 1.8
	Efek.debu(p, 0.8)
	Efek.semburan(p + V3(0, 0.15, 0), { arah = -s:depan() + V3(0, 0.5, 0), umur = 0.35, laju = 20, sebar = 30, besar = 0.22, warna = Color3.fromRGB(255, 214, 150), jumlah = 9, jatuh = -24, hambat = 2 })
end
local KHAS
local PICU = {
	TungTung = {
		Ultimate = { { 0.24, ketuk }, { 0.46, ketuk } },
		Menang = { { 0.2, ketuk }, { 0.37, ketuk }, { 0.54, ketuk } },
	},
	Ustadz = {
		Berat = {
			{ 0.45, kumpul }, { 0.7, kumpul },
			{ 0.98, function(s)
				local a = s:telapak("RightHand").Position:Lerp(s:telapak("LeftHand").Position, 0.5)
				gelombangMaju(a, s:depan(), 9, fajar(s), 0.38, 6.5)
				Efek.semburan(a, { arah = s:depan(), umur = 0.4, laju = 46, sebar = 24, besar = 0.5, warna = emas(s), jumlah = 24 })
				Efek.semburan(a, { arah = s:depan(), tekstur = ASAP, umur = 0.6, laju = 34, sebar = 22, besar = 1, akhir = 3.4, tembus = 0.6, warna = Color3.fromRGB(214, 206, 188), jumlah = 9, terang = 0.2, pengaruh = 0.7, jatuh = 0 })
				lampu(a, emas(s), 5, 16, 0.3)
			end },
		},
		Jurus = {
			{ 0.3, kumpul }, { 0.5, kumpul },
			{ 0.55, function(s) cincinLantai(s:lantai(), 4, fajar(s), 0.6) end },
			{ 0.75, kumpul },
			{ 0.95, function(s)
				local a = s:telapak("RightHand").Position
				local b = s:sasaran()
				local d = b - a
				lampu(a, emas(s), 5, 16, 0.35)
				if d.Magnitude > 0.5 then -- untaian cahaya melesat ke lawan
					gelombangMaju(a, d.Unit, math.min(d.Magnitude, 13), fajar(s), 0.24, 2.4)
					Efek.semburan(a, { arah = d.Unit, umur = 0.35, laju = 62, sebar = 7, besar = 0.6, warna = emas(s), jumlah = 26, hambat = 1.5, jatuh = 0 })
				end
			end },
		},
		Ultimate = {
			{ 0.3, kumpul }, { 0.5, kumpul }, { 0.62, function(s) cincinLantai(s:lantai(), 6, fajar(s), 0.7) end },
			{ 0.9, function(s) tiangCahaya(s:lantai(), fajar(s), 0.7) end },
			{ 0.97, function(s) -- sorot cahaya menyapu ke depan
				local a = s:telapak("RightHand").Position:Lerp(s:telapak("LeftHand").Position, 0.5)
				gelombangMaju(a, s:depan(), 11, fajar(s), 0.36, 7)
				Efek.semburan(a, { arah = s:depan(), umur = 0.4, laju = 58, sebar = 20, besar = 0.55, warna = emas(s), jumlah = 30, jatuh = 0 })
			end },
		},
		Sinema = {
			{ 0.4, kumpul },
			{ 0.9, function(s) tiangCahaya(s:sasaran() - V3(0, 3, 0), fajar(s), 0.7) end },
			{ 1.5, kumpul },
			{ 1.97, function(s)
				local a = s:telapak("RightHand").Position:Lerp(s:telapak("LeftHand").Position, 0.5)
				gelombangMaju(a, s:depan(), 12, fajar(s), 0.42, 10)
				lampu(a, emas(s), 8, 26, 0.45)
			end },
		},
		Menang = { { 0.35, function(s) tiangCahaya(s:lantai(), fajar(s), 1.4) end } },
	},
	Dukun = {
		Berat = {
			{ 0.97, function(s) -- sembur air kembang
				local a, h = s:mulut().Position, s:depan()
				Efek.semburan(a, { arah = h, umur = 0.45, laju = 44, sebar = 15, besar = 0.38, akhir = 0.12, warna = Color3.fromRGB(196, 226, 240), jumlah = 40, hambat = 2.5, jatuh = -14, terang = 0.5 })
				Efek.semburan(a, { arah = h, tekstur = ASAP, umur = 0.55, laju = 36, sebar = 14, besar = 0.5, akhir = 3, tembus = 0.55, warna = Color3.fromRGB(200, 222, 232), jumlah = 14, hambat = 3, jatuh = -3, terang = 0.25, pengaruh = 0.7 })
				Efek.semburan(a, { arah = h, umur = 0.9, laju = 32, sebar = 20, besar = 0.42, akhir = 0.3, warna = KEMBANG, jumlah = 12, hambat = 3, jatuh = -9, terang = 0.3 })
			end },
		},
		Jurus = {
			{ 0.35, function(s) Efek.semburan(s:telapak("LeftHand").Position, { tekstur = ASAP, umur = 0.6, laju = 4, sebar = 180, besar = 0.5, akhir = 1.7, tembus = 0.6, warna = s.K.Aura:Lerp(Color3.new(0.1, 0, 0.1), 0.5), jumlah = 5, terang = 0.1, jatuh = 3 }) end },
			{ 1, function(s)
				local a = s:telapak("LeftHand").Position
				Efek.semburan(a, { umur = 0.4, laju = 18, sebar = 180, besar = 0.4, warna = s.K.Aura, jumlah = 14 })
				lampu(a, s.K.Aura, 5, 14, 0.35)
			end },
		},
		Ultimate = {
			{ 0.12, function(s) asapGaib(s:lantai() + V3(0, 1, 0), s.K.Aura) end },
			{ 0.3, function(s) cincinLantai(s:lantai(), 4, s.K.Aura:Lerp(Color3.new(0, 0, 0), 0.45), 0.6) end },
		},
	},
	Tuyul = {
		Berat = {
			{ 0.35, function(s) Efek.suara("Koin", s:telapak("RightHand").Position, 0.6, s.nama) end },
			{ 0.72, function(s) kilauEmas(s:telapak("RightHand").Position, 8, 6) end },
			{ 0.99, function(s) kilauEmas(s:telapak("RightHand").Position, 12, 18) end },
		},
		Jurus = {
			{ 0.4, function(s) Skill.kepul(s:lantai() + V3(0, 1, 0)) end },
			{ 0.98, function(s)
				Skill.kepul(s.w.dasar.Position)
				Efek.cincin(CFrame.lookAlong(s.w.dasar.Position, s:depan()), 3.2, s.K.Aura, 0.35, 0.55)
				cincinLantai(s:lantai(), 5, s.K.Aura, 0.5)
				lampu(s.w.dasar.Position, s.K.Aura, 6, 16, 0.4)
			end },
		},
		Ultimate = {
			{ 0.14, function(s) Efek.suara("Tawa", s.w.dasar.Position, 0.8, s.nama) end },
			{ 0.55, function(s) cincinLantai(s:lantai(), 5, MERAH.Warna, 0.5); kilauEmas(s:lantai() + V3(0, 1, 0), 14, 10) end },
			{ 0.9, function(s) Efek.debu(s:lantai(), 1.4) end },
		},
		Sinema = {
			{ 1, function(s) Skill.koin(s:sasaran(), 6, 0.9); kilauEmas(s:sasaran(), 10) end },
			{ 2, function(s) Skill.koin(s:sasaran(), 6, 0.9); kilauEmas(s:sasaran(), 10) end },
			{ 3, function(s) Skill.koin(s:sasaran(), 8, 1); kilauEmas(s:sasaran(), 12) end },
			{ 3.25, function(s) cincinLantai(s:lantai(), 5, EMASKOIN, 0.45); Efek.debu(s:lantai(), 1.5) end },
			{ 4, function(s) -- kantong koin pecah: semburan emas
				local a = s:sasaran() - V3(0, 1.5, 0)
				Skill.koin(a, 34, 1.9, nil, s:lantai().Y + 0.2)
				kilauEmas(a, 40, 30)
				tiangCahaya(s:lantai() + s:depan() * 4.6, EMASKOIN, 0.4)
				Efek.gelombang(s:lantai() + s:depan() * 3, 11, EMASKOIN, 0.7, 0.4)
			end },
		},
		Menang = {
			{ 0.52, function(s) Efek.suara("Tawa", s.w.dasar.Position, nil, s.nama) end }, -- Tuyul
			{ 0.86, function(s) Skill.koin(s:telapak("RightHand").Position, 12, 0.8, V3(0, 6, 0), s:lantai().Y + 0.2); Efek.suara("Koin", s:telapak("RightHand").Position, nil, s.nama) end },
		},
	},
	Jawara = {
		Berat = {
			{ 0.4, function(s) cincinLantai(s:lantai(), 3.4, s.K.Aura, 0.45); Efek.debu(s:lantai(), 0.7) end },
			{ 0.97, function(s)
				local a = s:telapak("RightHand").Position
				gelombangMaju(a, s:depan(), 6, s.K.Aura, 0.34, 5.4)
				bekasCakar(a + s:depan() * 2.4, s.K.Aura:Lerp(PUTIH, 0.35), 5)
				daunBerputar(a, 10)
				lampu(a, s.K.Aura, 5, 15, 0.3)
			end },
		},
		Jurus = {
			{ 0.32, function(s)
				Efek.suara("Auman", s.w.dasar.Position, 0.7, s.nama)
				cincinLantai(s:lantai(), 5, s.K.Aura, 0.6)
				Efek.debu(s:lantai(), 1)
			end },
			{ 0.8, function(s) rohMaung(s.w.dasar.Position + V3(0, 1.4, 0), s:depan() * 6.5, s.K.Aura:Lerp(PUTIH, 0.3), 6.2, 0.62) end },
			{ 0.96, function(s) bekasCakar(s:sasaran(), s.K.Aura:Lerp(PUTIH, 0.4), 5.4); daunBerputar(s:sasaran(), 8) end },
			{ 1.94, function(s) bekasCakar(s:sasaran(), s.K.Aura:Lerp(PUTIH, 0.4), 6.2, true); daunBerputar(s:sasaran(), 10); Efek.debu(s:lantai(), 1.2) end },
		},
		Ultimate = {
			{ 0.2, function(s) Efek.suara("AumanPanjang", s.w.dasar.Position, 1.2, s.nama); cincinLantai(s:lantai(), 5, s.K.Aura, 0.7); daunBerputar(s:lantai() + V3(0, 1, 0), 14) end },
			{ 0.5, function(s) -- roh macan bangkit di belakangnya
				rohMaung(s.w.dasar.Position + V3(0, 3.2, 0) - s:depan() * 2, V3(0, 2.2, 0), s.K.Aura:Lerp(PUTIH, 0.35), 11, 1)
				tiangCahaya(s:lantai(), s.K.Aura, 0.7)
				Efek.getar(0.5)
			end },
			{ 0.93, function(s) Efek.suara("Auman", s.w.dasar.Position, 1.2, s.nama); rohMaung(s.w.dasar.Position + V3(0, 1.6, 0), s:depan() * 9, PUTIH:Lerp(s.K.Aura, 0.35), 9, 0.6); bekasCakar(s:sasaran(), MERAH.Warna:Lerp(PUTIH, 0.2), 6) end },
		},
		Sinema = {
			{ 0.97, function(s) bekasCakar(s:sasaran(), s.K.Aura:Lerp(PUTIH, 0.4), 5.6, true) end },
			{ 1.97, function(s) bekasCakar(s:sasaran(), s.K.Aura:Lerp(PUTIH, 0.4), 6) end },
			{ 2.97, function(s) gelombangMaju(s:telapak("RightHand").Position, s:depan(), 5, s.K.Aura, 0.35, 5) end },
			{ 3.3, function(s)
				Efek.suara("AumanPanjang", s.w.dasar.Position, 1.4, s.nama)
				rohMaung(s.w.dasar.Position + V3(0, 3.6, 0) - s:depan() * 2.5, V3(0, 1.6, 0), s.K.Aura:Lerp(PUTIH, 0.3), 13, 1.1)
				cincinLantai(s:lantai(), 8, s.K.Aura, 0.8)
			end },
			{ 3.95, function(s)
				rohMaung(s.w.dasar.Position + V3(0, 2, 0), s:depan() * 11, PUTIH:Lerp(s.K.Aura, 0.3), 12, 0.7)
				bekasCakar(s:sasaran(), PUTIH, 8); bekasCakar(s:sasaran(), s.K.Aura, 9, true)
				Efek.gelombang(s:lantai() + s:depan() * 3, 12, s.K.Aura, 0.7, 0.35)
				daunBerputar(s:sasaran(), 26)
				lampu(s:sasaran(), s.K.Aura, 9, 28, 0.5)
			end },
		},
		Menang = { { 0.6, function(s) rohMaung(s.w.dasar.Position + V3(0, 3.4, 0) - s:depan() * 2, V3(0, 1.5, 0), s.K.Aura:Lerp(PUTIH, 0.3), 9, 1.6); Efek.suara("Auman", s.w.dasar.Position, 0.8, s.nama) end } },
	},
	Zeus = {
		Ringan1 = { { 0.96, function(s) aliran(s, "RightHand") end } },
		Ringan2 = { { 0.96, function(s) aliran(s, "RightHand") end } },
		Ringan3 = { { 0.6, function(s) aliran(s, "RightHand", 2) end }, { 0.99, function(s) local a = s:lantai() + s:depan() * 3.2; Efek.petir(s:telapak("RightHand").Position + V3(0, 3, 0), a, s.K.Aura, 0.13, 0.22, 1); Efek.gelombang(a, 3.6, s.K.Aura, 0.4, 0.5); percikPetir(a, 12, nil, s.K.Aura) end } },
		Berat = {
			{ 0.34, function(s) Efek.suara("Setrum", s:telapak("RightHand").Position, 0.7, s.nama); aliran(s, "RightHand", 2); lampu(s:telapak("RightHand").Position, s.K.Aura, 5, 16, 0.6) end },
			{ 0.6, function(s) aliran(s, "RightHand", 2) end },
			{ 0.8, function(s) aliran(s, "RightHand", 2) end },
		},
		Jurus = {
			{ 0.14, function(s) awanBadai(s:sasaran(), 1.5); Efek.suara("Guntur", s:sasaran(), 0.6, s.nama) end },
			{ 0.3, function(s) local a = s:telapak("RightHand").Position; Efek.petir(a + V3(0.5, 15, 0), a, s.K.Aura, 0.13, 0.26, 2); lampu(a, s.K.Aura, 6, 20, 0.4) end },
			{ 0.36, function(s) s.incar = 0 end },
			{ 0.62, function(s) aliran(s, "RightHand", 2) end },
		},
		Ultimate = {
			{ 0.06, function(s) awanBadai(s.w.dasar.Position, 2); Efek.suara("Guntur", s.w.dasar.Position, 1, s.nama); naga(s, 1.24 * 0.94, { tinggi = 7.5, putaran = 0.62, tukik = 0.66, skala = 1.15, tengah = 0.2, geser = -0.6 }) end },
			{ 0.3, function(s) for _, j in { "RightHand", "LeftHand" } do local a = s:telapak(j).Position; Efek.petir(a + V3(0, 14, 0), a, s.K.Aura, 0.15, 0.3, 2) end; lampu(s.w.dasar.Position + V3(0, 3, 0), s.K.Aura, 8, 26, 0.6) end },
			{ 0.56, function(s) for _, j in { "RightHand", "LeftHand" } do aliran(s, j, 3) end; cincinLantai(s:lantai(), 6, s.K.Aura, 0.6) end },
			{ 0.97, function(s)
				local l, h = s:lantai(), s:depan()
				for i = 1, 3 do
					task.delay((i - 1) * 0.06, function() sambar(l + h * (i * 3) + V3(0, 1, 0), l.Y, 0.95, s.K) end)
				end
				Efek.tanah(l + h * 2.6, 7, s.K.Aura)
				Efek.getar(Config.Rasa.GuncangBerat)
			end },
		},
		Sinema = {
			{ 0.2, function(s) awanBadai(s:sasaran(), 3) end },
			{ 1, function(s) naga(s, 1.55, { tinggi = 9.5, putaran = 1.35, tukik = 0.68, skala = 1.75 }) end }, -- naga besar mengitari arena, menukik di hantaman terakhir
			{ 3.4, function(s) for _, j in { "RightHand", "LeftHand" } do local a = s:telapak(j).Position; Efek.petir(a + V3(0, 14, 0), a, s.K.Emas, 0.16, 0.34, 3) end; Efek.suara("Guntur", s.w.dasar.Position, 1.3, s.nama) end },
			{ 3.7, function(s) for _, j in { "RightHand", "LeftHand" } do aliran(s, j, 3) end end },
		},
		Menang = { { 0.34, function(s) local a = s:telapak("RightHand").Position; Efek.petir(a + V3(0, 16, 0), a, s.K.Aura, 0.17, 0.4, 3); lampu(a, s.K.Aura, 8, 26, 0.6); Efek.suara("Guntur", a, 0.9, s.nama) end }, { 0.62, function(s) aliran(s, "RightHand", 3) end } },
	},
	Rasdi = {
		Berat = { -- sleding tekel: debu dan percikan sepanjang luncuran
			{ 0.42, function(s) Efek.debu(s:lantai(), 0.9) end },
			{ 0.6, function(s) sledingan(s) end }, { 0.76, function(s) sledingan(s) end }, { 0.92, function(s) sledingan(s); Efek.getar(0.25) end },
			{ 1.12, function(s) Efek.debu(s:lantai() + s:depan() * 1.4, 1.3) end },
		},
		Jurus = { -- ember tinta diayun, lalu disiramkan ke depan
			{ 0.12, function(s) Rudal.ember(function() return s:telapak("RightHand") end, 0.98); Efek.suara("Ember", s.w.dasar.Position, 0.8, s.nama) end },
			{ 0.88, function(s)
				Rudal.tinta(s:telapak("RightHand").Position + V3(0, 0.4, 0), s:depan(), s:lantai().Y, 12)
				Efek.suara("Siram", s:sasaran(), 1, s.nama)
			end },
			{ 1.02, function(_) Efek.getar(0.3) end },
		},
		Ultimate = {
			{ 0.1, function(s) Efek.suara("Sirene", s.w.dasar.Position, 1, s.nama); cincinLantai(s:lantai(), 6, s.K.Aura, 0.7) end },
			{ 0.6, function(s) cincinLantai(s:lantai(), 9, s.K.Aura, 0.6); Efek.getar(0.25) end },
			{ 0.97, function(s) gelombangMaju(s:telapak("RightHand").Position, s:depan(), 6, s.K.Aura, 0.34, 5) end },
		},
		Sinema = { -- pukulan ke-1, 2, 3 = digebuk. Rudalnya mendarat tepat di hantaman ke-4
			{ 2.98, function(s) gelombangMaju(s:telapak("RightHand").Position, s:depan() + V3(0, 0.6, 0), 5, s.K.Aura, 0.35, 5) end },
			{ 3.16, function(s) Efek.suara("Sirene", s.w.dasar.Position, 1.2, s.nama) end },
			{ 3.28, function(s)
				local t, mayor = s:sasaran(), s.nama == "MayorDauf"
				t = V3(t.X, s:lantai().Y, t.Z)
				Efek.suara("Rudal", t, 1.2, s.nama)
				Rudal.jatuh(t, s:depan(), mayor, 0.72 * 1.8, function()
					Efek.suara("Nuklir", t, 1.4, s.nama)
				end)
			end },
		},
		Menang = { { 0.5, function(s) Kantor.kertas(s.w.dasar.Position + V3(0, 5, 0), 18) end } },
	},
	MayorDauf = {
		Berat = { { 0.5, function(s) Efek.debu(s:lantai() + s:depan(), 0.7) end } }, -- ranjaunya sendiri digambar saat server mengabarkannya (Skill.lempar)
		Jurus = {
			{ 0.14, function(s)
				Efek.suara("Kokang", s.w.dasar.Position, 0.9, s.nama)
				Rudal.tabung(function()
					local pundak = s:sendi("RightUpperArm").Position
					return CFrame.lookAlong(pundak + V3(0, 0.62, 0) + s:depan() * 0.5, s:depan())
				end, 1.02)
			end },
			{ 0.99, function(s) -- semburan ke belakang tabung
				local a = s:sendi("RightUpperArm").Position + V3(0, 0.6, 0)
				Efek.semburan(a - s:depan() * 1.8, { arah = -s:depan(), tekstur = ASAP, umur = 0.8, laju = 24, sebar = 18, besar = 1, akhir = 3.4, tembus = 0.45, warna = Color3.fromRGB(150, 146, 142), jumlah = 14, jatuh = 1, terang = 0.1, pengaruh = 0.6 })
				Efek.semburan(a + s:depan() * 2.4, { arah = s:depan(), umur = 0.25, laju = 30, sebar = 25, besar = 0.6, warna = Color3.fromRGB(255, 200, 120), jumlah = 14, jatuh = 0 })
				lampu(a + s:depan() * 2, Color3.fromRGB(255, 180, 100), 8, 20, 0.2)
				Efek.suara("Roket", a, 1.1, s.nama)
				Efek.getar(0.4)
			end },
		},
	},
	KuntilanakMerah = {
		Ringan3 = { { 0.98, function(s) mawar(s:sasaran(), 8, 10) end } },
		Berat = { { 0.97, function(s) local a = s:telapak("RightHand").Position; bekasCakar(a + s:depan() * 2, s.K.Aura, 4.6); mawar(a, 12, 18, s:depan()) end } },
		Jurus = {
			{ 0.4, function(s) cincinLantai(s:lantai(), 5, s.K.Aura, 0.6); mawar(s:lantai() + V3(0, 1, 0), 10, 6) end },
			{ 0.96, function(s) -- jeritan membawa badai kelopak
				local a = s:mulut().Position
				gelombangMaju(a, s:depan(), 10, s.K.Aura, 0.45, 6)
				mawar(a, 34, 40, s:depan())
				lampu(a, s.K.Aura, 7, 22, 0.45)
			end },
		},
		Ultimate = {
			{ 0.2, function(s) tiangCahaya(s:lantai(), s.K.Aura, 0.8); mawar(s:lantai() + V3(0, 2, 0), 18, 8) end },
			{ 0.95, function(s) bekasCakar(s:sasaran(), s.K.Aura, 6.4); mawar(s:sasaran(), 22, 18) end },
		},
		Sinema = {
			{ 0.98, function(s) mawar(s:sasaran(), 12, 14); bekasCakar(s:sasaran(), s.K.Aura, 5) end },
			{ 1.98, function(s) mawar(s:sasaran(), 12, 14); bekasCakar(s:sasaran(), s.K.Aura, 5, true) end },
			{ 2.98, function(s) mawar(s:sasaran(), 14, 16); bekasCakar(s:sasaran(), s.K.Aura, 5.6) end },
			{ 3.97, function(s)
				mawar(s:sasaran(), 46, 26)
				tiangCahaya(s:sasaran() - V3(0, 3, 0), s.K.Aura, 0.7)
				Efek.gelombang(s:lantai() + s:depan() * 3, 11, s.K.Aura, 0.7, 0.4)
			end },
		},
		Menang = { { 0.35, function(s) mawar(s.w.dasar.Position + V3(0, 5, 0), 30, 7) end } },
	},
}

-- efek khas skin lain: lihat SkillSkin.luau
PICU.MayorDauf.Ultimate, PICU.MayorDauf.Sinema = PICU.Rasdi.Ultimate, PICU.Rasdi.Sinema
KHAS = require(script.Parent.SkillSkin)({ koin = Skill.koin, kilau = kilauEmas, lampu = lampu, tiang = tiangCahaya, cincin = cincinLantai, maju = gelombangMaju, cakar = bekasCakar })
for id, d in KHAS.Baku do
	PICU[id] = d
end
for id, d in KHAS.Tambah do -- efek karakter aslinya, ditambah milik skin
	local gabung = {}
	for gerak, daftar in PICU[Config.dasar(id)] or {} do
		gabung[gerak] = table.clone(daftar)
	end
	for gerak, daftar in d do
		gabung[gerak] = gabung[gerak] or {}
		for _, x in daftar do
			table.insert(gabung[gerak], x)
		end
	end
	PICU[id] = gabung
end
Config.turun(PICU)

------------------------------------------------------------------ keris terbang
local JUMLAH_KERIS = 5
function Skill:_kerisTerbang(p, sinema)
	if not p then
		if self.terbang then
			for _, k in self.terbang do
				k(nil)
			end
		end
		return
	end
	if not self.terbang then
		self.terbang = {}
		for i = 1, JUMLAH_KERIS do
			self.terbang[i] = alat("Keris", self.w.model, 1.25)
		end
		self.asalTerbang = {}
	end
	local pusat = self.w.dasar.Position
	local tuju = self:sasaran()
	for i, atur in self.terbang do
		-- pembuka: keris ke-1 dilempar (digambar sebagai benda terbang). Penutup: keris ke-2 dst. melesat di tiap hantaman
		local muncul = sinema and 1 or halus(0.12 + i * 0.06, 0.42 + i * 0.06, p) * (1 - halus(1.25, 1.6, p))
		local hantam = sinema and i - 1 or math.huge
		if muncul <= 0.01 or p > hantam + 0.12 or (i == 1 and (sinema or p > 0.97)) then
			atur(nil)
			self.asalTerbang[i] = nil
		else
			local a = i / JUMLAH_KERIS * 2 * pi + self.t * 1.7
			local r = 2.6 + 0.25 * sin(self.t * 3 + i)
			local melayang = pusat + V3(cos(a) * r, 2.2 + 2.9 * muncul + 0.2 * sin(self.t * 4 + i * 2), sin(a) * r)
			local u = sinema and halus(hantam - 0.3, hantam, p) or 0
			if u <= 0 then
				self.asalTerbang[i] = melayang
				local arah = tuju - melayang
				atur(CFrame.lookAlong(melayang, arah.Magnitude > 0.1 and arah.Unit or self:depan()) * SUDUT(rad(-90), 0, 0), 1 - muncul)
			else -- melesat ke lawan
				local asal = self.asalTerbang[i] or melayang
				local titik = asal:Lerp(tuju, u * u * 0.94)
				atur(CFrame.lookAlong(titik, (tuju - asal).Unit) * SUDUT(rad(-90), 0, 0) * SUDUT(0, self.t * 22, 0), 0)
			end
		end
	end
end

------------------------------------------------------------------ tiap frame (dipanggil dari Wujud setelah sendi digerakkan)
function Skill:langkah(dt)
	self.t += dt
	local w = self.w
	local aksi = w.gerak.aksi
	local id = aksi and w.id or nil
	local p = aksi and aksi.p or 0
	if aksi ~= self.aksiLalu then
		self.aksiLalu, self.lalu = aksi, 0
		if self.slot then -- gerakannya putus atau selesai: mesinnya masuk lagi ke tanah
			self.slot:tutup()
			self.slot = nil
		end
	end
	local daftar = id and PICU[self.nama] and PICU[self.nama][id]
	if daftar and w.transparan < 0.5 then
		for _, x in daftar do
			if self.lalu < x[1] and p >= x[1] then
				x[2](self)
			end
		end
	end
	self.lalu = p

	if self.asli == "Dukun" then
		local ult = (id == "Ultimate" or id == "Sinema") and p < (id == "Sinema" and 4.2 or 1.7)
		local pegang = self:telapak("RightHand") * SUDUT(rad(-90), 0, 0)
		local hilang = ult and (id == "Sinema" and 1 or halus(0.05, 0.2, p) * (1 - halus(1.4, 1.65, p))) or 0 -- keris di tangan ikut terbang
		self.keris(hilang < 0.98 and w.transparan < 0.6 and pegang or nil, math.max(hilang, w.transparan))
		self.jejakPart.CFrame = pegang
		self:_kerisTerbang(ult and p or nil, id == "Sinema")
		if id == "Jurus" and p > 0.12 and p < 1.5 then
			local b = self:telapak("LeftHand") * CF(0, -0.08, 0) * SUDUT(rad(-90), 0, 0) * SUDUT(0, rad(20), 0) * CF(0, 0.1, 0)
			local t = math.max(1 - halus(0.12, 0.3, p), halus(1.38, 1.5, p))
			self.boneka(b, t)
			self.jarum(p >= 0.98 and b * CF(0.02, 0.24, 0.12) * SUDUT(rad(62), 0, rad(-12)) or nil, t)
			self.adaBoneka = true
		elseif self.adaBoneka then
			self.adaBoneka = false
			self.boneka(nil)
			self.jarum(nil)
		end
	elseif self.asli == "TungTung" then
		local T = Skill.Pentungan
		local lokal = w.gerak:letak("RightHand") * CF(0, -self.genggam, 0) * SUDUT(rad(-90), 0, 0)
		if self.tulang then
			self.tulang.Transform = self.balik * (lokal * CF(T.Geser) * SUDUT(rad(T.Putar.X), rad(T.Putar.Y), rad(T.Putar.Z)))
		else
			self.pentung.CFrame = w.dasar * lokal * CF(0, 1, 0)
		end
		self.jejakPart.CFrame = w.dasar * lokal
	end
	if self.asli == "Zeus" then
		self:_langkahZeus(id, p, dt)
	end
	self:_susulan(dt)
end
-- lembing petir di tangan, dan lingkaran bidik yang mengikuti lawan sebelum petir jatuh
function Skill:_langkahZeus(id, p, dt)
	if id == "Berat" and p > 0.3 and p < 0.985 then
		self.lembing = self.lembing or lembing(self.w.model, self.K.Aura)
		self.adaLembing = true
		local a = self:telapak("RightHand").Position
		local h = (self:sasaran() - a) * V3(1, 0.4, 1)
		h = h.Magnitude > 0.2 and h.Unit or self:depan()
		self.lembing(CFrame.lookAlong(a, h) * SUDUT(rad(-90), 0, 0) * SUDUT(0, self.t * 9, 0), math.max(1 - halus(0.3, 0.5, p), self.w.transparan))
	elseif self.adaLembing then
		self.adaLembing = false
		self.lembing(nil)
	end
	if id == "Jurus" and self.incar and p < 1.98 and self.w.transparan < 0.5 then
		if p < 0.72 or (p > 1.05 and p < 1.7) then
			local s = self:sasaran()
			self.titikIncar = V3(s.X, self:lantai().Y, s.Z)
		end
		self.incar -= dt
		if self.incar <= 0 and self.titikIncar then
			self.incar = 0.11
			Efek.gelombang(self.titikIncar, p < 1 and 4.6 - 2.6 * p or 3, self.K.Aura, 0.3, 0.5)
		end
	elseif self.incar and id ~= "Jurus" then
		self.incar = nil
	end
end
-- letak tulang pentungan terhadap genggaman (tulangnya ada di tengah pentungan)
Skill.Pentungan = { Geser = V3(0, 0.28, 0), Putar = V3(0, 0, 0) }

------------------------------------------------------------------ api & santet di badan korban
local function pancar(induk, o)
	local e = Instance.new("ParticleEmitter")
	e.Texture = o.tekstur
	e.Rate = o.rate * Efek.padat
	e.Lifetime = NumberRange.new(o.umur * 0.6, o.umur)
	e.Speed = NumberRange.new(o.laju * 0.4, o.laju)
	e.EmissionDirection = Enum.NormalId.Top
	e.SpreadAngle = Vector2.new(18, 18)
	e.Acceleration = V3(0, o.naik, 0)
	e.Size = o.ukuran
	e.Transparency = o.tembus
	e.Color = o.warna
	e.LightEmission = o.terang
	e.LightInfluence = 0
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-90, 90)
	e.ZOffset = 1.4 -- tampak di depan badan, bukan terpendam di dalamnya
	e.LockedToPart = true -- api menempel di badan walau korban bergerak
	e.Enabled = false
	e.Parent = induk
	return e
end
function Skill:_selubung()
	if not self.selubung then
		local s = self.w.spec
		local p = polos(self.w.model, Enum.PartType.Block, V3(s.Ukuran.UpperTorso.X * 0.9 + 0.3, (s.Atas - s.Bawah) * 0.66, 1.3), PUTIH, Enum.Material.SmoothPlastic, 1)
		p.Name = "Selubung"
		self.selubung = p
		self.api = pancar(p, { tekstur = NYALA, rate = 60, umur = 0.65, laju = 3.5, naik = 6, terang = 1,
			ukuran = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.3, 1.45), NumberSequenceKeypoint.new(1, 0.2) }),
			tembus = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(1, 1) }),
			warna = ColorSequence.new(Color3.fromRGB(255, 214, 120), Color3.fromRGB(240, 84, 26)) })
		self.asap = pancar(p, { tekstur = ASAP, rate = 13, umur = 1.1, laju = 1.6, naik = 2, terang = 0.1,
			ukuran = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 2.1) }),
			tembus = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.62), NumberSequenceKeypoint.new(1, 1) }),
			warna = ColorSequence.new(Config.Karakter.Dukun.Aura, Color3.fromRGB(74, 30, 66)) })
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Enabled = API, 13, 2.2, false
		l.Parent = p
		self.lampuApi = l
	end
	self.selubung.CFrame = self.w.dasar * CF(0, 0.2, 0)
end
function Skill:tanda(bakar, santet) -- diatur tiap frame dari keadaan server
	self.bakar, self.santet = bakar, santet
end
function Skill:_susulan(dt)
	local b, s = self.bakar and true or false, self.santet and true or false
	if b or s then
		self:_selubung()
	end
	if self.selubung then
		if self.api.Enabled ~= b then
			self.api.Enabled, self.lampuApi.Enabled = b, b
		end
		if b then
			self.lampuApi.Brightness = 2 + 0.7 * sin(self.t * 21) + 0.4 * sin(self.t * 37)
		end
		if self.asap.Enabled ~= s then
			self.asap.Enabled = s
		end
	end
	-- jarum santet berputar mengelilingi korban
	self.kuatSantet = (self.kuatSantet or 0) + ((s and 1 or 0) - (self.kuatSantet or 0)) * (1 - math.exp(-dt * 8))
	if self.kuatSantet > 0.02 then
		if not self.jarumKeliling then
			self.jarumKeliling = {}
			for i = 1, 4 do
				self.jarumKeliling[i] = alat("Jarum", self.w.model, 1.7)
			end
		end
		self.adaJarum = true
		for i, atur in self.jarumKeliling do
			local a = i / 4 * 2 * pi - self.t * 2.2
			local c = self.w.dasar * CF(0, 1.1 + 0.5 * sin(self.t * 1.6 + i * 1.7), 0)
			local titik = c.Position + V3(cos(a), 0, sin(a)) * (1.75 + 1.4 * (1 - self.kuatSantet))
			atur(CFrame.lookAt(titik, c.Position) * SUDUT(rad(-90), 0, 0), 1 - self.kuatSantet)
		end
	elseif self.adaJarum then
		self.adaJarum = false
		for _, atur in self.jarumKeliling do
			atur(nil)
		end
	end
end

------------------------------------------------------------------ saat server mengabarkan pukulan (dipanggil walau meleset)
-- mengembalikan true kalau karakter ini punya efek sendiri
function Skill.pukul(d, nama, w, kaki, hadap)
	local K = Config.Karakter[nama]
	nama = Config.dasar(nama)
	if nama == "TungTung" then
		if d.gerak == "Berat" or d.gerak == "Jurus" or (d.gerak == "Sinema" and d.akhir) then
			local besar = d.gerak == "Sinema" or (d.gerak == "Jurus" and d.akhir)
			Efek.tanah(kaki + hadap * 3, besar and 9 or d.gerak == "Berat" and 5.5 or 3, K.Aura)
			Efek.getar(Config.Rasa.GuncangBerat * (besar and 1 or 0.6))
		end
		return true
	elseif nama == "Ustadz" then
		if d.gerak == "Berat" then
			Efek.getar(Config.Rasa.GuncangBerat * 0.7)
		elseif d.gerak == "Jurus" or d.gerak == "Sinema" then
			if d.gerak == "Sinema" then
				Efek.gelombang(kaki + V3(0, 0.1, 0), 12, Config.dasar(w.nama) == w.nama and FAJAR or K.Aura, 0.6, 0.7)
				Efek.getar(Config.Rasa.GuncangBerat)
			end
		end
		return true
	elseif nama == "Dukun" then
		if d.gerak == "Berat" then
			-- tampilannya ada di PICU, suaranya di slot Berat
		elseif d.gerak == "Sinema" then
			Efek.getar(Config.Rasa.GuncangRingan)
		end
		return true
	elseif nama == "Tuyul" then
		return true
	elseif nama == "Jawara" then
		if d.gerak == "Berat" or d.gerak == "Jurus" or d.gerak == "Sinema" then
			Efek.getar(Config.Rasa.GuncangBerat * ((d.gerak == "Berat" or d.akhir) and 0.8 or 0.45))
		end
		return true
	elseif nama == "Rasdi" then
		if d.gerak == "Sinema" then
			Efek.getar(Config.Rasa.GuncangBerat * (d.akhir and 1.1 or 0.45))
		end
		return true
	elseif nama == "Zeus" then
		local s = w.skill
		if d.gerak == "Jurus" or d.gerak == "Sinema" then -- petir jatuh di lawan; kalau dielak, jatuh di tempat bidikannya tadi
			local luput = d.hasil == "Luput" or d.hasil == "Sempurna"
			local t = luput and s.titikIncar and s.titikIncar + V3(0, 1, 0) or s:sasaran()
			local besar = d.gerak == "Sinema" and (d.akhir and 2 or 1.1) or 1.15
			sambar(t, kaki.Y, besar, K)
			Efek.suara("Sambar", t, d.akhir and 1.1 or 0.9, w.nama)
			Efek.getar(Config.Rasa.GuncangBerat * (besar > 1.5 and 1.2 or 0.6))
			if d.gerak == "Sinema" and d.akhir then
				Efek.tanah(kaki + hadap * 4, 9, K.Aura)
			end
		end
		return true
	end
	return false
end
-- tambahan di titik kena (hanya kalau masuk)
function Skill.kena(d, nama, titik, warna)
	local rupa = nama
	nama = Config.dasar(nama)
	if rupa == "Rasdi" and d.gerak == "Jurus" then
		Rudal.basah(titik)
	end
	if nama == "Ustadz" and (d.gerak == "Jurus" or d.gerak == "Ultimate" or d.gerak == "Sinema") then
		api(titik - V3(0, 1.2, 0), 14)
		Efek.suara("Api", titik, nil, nama)
	elseif nama == "Dukun" and d.gerak == "Jurus" then
		asapGaib(titik, warna)
		Efek.suara("Santet", titik)
		lampu(titik, warna, 5, 14, 0.4)
	elseif nama == "Tuyul" and (d.gerak == "Berat" or d.gerak == "Kembaran" or d.gerak == "Ultimate" or d.gerak == "Sinema") then
		Skill.koin(titik, d.gerak == "Berat" and 8 or 5, 0.9)
		kilauEmas(titik, 12)
		Efek.suara("Koin", titik, nil, nama)
	elseif nama == "Zeus" then
		percikPetir(titik, 8, 16, Config.Karakter[rupa].Aura)
		if d.gerak == "Berat" or d.gerak == "Ringan3" then
			Efek.suara("Setrum", titik, nil, nama)
		end
	elseif rupa == "Jawara" and d.gerak ~= "Eksekusi" then
		daunBerputar(titik, 4)
	elseif rupa == "KuntilanakMerah" then
		mawar(titik, 5, 9)
	end
	if KHAS.Kena[rupa] then
		KHAS.Kena[rupa](titik)
	end
end
function Skill.tikLuka(pos) -- santet menggerogoti dari dalam: tetes gaib keunguan, sengaja bukan merah darah
	Efek.semburan(pos, { umur = 0.6, laju = 9, sebar = 180, besar = 0.36, akhir = 0.14, warna = Color3.fromRGB(150, 40, 170), jumlah = 10, jatuh = -20, hambat = 2, terang = 0.5 })
	asapGaib(pos, Config.Karakter.Dukun.Aura)
	Efek.suara("Santet", pos, 0.45)
end
function Skill.tikBakar(pos)
	Efek.semburan(pos, { umur = 0.5, laju = 10, sebar = 180, besar = 0.3, warna = EMAS, jumlah = 6, jatuh = 7 })
	Efek.suara("Bakar", pos)
end

return Skill
