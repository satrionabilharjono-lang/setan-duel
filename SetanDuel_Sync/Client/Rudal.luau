--!nonstrict
--[[
	RUDAL — benda skill MAS RASDI (tinta hitam, Rudal Ngawi) dan MAYOR DAUF (ranjau, roket RPG, Rudal Nuklir Ngawi).
	Hanya tampilan: kena atau tidaknya tetap diputuskan server.
	Semua bentuknya dari Part biasa yang dibuat saat dipakai lalu dibuang, jadi tidak menambah beban di luar adegannya.
]]
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Efek = require(script.Parent.Efek)
local Kantor = require(script.Parent.Kantor)
local tiapFrame = Kantor.tiapFrame
local V3, CF, SUDUT, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local rad, sin, cos, pi, exp, clamp = math.rad, math.sin, math.cos, math.pi, math.exp, math.clamp
local PUTIH, ASAP, NYALA = Color3.new(1, 1, 1), "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/fire_main.dds"
local BALOK, SILINDER, BOLA = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Ball
local HITAM, BAJA, TINTA = rgb(24, 24, 27), rgb(66, 66, 72), rgb(9, 9, 12)
local HALUS, LOGAM, NEON = Enum.Material.SmoothPlastic, Enum.Material.Metal, Enum.Material.Neon
local TEGAK = SUDUT(0, 0, rad(90)) -- silinder berdiri
local Rudal = {}

local function halus(a, b, x)
	local u = clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local function bagian(induk, bentuk, ukuran, warna, bahan, tembus)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if bentuk == "Lonjong" then -- bola yang boleh gepeng
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	else
		p.Shape = bentuk
	end
	p.Size, p.Color, p.Material, p.Transparency = ukuran, warna, bahan or HALUS, tembus or 0
	p.CFrame = CF(0, -500, 0)
	p.Parent = induk
	return p
end
local function rakit(induk, isi, k) -- isi = { { bentuk, ukuran, letak, warna, bahan } } -> fungsi(cf, tembus)
	local daftar = {}
	for i, r in isi do
		daftar[i] = { p = bagian(induk, r[1], r[2] * k, r[4], r[5]), cf = r[3].Rotation + r[3].Position * k }
	end
	return function(cf, tembus)
		for _, b in daftar do
			b.p.CFrame = cf * b.cf
			if tembus then
				b.p.Transparency = tembus
			end
		end
	end, daftar
end
local function wadah(nama)
	local m = Instance.new("Model")
	m.Name = nama
	m.Parent = Efek.wadah
	return m
end
local function lampu(pos, warna, kuat, jarak, lama)
	local p = Efek.titik(pos)
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Parent = warna, kuat, jarak, p
	TweenService:Create(l, TweenInfo.new(lama), { Brightness = 0 }):Play()
	Debris:AddItem(p, lama + 0.05)
end

------------------------------------------------------------------ TINTA: gumpalan hitam mengilap menyembur ke depan, jatuh jadi genangan
local function genangan(pos, r, lama)
	local p = bagian(Efek.wadah, SILINDER, V3(0.06, 0.2, 0.2), TINTA)
	p.Reflectance = 0.12
	p.CFrame = CF(pos + V3(0, 0.05 + math.random() * 0.03, 0)) * TEGAK
	TweenService:Create(p, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = V3(0.06, r * 2, r * 2) }):Play()
	TweenService:Create(p, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, lama - 0.6), { Transparency = 1 }):Play()
	Debris:AddItem(p, lama + 0.05)
