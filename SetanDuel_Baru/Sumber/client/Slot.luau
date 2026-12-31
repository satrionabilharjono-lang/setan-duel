--!nonstrict
--[[
	SLOT — mesin slot milik skin AKANG RUNGKAD. Hanya tampilan jurus: tidak ada koin yang dipasang, tidak ada undian,
	hasil gulungannya sudah ditentukan dari awal dan selalu sama. Damage-nya tetap dihitung server seperti Akang biasa.
	Slot.mesin{ cf = letak di lantai (menghadap -Z), skala, hasil = { "7", "7", "7" }, langit = true } -> mesin
	  mesin:tarik()  mesin:henti(i)  mesin:semprot(arah, jumlah)  mesin:roboh(saatJatuh)  mesin:tutup()
	Slot.melayang(ambilTitik, hasil) -> panel gulungan kecil di atas kepala, dengan perintah yang sama
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local AlatSpec = require(ReplicatedStorage:WaitForChild("Shared").AlatSpec)
local Efek = require(script.Parent.Efek)
local Hemat = require(script.Parent.Hemat)
local Slot = {}
local Mesin = {}
Mesin.__index = Mesin

local V3, CF, SUDUT, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local EMAS, UNGU, KERTAS = rgb(255, 200, 74), rgb(48, 14, 66), rgb(250, 240, 214)
local SIMBOL = { "7", "🍒", "🍋", "🔔", "💎", "💀" }
local hidup, jalan = {}, nil

local function halus(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

------------------------------------------------------------------ satu gulungan: tiga simbol yang bergeser turun
local function gulungan(induk, x, l, t, nomor)
	local f = Instance.new("Frame")
	f.BackgroundColor3, f.BorderSizePixel, f.ClipsDescendants = KERTAS, 0, true
	f.Position, f.Size = UDim2.fromScale(x, 0.06), UDim2.fromScale(l, 0.88)
	f.Parent = induk
	local label = {}
	for i = 1, 3 do
		local k = Instance.new("TextLabel")
		k.BackgroundTransparency, k.Size = 1, UDim2.fromScale(1, 0.72)
		k.TextScaled, k.Font = true, Enum.Font.Bangers
		k.Parent = f
		label[i] = k
	end
	local bayang = Instance.new("Frame") -- lengkung silinder: gelap di atas dan bawah
	bayang.BackgroundColor3, bayang.BorderSizePixel, bayang.Size, bayang.ZIndex = rgb(30, 10, 34), 0, UDim2.fromScale(1, 1), 3
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.28, 0.9), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(0.72, 0.9), NumberSequenceKeypoint.new(1, 0.15) })
	g.Parent = bayang
	bayang.Parent = f
	local R = { off = nomor * 1.7, laju = 0, akhir = nil, f = f }
	local tetap = {}
	local function simbol(i)
		return tetap[i] or SIMBOL[(i * 5 + nomor * 2) % #SIMBOL + 1]
	end
	function R.gambar()
		local dasar = math.floor(R.off)
		local sisa = R.off - dasar
		for i, k in label do
			local s = simbol(dasar + i - 1)
			if k.Text ~= s then
				k.Text = s
				k.TextColor3 = s == "7" and rgb(214, 24, 36) or rgb(255, 255, 255)
			end
			k.Position = UDim2.fromScale(0, 0.14 + (sisa - (i - 1)) * 0.8)
		end
	end
	function R.berhenti(s)
		R.akhir = math.ceil(R.off) + 1
		tetap[R.akhir] = s
	end
	function R.langkah(dt)
		if R.akhir then
			local d = R.akhir - R.off
			if d < 0.004 then
				R.off, R.laju, R.akhir = R.akhir, 0, nil
			else
				R.off += math.min(d, math.max(d * 16, 2) * dt)
			end
		elseif R.laju > 0 then
			R.off += R.laju * dt
		else
			return
		end
		R.gambar()
	end
	R.gambar()
	return R
end
local function tigaGulungan(induk)
	local r = {}
	for i = 1, 3 do
		r[i] = gulungan(induk, 0.02 + (i - 1) * 0.327, 0.306, 1, i)
	end
	return r
end

local function putar(dt)
	for m in hidup do
		m.t += dt
		if m.t > m.lama and not m.pergi then
			m:tutup()
		end
		m:_langkah(dt)
	end
	if not next(hidup) and jalan then
		jalan:Disconnect()
		jalan = nil
	end
end
local function daftarkan(m)
	hidup[m] = true
	jalan = jalan or RunService.PreRender:Connect(putar)
	return m
end

------------------------------------------------------------------ bagian 3D
local function bagian(nama, skala, induk)
	local w = ReplicatedStorage:FindFirstChild("ModelKarakter")
	local asal = w and w:FindFirstChild("AlatSkill") and w.AlatSkill:FindFirstChild(nama)
	local sp = AlatSpec[nama]
	local p
	if asal then
		p = asal:Clone()
		Hemat.alat(p)
	else -- mesh belum terpasang di place: kotak polos
		p = Instance.new("Part")
		p.Color = nama == "MesinSlot" and rgb(140, 20, 34) or rgb(210, 210, 216)
	end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, nama == "MesinSlot"
	p.Size = sp.Ukuran * skala
	p.Parent = induk
	return p, CF(sp.Pusat * skala)
end

function Slot.contoh(induk) -- mesin dan tuas ditempel ke induk supaya teksturnya ikut dimuat lebih awal
	for _, n in { "MesinSlot", "TuasSlot" } do
		local p = bagian(n, 0.5, induk)
		p.CFrame = induk:GetPivot()
	end
end
function Slot.mesin(o)
	local s = o.skala or 1
	local self = setmetatable({ t = 0, lama = o.lama or 6, cf = o.cf, s = s, hasil = o.hasil or { "7", "7", "7" }, langit = o.langit, tuas = 0, tuTuas = 0, miring = 0 }, Mesin)
	local m = Instance.new("Model")
	m.Name = "MesinSlot"
	self.model = m
	self.badan, self.gBadan = bagian("MesinSlot", s, m)
	self.tuasP, self.gTuas = bagian("TuasSlot", s, m)
	local layar = Instance.new("Part")
	layar.Name = "LayarSlot"
	layar.Anchored, layar.CanCollide, layar.CanQuery, layar.CanTouch, layar.CastShadow = true, false, false, false, false
	layar.Color, layar.Material, layar.Size = UNGU, Enum.Material.SmoothPlastic, V3(1.98, 1.14, 0.06) * s
	layar.Parent = m
	self.layar = layar
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.Brightness = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(396, 228), 0, 1.6
	g.Parent = layar
	self.gulung = tigaGulungan(g)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = EMAS, 14 * s, 2.2
	l.Parent = layar
	self.lampu = l
	m.Parent = Efek.wadah
	self:_langkah(0)
	return daftarkan(self)
end
function Mesin:_langkah(dt)
	for _, r in self.gulung do
		r.langkah(dt)
	end
	if not self.badan then -- panel melayang
		return
	end
	-- muncul dari tanah, atau jatuh dari langit lalu memantul kecil
	local y
	if self.langit then
		local u = math.clamp(self.t / 0.26, 0, 1)
		y = 26 * (1 - u * u) + (u >= 1 and 0.5 * math.max(0, math.sin((self.t - 0.26) * 16)) * math.exp(-(self.t - 0.26) * 9) or 0)
		if u >= 1 and not self.mendarat then
			self.mendarat = true
			local a = self.cf.Position
			Efek.debu(a + V3(0, 0.2, 0), 1.8)
			Efek.gelombang(a + V3(0, 0.1, 0), 7, EMAS, 0.5, 0.4)
			Efek.getar(0.6)
		end
	else
		y = -5.3 * self.s * (1 - halus(self.t / 0.24))
	end
	if self.pergi then
		self.pergi += dt
		y -= 5.6 * self.s * halus(self.pergi / 0.3)
		if self.pergi > 0.32 then
			self:hancur()
			return
		end
	end
	self.tuas += (self.tuTuas - self.tuas) * (1 - math.exp(-dt * (self.tuTuas > 0 and 26 or 9)))
	if self.tuTuas > 0 and self.tuas > 0.96 then
		self.tuTuas = 0
	end
	if self.robohT then
		self.robohT += dt
		local u = math.clamp(self.robohT / 0.28, 0, 1)
		self.miring = math.rad(86) * u * u
		if u >= 1 then
			local fn = self.saatJatuh
			self:hancur()
			if fn then
				fn()
			end
			return
		end
	end
	local s = self.s
	local getar = (self.berputar and not self.robohT) and math.sin(self.t * 70) * 0.012 or 0
	local cf = self.cf * CF(0, y, -0.85 * s) * SUDUT(-self.miring, 0, getar) * CF(0, 0, 0.85 * s)
	self.badan.CFrame = cf * self.gBadan
	self.layar.CFrame = cf * CF(V3(0, 2.55, -0.585) * s)
	self.tuasP.CFrame = cf * CF(V3(-1.4, 2.5, 0) * s) * SUDUT(-math.rad(12 + 78 * self.tuas), 0, 0) * self.gTuas
	self.lampu.Brightness = self.berputar and (math.floor(self.t * 12) % 2 == 0 and 3.4 or 1.4) or 2.2
end
function Mesin:tarik() -- tuas turun, ketiga gulungan berputar
	self.tuTuas = 1
	self.berputar = true
	for i, r in self.gulung do
		r.laju, r.akhir = 13 + i * 1.5, nil
	end
	Efek.suara("Tuas", self:titik(), nil, "JawaraSlot")
end
function Mesin:henti(i)
	local r = self.gulung[i]
	if r and r.laju > 0 then
		r.laju = 0
		r.berhenti(self.hasil[i])
		if i == 3 then
			self.berputar = false
		end
		Efek.suara("Gulungan", self:titik(), nil, "JawaraSlot")
	end
end
function Mesin:titik() -- tengah layar gulungan
	return self.layar and self.layar.Position or self.ambil()
end
function Mesin:mulut() -- lubang koin
	return self.cf and (self.cf * CF(V3(0, 0.8, -1.1) * self.s)).Position or self.ambil()
end
function Mesin:roboh(saatJatuh)
	if not self.robohT and not self.pergi and self.badan then
		self.robohT, self.saatJatuh = 0, saatJatuh
	end
end
function Mesin:tutup() -- masuk lagi ke tanah
	if self.badan and not self.robohT then
		self.pergi = self.pergi or 0
	elseif not self.badan then
		self:hancur()
	end
end
function Mesin:hancur()
	hidup[self] = nil
	if self.model then
		self.model:Destroy()
		self.model = nil
	end
end

------------------------------------------------------------------ panel kecil di atas kepala
function Slot.melayang(ambil, hasil)
	local self = setmetatable({ t = 0, lama = 2.6, hasil = hasil or { "🍒", "🍒", "🍒" }, ambil = ambil }, Mesin)
	local p = Instance.new("Part")
	p.Name = "PanelSlot"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	p.Size = V3(0.2, 0.2, 0.2)
	p.CFrame = CF(ambil())
	local g = Instance.new("BillboardGui")
	g.Size, g.LightInfluence, g.Brightness = UDim2.fromScale(0.4, 0.2), 0, 1.5
	g.Adornee = p
	local f = Instance.new("Frame")
	f.BackgroundColor3, f.BorderSizePixel, f.Size = UNGU, 0, UDim2.fromScale(1, 1)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.12, 0)
	c.Parent = f
	local st = Instance.new("UIStroke")
	st.Color, st.Thickness = EMAS, 3
	st.Parent = f
	f.Parent = g
	g.Parent = p
	p.Parent = Efek.wadah
	self.model = p
	self.gulung = tigaGulungan(f)
	TweenService:Create(g, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Size = UDim2.fromScale(3.4, 1.7) }):Play()
	self._langkah = function(m, dt)
		p.CFrame = CF(ambil())
		for _, r in m.gulung do
			r.langkah(dt)
		end
	end
	return daftarkan(self)
