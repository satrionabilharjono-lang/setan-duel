--!nonstrict
-- SUASANA — kehidupan kecil di map: api obor yang bergoyang, daun gugur, sinar bulan, mata di kegelapan, dan kelelawar.
-- Semuanya digambar di komputer pemain saja dan mengikuti menu Pengaturan.
local RunService = game:GetService("RunService")
local Suara = require(script.Parent.Suara)
local Suasana = {}
local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, rad, pi, noise = math.sin, math.cos, math.rad, math.pi, math.noise
local rgb = Color3.fromRGB
local wadah = Instance.new("Folder")
wadah.Name = "SuasanaLokal"

local obor, lentera, daun, mata, kelelawar, sinar = {}, {}, {}, {}, {}, {}
local pusat = Vector3.zero
local nyala, jumlahDaun = true, 0

local function part(ukuran, warna, bahan, bentuk)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.Color, p.Material = ukuran, warna, bahan
	if bentuk then
		p.Shape = bentuk
	end
	return p
end

local function daunBaru(d, awal)
	local a, r = math.random() * 2 * pi, math.sqrt(math.random()) * 30
	d.x, d.z = cos(a) * r, sin(a) * r
	d.y = awal and math.random() * 15 or 13 + math.random() * 5
	d.laju, d.ayun, d.putar, d.fase = 0.9 + math.random() * 0.9, 0.8 + math.random() * 1.2, 1 + math.random() * 2, math.random() * 6
	d.diam = 0
end

-- sorot cahaya bulan: lembaran cahaya miring yang memudar ke semua tepinya
local function buatSinar(x, z, lebar, tinggi, miring)
	local p = part(V3(0.2, 0.2, 0.2), rgb(255, 255, 255), Enum.Material.SmoothPlastic)
	p.Transparency = 1
	p.CFrame = CF(pusat + V3(x, tinggi / 2 - 2, z))
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(tinggi, tinggi)
	g.LightInfluence, g.Brightness = 0, 0.12
	g.MaxDistance = 220
	local grup = Instance.new("CanvasGroup")
	grup.BackgroundTransparency = 1
	grup.Size = UDim2.fromScale(1, 1)
	grup.GroupTransparency = 0.78
	local bilah = Instance.new("Frame")
	bilah.BackgroundTransparency = 1
	bilah.AnchorPoint = Vector2.new(0.5, 0.5)
	bilah.Position = UDim2.fromScale(0.5, 0.5)
	bilah.Size = UDim2.fromScale(lebar / tinggi, 1)
	bilah.Rotation = miring
	bilah.Parent = grup
	for i = 1, 3 do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = rgb(176, 200, 244)
		f.Position = UDim2.fromScale((i - 1) * 0.3, 0)
		f.Size = UDim2.fromScale(0.42, 1)
		local u = Instance.new("UIGradient")
		u.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, i == 2 and 0 or 0.4), NumberSequenceKeypoint.new(1, 1) })
		u.Parent = f
		f.Parent = bilah
	end
	local tegak = Instance.new("UIGradient")
	tegak.Rotation = 90
	tegak.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.1), NumberSequenceKeypoint.new(0.6, 0.45), NumberSequenceKeypoint.new(0.82, 0.9), NumberSequenceKeypoint.new(1, 1) })
	tegak.Parent = grup
	grup.Parent = g
	g.Parent = p
	p.Parent = wadah
	table.insert(sinar, { p = p, g = g, grup = grup, fase = math.random() * 6 })
end