end
function Rudal.tinta(asal, arah, lantai, jarak) -- semburan melengkung sejauh `jarak`
	local m = wadah("Tinta")
	local n = Efek.padat < 0.6 and 9 or 18
	local butir = {}
	for i = 1, n do
		local a = rad((math.random() - 0.5) * 46)
		local h = CFrame.Angles(0, a, 0):VectorToWorldSpace(arah)
		local j = jarak * (0.35 + 0.65 * math.random())
		local d = 0.35 + 0.75 * math.random() ^ 2
		butir[i] = { p = bagian(m, "Lonjong", V3(d, d, d), TINTA), h = h, j = j, d = d, naik = 0.6 + 1.7 * math.random(), tunda = 0.05 * math.random(), umur = 0.2 + 0.2 * j / jarak }
		butir[i].p.Reflectance = 0.14
	end
	Efek.semburan(asal, { arah = arah, umur = 0.45, laju = 34, sebar = 22, besar = 0.5, akhir = 0.2, warna = TINTA, jumlah = 26, jatuh = -26, hambat = 1.5, terang = 0, pengaruh = 0.4 })
	tiapFrame(0.55, function(_, t)
		for _, b in butir do
			local u = clamp((t - b.tunda) / b.umur, 0, 1)
			if u >= 1 then
				if not b.jatuh then
					b.jatuh = true
					b.p.Transparency = 1
					genangan(V3(b.x.X, lantai, b.x.Z), 0.5 + b.d * (0.9 + 0.8 * math.random()), 2.6)
				end
			else
				local ke = asal + b.h * b.j * u
				local y = asal.Y + (lantai - asal.Y) * u * u + b.naik * 4 * u * (1 - u) * 0.6
				b.x = V3(ke.X, y, ke.Z)
				local l = 1 + 0.9 * (1 - u)
				b.p.Size = V3(b.d, b.d, b.d * l)
				b.p.CFrame = CFrame.lookAlong(b.x, b.h + V3(0, 0.6 - 1.6 * u, 0))
			end
		end
	end, function()
		m:Destroy()
	end)
end
function Rudal.ember(ambil, lama) -- ember kaleng yang diayun; ambil() -> CFrame telapak
	local m = wadah("Ember")
	local atur = rakit(m, {
		{ SILINDER, V3(1.0, 1.05, 1.05), CF(0, 0, 0) * TEGAK, rgb(92, 92, 98), LOGAM }, { SILINDER, V3(0.12, 1.2, 1.2), CF(0, 0.5, 0) * TEGAK, rgb(132, 132, 138), LOGAM },
		{ SILINDER, V3(0.06, 1.0, 1.0), CF(0, 0.56, 0) * TEGAK, TINTA, HALUS },
	}, 1)
	tiapFrame(lama, function(u)
		atur(ambil() * CF(0, -0.55, 0), math.max(1 - halus(0, 0.12, u), halus(0.88, 1, u)))
	end, function()
		m:Destroy()
	end)
end
function Rudal.basah(pos) -- tinta mengenai badan
	Efek.semburan(pos, { umur = 0.6, laju = 13, sebar = 180, besar = 0.45, akhir = 0.15, warna = TINTA, jumlah = 22, jatuh = -24, hambat = 2, terang = 0, pengaruh = 0.4 })
end

------------------------------------------------------------------ RANJAU
local function isiRanjau()
	local isi = { { SILINDER, V3(0.3, 1.9, 1.9), CF(0, 0.15, 0) * TEGAK, rgb(58, 62, 50), LOGAM }, { SILINDER, V3(0.24, 1.35, 1.35), CF(0, 0.36, 0) * TEGAK, rgb(38, 40, 36), LOGAM }, { SILINDER, V3(0.2, 0.5, 0.5), CF(0, 0.52, 0) * TEGAK, rgb(255, 60, 44), NEON } }
	for i = 1, 6 do
		local a = i / 6 * 2 * pi
		table.insert(isi, { BALOK, V3(0.22, 0.34, 0.16), CF(sin(a) * 0.92, 0.17, cos(a) * 0.92) * SUDUT(0, a, 0), rgb(82, 86, 70), LOGAM })
	end
	return isi
end
function Rudal.ranjau(pos, lantai, radius, siap, umur) -- -> fungsi membuangnya. pos = letak di server
	local m = wadah("Ranjau")
	local atur, daftar = rakit(m, isiRanjau(), 1)
	local tempat = CF(pos.X, lantai, pos.Z) * SUDUT(0, math.random() * 6, 0)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = rgb(255, 60, 40), 9, 0, daftar[3].p
	-- lingkaran tipis: batas bahayanya jujur terlihat oleh kedua pemain
	local tanda = bagian(m, SILINDER, V3(0.04, radius * 2, radius * 2), rgb(255, 70, 50), NEON, 1)
	tanda.CFrame = CF(pos.X, lantai + 0.05, pos.Z) * TEGAK
	local hidup, bunyi = true, 0
	tiapFrame(umur + 1, function(_, t)
		if not hidup then
			return
		end
		atur(tempat + V3(0, 1.6 * (1 - halus(0, 0.12, t)), 0))
		local aktif = t >= siap
		local kedip = (t * (aktif and 2.2 or 7)) % 1 < 0.35
		daftar[3].p.Color = kedip and rgb(255, 70, 50) or rgb(70, 20, 16)
		l.Brightness = kedip and 2.4 or 0
		tanda.Transparency = aktif and (kedip and 0.8 or 0.9) or 1
		if aktif and t - bunyi > 1.4 then
			bunyi = t
			Efek.suara("Kedip", tempat.Position, 0.5, "MayorDauf")
		end
	end)
	return function()
		hidup = false
		m:Destroy()
	end
