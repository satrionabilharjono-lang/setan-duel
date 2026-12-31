--!nonstrict
--[[
	AWAN — awan petir yang ditunggangi Zeus (biru) dan Hades (merah). Badannya sendiri dinaikkan oleh Gerak (tinggiAwan); di sini hanya gumpalan, asap, dan kilatnya.
	Memakai sedikit part yang dipakai ulang. Di mode ringan: gumpalan lebih sedikit, tanpa kilat kecil.
]]
local Efek = require(script.Parent.Efek)
local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, rad = math.sin, math.cos, math.rad
local PUTIH = Color3.new(1, 1, 1)
local Awan = {}
Awan.__index = Awan
-- { letak, ukuran, seberapa terang }
local GUMPAL = {
	{ V3(0, -0.10, 0), V3(3.5, 0.95, 3.0), 0.55 }, { V3(1.25, -0.02, 0.35), V3(2.1, 1.05, 2.0), 0.3 }, { V3(-1.25, -0.02, 0.2), V3(2.2, 1.0, 2.1), 0.3 },
	{ V3(0.15, -0.12, 1.35), V3(2.5, 0.85, 1.9), 0.15 }, { V3(-0.2, -0.16, -1.2), V3(2.2, 0.75, 1.5), 0.45 }, { V3(0.8, -0.32, -0.7), V3(1.7, 0.7, 1.6), 0.2 },
}

function Awan.baru(w)
	local self = setmetatable({ w = w, t = math.random() * 6, kilat = 0.4, g = {}, miring = Vector3.zero, tampak = -1 }, Awan)
	local aura = w.K.Aura
	local gelap = aura:Lerp(Color3.fromRGB(34, 38, 58), 0.72)
	local m = Instance.new("Model")
	m.Name = "AwanPetir"
	for i = 1, Efek.padat < 0.6 and 4 or #GUMPAL do
		local x = GUMPAL[i]
		local p = Instance.new("Part")
		p.Name = "Gumpal"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.Size, p.Transparency = Enum.Material.SmoothPlastic, x[2], 1
		p.Color = gelap:Lerp(aura:Lerp(PUTIH, 0.55), x[3])
		local s = Instance.new("SpecialMesh")
		s.MeshType, s.Parent = Enum.MeshType.Sphere, p
		p.Parent = m
		self.g[i] = { p = p, x = x }
	end
	local inti = self.g[1].p
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = aura, 11, 0, false, inti
	self.lampu = l
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 13 * math.max(Efek.padat, 0.4), NumberRange.new(0.7, 1.3), NumberRange.new(0.2, 1), Vector2.new(180, 30)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 2.9) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.62), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(aura:Lerp(PUTIH, 0.6), gelap:Lerp(PUTIH, 0.25))
	e.LightEmission, e.LightInfluence, e.Rotation, e.RotSpeed = 0.25, 0.4, NumberRange.new(0, 360), NumberRange.new(-30, 30)
	e.Enabled = false
	e.Parent = inti
	self.asap = e
	m.Parent = w.model
	self.m = m
	return self
end

function Awan:langkah(dt)
	local w = self.w
	local tampak = math.clamp(w.gerak.awanY, 0, 1) * (1 - w.transparan)
	if tampak < 0.01 then
		if self.tampak ~= 0 then
			self.tampak = 0
			self.asap.Enabled, self.lampu.Brightness = false, 0
			for _, g in self.g do
				g.p.Transparency = 1
			end
		end
		return
	end
	self.t += dt
	local t = self.t
	-- letaknya mengikuti badan (termasuk terbang di adegan), condong ke arah laju
	local v = w.dasar:VectorToObjectSpace(w.v)
	self.miring = self.miring:Lerp(v, 1 - math.exp(-6 * dt))
	local dasar = w.dasar * w.gerak.jalurKini * CF(0, w.spec.Bawah + w.gerak.tinggiAwan - 0.34, 0.1) * SUDUT(rad(math.clamp(self.miring.Z * 0.9, -14, 14)), 0, rad(math.clamp(-self.miring.X * 0.9, -14, 14)))
	local kilau = self.nyala or 0
	for i, g in self.g do
		local x = g.x
		local b = (0.55 + 0.45 * tampak) * (1 + 0.05 * sin(t * 2.1 + i * 1.9))
		g.p.Size = x[2] * b
		g.p.CFrame = dasar * CF(x[1] * (0.7 + 0.3 * tampak) + V3(0.07 * sin(t * 1.3 + i), 0.05 * sin(t * 1.7 + i * 2), 0.07 * cos(t * 1.1 + i))) * SUDUT(0, 0.12 * sin(t * 0.6 + i), 0)
	end
	if math.abs(tampak - self.tampak) > 0.02 then
		self.tampak = tampak
		for _, g in self.g do
			g.p.Transparency = 1 - 0.94 * tampak
		end
	end
	self.asap.Enabled = tampak > 0.5
	self.nyala = kilau * math.exp(-9 * dt)
	self.lampu.Brightness = (1.1 + 5 * kilau) * tampak
	-- kilat kecil di dalam dan ke tanah
	self.kilat -= dt
	if self.kilat <= 0 and tampak > 0.8 then
		self.kilat = Efek.padat < 0.6 and 1.4 or 0.28 + 0.5 * math.random()
		self.nyala = 1
		local a = math.random() * 6.28
		local pinggir = (dasar * CF(cos(a) * 1.5, -0.2, sin(a) * 1.3)).Position
		local ke = math.random() < 0.55 and pinggir + V3(cos(a) * 0.9, -0.9 - math.random() * 0.5, sin(a) * 0.9) or (dasar * CF(cos(a + 1.6) * 1.7, 0.1, sin(a + 1.6) * 1.4)).Position
		Efek.petir(pinggir, ke, w.K.Aura, 0.06, 0.16, 0)
	end
end

return Awan
