--!nonstrict
-- EFEK — percikan, gelombang tanah, debu, sabetan, guncangan.
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Suara = require(script.Parent.Suara)
local Efek = { guncang = 0, fov = 0, padat = 1, guncangan = 1 } -- padat: pengali jumlah partikel (HP lebih kecil)

local wadah = Instance.new("Folder")
wadah.Name = "EfekLokal"
wadah.Parent = workspace

local function titik(pos)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.CFrame = CFrame.new(pos)
	p.Parent = wadah
	return p
end
Efek.wadah, Efek.titik = wadah, titik

Efek.suara = Suara.main -- (nama, letak, keras, karakter)

function Efek.semburan(pos, o)
	local p = titik(pos)
	if o.arah and o.arah.Magnitude > 0.01 then
		p.CFrame = CFrame.lookAlong(pos, o.arah)
	end
	local e = Instance.new("ParticleEmitter")
	e.Texture = o.tekstur or "rbxasset://textures/particles/sparkles_main.dds"
	e.Enabled = false
	e.EmissionDirection = Enum.NormalId.Front
	e.Lifetime = NumberRange.new(o.umur * 0.5, o.umur)
	e.Speed = NumberRange.new(o.laju * 0.35, o.laju)
	e.SpreadAngle = Vector2.new(o.sebar, o.sebar)
	e.Drag = o.hambat or 5
	e.Acceleration = Vector3.new(0, o.jatuh or -12, 0)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, o.besar), NumberSequenceKeypoint.new(1, o.akhir or 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, o.tembus or 0), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(o.warna)
	e.LightEmission = o.terang or 1
	e.LightInfluence = o.pengaruh or 0
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-120, 120)
	e.Parent = p
	e:Emit(math.max(1, math.floor(o.jumlah * Efek.padat + 0.5)))
	Debris:AddItem(p, o.umur + 0.2)
end