end

-- tulisan besar yang meletup lalu memudar
function Slot.tulisan(pos, isi, warna)
	local p = Efek.titik(pos)
	local g = Instance.new("BillboardGui")
	g.Size, g.LightInfluence, g.Brightness, g.AlwaysOnTop = UDim2.fromScale(2, 0.7), 0, 2, false
	g.StudsOffset = V3(0, 0, 3)
	g.Adornee = p
	local k = Instance.new("TextLabel")
	k.BackgroundTransparency, k.Size, k.Rotation = 1, UDim2.fromScale(1, 1), -6
	k.Text, k.TextColor3, k.TextScaled, k.Font = isi, warna or EMAS, true, Enum.Font.Bangers
	local st = Instance.new("UIStroke")
	st.Color, st.Thickness = rgb(70, 8, 30), 5
	st.Parent = k
	k.Parent = g
	g.Parent = p
	TweenService:Create(g, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Size = UDim2.fromScale(11, 3.6) }):Play()
	task.delay(0.95, function()
		TweenService:Create(k, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		TweenService:Create(st, TweenInfo.new(0.35), { Transparency = 1 }):Play()
	end)
	game:GetService("Debris"):AddItem(p, 1.4)
end
function Slot.bersih()
	for m in table.clone(hidup) do
		m:hancur()
	end
end
return Slot
