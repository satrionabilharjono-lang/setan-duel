--!nonstrict
--[[
	PANGGUNG — tempat dan pemeran tambahan di adegan penutup ultimate:
	  Tung Tung : alam sahur (dinding kampung gelap yang menutup, jam merah pukul 3, jendela yang menyala tiap ketukan)
	  Pak Aji   : awan terbelah dan cahaya turun
	  Zeus      : naga petir yang turun dari langit lalu menembus lawan
	  Mas Rasdi : pesawat pengebom yang membawa rudalnya
	Waktunya detik sejak adegan mulai (jam server), jadi sama di kedua layar. Hanya tampilan; hantamannya tetap dari server.
	mulai(o, ke) -> { langkah(t), selesai(paksa) } atau nil. o = isi Sinema.mulai, ke = arah penyerang ke lawan.
]]
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Pose = require(Shared.Pose)
local Efek = require(script.Parent.Efek)
local Suara = require(script.Parent.Suara)
local Naga = require(script.Parent.Naga)
local Rudal = require(script.Parent.Rudal)
local Slot = require(script.Parent.Slot)
local Adegan = require(script.Parent.Adegan)
local Kost = require(script.Parent.Kost)
local V3, CF, SUDUT, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi
local PUTIH, HITAM = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local ASAP = "rbxasset://textures/particles/smoke_main.dds"
local NEON, POLOS = Enum.Material.Neon, Enum.Material.SmoothPlastic
local TEGAK = SUDUT(0, 0, rad(90))
local P = {}
local Panggung = { khas = P }

local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local function pantul(u) -- masuk dengan sedikit kelebihan lalu pas
	u = math.clamp(u, 0, 1) - 1
	return 1 + 2.4 * u * u * u + 1.4 * u * u
end
local function benda(m, ukuran, warna, bahan, bentuk, tembus)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.Color, p.Material, p.Transparency = ukuran, warna, bahan or POLOS, tembus or 0
	if bentuk == "Lonjong" then
		local s = Instance.new("SpecialMesh")
		s.MeshType, s.Parent = Enum.MeshType.Sphere, p
	elseif bentuk then
		p.Shape = bentuk
	end
	p.CFrame = CF(0, -500, 0)
	p.Parent = m
	return p
end
local function warnaDunia(tint, kontras, gelap, jenuh, lama)
	local c = Instance.new("ColorCorrectionEffect")
	c.Name = "AlamUltimate"
	c.Parent = Lighting
	TweenService:Create(c, TweenInfo.new(lama), { TintColor = tint, Contrast = kontras, Brightness = gelap, Saturation = jenuh }):Play()
	return function(cepat)
		TweenService:Create(c, TweenInfo.new(cepat), { TintColor = PUTIH, Contrast = 0, Brightness = 0, Saturation = 0 }):Play()
		task.delay(cepat + 0.05, function()
			c:Destroy()
		end)
	end
end
local function acara(daftar) -- { { detik, fn }, ... } dijalankan sekali saat waktunya lewat. Yang sudah basi (kabar terlambat) dilewati
	local n = 1
	return function(t)
		while daftar[n] and t >= daftar[n][1] do
			if t - daftar[n][1] < 0.4 then
				daftar[n][2]()
			end
			n += 1
		end
	end
end
local function gambar(p, muka, kanvas, terang)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.Brightness = muka, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(kanvas, kanvas), 0, terang
	local grup = Instance.new("CanvasGroup")
	grup.BackgroundTransparency, grup.Size = 1, UDim2.fromScale(1, 1)
	grup.Parent = g
	g.Parent = p
	return grup
end