end
function Rudal.ledakanKecil(pos, warna)
	Efek.semburan(pos, { umur = 0.35, laju = 30, sebar = 180, besar = 0.6, warna = rgb(255, 214, 150), jumlah = 22, jatuh = -20, hambat = 2 })
	Efek.semburan(pos, { tekstur = NYALA, umur = 0.4, laju = 12, sebar = 180, besar = 2.2, akhir = 0.6, tembus = 0.1, warna = rgb(255, 140, 60), jumlah = 14, jatuh = 4 })
	Efek.semburan(pos, { tekstur = ASAP, umur = 1.1, laju = 9, sebar = 180, besar = 1.4, akhir = 4.2, tembus = 0.45, warna = rgb(44, 42, 42), jumlah = 14, jatuh = 4, terang = 0, pengaruh = 0.6 })
	Efek.gelombang(pos, 8, warna or rgb(255, 190, 120), 0.4, 0.35)
	lampu(pos, rgb(255, 170, 90), 9, 26, 0.35)
	Efek.getar(0.55)
end

------------------------------------------------------------------ ROKET RPG
function Rudal.roket(induk) -- -> fungsi(cf) dengan -Z = arah terbang
	return rakit(induk, {
		{ SILINDER, V3(1.5, 0.36, 0.36), SUDUT(0, rad(90), 0), rgb(70, 78, 56), LOGAM }, { "Lonjong", V3(0.62, 0.62, 1.5), CF(0, 0, -1.05), rgb(46, 52, 40), LOGAM }, { SILINDER, V3(0.3, 0.44, 0.44), CF(0, 0, 0.8) * SUDUT(0, rad(90), 0), BAJA, LOGAM },
		{ BALOK, V3(0.05, 0.9, 0.4), CF(0, 0, 0.8), BAJA, LOGAM }, { BALOK, V3(0.9, 0.05, 0.4), CF(0, 0, 0.8), BAJA, LOGAM }, { BOLA, V3(0.4, 0.4, 0.4), CF(0, 0, 1.05), rgb(255, 190, 110), NEON },
	}, 1)
end
function Rudal.tabung(ambil, lama) -- peluncur di pundak; ambil() -> CFrame (-Z = arah bidik)
	local m = wadah("Peluncur")
	local atur = rakit(m, {
		{ SILINDER, V3(4.4, 0.5, 0.5), SUDUT(0, rad(90), 0), rgb(70, 78, 56), LOGAM }, { SILINDER, V3(0.7, 0.86, 0.86), CF(0, 0, 2.1) * SUDUT(0, rad(90), 0), rgb(48, 54, 40), LOGAM }, { SILINDER, V3(1.5, 0.62, 0.62), CF(0, 0, -0.2) * SUDUT(0, rad(90), 0), rgb(116, 78, 46), Enum.Material.Wood },
		{ BALOK, V3(0.16, 0.7, 0.26), CF(0, -0.55, -0.9) * SUDUT(rad(-12), 0, 0), rgb(40, 40, 42), HALUS }, { BALOK, V3(0.1, 0.5, 0.16), CF(0.2, 0.42, -0.6), rgb(40, 40, 42), HALUS },
	}, 0.92)
	tiapFrame(lama, function(u)
		atur(ambil(), math.max(1 - halus(0, 0.1, u), halus(0.9, 1, u)))
	end, function()
		m:Destroy()
	end)
end