local padatKini = 1
local neon, bianglala, gondola = {}, nil, {}
-- dipanggil tiap berganti tempat: isi lama dibuang, lalu dibuat lagi sesuai tempatnya
function Suasana.siapkan(arena, tengah, isi)
	pusat = tengah
	isi = isi or {}
	wadah:ClearAllChildren()
	for _, t in { obor, lentera, daun, mata, kelelawar, sinar, neon, gondola } do
		table.clear(t)
	end
	bianglala = nil
	if isi.Lampu then -- pengali terang lampu arena (Config.Peta), supaya dinding putihnya tidak silau
		for _, l in arena:GetDescendants() do
			if l:IsA("PointLight") or l:IsA("SpotLight") then
				local kuat = l:GetAttribute("Kuat") or l.Brightness
				l:SetAttribute("Kuat", kuat)
				l.Brightness = kuat * isi.Lampu
			end
		end
	end
	local n = 0
	for _, d in arena:GetDescendants() do
		if d.Name == "Api" or d.Name == "Tungku" or d.Name == "ApiLentera" or d.Name == "ApiLilin" or d.Name == "IntiLentera" or d.Name == "CahayaCandi" then
			local l = d:FindFirstChildOfClass("PointLight")
			if l then
				table.insert(obor, { l = l, dasar = l.Brightness, jarak = l.Range, fase = math.random() * 40, goyang = (d.Name == "Api" or d.Name == "Tungku") and 0.34 or d.Name == "ApiLilin" and 0.45 or 0.14 })
			end
			if d.Name == "Api" then
				n += 1
				if n % 2 == 0 and not d:FindFirstChild("ApiObor") then
					Suara.ulang("ApiObor", d, 26)
				end
			end
		elseif d.Name == "Lampion" then
			local cf = d:GetAttribute("Letak") or d.CFrame
			d:SetAttribute("Letak", cf)
			table.insert(lentera, { p = d, cf = cf, fase = math.random() * 6 })
		elseif d.Name == "LampuNeon" then -- neon rumah sakit: sesekali berkedip mati
			local l = d:FindFirstChildOfClass("PointLight")
			local warna = d:GetAttribute("Warna") or d.Color
			d:SetAttribute("Warna", warna)
			table.insert(neon, { p = d, l = l, warna = warna, t = math.random() * 6, rusak = #neon % 3 == 0 })
		elseif d.Name == "Putar" and d:IsA("Model") then
			local poros = d.PrimaryPart or d:FindFirstChild("Poros")
			if poros then
				local cf = d:GetAttribute("Letak") or d:GetPivot()
				d:SetAttribute("Letak", cf) -- letak asli, supaya tidak bergeser tiap kembali ke arena ini
				bianglala = { m = d, cf = cf }
			end
		elseif d.Name == "Gondola" and d:IsA("Model") then
			table.insert(gondola, { m = d, sudut = d:GetAttribute("Sudut") or 0 })
		end
	end
	for i = 1, isi.Daun and 18 or 0 do
		local putih = i % 4 == 0
		local p = part(putih and V3(0.24, 0.02, 0.24) or V3(0.3, 0.02, 0.14), putih and rgb(226, 214, 184) or i % 2 == 0 and rgb(104, 70, 34) or rgb(74, 66, 34), Enum.Material.SmoothPlastic)
		p.Name = "Daun"
		local d = { p = p }
		daunBaru(d, true)
		daun[i] = d
	end
	-- sepasang mata yang mengintai dari sela pohon
	for i, q in { { 60, 52 }, { 96, 58 }, { 131, 50 }, { 163, 54 }, { 212, 56 }, { 236, 52 }, { 308, 50 }, { 336, 56 } } do
		if not isi.Mata then
			break
		end
		local a = rad(q[1])
		local pos = pusat + V3(cos(a) * q[2], 3.4 + (i % 3) * 1.3, sin(a) * q[2])
		local muka = CFrame.lookAt(pos, pusat + V3(0, 3, 0))
		local warna = i % 3 == 0 and rgb(255, 72, 48) or rgb(255, 196, 86)
		local m = { b = {}, cf = muka, t = math.random() * 9, buka = 0 }
		for k, x in { -0.27, 0.27 } do
			local p = part(V3(0.2, 0.2, 0.2), warna, Enum.Material.Neon, Enum.PartType.Ball)
			p.Name = "Mata"
			p.CFrame = muka * CF(x, 0, 0)
			p.Transparency = 1
			p.Parent = wadah
			m.b[k] = p
		end
		mata[i] = m
	end
	for i = 1, isi.Kelelawar and 6 or 0 do
		local k = { sayap = {}, r = 24 + i * 7, h = 25 + (i * 5) % 11, laju = 0.22 + 0.05 * (i % 3), fase = i * 1.3 }
		for q = 1, 2 do
			local p = part(V3(1.15, 0.05, 0.7), rgb(14, 13, 18), Enum.Material.SmoothPlastic)
			p.Name = "Kelelawar"
			p.Parent = wadah
			k.sayap[q] = p
		end
		kelelawar[i] = k
	end
	if isi.Sinar then
		buatSinar(-34, -52, 17, 58, 24)
		buatSinar(26, -58, 14, 60, 22)
		buatSinar(58, 8, 15, 54, 24)
		buatSinar(-60, 14, 15, 54, 22)
		buatSinar(10, 58, 16, 56, 24)
	end
	wadah.Parent = workspace
	Suasana.nyala(nyala, padatKini)
end

function Suasana.nyala(ya, padat)
	nyala, padatKini = ya, padat
	jumlahDaun = ya and math.floor(#daun * padat + 0.5) or 0
	for i, d in daun do
		d.p.Parent = i <= jumlahDaun and wadah or nil
	end
	for _, s in sinar do
		s.g.Enabled = ya and padat > 0.5
	end
	for _, k in kelelawar do
		for _, p in k.sayap do
			p.Parent = ya and wadah or nil
		end
	end
	for _, m in mata do
		for _, p in m.b do
			p.Parent = ya and wadah or nil
		end
	end
end
function Suasana.sorak() -- semua mata terbuka bersamaan saat seseorang tumbang
	for _, m in mata do
		m.t, m.buka, m.kedip = 3 + math.random(), 1, nil
	end
end

local t, lambat = 0, 0
RunService.PreRender:Connect(function(dt)
	t += dt
	lambat += dt
	for _, o in obor do
		local g = noise(t * 3.1 + o.fase, o.fase) * 0.9 + noise(t * 9 + o.fase, 7.7) * 0.5
		o.l.Brightness = o.dasar * (1 + o.goyang * g)
	end
	for _, q in neon do
		q.t -= dt
		if q.t <= 0 then
			q.mati = not q.mati and (q.rusak or math.random() < 0.3)
			q.t = q.mati and 0.04 + math.random() * 0.12 or (q.rusak and 0.08 + math.random() * 1.6 or 2 + math.random() * 7)
			q.p.Color = q.mati and rgb(70, 84, 78) or q.warna
			if q.l then
				q.l.Enabled = not q.mati
			end
		end
	end
	if not nyala then
		return
	end
	local cam = workspace.CurrentCamera
	local mataKamera = cam and cam.CFrame.Position or pusat
	for i = 1, jumlahDaun do
		local d = daun[i]
		if d.y > 0.12 then
			d.y -= d.laju * dt
			local s = sin(t * d.ayun + d.fase)
			d.x += (0.5 + s * 0.9) * dt
			d.z += cos(t * d.ayun * 0.7 + d.fase) * 0.6 * dt
			local letak = pusat + V3(d.x, math.max(d.y, 0.1), d.z)
			if (letak - mataKamera).Magnitude < 7 then -- jangan melintas tepat di depan kamera
				daunBaru(d)
			end
			d.p.CFrame = CF(letak) * SUDUT(s * 0.9, t * d.putar + d.fase, cos(t * d.ayun + d.fase) * 0.7)
		else
			d.diam += dt
			if d.diam > 5 then
				daunBaru(d)
			end
		end
	end
	for _, k in kelelawar do
		local a = t * k.laju + k.fase
		local r = k.r + 8 * sin(t * 0.31 + k.fase)
		local pos = pusat + V3(cos(a) * r, k.h + 3 * sin(t * 0.8 + k.fase * 2), sin(a) * r)
		local arah = V3(-sin(a), 0.12 * cos(t * 0.8 + k.fase * 2), cos(a))
		local c = CFrame.lookAlong(pos, arah)
		local kepak = sin(t * 13 + k.fase * 5) * 0.75
		k.sayap[1].CFrame = c * SUDUT(0, 0, kepak) * CF(0.55, 0, 0)
		k.sayap[2].CFrame = c * SUDUT(0, 0, -kepak) * CF(-0.55, 0, 0)
	end
	if lambat < 0.05 then -- sisanya cukup 20 kali per detik
		return
	end
	local jeda = lambat
	lambat = 0
	if bianglala then -- berputar pelan sendiri, gondolanya tetap tegak
		local a = t * 0.07
		bianglala.m:PivotTo(CF(bianglala.cf.Position) * SUDUT(0, 0, a) * bianglala.cf.Rotation)
		for _, g in gondola do
			local s = g.sudut + a
			g.m:PivotTo(CF(bianglala.cf.Position + V3(cos(s) * 22, sin(s) * 22, 0)) * SUDUT(0, 0, 0.05 * sin(t * 0.9 + g.sudut * 3)) * SUDUT(0, rad(90), 0))
		end
	end
	for _, l in lentera do
		l.p.CFrame = l.cf * SUDUT(0.05 * sin(t * 1.1 + l.fase), 0, 0.06 * sin(t * 0.9 + l.fase * 2))
	end
	for _, s in sinar do
		s.grup.GroupTransparency = 0.76 + 0.1 * sin(t * 0.35 + s.fase)
	end
	for _, m in mata do
		m.t -= jeda
		if m.t <= 0 then
			if m.buka > 0 then
				m.t, m.buka = 4 + math.random() * 9, 0
			else
				m.t, m.buka = 2.5 + math.random() * 4, 1
				m.kedip = t + 0.9 + math.random() * 1.4
			end
		end
		local b = m.buka
		if b > 0 and m.kedip and t > m.kedip and t < m.kedip + 0.14 then
			b = 0
		end
		m.v = (m.v or 0) + (b - (m.v or 0)) * 0.5
		for _, p in m.b do
			p.Transparency = 1 - 0.9 * m.v
			p.Size = V3(0.2, 0.2, 0.2) * (0.4 + 0.6 * m.v)
		end
	end
end)

return Suasana