------------------------------------------------------------------ TUNG TUNG: alam sahur
function P.TungTung(o, c)
	local hemat = Efek.padat < 0.6
	local MERAH, KUNING = rgb(255, 34, 26), rgb(255, 178, 70)
	local w, m = o.wujud[o.oleh], c.m
	local tengah = c.tengah
	local R, TINGGI = 18, 27
	o.sudut.pusat, o.sudut.radius = tengah, R - 2.2 -- kamera tetap di dalam alamnya
	local lepasWarna = warnaDunia(rgb(255, 176, 164), 0.16, -0.05, -0.12, 0.9)
	-- dinding gelap yang bangkit dari tanah, dua bilah tiap ketukan
	local N = hemat and 10 or 14
	local lebar = 2 * R * math.tan(pi / N) + 0.6
	local arah0 = math.atan2(-c.h.Z, -c.h.X)
	local dinding = {}
	for i = 1, N do
		local a = arah0 + pi + (i % 2 == 0 and 1 or -1) * math.floor(i / 2) * 2 * pi / N -- mulai dari belakang lawan, lalu menutup ke kiri dan kanan
		local pos = tengah + V3(cos(a) * R, TINGGI / 2 - 0.5, sin(a) * R)
		dinding[i] = { p = benda(m, V3(lebar, TINGGI, 0.6), i % 2 == 0 and rgb(20, 8, 13) or rgb(15, 6, 11)), cf = CFrame.lookAt(pos, V3(tengah.X, pos.Y, tengah.Z)), saat = 0.2 + math.floor((i - 1) / 2) * 2.1 / (N / 2) }
	end
	local atap = benda(m, V3(0.6, R * 2.1, R * 2.1), rgb(12, 4, 9), POLOS, Enum.PartType.Cylinder, 1)
	atap.CFrame = CF(tengah + V3(0, TINGGI - 1, 0)) * TEGAK
	-- lantainya muka jam raksasa
	local alas = benda(m, V3(R * 1.9, 0.05, R * 1.9), HITAM, POLOS, nil, 1)
	alas.CFrame = CFrame.lookAlong(tengah + V3(0, 0.09, 0), c.h)
	local muka = gambar(alas, Enum.NormalId.Top, 512, 2)
	muka.GroupTransparency = 1
	Adegan.bulatan(muka, 246, 5, MERAH)
	Adegan.bulatan(muka, 214, 2, MERAH, 0.35)
	Adegan.bulatan(muka, 90, 3, MERAH, 0.3)
	for i = 0, 11 do
		local a = i / 12 * 2 * pi
		local d = i % 3 == 0 and 44 or 20
		Adegan.garis(muka, 256 + cos(a) * (240 - d), 256 + sin(a) * (240 - d), 256 + cos(a) * 240, 256 + sin(a) * 240, i % 3 == 0 and 10 or 4, MERAH)
	end
	-- jam merah di langit: jarumnya diputar ketukan sampai menunjuk pukul 3
	local jam = benda(m, V3(9, 9, 0.2), rgb(40, 6, 8), POLOS, nil, 1)
	local letakJam = CFrame.lookAt(tengah + c.h * (R - 1.4) + c.k * 5 + V3(0, 9.4, 0), w.dasar.Position + V3(0, 5, 0))
	local mj = gambar(jam, Enum.NormalId.Front, 400, 2.6)
	mj.GroupTransparency = 1
	local piring = Adegan.bulatan(mj, 190, 9, MERAH)
	piring.BackgroundTransparency, piring.BackgroundColor3 = 0.12, rgb(60, 6, 8)
	for i = 0, 11 do
		local a = i / 12 * 2 * pi
		local d = i % 3 == 0 and 40 or 20
		Adegan.garis(mj, 200 + cos(a) * (176 - d), 200 + sin(a) * (176 - d), 200 + cos(a) * 176, 200 + sin(a) * 176, i % 3 == 0 and 12 or 6, rgb(255, 210, 190))
	end
	local jarum = {}
	for i, q in { { 150, 9 }, { 98, 15 } } do -- panjang, pendek
		local poros = Instance.new("Frame")
		poros.BackgroundTransparency, poros.AnchorPoint, poros.Position, poros.Size = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(20, 20)
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.AnchorPoint, f.Position, f.Size = 0, rgb(255, 232, 214), Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.7), UDim2.fromOffset(q[2], q[1])
		f.Parent, poros.Parent = poros, mj
		jarum[i] = poros
	end
	-- rumah-rumah kampung menempel di dinding; jendelanya menyala satu per satu
	local rumah, jendela = {}, {}
	for i = 1, hemat and 5 or 9 do
		local a = arah0 + pi + (i - (hemat and 3 or 5)) * (hemat and 0.62 or 0.44) + 0.05
		local t = 3 + (i * 7 % 5) * 0.55
		local pos = tengah + V3(cos(a) * (R - 1), 0, sin(a) * (R - 1))
		local cf = CFrame.lookAt(pos, V3(tengah.X, pos.Y, tengah.Z))
		table.insert(rumah, { p = benda(m, V3(4.4, t, 0.8), rgb(8, 3, 6)), cf = cf * CF(0, t / 2, 0) })
		table.insert(rumah, { p = benda(m, V3(3.7, 3.7, 0.7), rgb(8, 3, 6)), cf = cf * CF(0, t, 0) * SUDUT(0, 0, rad(45)) })
		for k = -1, 1, 2 do
			local j = benda(m, V3(0.8, 0.9, 0.1), rgb(24, 10, 12))
			table.insert(rumah, { p = j, cf = cf * CF(k * 1.1, t * 0.56, -0.44) })
			table.insert(jendela, j)
		end
	end
	local lampu = benda(m, V3(0.2, 0.2, 0.2), MERAH, POLOS, nil, 1)
	lampu.CFrame = CF(tengah + V3(0, 9, 0))
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = rgb(255, 70, 54), 42, 0, false, lampu
	-- mata merah di wajahnya
	local mata = {}
	for i, x in { -1, 1 } do
		local b = benda(m, V3(0.2, 0.2, 0.2), MERAH, NEON, Enum.PartType.Ball, 1)
		local g = Instance.new("BillboardGui")
		g.Size, g.LightInfluence, g.Brightness = UDim2.fromScale(0, 0), 0, 4
		for k, u in { 1, 0.45 } do
			local f, cc, gr = Instance.new("Frame"), Instance.new("UICorner"), Instance.new("UIGradient")
			f.BorderSizePixel, f.BackgroundColor3, f.BackgroundTransparency, f.AnchorPoint, f.Position, f.Size = 0, k == 1 and MERAH or rgb(255, 190, 170), k == 1 and 0.45 or 0, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(u, u)
			cc.CornerRadius, cc.Parent = UDim.new(1, 0), f
			gr.Transparency, gr.Parent = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }), k == 1 and f or nil
			f.Parent = g
		end
		g.Parent = b
		mata[i] = { b = b, g = g, x = x }
	end
	local M = Config.Karakter.TungTung.Mata
	-- acara: tiap ketukan
	local rekaman = #Suara.cari("Sahur", w.nama) > 0
	local denyut, jarumKini, jarumTuju = 0, 0, 0
	local daftar = {}
	local ketukan = #Pose.KetukSahur
	for i, t in Pose.KetukSahur do
		table.insert(daftar, { t, function()
			denyut = 1
			jarumTuju = i / ketukan
			local dada = (w.dasar * CF(0, 1.2, -0.4)).Position
			if not rekaman then
				Efek.suara("Ketuk", nil, 1.5 + 0.06 * i, w.nama) -- tanpa letak: selalu terdengar jelas dari kamera mana pun, makin lama makin keras
			end
			Efek.semburan(dada, { umur = 0.35, laju = 14, sebar = 180, besar = 0.35, warna = KUNING, jumlah = 8 })
			Efek.gelombang(tengah + V3(0, 0.15, 0), 5 + i * 1.3, MERAH, 0.5, 0.45)
			Efek.getar(0.14 + 0.03 * i)
			for k = 1, 2 do
				local j = jendela[(i - 1) * 2 + k]
				if j then
					j.Color, j.Material = KUNING, NEON
				end
			end
		end })
	end
	table.insert(daftar, { 2.66, function() -- SAHUR!
		denyut = 1.6
		Slot.tulisan((w.dasar * CF(0, 8.2, 0)).Position, "SAHUUUR!", MERAH)
		for _, j in jendela do
			j.Color, j.Material = MERAH, NEON
		end
		if not rekaman then
			Efek.suara("Ketuk", nil, 2.4, w.nama)
			Efek.suara("Gemuruh")
		end
		Efek.gelombang(tengah + V3(0, 0.15, 0), R, MERAH, 0.8, 0.25)
		Efek.getar(0.9)
		Efek.zoom(6)
	end })
	if rekaman then
		Efek.suara("Sahur", w.dasar.Position + V3(0, 3, 0), nil, w.nama)
	end
	Efek.suara("Gemuruh", nil, 0.5)
	local jalankan = acara(daftar)
	local akhir = c.kena[#c.kena] + 0.55 -- sesudah hantaman terakhir, alamnya runtuh
	local lalu = 0
	local petirMata = 0
	return function(t)
		local dt = math.clamp(t - lalu, 0, 0.1)
		lalu = t
		jalankan(t)
		denyut *= math.exp(-6 * dt)
		local turun = halus(akhir, akhir + 0.5, t)
		for _, d in dinding do
			local u = pantul((t - d.saat) / 0.4) * (1 - turun)
			d.p.CFrame = d.cf + V3(0, -(TINGGI + 1) * (1 - u), 0)
		end
		local kampung = halus(0.5, 1.5, t) * (1 - turun)
		for _, r in rumah do
			r.p.CFrame = r.cf + V3(0, -8.5 * (1 - kampung), 0)
		end
		atap.Transparency = 1 - halus(1.7, 2.3, t) * (1 - turun)
		muka.GroupTransparency = 1 - (0.35 + 0.65 * math.min(denyut, 1)) * halus(0.2, 0.6, t) * (1 - turun)
		l.Brightness = (0.7 + 3 * denyut) * halus(0.3, 1.2, t) * (1 - turun)
		jarumKini += (jarumTuju - jarumKini) * (1 - math.exp(-9 * dt))
		mj.GroupTransparency = 1 - halus(0.9, 1.5, t) * (1 - turun)
		jam.CFrame = letakJam * SUDUT(0, 0, 0.02 * sin(t * 30) * denyut)
		jarum[1].Rotation, jarum[2].Rotation = 360 * 3 * jarumKini, 90 * jarumKini -- berhenti tepat pukul tiga
		-- matanya membara sejak "sahur"
		local merah = halus(2.5, 2.75, t) * (1 - halus(akhir + 0.1, akhir + 0.6, t))
		local kepala = w.dasar * w.gerak:letak("Head")
		for _, q in mata do
			local cf = kepala * CF(M.X * q.x, M.Y, M.Z)
			q.b.CFrame = cf
			q.b.Transparency = 1 - merah
			local s = merah * (0.78 + 0.14 * sin(t * 23) + 0.5 * math.min(denyut, 1))
			q.g.Size = UDim2.fromScale(s, s)
			if merah > 0.5 and t > petirMata then -- jejak merah di udara saat ia bergerak
				Efek.semburan(cf.Position, { umur = 0.32, laju = 0.4, sebar = 180, besar = 0.34, warna = MERAH, jumlah = 1, jatuh = 1 })
			end
		end
		if t > petirMata then
			petirMata = t + (hemat and 0.09 or 0.045)
		end
	end, function()
		lepasWarna(0.4)
	end
end

------------------------------------------------------------------ PAK AJI: awan terbelah, cahaya turun
function P.Ustadz(o, c)
	local hemat = Efek.padat < 0.6
	local w, m = o.wujud[o.oleh], c.m
	local EMAS = w.nama == "Ustadz" and rgb(255, 214, 140) or w.K.Aura
	local lepasWarna = warnaDunia(rgb(255, 238, 208), 0.08, -0.03, 0.05, 1.2)
	local pusatAwan = c.tengah + V3(0, 23, 0)
	local gumpal = {}
	for i = 1, hemat and 14 or 26 do -- dua lapis awan yang semula menutup penuh
		local a = i * 2.39996
		local r = 2.7 * math.sqrt(i) - 2
		local s = 5.4 + 2.6 * math.abs(sin(i * 3.1))
		local p = benda(m, V3(s * 1.5, s * 0.62, s * 1.3), rgb(196, 190, 186):Lerp(rgb(116, 116, 132), 0.5 + 0.5 * sin(i * 1.7)), POLOS, "Lonjong", 1)
		gumpal[i] = { p = p, a = a, r = r, y = 1.6 * sin(i * 2.2) + (i % 2) * 1.8, s = s, f = i * 1.3 }
	end
	-- pancaran cahaya: beberapa berkas lebar dari celah awan ke tanah
	local jangkar = benda(m, V3(0.2, 0.2, 0.2), EMAS, POLOS, nil, 1)
	jangkar.CFrame = CF(c.lantaiB)
	local berkas = {}
	for i = 1, hemat and 3 or 5 do
		local a = i / (hemat and 3 or 5) * 2 * pi
		local x, y = Instance.new("Attachment"), Instance.new("Attachment")
		x.Position, y.Position = V3(cos(a) * 1.6, 25, sin(a) * 1.6), V3(cos(a) * 2.2, 0.1, sin(a) * 2.2)
		x.Parent, y.Parent = jangkar, jangkar
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1, b.FaceCamera, b.Segments = x, y, true, 1
		b.LightEmission, b.LightInfluence, b.Brightness = 1, 0, 1.6
		b.Color = ColorSequence.new(EMAS:Lerp(PUTIH, 0.5), EMAS)
		b.Transparency, b.Width0, b.Width1 = NumberSequence.new(1), 1.5, 3.2
		b.Parent = jangkar
		berkas[i] = { b = b, x = x, y = y, a = a }
	end
	-- lantai: bintang segi delapan (hiasan geometris), berputar pelan
	local alas = benda(m, V3(15, 0.05, 15), PUTIH, POLOS, nil, 1)
	local hias = gambar(alas, Enum.NormalId.Top, 512, 2.2)
	hias.GroupTransparency = 1
	Adegan.bulatan(hias, 246, 4, EMAS)
	Adegan.bulatan(hias, 228, 2, PUTIH, 0.3)
	Adegan.bulatan(hias, 96, 3, EMAS)
	for q = 0, 1 do
		for i = 0, 3 do
			local a1, a2 = i * pi / 2 + q * pi / 4, (i + 1) * pi / 2 + q * pi / 4
			Adegan.garis(hias, 256 + cos(a1) * 224, 256 + sin(a1) * 224, 256 + cos(a2) * 224, 256 + sin(a2) * 224, 4, q == 0 and EMAS or PUTIH)
			Adegan.garis(hias, 256 + cos(a1) * 130, 256 + sin(a1) * 130, 256 + cos(a2) * 130, 256 + sin(a2) * 130, 3, EMAS)
		end
	end
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = EMAS, 40, 0, false, jangkar
	local debu = Instance.new("ParticleEmitter") -- butir cahaya yang naik perlahan
	debu.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	debu.Rate, debu.Lifetime, debu.Speed, debu.SpreadAngle = 34 * math.max(Efek.padat, 0.4), NumberRange.new(1.4, 2.6), NumberRange.new(1, 4), Vector2.new(12, 12)
	debu.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.34), NumberSequenceKeypoint.new(1, 0) })
	debu.Color, debu.LightEmission, debu.LightInfluence, debu.Enabled = ColorSequence.new(EMAS:Lerp(PUTIH, 0.4), EMAS), 1, 0, false
	local kotak = benda(m, V3(15, 0.2, 15), EMAS, POLOS, nil, 1)
	kotak.CFrame = CF(c.tengah + V3(0, 0.3, 0))
	debu.Parent = kotak
	local function baca() -- bacaannya: riak cahaya halus dari depan mulutnya
		local k = w.dasar * w.gerak:letak("Head") * CF(0, 0.42, -0.6)
		Efek.cincin(CFrame.lookAlong(k.Position, k.LookVector), 1.7, EMAS, 0.7, 0.45, k.LookVector * 2.2)
		Efek.suara("Cahaya", k.Position, 0.35, w.nama)
	end
	local function belah()
		Efek.suara("Cahaya", nil, 1, w.nama)
		Efek.suara("Gemuruh", nil, 0.6)
		Efek.getar(0.5)
		Efek.cincin(CF(pusatAwan) * SUDUT(rad(90), 0, 0), 22, EMAS, 1.1, 0.2)
	end
	local function turun(besar)
		return function()
			Efek.gelombang(c.lantaiB + V3(0, 0.1, 0), 9 * besar, EMAS, 0.7, 0.25)
			Efek.semburan(c.lantaiB + V3(0, 0.6, 0), { umur = 0.8, laju = 26 * besar, sebar = 180, besar = 0.5, warna = EMAS, jumlah = math.floor(26 * besar), jatuh = -8, hambat = 2.5 })
			Efek.getar(0.7 * besar)
		end
	end
	local K1, K2 = c.kena[1], c.kena[#c.kena]
	local jalankan = acara({ { 0.2, baca }, { 0.45, baca }, { 0.7, baca }, { 0.95, baca }, { 1.32, belah }, { 1.95, baca }, { K1, turun(1) }, { K1 + 0.35, baca }, { K1 + 0.6, baca }, { K2, turun(1.6) } })
	return function(t)
		jalankan(t)
		local habis = halus(o.sampai - o.t0 - 0.7, o.sampai - o.t0 - 0.15, t)
		local muncul = halus(0.1, 0.8, t) * (1 - habis)
		local buka = halus(1.3, 2.05, t)
		for i, g in gumpal do
			local a = g.a + t * 0.05
			local r = g.r + buka * (9 + 12 / (0.5 + g.r * 0.25)) -- yang di tengah tersibak paling jauh
			g.p.CFrame = CF(pusatAwan + V3(cos(a) * r, g.y + 0.4 * sin(t * 0.9 + g.f), sin(a) * r)) * SUDUT(0, -a, 0)
			g.p.Transparency = 1 - 0.94 * muncul
			g.p.Color = g.p.Color:Lerp(EMAS:Lerp(PUTIH, 0.35), i % 3 == 0 and buka * 0.05 or buka * 0.02)
		end
		local hantam = math.max(math.exp(-4 * math.abs(t - K1 - 0.05)), 1.4 * math.exp(-3 * math.max(t - K2, 0)) * (t >= K2 - 0.05 and 1 or 0))
		local nyala = halus(1.45, 2.2, t) * (1 - habis)
		for i, b in berkas do
			local a = b.a + t * 0.35
			local lebar = 1 + 1.5 * hantam
			b.x.Position, b.y.Position = V3(cos(a) * 1.4, 25, sin(a) * 1.4), V3(cos(a) * 1.8 * lebar, 0.1, sin(a) * 1.8 * lebar)
			b.b.Width0, b.b.Width1 = 1.6 * lebar, 3.4 * lebar
			local k = math.clamp(1 - nyala * (0.13 + 0.04 * sin(t * 2.3 + i * 1.7) + 0.2 * hantam), 0, 1)
			b.b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, k), NumberSequenceKeypoint.new(0.85, k), NumberSequenceKeypoint.new(1, 1) })
		end
		l.Brightness = (1.4 + 6 * hantam) * nyala
		debu.Enabled = t > 0.5 and habis < 0.2
		hias.GroupTransparency = 1 - halus(0.3, 0.9, t) * (1 - habis) * (0.6 + 0.4 * math.min(hantam, 1))
		alas.CFrame = CF(c.tengah + V3(0, 0.1, 0)) * SUDUT(0, t * 0.3, 0)
	end, function()
		lepasWarna(0.5)
	end