------------------------------------------------------------------ RUDAL NUKLIR: badan hitam, hidung lancip, empat sirip, tulisan NGAWI
local function isiNuklir(mayor)
	local pita = mayor and rgb(232, 186, 40) or rgb(226, 226, 230)
	local isi = {
		{ SILINDER, V3(5.2, 2, 2), CF(0, 0, 0) * TEGAK, HITAM, HALUS }, { "Lonjong", V3(2, 4.4, 2), CF(0, -2.6, 0), HITAM, HALUS }, { SILINDER, V3(0.34, 2.06, 2.06), CF(0, -1.9, 0) * TEGAK, pita, HALUS }, { SILINDER, V3(0.2, 2.06, 2.06), CF(0, -1.45, 0) * TEGAK, pita, HALUS },
		{ SILINDER, V3(0.34, 2.06, 2.06), CF(0, 1.9, 0) * TEGAK, pita, HALUS }, { SILINDER, V3(0.9, 1.5, 1.5), CF(0, 2.95, 0) * TEGAK, BAJA, LOGAM }, { SILINDER, V3(0.3, 1.1, 1.1), CF(0, 3.5, 0) * TEGAK, rgb(255, 170, 90), NEON },
	}
	for i = 0, 3 do
		local c = SUDUT(0, i * pi / 2 + pi / 4, 0)
		table.insert(isi, { BALOK, V3(0.14, 1.9, 1.5), c * CF(0, 2.5, 1.5), HITAM, HALUS })
		table.insert(isi, { BALOK, V3(0.16, 0.24, 1.5), c * CF(0, 3.5, 1.5), pita, HALUS })
	end
	return isi
end
local function tulisan(induk, k) -- NGAWI di dua sisi badannya
	local papan = {}
	for i, z in { -1, 1 } do
		local p = bagian(induk, BALOK, V3(1.3, 3, 0.05) * k, HITAM, nil, 1)
		local g = Instance.new("SurfaceGui")
		g.Face, g.LightInfluence, g.CanvasSize = Enum.NormalId.Front, 0.3, Vector2.new(130, 300)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.AnchorPoint, t.Position, t.Size, t.Rotation = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(300, 130), 90
		t.Text, t.FontFace, t.TextScaled, t.TextColor3 = "NGAWI", Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold), true, PUTIH
		t.Parent, g.Parent = g, p
		papan[i] = { p = p, cf = CF(0, 0, z * 1.04 * k) * SUDUT(0, z == 1 and pi or 0, 0) }
	end
	return function(cf)
		for _, q in papan do
			q.p.CFrame = cf * q.cf
		end
	end
end
local function sasaranLantai(pos, r, warna, lama) -- lingkaran bidik yang menyempit di lantai
	local p = bagian(Efek.wadah, BALOK, V3(r * 2, 0.05, r * 2), warna, nil, 1)
	p.CFrame = CF(pos + V3(0, 0.08, 0))
	local g = Instance.new("SurfaceGui")
	g.Face, g.LightInfluence, g.Brightness, g.CanvasSize = Enum.NormalId.Top, 0, 2, Vector2.new(512, 512)
	for i, d in { 490, 330, 90 } do
		local f, c, s = Instance.new("Frame"), Instance.new("UICorner"), Instance.new("UIStroke")
		f.BackgroundTransparency, f.AnchorPoint, f.Position, f.Size = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(d, d)
		c.CornerRadius, s.Color, s.Thickness = UDim.new(1, 0), warna, i == 1 and 8 or 5
		c.Parent, s.Parent, f.Parent = f, f, g
		if i == 1 then
			TweenService:Create(f, TweenInfo.new(lama, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.fromOffset(110, 110) }):Play()
		end
	end
	for i = 0, 3 do
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.AnchorPoint, f.Rotation = 0, warna, Vector2.new(0.5, 0.5), i * 90
		f.Position, f.Size = UDim2.fromOffset(256 + 205 * sin(i * pi / 2), 256 + 205 * cos(i * pi / 2)), UDim2.fromOffset(8, 90)
		f.Parent = g
	end
	g.Parent = p
	Debris:AddItem(p, lama)
end

