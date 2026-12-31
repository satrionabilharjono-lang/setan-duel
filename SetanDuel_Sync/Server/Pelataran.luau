--!nonstrict
--[[
	PELATARAN — memperluas lobi saat server menyala: gerbang, papan, gapura, dan tembok digeser menjauh dari altar, lalu bagian barunya
	diisi lantai batu, taman, lentera, umbul-umbul, dua kolam teratai, dan panggung Paket Legenda.
	Model Lobi di Workspace tidak berubah: matikan dengan Config.Lobi.Luas = 0, lobinya kembali ke ukuran asli.
	Angka di bawah ini jarak dari altar (stud). Karakter di panggung digambar client/Legenda.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, rad, pi, sqrt = math.sin, math.cos, math.rad, math.pi, math.sqrt
local rgb = Color3.fromRGB
local B = Enum.Material
local Pelataran = {}
local LAMA = 50 -- jari-jari tembok asli
local BATU, BATU_GELAP, BATA, EMAS = rgb(86, 79, 85), rgb(62, 56, 62), rgb(98, 58, 44), rgb(186, 138, 58)

local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
-- tinggi tanah di luar lobi, rumusnya sama dengan client/Medan (LAIN.Lobi); luas = berapa jauh lobinya melebar
local function tanah(x, z, luas)
	local dalam, bukit, r = 50.5 + luas, 72 + luas, sqrt(x * x + z * z)
	local h = -0.3 + (math.noise(x / 23, z / 23, 7.25) + 0.2) * halus(dalam + 5, dalam + 28, r)
	return h + halus(bukit, 158, r) * (46 * 0.45 + 46 * (math.noise(x / 66, z / 66, 7.25 * 1.7) + 0.4) + 5 * math.noise(x / 19, z / 19, 7.25))
end
local function part(induk, nama, ukuran, cf, warna, bahan, o)
	local p = Instance.new("Part")
	p.Name = nama
	p.Anchored, p.CanTouch, p.CanQuery = true, false, false
	p.CanCollide = o ~= nil and o.padat == true
	p.CastShadow = o ~= nil and o.bayang == true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if o and o.bulat then -- silinder tegak: ukuran = (garis tengah, tinggi, garis tengah)
		p.Shape = Enum.PartType.Cylinder
		ukuran = V3(ukuran.Y, ukuran.X, ukuran.Z)
		cf *= SUDUT(0, 0, pi / 2)
	end
	p.Size, p.CFrame, p.Color, p.Material = ukuran, cf, warna, bahan
	p.Transparency = o and o.tembus or 0
	p.Parent = induk
	return p
end
local function model(induk, nama)
	local m = Instance.new("Model")
	m.Name = nama
	m.Parent = induk
	return m
end
-- letak pada sudut a (derajat, 0 = arah gerbang tengah, 180 = gapura) sejauh r, menghadap altar
local function letak(a, r, y)
	local x, z = sin(rad(a)) * r, -cos(rad(a)) * r
	return CFrame.lookAt(V3(x, y or 0, z), V3(0, y or 0, 0))
end

local function lentera(induk, cf, terang)
	local m = model(induk, "Lentera")
	part(m, "Lentera", V3(2.3, 0.5, 2.3), cf * CF(0, 0.25, 0), BATU_GELAP, B.Slate, { padat = true })
	part(m, "Lentera", V3(1, 3.2, 1), cf * CF(0, 2.1, 0), BATU, B.Slate, { padat = true, bayang = true })
	part(m, "Lentera", V3(1.9, 0.3, 1.9), cf * CF(0, 3.85, 0), BATU_GELAP, B.Slate)
	local api = part(m, "IntiLentera", V3(1.15, 1.2, 1.15), cf * CF(0, 4.6, 0), rgb(255, 190, 114), B.Neon, { tembus = 0.15 })
	for _, q in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
		part(m, "Lentera", V3(0.2, 1.2, 0.2), cf * CF(q[1] * 0.68, 4.6, q[2] * 0.68), BATU_GELAP, B.Slate)
	end
	part(m, "Lentera", V3(2.3, 0.35, 2.3), cf * CF(0, 5.37, 0), BATA, B.Slate)
	part(m, "Lentera", V3(1.4, 0.4, 1.4), cf * CF(0, 5.75, 0), BATU_GELAP, B.Slate)
	part(m, "Lentera", V3(0.4, 0.7, 0.4), cf * CF(0, 6.3, 0), EMAS, B.Metal)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = rgb(255, 184, 110), 30, 2.3, false
	l:SetAttribute("Kecil", not terang) -- grafik Rendah hanya menyalakan sebagian
	l.Parent = api
end
local function umbul(induk, cf, n) -- umbul-umbul bambu, ujungnya melengkung ke arah altar
	local m = model(induk, "Umbul")
	local KAIN = { rgb(132, 24, 28), rgb(214, 204, 186), rgb(30, 27, 32) }
	part(m, "Umbul", V3(1.5, 0.7, 1.5), cf * CF(0, 0.35, 0), BATU_GELAP, B.Slate, { padat = true, bulat = true })
	part(m, "Umbul", V3(0.34, 11, 0.34), cf * CF(0, 5.6, 0), rgb(120, 104, 58), B.Wood, { bulat = true, bayang = true })
	part(m, "Umbul", V3(0.24, 2.6, 0.24), cf * CF(0, 12, -0.75) * SUDUT(rad(-38), 0, 0), rgb(120, 104, 58), B.Wood, { bulat = true })
	part(m, "Umbul", V3(0.42, 0.42, 0.42), cf * CF(0, 13, -1.6), EMAS, B.Metal)
	part(m, "Umbul", V3(0.08, 6.8, 1.5), cf * CF(0, 7.4, -0.95), KAIN[n % 3 + 1], B.Fabric, { bayang = true })
	part(m, "Umbul", V3(0.1, 0.7, 1.5), cf * CF(0, 4.3, -0.95), EMAS, B.Fabric)
end
local function taman(induk, hiasan, cf, semak, acak)
	part(induk, "Taman", V3(8.4, 0.7, 7.4), cf * CF(0, 0.3, 0), BATU_GELAP, B.Slate, { padat = true })
	part(induk, "Taman", V3(7.4, 0.3, 6.4), cf * CF(0, 0.55, 0), rgb(52, 62, 38), B.Grass)
	if #semak == 0 then
		return
	end
	for _ = 1, 4 do
		local s = semak[acak:NextInteger(1, #semak)]:Clone()
		s.Parent = hiasan
		local di = cf * CF(acak:NextNumber(-2.9, 2.9), 0.7, acak:NextNumber(-2.3, 2.3))
		s:PivotTo(CF(di.Position + V3(0, s.Size.Y * 0.35, 0)) * SUDUT(0, acak:NextNumber(0, 6.28), 0) * s.CFrame.Rotation)
	end
end
local function kolam(induk, cf, acak)
	local m = model(induk, "Kolam")
	local R, N = 7, 20
	for i = 1, N do
		local c = cf * SUDUT(0, i / N * 2 * pi, 0)
		part(m, "Kolam", V3(2 * R * math.tan(pi / N) + 0.35, 1, 1.1), c * CF(0, 0.5, -R), i % 2 == 0 and BATU or BATU_GELAP, B.Slate, { padat = true })
	end
	part(m, "Kolam", V3(R * 2, 0.1, R * 2), cf * CF(0, 0.12, 0), rgb(10, 30, 36), B.Slate, { bulat = true })
	part(m, "Air", V3(R * 2, 0.12, R * 2), cf * CF(0, 0.66, 0), rgb(44, 104, 116), B.Glass, { bulat = true, tembus = 0.42 })
	for i = 1, 7 do
		local a, r = i / 7 * 2 * pi + acak:NextNumber(-0.25, 0.25), acak:NextNumber(3.4, 5.6)
		local c = cf * CF(cos(a) * r, 0.75, sin(a) * r)
		local d = acak:NextNumber(1.2, 1.9)
		part(m, "Teratai", V3(d, 0.06, d), c, rgb(58, 96, 52), B.SmoothPlastic, { bulat = true })
		if i % 2 == 1 then
			for k = 0, 4 do
				part(m, "Teratai", V3(0.2, 0.5, 0.36), c * SUDUT(0, k / 5 * 2 * pi, 0) * CF(0, 0.22, -0.2) * SUDUT(rad(-34), 0, 0), rgb(236, 158, 184), B.SmoothPlastic)
			end
			part(m, "Teratai", V3(0.2, 0.26, 0.2), c * CF(0, 0.2, 0), rgb(255, 214, 120), B.Neon)
		end
	end
	-- candi kecil di tengahnya
	part(m, "Kolam", V3(3.2, 0.8, 3.2), cf * CF(0, 0.6, 0), BATU_GELAP, B.Slate, { padat = true })
	part(m, "Kolam", V3(2.2, 1.6, 2.2), cf * CF(0, 1.8, 0), BATU, B.Slate, { padat = true, bayang = true })
	part(m, "Kolam", V3(2.7, 0.3, 2.7), cf * CF(0, 2.75, 0), BATU_GELAP, B.Slate)
	part(m, "Kolam", V3(1.6, 0.9, 1.6), cf * CF(0, 3.35, 0), BATA, B.Slate)
	part(m, "Kolam", V3(2, 0.25, 2), cf * CF(0, 3.9, 0), BATU_GELAP, B.Slate)
	part(m, "Kolam", V3(0.9, 0.8, 0.9), cf * CF(0, 4.4, 0), BATU, B.Slate)
	local inti = part(m, "Kolam", V3(0.45, 0.8, 0.45), cf * CF(0, 5.2, 0), rgb(150, 236, 224), B.Neon)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = rgb(130, 226, 220), 18, 1.3, false
	l:SetAttribute("Kecil", true)
	l.Parent = inti
end
local function panggung(induk, cf) -- panggung Paket Legenda; cf menghadap altar
	local m = model(induk, "PanggungLegenda")
	local MERAH = rgb(86, 20, 24)
	for i, r in { 12, 10.8, 9.6 } do
		part(m, "Panggung", V3(r * 2, 0.5, r * 2), cf * CF(0, i * 0.5 - 0.25, 0), i % 2 == 1 and BATU_GELAP or BATU, B.Slate, { padat = true, bulat = true })
		part(m, "Panggung", V3(r * 2 + 0.12, 0.09, r * 2 + 0.12), cf * CF(0, i * 0.5 - 0.09, 0), EMAS, B.Metal, { bulat = true })
	end
	part(m, "Panggung", V3(18.4, 0.05, 18.4), cf * CF(0, 1.51, 0), MERAH, B.Fabric, { bulat = true })
	-- latar: dua tiang, tiga kain, dan papan nama
	for _, s in { -1, 1 } do
		local t = cf * CF(s * 8.6, 1.5, 6.2)
		part(m, "Panggung", V3(2.6, 1, 2.6), t * CF(0, 0.5, 0), BATU_GELAP, B.Slate, { padat = true })
		part(m, "Panggung", V3(1.7, 10.4, 1.7), t * CF(0, 6, 0), BATU, B.Slate, { padat = true, bayang = true })
		part(m, "Panggung", V3(2.3, 0.4, 2.3), t * CF(0, 11.3, 0), BATA, B.Slate)
		part(m, "Panggung", V3(1.5, 0.7, 1.5), t * CF(0, 11.8, 0), BATU_GELAP, B.Slate)
		part(m, "Panggung", V3(0.6, 1.2, 0.6), t * CF(0, 12.7, 0), EMAS, B.Metal)
	end
	part(m, "Panggung", V3(15.6, 0.7, 0.9), cf * CF(0, 11.4, 6.2), rgb(74, 54, 38), B.Wood, { bayang = true })
	for i = -1, 1 do
		part(m, "Panggung", V3(4.6, 8.8, 0.14), cf * CF(i * 4.9, 6.7, 6.3), i == 0 and MERAH or rgb(30, 25, 30), B.Fabric)
		part(m, "Panggung", V3(4.6, 0.35, 0.18), cf * CF(i * 4.9, 2.45, 6.28), EMAS, B.Metal)
	end
	part(m, "PapanLegenda", V3(15, 3.4, 0.4), cf * CF(0, 13.6, 5.9) * SUDUT(rad(-7), 0, 0), rgb(24, 18, 24), B.WoodPlanks, { bayang = true })
	for _, y in { 11.8, 15.4 } do
		part(m, "Panggung", V3(15.4, 0.3, 0.6), cf * CF(0, y, 5.9 - (y - 13.6) * 0.12), EMAS, B.Metal)
	end
	-- alas tiap karakter; skinnya di sisi luar, sedikit lebih rendah dan lebih maju
	local isi = Config.Gamepass.Legenda.Karakter
	local tempat = { { -7, -0.4, 0.55 }, { -2.5, 1.9, 1.05 }, { 2.5, 1.9, 1.05 }, { 7, -0.4, 0.55 } }
	for i, q in tempat do
		local nama = isi[i]
		if nama then
			local c = cf * CF(q[1], 1.5, q[2])
			part(m, "Panggung", V3(4, q[3], 4), c * CF(0, q[3] / 2, 0), BATU, B.Slate, { padat = true, bulat = true })
			part(m, "Panggung", V3(4.12, 0.14, 4.12), c * CF(0, q[3] - 0.07, 0), EMAS, B.Metal, { bulat = true })
			local t = part(m, "TempatLegenda", V3(1, 1, 1), c * CF(0, q[3] + 0.02, 0), BATU, B.SmoothPlastic, { tembus = 1 })
			t:SetAttribute("Karakter", nama)
			t:SetAttribute("Urut", i)
		end
	end
	local depan = part(m, "DepanLegenda", V3(1, 1, 1), cf * CF(0, 3, -7.5), BATU, B.SmoothPlastic, { tembus = 1 })
	depan:SetAttribute("Karakter", "")
	for _, s in { -1, 1 } do -- dua cahaya hangat dari depan, supaya wajah mereka terbaca
		local c = part(m, "CahayaLegenda", V3(0.2, 0.2, 0.2), cf * CF(s * 4.6, 7.5, -5.5), BATU, B.SmoothPlastic, { tembus = 1 })
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = rgb(255, 222, 176), 17, 1.9, false
		l.Parent = c
	end
end

local function luaskan(L, D)
	local acak = Random.new(31)
	local function geserkan(d, v)
		if d:IsA("BasePart") then
			d.CFrame += v
		else -- bagiannya digeser langsung: titik pangkal (pivot) model pohon dan bambu tidak bisa dipercaya
			for _, q in d:GetDescendants() do
				if q:IsA("BasePart") then
					q.CFrame += v
				end
			end
		end
	end
	local function keluar(p) -- arah menjauhi altar, sejauh D
		local h = V3(p.X, 0, p.Z)
		return h.Magnitude > 1 and h.Unit * D or Vector3.zero
	end
	for _, m in L.Stasiun:GetChildren() do
		geserkan(m, keluar(m.PapanNama.Position))
	end
	for _, d in L.Stasiun.Latihan:GetDescendants() do -- Latihan pindah ke dekat gapura; tempat lamanya dipakai panggung Legenda, yang terlihat sejak pemain muncul
		if d:IsA("BasePart") then
			d.CFrame = SUDUT(0, -rad(41), 0) * d.CFrame
		end
	end
	-- papan juara: tiap bagian ikut papan yang terdekat
	local papan = { L.PapanBesar.PapanJuara.Position, L.PapanBesar.PapanDuel.Position }
	for _, d in L.PapanBesar:GetChildren() do
		local p = d.Position
		local dekat = (p - papan[1]).Magnitude < (p - papan[2]).Magnitude and papan[1] or papan[2]
		geserkan(d, keluar(dekat))
	end
	for _, d in L.Gapura:GetChildren() do
		geserkan(d, V3(0, 0, D))
	end
	geserkan(L.TitikMasuk, V3(0, 0, D * 0.9)) -- tidak sejauh gapuranya
	local api, isi = nil, L.Obor:GetChildren() -- satu obor = empat bagian di letak yang sama
	for _, d in isi do
		api = keluar(d.Position)
		geserkan(d, api)
	end
	for _, nama in { "PohonMati", "Bambu", "Pisang", "Semak", "BatuBesar" } do
		local f = L:FindFirstChild(nama)
		for _, d in f and f:GetChildren() or {} do
			local b = d:IsA("BasePart") and d or d:FindFirstChildWhichIsA("BasePart", true)
			if b then
				local p = b.Position
				local v = keluar(p)
				geserkan(d, v + V3(0, tanah(p.X + v.X, p.Z + v.Z, D) - tanah(p.X, p.Z, 0), 0))
			end
		end
	end
	-- lantai, pagar tak terlihat, kabut, cahaya bulan
	local k = (LAMA + D) / LAMA
	for _, d in L.Tanah:GetChildren() do
		d.Size = V3(d.Size.X, d.Size.Y + D * 2, d.Size.Z + D * 2)
	end
	for _, d in L.Dinding:GetChildren() do
		geserkan(d, keluar(d.Position))
		d.Size = V3(d.Size.X * k + 0.3, d.Size.Y, d.Size.Z)
	end
	for _, d in L.Suasana:GetChildren() do
		if d.Name == "Kabut" then
			d.Size = V3(d.Size.X * k, d.Size.Y, d.Size.Z * k)
			for _, e in d:GetChildren() do
				if e:IsA("ParticleEmitter") then
					e.Rate *= 1.5
				end
			end
		else
			d.CFrame += V3(d.Position.X, 0, d.Position.Z) * 0.75
		end
	end
	local bulan = L.Suasana:FindFirstChild("CahayaBulan")
	for i = 0, 3 do -- empat cahaya bulan tambahan di bagian barunya
		local b = bulan:Clone()
		b.CFrame = bulan.CFrame.Rotation + V3(sin(rad(45 + i * 90)) * 54, bulan.Position.Y, -cos(rad(45 + i * 90)) * 54)
		local l = b:FindFirstChildOfClass("SpotLight")
		if l then
			l.Brightness *= 1.7
		end
		b.Parent = L.Suasana
	end
	-- tembok pinggir disusun ulang dari dua potongan aslinya
	local bawah, atas = L.Tembok:GetChildren()[1], L.Tembok:GetChildren()[2]
	local R = LAMA + D
	local n = math.floor(2 * pi * R / 6.6)
	local contoh = { bawah:Clone(), atas:Clone() }
	L.Tembok:ClearAllChildren()
	for i = 1, n do
		local a = i / n * 2 * pi
		local x, z = sin(a) * R, -cos(a) * R
		if not (z > 0 and math.abs(x) < 12) then -- celah gapura
			for _, c in contoh do
				local p = c:Clone()
				p.CFrame = CFrame.lookAt(V3(x, c.Position.Y, z), V3(0, c.Position.Y, 0))
				p.Parent = L.Tembok
			end
		end
	end

	------------------------------------------------ isi bagian barunya
	local P = Instance.new("Folder")
	P.Name = "Pelataran"
	local H = Instance.new("Folder") -- dikurangi di grafik Rendah (lihat client/Grafik)
	H.Name = "Hiasan"
	local SELA = { 0, 24, -24, 48, -48, 72, -72, 99, -99, 131, -131, 164, -164 } -- sudut di antara gerbang dan papan
	local TAMAN = { 0, 24, -24, 48, -48, 72, -72, 99, -99 }
	local rTaman = 46 + D - 1.5
	local lantai = Instance.new("Folder")
	lantai.Name = "Lantai"
	lantai.Parent = P
	-- bingkai di batas lantai lama
	for i = 1, 60 do
		local c = letak(i * 6, LAMA + 1.2, -0.13)
		part(lantai, "Lantai", V3(5.3, 0.4, 2.2), c, i % 2 == 0 and BATU_GELAP or rgb(74, 66, 72), B.Slate)
	end
	for i = 1, 60 do
		part(lantai, "Lantai", V3(5.42, 0.1, 0.22), letak(i * 6, LAMA + 2.45, 0.03), EMAS, B.Metal)
	end
	local baris = math.max(math.floor((D - 3) / 4.6 + 0.5), 1)
	local tebal = (D - 2.6) / baris
	for b = 1, baris do
		local r = LAMA + 2.6 + (b - 0.5) * tebal
		local jumlah = math.floor(2 * pi * r / 6.8)
		for i = 1, jumlah do
			local a = (i + (b % 2) * 0.5) / jumlah * 360
			local c = letak(a, r, 0)
			local ada = true
			for _, t in TAMAN do -- tidak perlu lantai di bawah taman
				local q = letak(t, rTaman, 0):PointToObjectSpace(c.Position)
				ada = ada and not (math.abs(q.X) < 2.4 and math.abs(q.Z) < 2)
			end
			if ada then
				local g = acak:NextNumber(0.84, 1.08)
				part(lantai, "Lantai", V3(2 * pi * r / jumlah - 0.14, 0.4, tebal - 0.14), c * CF(0, -0.16 - acak:NextNumber(0, 0.05), 0), Color3.new(BATU.R * g, BATU.G * g, BATU.B * g), b % 3 == 2 and B.Cobblestone or B.Slate)
			end
		end
	end
	local semak = {}
	for _, d in L.Semak:GetChildren() do
		if d:IsA("MeshPart") and d.Size.Y > 2 then
			table.insert(semak, d)
		end
	end
	for _, a in TAMAN do
		local c = letak(a, rTaman)
		taman(P, H, c, semak, acak)
		lentera(P, c * CF(0, 0.6, 0.6), false)
	end
	for i, a in SELA do
		if math.abs(a) ~= 131 then -- di sana jalannya lebih sempit
			umbul(H, letak(a, LAMA + 1.2), i)
		end
		if math.abs(a) ~= 99 then
			lentera(P, letak(a, 35), i % 2 == 1)
		end
	end
	kolam(P, letak(99, 37), acak)
	kolam(P, letak(-99, 37), acak)
	panggung(P, letak(118, 35 + D))
	H.Parent = L
	P.Parent = L
end

function Pelataran.bangun(L)
	local D = Config.Lobi.Luas or 0
	if not L or D <= 0 or L:GetAttribute("Luas") then
		return
	end
	local ok, galat = xpcall(luaskan, debug.traceback, L, D)
	L:SetAttribute("Luas", D)
	if not ok then
		warn("[SetanDuel] Pelataran lobi: " .. tostring(galat))
	end
end

return Pelataran