-- cincin cahaya berongga: garis terang + pendar lembut. bidang = arah hadap cincin, geser = pindah sambil membesar
function Efek.cincin(bidang, radius, warna, lama, tembus, geser)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(1.5, 1.5, 0.05)
	p.CFrame = bidang
	local info = TweenInfo.new(lama, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local pudar = TweenInfo.new(lama, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for _, muka in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local g = Instance.new("SurfaceGui")
		g.Face = muka
		g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		g.CanvasSize = Vector2.new(320, 320)
		g.LightInfluence = 0
		g.Brightness = 2
		for k, tebal in { 4, 22 } do
			local f = Instance.new("Frame")
			f.BackgroundTransparency = 1
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			f.Size = UDim2.fromOffset(272, 272)
			local sudut = Instance.new("UICorner")
			sudut.CornerRadius = UDim.new(1, 0)
			sudut.Parent = f
			local garis = Instance.new("UIStroke")
			garis.Color = k == 1 and warna:Lerp(Color3.new(1, 1, 1), 0.35) or warna
			garis.Thickness = tebal
			garis.Transparency = k == 1 and tembus * 0.5 or 0.5 + tembus * 0.5
			garis.Parent = f
			f.Parent = g
			TweenService:Create(garis, pudar, { Transparency = 1 }):Play()
		end
		g.Parent = p
	end
	p.Parent = wadah
	TweenService:Create(p, info, { Size = Vector3.new(radius * 2, radius * 2, 0.05), CFrame = geser and bidang + geser or bidang }):Play()
	Debris:AddItem(p, lama + 0.05)
end

function Efek.gelombang(pos, radius, warna, lama, tembus)
	Efek.cincin(CFrame.new(pos + Vector3.new(0, 0.05, 0)) * CFrame.Angles(math.rad(90), 0, 0), radius, warna, lama, tembus or 0.45)
end

function Efek.debu(pos, kuat)
	Efek.semburan(pos, { tekstur = "rbxasset://textures/particles/smoke_main.dds", umur = 0.9, laju = 7 * kuat, sebar = 180, besar = 0.8 * kuat + 0.4, akhir = 3 * kuat, tembus = 0.72, warna = Color3.fromRGB(112, 100, 86), jumlah = math.ceil(7 * kuat), jatuh = 1.5, terang = 0, pengaruh = 1, hambat = 6 })
end

function Efek.kena(pos, arah, berat, aura)
	Efek.semburan(pos, { umur = berat and 0.5 or 0.32, laju = berat and 42 or 27, sebar = 42, besar = berat and 0.85 or 0.5, warna = Color3.fromRGB(255, 214, 170), jumlah = berat and 26 or 13, arah = arah })
	Efek.semburan(pos, { tekstur = "rbxasset://textures/particles/smoke_main.dds", umur = 0.55, laju = 13, sebar = 60, besar = 0.7, akhir = berat and 2.6 or 1.6, tembus = 0.35, warna = Color3.fromRGB(104, 100, 112), jumlah = berat and 12 or 6, arah = arah, terang = 0, pengaruh = 0.7 })
	Efek.bintang(pos, aura, berat and 7 or 4, berat and 0.22 or 0.15)
	if berat then
		Efek.semburan(pos, { umur = 0.45, laju = 18, sebar = 180, besar = 0.5, warna = aura, jumlah = 14 })
	end
end

-- kilatan bintang di titik kena: dua goresan silang dan satu inti terang
local bintang, giliranBintang = {}, 0
function Efek.bintang(pos, warna, besar, lama)
	giliranBintang = giliranBintang % 5 + 1
	local b = bintang[giliranBintang]
	if not b then
		local p = Instance.new("Part")
		p.Name = "Bintang"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		local g = Instance.new("BillboardGui")
		g.LightInfluence, g.Brightness = 0, 3
		g.Parent = p
		b = { p = p, g = g, f = {} }
		for k = 1, 3 do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromScale(0.5, 0.5)
			local u = Instance.new("UIGradient")
			u.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
			u.Parent = f
			f.Parent = g
			b.f[k] = f
		end
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = b.f[3]
		bintang[giliranBintang] = b
	end
	b.p.CFrame = CFrame.new(pos)
	b.g.Size = UDim2.fromScale(besar, besar)
	b.g.StudsOffset = Vector3.new(0, 0, 1.2)
	b.p.Parent = wadah
	lama = lama or 0.16
	local putar = math.random() * 180
	for k, f in b.f do
		f.BackgroundColor3 = k == 3 and warna:Lerp(Color3.new(1, 1, 1), 0.7) or warna:Lerp(Color3.new(1, 1, 1), 0.4)
		f.BackgroundTransparency = 0
		f.Rotation = putar + (k == 2 and 78 or 0)
		f.Size = k == 3 and UDim2.fromScale(0.3, 0.3) or UDim2.fromScale(k == 1 and 0.35 or 0.25, 0.07)
		TweenService:Create(f, TweenInfo.new(lama, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = k == 3 and UDim2.fromScale(0.12, 0.12) or UDim2.fromScale(k == 1 and 1 or 0.7, 0.015) }):Play()
		TweenService:Create(f, TweenInfo.new(lama, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
	end
	b.nomor = (b.nomor or 0) + 1
	local n = b.nomor
	task.delay(lama + 0.03, function()
		if b.nomor == n then
			b.p.Parent = nil
		end
	end)
end

function Efek.blok(pos, arah)
	Efek.semburan(pos, { umur = 0.28, laju = 20, sebar = 70, besar = 0.35, warna = Color3.fromRGB(196, 206, 220), jumlah = 10, arah = -arah })
	Efek.bintang(pos, Color3.fromRGB(170, 190, 220), 2.6, 0.12)
end

function Efek.parry(pos, arah)
	Efek.semburan(pos, { umur = 0.42, laju = 46, sebar = 80, besar = 0.6, warna = Color3.fromRGB(255, 226, 140), jumlah = 34, arah = -arah })
	Efek.bintang(pos, Color3.fromRGB(255, 214, 120), 8, 0.26)
	Efek.cincin(CFrame.lookAlong(pos, arah), 3, Color3.fromRGB(255, 222, 150), 0.35, 0.2)
	local p = titik(pos)
	local l = Instance.new("PointLight")
	l.Color = Color3.fromRGB(255, 220, 140)
	l.Range, l.Brightness = 20, 9
	l.Parent = p
	TweenService:Create(l, TweenInfo.new(0.28), { Brightness = 0 }):Play()
	Debris:AddItem(p, 0.35)
end

function Efek.tanah(pos, radius, warna)
	Efek.gelombang(pos + Vector3.new(0, 0.1, 0), radius, warna, 0.55)
	Efek.debu(pos + Vector3.new(0, 0.4, 0), 2.2)
	local n = Efek.padat < 1 and 6 or 10
	for i = 1, n do -- bongkahan tanah
		local a = i / n * math.pi * 2 + math.random() * 0.4
		local r = radius * (0.3 + math.random() * 0.3)
		local b = Instance.new("Part")
		b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false
		b.Material = Enum.Material.Ground
		b.Color = Color3.fromRGB(72, 60, 50)
		local s = 0.5 + math.random() * 1.1
		b.Size = Vector3.new(s, s * 0.8, s)
		local dasar = CFrame.new(pos + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(math.random() * 2, math.random() * 6, math.random() * 2)
		b.CFrame = dasar * CFrame.new(0, -s, 0)
		b.Parent = wadah
		TweenService:Create(b, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = dasar }):Play()
		task.delay(1.1 + math.random() * 0.5, function()
			TweenService:Create(b, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = dasar * CFrame.new(0, -s * 1.6, 0) }):Play()
		end)
		Debris:AddItem(b, 2.6)
	end
end

function Efek.jeritan(pos, arah, warna)
	for i = 0, 3 do
		task.delay(i * 0.09, function()
			local p = Instance.new("Part")
			p.Shape = Enum.PartType.Ball
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material = Enum.Material.ForceField
			p.Color = warna
			p.Size = Vector3.new(2, 2, 2)
			p.CFrame = CFrame.new(pos + arah * 1.5)
			p.Parent = wadah
			TweenService:Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(15, 15, 15), CFrame = CFrame.new(pos + arah * 8), Transparency = 1 }):Play()
			Debris:AddItem(p, 0.6)
		end)
	end
end

-- gambar bercahaya yang selalu menghadap kamera, membesar lalu memudar (roh macan, bekas cakar)
-- o = { besar, akhir, lama, warna, tembus, putar, geser = Vector3, masuk = bagian awal untuk muncul }
function Efek.gambar(pos, id, o)
	local p = titik(pos)
	local g = Instance.new("BillboardGui")
	g.LightInfluence, g.Brightness = 0, o.terang or 2
	g.Size = UDim2.fromScale(o.besar, o.besar)
	g.Adornee = p
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency = 1
	i.Size = UDim2.fromScale(1, 1)
	i.Image = id
	i.ImageColor3 = o.warna
	i.Rotation = o.putar or 0
	i.ImageTransparency = 1
	i.Parent = g
	g.Parent = p
	local masuk = o.lama * (o.masuk or 0.2)
	TweenService:Create(i, TweenInfo.new(masuk, Enum.EasingStyle.Quad), { ImageTransparency = o.tembus or 0 }):Play()
	TweenService:Create(g, TweenInfo.new(o.lama, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromScale(o.akhir or o.besar, o.akhir or o.besar) }):Play()
	if o.geser then
		TweenService:Create(p, TweenInfo.new(o.lama, o.gaya or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { CFrame = CFrame.new(pos + o.geser) }):Play()
	end
	task.delay(o.lama * 0.5, function()
		TweenService:Create(i, TweenInfo.new(o.lama * 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { ImageTransparency = 1 }):Play()
	end)
	Debris:AddItem(p, o.lama + 0.1)
end

-- kilatan petir bercabang dari satu titik ke titik lain. Berkedip dua kali lalu padam
function Efek.petir(dari, ke, warna, tebal, lama, cabang)
	local panjang = (ke - dari).Magnitude
	if panjang < 0.3 then
		return
	end
	local wadahPetir = titik(dari)
	local n = math.clamp(math.floor(panjang / 1.25), 3, 16)
	local arah = (ke - dari).Unit
	local x = arah:Cross(math.abs(arah.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis).Unit
	local y = arah:Cross(x)
	local titikan = {}
	lama = lama or 0.28
	for k = 0, n do
		local goyang = (k == 0 or k == n) and 0 or math.min(panjang * 0.045, 0.62)
		local a = Instance.new("Attachment")
		a.Parent = wadahPetir
		a.Position = dari:Lerp(ke, k / n) + x * ((math.random() - 0.5) * 2 * goyang) + y * ((math.random() - 0.5) * 2 * goyang) - dari
		titikan[k] = a
	end
	local balok = {}
	local PENDAR = Efek.padat >= 0.6 and { { 2.1, 0.66 }, { 3.6, 0.84 }, { 5.6, 0.92 } } or { { 2.6, 0.72 } }
	local function sambung(a, b, lebar, lapis) -- lapis kosong = inti putih; 1..3 = pendar yang makin lebar dan makin tipis
		local m = Instance.new("Beam")
		m.Attachment0, m.Attachment1 = a, b
		m.FaceCamera, m.Segments = true, 1
		m.LightEmission, m.LightInfluence, m.Brightness = 1, 0, lapis and 2 or 5
		local w = lebar * (lapis and PENDAR[lapis][1] or 1)
		m.Width0, m.Width1 = w, w
		m.Color = ColorSequence.new(lapis and warna or warna:Lerp(Color3.new(1, 1, 1), 0.88))
		m.Transparency = NumberSequence.new(lapis and PENDAR[lapis][2] or 0)
		m.ZOffset = lapis and -0.05 * lapis or 0.1
		m.Parent = wadahPetir
		table.insert(balok, m)
	end
	for k = 1, n do
		local w = tebal * (1.15 - 0.45 * k / n) -- menipis ke ujung
		sambung(titikan[k - 1], titikan[k], w)
		for l = 1, #PENDAR do
			sambung(titikan[k - 1], titikan[k], w, l)
		end
	end
	if cabang ~= 0 and Efek.padat >= 0.6 then
		for _ = 1, cabang or 2 do
			local k = math.random(1, n - 1)
			local lalu = titikan[k]
			local ke2 = lalu.Position
			for _ = 1, 2 do
				ke2 += arah * (0.9 + math.random()) + (x * (math.random() - 0.5) + y * (math.random() - 0.5)) * 3
				local a = Instance.new("Attachment")
				a.Parent = wadahPetir
				a.Position = ke2
				sambung(lalu, a, tebal * 0.45)
				sambung(lalu, a, tebal * 0.45, 1)
				lalu = a
			end
		end
	end
	task.spawn(function()
		for _, v in { { 0.45, 0 }, { 0.12, 0.85 }, { 0.43, 0.1 } } do
			for _, m in balok do
				m.Enabled = v[2] < 0.5
			end
			task.wait(lama * v[1])
		end
		wadahPetir:Destroy()
	end)
	Debris:AddItem(wadahPetir, lama + 0.5)
end

function Efek.asap(pos, warna)
	Efek.semburan(pos, { tekstur = "rbxasset://textures/particles/smoke_main.dds", umur = 0.9, laju = 9, sebar = 180, besar = 1.4, akhir = 3.6, tembus = 0.6, warna = warna, jumlah = 13, jatuh = 3, terang = 0, pengaruh = 0.8 })
end

function Efek.getar(kuat)
	Efek.guncang = math.min(1.4, math.max(Efek.guncang, kuat * Config.Tampilan.GuncangLayar * Efek.guncangan))
end
function Efek.zoom(derajat)
	Efek.fov = derajat
end

return Efek