-- ledakan jamur: bola api, dinding debu yang melebar, batang asap, lalu tudung yang bergulung naik
function Rudal.ledakan(pos, mayor)
	local k = mayor and 1.45 or 1.15
	local hemat = Efek.padat < 0.6
	local m = wadah("Ledakan")
	local API, JINGGA = rgb(255, 226, 170), rgb(255, 128, 44)
	local inti, bola = bagian(m, BOLA, V3(1, 1, 1), API, NEON), bagian(m, BOLA, V3(1, 1, 1), JINGGA, NEON, 0.35)
	local nTudung, nBatang = hemat and 16 or 26, hemat and 6 or 9
	local tudung, batang = {}, {}
	for i = 1, nTudung do -- dua lapis gumpalan: cincin luar yang bergulung, dan gundukan di atasnya
		local atas = i % 3 == 0
		tudung[i] = { p = bagian(m, "Lonjong", V3(1, 1, 1), JINGGA), a = i * 2.39996, atas = atas, s = (atas and 0.8 or 0.62) + 0.3 * math.random(), f = i * 1.7, j = atas and 0.5 * math.random() or 0.8 + 0.35 * math.random(), gelap = 0.75 + 0.5 * math.random() }
	end
	local pucuk = bagian(m, "Lonjong", V3(1, 1, 1), JINGGA)
	for i = 1, nBatang do
		batang[i] = { p = bagian(m, "Lonjong", V3(1, 1, 1), JINGGA), u = (i - 0.5) / nBatang, a = i * 2.4, s = 0.75 + 0.45 * math.random() }
	end
	-- asap sungguhan yang ikut naik: inilah yang paling terlihat, gumpalannya hanya jadi isi yang menyala di dalamnya
	local function asap(ukuran, rate, besar)
		local p = bagian(m, BALOK, ukuran, HITAM, nil, 1)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = ASAP, hemat and rate * 0.45 or rate, NumberRange.new(0.8, 1.25), NumberRange.new(1, 4), Vector2.new(180, 180)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, besar * 0.7), NumberSequenceKeypoint.new(1, besar * 1.5) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.18, 0.12), NumberSequenceKeypoint.new(0.6, 0.35), NumberSequenceKeypoint.new(1, 1) })
		e.LightInfluence, e.LightEmission, e.Rotation, e.RotSpeed, e.ZOffset = 0.15, 0.05, NumberRange.new(0, 360), NumberRange.new(-50, 50), 1.5
		e.Parent = p
		return p, e
	end
	local puncak, e = asap(V3(9, 2.4, 9) * k, 130, 4.6 * k)
	local tiangAsap, e2 = asap(V3(1.4, 2, 1.4) * k, 80, 2.8 * k)
	local ABU, ABU2 = rgb(60, 56, 56), rgb(28, 26, 28)
	local LAMA = 2.1
	tiapFrame(LAMA, function(_, t)
		local isi = halus(0.32, 0.78, t) -- gumpalan menyalanya padam, tinggal asapnya
		-- kilat inti
		local r = (2 + 8 * (1 - exp(-t * 11))) * k
		inti.Size = V3(1, 1, 1) * r * (1 - 0.25 * halus(0.12, 0.35, t))
		inti.CFrame, inti.Transparency = CF(pos + V3(0, r * 0.22, 0)), halus(0.06, 0.28, t)
		bola.Size = V3(1, 1, 1) * r * 1.3
		bola.CFrame, bola.Transparency = CF(pos + V3(0, r * 0.25, 0)), 0.45 + 0.55 * halus(0.08, 0.34, t)
		-- tudung jamur bergulung: donat yang naik sambil berputar ke dalam
		local naik = (1.5 + 10.5 * (1 - exp(-t * 2.4))) * k
		local lebar = (1 + 4.4 * (1 - exp(-t * 2.8))) * k
		local dingin = halus(0.12, 0.95, t)
		for _, b in tudung do
			local s = (1.6 + 2.3 * (1 - exp(-t * 3))) * b.s * k
			local g = t * 3 + b.f
			local j = lebar * b.j + (b.atas and 0 or cos(g) * 0.7 * k)
			b.p.Size = V3(s, s * 0.88, s)
			b.p.CFrame = CF(pos + V3(cos(b.a) * j, naik + (b.atas and 1.5 * k or sin(g) * 0.7 * k), sin(b.a) * j)) * SUDUT(g, b.a, g * 0.5)
			b.p.Color = JINGGA:Lerp(rgb(150, 62, 26), halus(0.1, 0.5, t)):Lerp(b.atas and ABU or ABU2, clamp(dingin * b.gelap - (b.atas and 0 or 0.15 * sin(g)), 0, 1))
			b.p.Material = dingin < 0.25 and NEON or HALUS
			b.p.Transparency = isi
		end
		local s = (2.6 + 5.4 * (1 - exp(-t * 2.8))) * k
		pucuk.Size, pucuk.CFrame = V3(s, s * 0.62, s), CF(pos + V3(0, naik + 0.6 * k, 0))
		pucuk.Color, pucuk.Transparency = JINGGA:Lerp(ABU2, dingin), isi
		puncak.Size = V3(lebar * 1.9, 2.4 * k, lebar * 1.9)
		puncak.CFrame = CF(pos + V3(0, naik + 0.4 * k, 0))
		tiangAsap.Size = V3(1.4 * k, naik, 1.4 * k)
		tiangAsap.CFrame = CF(pos + V3(0, naik / 2, 0))
		local warna = rgb(255, 146, 62):Lerp(rgb(122, 62, 38), halus(0.1, 0.45, t)):Lerp(rgb(104, 98, 96), halus(0.4, 1, t))
		e.Color, e2.Color = ColorSequence.new(warna, warna:Lerp(rgb(58, 54, 54), 0.6)), ColorSequence.new(warna)
		e.Enabled, e2.Enabled = t < LAMA - 0.85, t < LAMA - 0.85
		for _, b in batang do
			local q = (1.3 + 1.1 * (1 - exp(-t * 3)) + 1.4 * (1 - b.u) ^ 2) * b.s * k
			b.p.Size = V3(q, q * 1.3, q)
			b.p.CFrame = CF(pos + V3(cos(b.a + t * 2) * 0.45 * k, naik * b.u * 0.98, sin(b.a + t * 2) * 0.45 * k)) * SUDUT(0, t * 3 + b.a, 0)
			b.p.Color = rgb(255, 150, 66):Lerp(ABU2, halus(0.1 + b.u * 0.2, 0.9 + b.u * 0.2, t))
			b.p.Transparency = isi
		end
	end, function()
		m:Destroy()
	end)
	-- dinding debu melebar di permukaan tanah
	for i = 1, hemat and 8 or 16 do
		local a = i / (hemat and 8 or 16) * 2 * pi
		local h = V3(cos(a), 0.12, sin(a))
		Efek.semburan(pos + h * 1.5 + V3(0, 0.6, 0), { arah = h, tekstur = ASAP, umur = 1.1, laju = 34 * k, sebar = 12, besar = 1.6, akhir = 5.5 * k, tembus = 0.5, warna = rgb(126, 112, 98), jumlah = 3, jatuh = 1.5, terang = 0.05, pengaruh = 0.8, hambat = 2.2 })
	end
	local bawah = pos + V3(0, 0.6, 0)
	Efek.semburan(bawah, { umur = 0.9, laju = 46 * k, sebar = 180, besar = 0.7, warna = API, jumlah = hemat and 20 or 44, jatuh = -30, hambat = 1.6 })
	Efek.semburan(bawah, { tekstur = ASAP, umur = 1.8, laju = 26 * k, sebar = 180, besar = 3, akhir = 8, tembus = 0.55, warna = rgb(70, 66, 64), jumlah = hemat and 10 or 22, jatuh = 2, terang = 0, pengaruh = 0.7, hambat = 3 })
	Efek.tanah(pos, 12 * k, JINGGA)
	for i = 0, mayor and 3 or 1 do
		task.delay(i * 0.13, function()
			Efek.gelombang(pos + V3(0, 0.15 + i * 0.3, 0), (20 + i * 7) * k, i % 2 == 0 and PUTIH or JINGGA, 0.7, 0.3 + 0.1 * i)
		end)
	end
	lampu(pos + V3(0, 5, 0), rgb(255, 190, 120), 14, 60, 0.9)
	Efek.getar(1.4)
	if mayor then -- tiang cahaya, cincin di langit, dan abu yang turun setelahnya
		local tiang = bagian(Efek.wadah, SILINDER, V3(120, 3, 3), API, NEON, 0.25)
		tiang.CFrame = CF(pos + V3(0, 60, 0)) * TEGAK
		TweenService:Create(tiang, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = V3(120, 0.1, 0.1), Transparency = 1 }):Play()
		Debris:AddItem(tiang, 0.55)
		task.delay(0.35, function()
			Efek.cincin(CF(pos + V3(0, 11, 0)) * SUDUT(rad(90), 0, 0), 22, rgb(236, 232, 226), 0.9, 0.35)
			Efek.getar(0.9)
		end)
		task.delay(0.8, function()
			for i = 1, hemat and 2 or 5 do
				Efek.semburan(pos + V3(cos(i * 1.3) * 7, 15, sin(i * 1.3) * 7), { umur = 2.4, laju = 3, sebar = 180, besar = 0.3, akhir = 0.2, warna = rgb(170, 168, 166), jumlah = 12, jatuh = -5, hambat = 1, terang = 0.1, pengaruh = 0.6 })
			end
		end)
	end