end

------------------------------------------------------------------ ZEUS: naga turun dari badai
-- { detik, ke kanan, tinggi, ke depan } terhadap titik di bawah lawan
local JALUR_NAGA = { { 0.45, -20, 31, 32 }, { 0.8, -9, 25, 25 }, { 1.15, 4, 17, 15 }, { 1.5, 6, 11, 4 }, { 1.85, 0, 10.5, -2 }, { 2.15, -9, 11, -9 }, { 2.4, -9.5, 6, -9 } }
function P.Zeus(o, c)
	local w = o.wujud[o.oleh]
	local L = w.K.Aura
	local lepasWarna = warnaDunia(L:Lerp(PUTIH, 0.62), 0.14, -0.09, -0.1, 0.6)
	local K = c.kena
	-- lintasan: diperkenalkan dari langit, menembus lawan tiga kali dari arah berbeda, membubung, lalu menukik
	local titik = table.clone(JALUR_NAGA)
	for _, q in { { K[1], 0, 2.6, 0 }, { K[1] + 0.2, -7, 3.8, 7.5 }, { K[2] - 0.12, -7, 3.4, 1.5 }, { K[2], 0, 2.8, 0 }, { K[2] + 0.18, 5.5, 4.6, -4 }, { K[3] - 0.12, 2.5, 4, -6.5 }, { K[3], 0, 3, 0 }, { K[3] + 0.22, -6, 9, 6 }, { K[4] - 0.42, 3, 21, 1 }, { K[4] - 0.26, 0, 22.5, 0.5 }, { K[4], 0, 1.2, 0 } } do
		table.insert(titik, q)
	end
	local t0, t1 = titik[1][1], titik[#titik][1]
	local lawan = o.wujud[3 - o.oleh]
	local function letak(t)
		t = math.clamp(t, t0, t1)
		local i = 1
		while i < #titik - 1 and t >= titik[i + 1][1] do
			i += 1
		end
		local a, b = titik[i], titik[i + 1]
		local p, q = titik[i - 1] or a, titik[i + 2] or b
		local d = b[1] - a[1]
		local u = (t - a[1]) / d
		local x = {}
		for n = 2, 4 do -- Hermite dengan jarak waktu tak seragam: lajunya sambung-menyambung
			local va = (b[n] - p[n]) / math.max(b[1] - p[1], 0.01) * d
			local vb = (q[n] - a[n]) / math.max(q[1] - a[1], 0.01) * d
			x[n] = (2 * u ^ 3 - 3 * u ^ 2 + 1) * a[n] + (u ^ 3 - 2 * u ^ 2 + u) * va + (3 * u ^ 2 - 2 * u ^ 3) * b[n] + (u ^ 3 - u ^ 2) * vb
		end
		return c.lantaiB + c.k * x[2] + V3(0, math.max(x[3], 0.8), 0) + c.h * x[4]
	end
	local naga
	local lama = t1 - t0
	local function sentuh(besar)
		return function()
			local pos = lawan.dasar * (lawan.gerak:pusat() + V3(0, 1, 0))
			Efek.suara("Sambar", pos, 0.8 * besar, w.nama)
			for _ = 1, 3 do
				Efek.petir(pos, pos + V3(math.random() - 0.5, math.random() - 0.3, math.random() - 0.5) * 9, L, 0.12 * besar, 0.24, 1)
			end
			Efek.semburan(pos, { umur = 0.4, laju = 26, sebar = 180, besar = 0.4, warna = L:Lerp(PUTIH, 0.35), jumlah = math.floor(18 * besar), jatuh = -14, hambat = 3 })
			Efek.getar(0.5 * besar)
		end
	end
	local function awan()
		for i = 1, Efek.padat < 0.6 and 5 or 10 do
			local a = i / 10 * 2 * pi * (Efek.padat < 0.6 and 2 or 1)
			Efek.semburan(c.lantaiB + V3(cos(a) * 11, 22 + (i % 3) * 1.4, sin(a) * 11), { tekstur = ASAP, umur = 2.6, laju = 1.6, sebar = 180, besar = 8, akhir = 13, tembus = 0.3, warna = rgb(46, 52, 78), jumlah = 3, jatuh = 0, terang = 0, pengaruh = 0.6 })
		end
	end
	local function kilat(x, z)
		return function()
			local a = c.lantaiB + c.k * x + c.h * z
			Efek.petir(a + V3(3, 27, 0), a + V3(0, 0.2, 0), L, 0.2, 0.34, 3)
			Efek.suara("Guntur", a, 0.9, w.nama)
			Efek.gelombang(a + V3(0, 0.1, 0), 4, L, 0.45, 0.4)
			Efek.getar(0.35)
		end
	end
	local jalankan = acara({
		{ 0.05, awan }, { 0.3, kilat(-9, 9) }, { t0, function()
			naga = Naga.terbang({ jalur = function(u) return letak(t0 + u * lama) end, lama = lama, warna = L, inti = w.K.Emas and w.K.Emas:Lerp(PUTIH, 0.35) or nil, skala = 1.7 })
		end },
		{ 0.62, kilat(10, 12) }, { 1.45, function() Efek.suara("Guntur", letak(1.5), 1.3, w.nama); Efek.getar(0.7); Efek.cincin(CFrame.lookAt(letak(1.5), w.dasar.Position), 9, L, 0.7, 0.35) end }, { 1.9, awan },
		{ K[1], sentuh(1) }, { K[2], sentuh(1) }, { K[3], sentuh(1.2) }, { K[3] + 0.3, awan }, { K[4] - 0.34, function() Efek.suara("Guntur", nil, 1.3, w.nama) end },
	})
	return function(t)
		jalankan(t)
		o.sudut.benda.Naga = naga and naga.pos or c.lantaiB + V3(0, 20, 0) + c.h * 12
	end, function()
		lepasWarna(0.5)
	end
end

------------------------------------------------------------------ MAS RASDI: pesawat pengebom
function P.Rasdi(o, c)
	local w = o.wujud[o.oleh]
	local mayor = w.nama == "MayorDauf"
	local tiba = c.kena[#c.kena]
	local lepas = tiba - 1.3 -- saat rudalnya dilepas
	local TINGGI, LAJU = 34, 46
	local jalan = Rudal.TurunMiring * TINGGI
	local pesawat
	local function letak(t) -- datang dari seberang, melintas di atas kepala mereka
		return c.lantaiB + c.h * (jalan + (lepas - t) * LAJU) + V3(0, TINGGI + 1.2 * sin(t * 1.4), 0)
	end
	local mulai = lepas - 1.35
	local jalankan = acara({
		{ mulai, function()
			pesawat = Rudal.pesawat(mayor)
			Efek.suara("Pesawat", c.lantaiB + c.h * 20 + V3(0, 14, 0), 1.2, w.nama)
			Efek.suara("Sirene", w.dasar.Position, 0.8, w.nama)
		end },
		{ lepas, function()
			Efek.suara("Rudal", c.lantaiB, 1.2, w.nama)
			Rudal.jatuh(c.lantaiB, c.h, mayor, tiba - lepas, function()
				Efek.suara("Nuklir", c.lantaiB, 1.4, w.nama)
			end, TINGGI - 3)
		end },
	})
	return function(t)
		jalankan(t)
		if pesawat then
			local u = halus(lepas + 1.1, lepas + 1.5, t)
			pesawat.atur(CFrame.lookAlong(letak(t), -c.h) * SUDUT(rad(2 * sin(t * 1.1)), 0, rad(7 * sin(t * 1.3))), t, u)
			if u >= 1 then
				pesawat.buang()
				pesawat = nil
			end
		end
		o.sudut.benda.Pesawat = letak(math.clamp(t, mulai, lepas))
	end, function()
		if pesawat then
			pesawat.buang()
			pesawat = nil
		end
	end
end

Kost.panggung(P) -- Emak-Emak: langit ungu dan kerikil yang terangkat

------------------------------------------------------------------
function Panggung.mulai(o, ke)
	local nama = o.karakter[o.oleh]
	local buat = P[nama] or P[Config.dasar(nama)]
	if not buat then
		return nil
	end
	local m = Instance.new("Model")
	m.Name = "PanggungUltimate"
	m.Parent = Efek.wadah
	local a, b = o.cf[o.oleh].Position, o.cf[3 - o.oleh].Position
	local Y = o.pusat.Y
	local c = { m = m, lantai = Y, h = ke, k = V3(-ke.Z, 0, ke.X), tengah = V3((a.X + b.X) / 2, Y, (a.Z + b.Z) / 2), lantaiA = V3(a.X, Y, a.Z), lantaiB = V3(b.X, Y, b.Z), kena = Config.Karakter[nama].Serangan.Sinema.Kena }
	local langkah, tutup = buat(o, c)
	return {
		langkah = langkah,
		selesai = function()
			tutup()
			m:Destroy()
		end,
	}
end

return Panggung