end
Rudal.TurunMiring = 0.42 -- tiap 1 stud turun, rudalnya datang dari sejauh ini ke belakang
function Rudal.jatuh(tujuan, dari, mayor, lama, saatTiba, tinggi) -- dari = arah datangnya (mendatar), sedikit miring. tinggi = ketinggian mulai (kosong = dari luar layar)
	local k = mayor and 1.95 or 1.45
	local m = wadah("Rudal")
	local atur, daftar = rakit(m, isiNuklir(mayor), k)
	local tulis = tulisan(m, k)
	local tepi = Instance.new("Highlight") -- badannya hitam: garis terang supaya kelihatan di langit malam
	tepi.FillTransparency, tepi.OutlineColor, tepi.OutlineTransparency, tepi.DepthMode, tepi.Parent = 1, rgb(255, 214, 170), 0.15, Enum.HighlightDepthMode.Occluded, m
	local ekor = daftar[7].p
	local a, b, trail = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Trail")
	a.Position, b.Position = V3(0, 0, 0.9 * k), V3(0, 0, -0.9 * k)
	a.Parent, b.Parent = ekor, ekor
	trail.Attachment0, trail.Attachment1, trail.FaceCamera, trail.Lifetime, trail.LightEmission, trail.LightInfluence = a, b, true, 0.55, 0.2, 0.4
	trail.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 200, 130)), ColorSequenceKeypoint.new(0.2, rgb(150, 146, 144)), ColorSequenceKeypoint.new(1, rgb(60, 58, 60)) })
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	trail.WidthScale = NumberSequence.new(0.9, 2.2)
	trail.Parent = ekor
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Parent = rgb(255, 170, 90), 6, 26, ekor
	sasaranLantai(tujuan, 7 * k, rgb(255, 58, 44), lama)
	local arah = (V3(0, 1, 0) + dari * Rudal.TurunMiring).Unit
	local mulai = tinggi and tinggi / arah.Y - 4.6 * k or 78
	local hadap = CFrame.lookAlong(Vector3.zero, arah:Cross(V3(dari.Z, 0, -dari.X)), arah) -- sumbu Y = ekor
	local lalu = 0
	tiapFrame(lama, function(u, t)
		local s = mulai * (1 - u ^ (tinggi and 1.9 or 1.55)) -- makin dekat makin cepat
		local c = (hadap + tujuan + arah * (s + 4.6 * k)) * SUDUT(0, t * 1.6, 0)
		if tinggi and u < 0.45 then -- baru lepas dari perut pesawat: masih mendatar, lalu menunduk
			local v = 1 - halus(0, 0.45, u)
			c = CFrame.new(c.Position) * (hadap:Lerp(CFrame.lookAlong(Vector3.zero, V3(0, 1, 0), dari), v)) * SUDUT(0, t * 1.6, 0)
		end
		atur(c)
		tulis(c)
		if t - lalu > (Efek.padat < 0.6 and 0.09 or 0.045) then
			lalu = t
			Efek.semburan((c * CF(0, 4 * k, 0)).Position, { tekstur = ASAP, umur = 0.8, laju = 3, sebar = 180, besar = 1.6 * k, akhir = 3.6 * k, tembus = 0.5, warna = rgb(120, 116, 114), jumlah = 2, jatuh = 0, terang = 0.1, pengaruh = 0.6 })
		end
	end, function()
		m:Destroy()
		Rudal.ledakan(tujuan, mayor)
		saatTiba()
	end)
end

------------------------------------------------------------------ PESAWAT PENGEBOM: badan gemuk, empat mesin, lampu berkedip. -Z = arah terbang
function Rudal.pesawat(mayor) -- -> { atur(cf, t, pudar), buang() }
	local BADAN, SAYAP, GELAP = mayor and rgb(96, 106, 74) or rgb(120, 124, 134), mayor and rgb(80, 88, 60) or rgb(98, 102, 112), rgb(40, 42, 48)
	local m = wadah("Pesawat")
	local DATAR = SUDUT(0, rad(90), 0)
	local isi = {
		{ SILINDER, V3(17, 3.2, 3.2), DATAR, BADAN, HALUS }, { "Lonjong", V3(3.2, 3.2, 5.6), CF(0, 0, -8.5), BADAN, HALUS }, { "Lonjong", V3(2.7, 2.7, 9), CF(0, 0.35, 8.5), BADAN, HALUS }, { "Lonjong", V3(2, 1.3, 2.6), CF(0, 1.1, -8.4), rgb(150, 200, 236), HALUS },
		{ BALOK, V3(15, 0.4, 3.6), CF(-7.6, 0.4, 0.6) * SUDUT(0, rad(-13), rad(-3)), SAYAP, HALUS }, { BALOK, V3(15, 0.4, 3.6), CF(7.6, 0.4, 0.6) * SUDUT(0, rad(13), rad(3)), SAYAP, HALUS },
		{ BALOK, V3(9.6, 0.3, 2.2), CF(0, 0.9, 11.4), SAYAP, HALUS }, { BALOK, V3(0.3, 4.6, 2.8), CF(0, 2.9, 11.2) * SUDUT(rad(-18), 0, 0), SAYAP, HALUS },
		{ BALOK, V3(1.9, 0.2, 5.4), CF(0, -1.6, 0.4), GELAP, HALUS }, -- pintu bom
		{ BOLA, V3(0.7, 0.7, 0.7), CF(-14.6, 0.9, 3.8), rgb(255, 50, 40), NEON }, { BOLA, V3(0.7, 0.7, 0.7), CF(14.6, 0.9, 3.8), rgb(80, 255, 120), NEON }, { BOLA, V3(0.6, 0.6, 0.6), CF(0, 5.2, 12), PUTIH, NEON },
	}
	local mesin = { -9.4, -5, 5, 9.4 }
	for _, x in mesin do
		table.insert(isi, { SILINDER, V3(3.4, 1.5, 1.5), CF(x, 0.1, -1.6 + math.abs(x) * 0.22) * DATAR, GELAP, LOGAM })
	end
	local atur, daftar = rakit(m, isi, 1)
	local baling = {}
	for i, x in mesin do
		baling[i] = { p = bagian(m, SILINDER, V3(0.12, 3.5, 3.5), rgb(210, 214, 220), HALUS, 0.68), cf = CF(x, 0.1, -3.45 + math.abs(x) * 0.22) * DATAR }
	end
	local tepi = Instance.new("Highlight") -- garis tepi supaya bentuknya terbaca di langit malam
	tepi.FillTransparency, tepi.OutlineColor, tepi.OutlineTransparency, tepi.DepthMode, tepi.Parent = 1, rgb(214, 224, 240), 0.35, Enum.HighlightDepthMode.Occluded, m
	for _, i in { 5, 6 } do -- jejak putih dari kedua sayap
		local a, b, t = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Trail")
		a.Position, b.Position = V3(i == 5 and -6 or 6, 0.3, 1.8), V3(i == 5 and -6 or 6, -0.3, 1.8)
		a.Parent, b.Parent = daftar[i].p, daftar[i].p
		t.Attachment0, t.Attachment1, t.FaceCamera, t.Lifetime, t.LightInfluence = a, b, true, 0.9, 0.3
		t.Color, t.Transparency = ColorSequence.new(rgb(226, 230, 238)), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
		t.Parent = daftar[i].p
	end
	return {
		atur = function(cf, t, pudar)
			atur(cf, pudar > 0 and pudar or nil)
			tepi.OutlineTransparency = 0.35 + 0.65 * pudar
			for i = 10, 12 do
				daftar[i].p.Transparency = math.max(pudar, (t * 2.4 + i * 0.33) % 1 < 0.4 and 0 or 0.85)
			end
			for _, b in baling do
				b.p.CFrame = cf * b.cf
				b.p.Transparency = math.max(pudar, 0.62 + 0.14 * sin(t * 50))
			end
		end,
		buang = function()
			m:Destroy()
		end,
	}
end
return Rudal
