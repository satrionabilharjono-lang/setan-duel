--!nonstrict
-- BADAN — tubuh fisik tak terlihat. Ukuran sama untuk semua karakter; wujud setan digambar oleh client.
local PhysicsService = game:GetService("PhysicsService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Badan = {}

function Badan.siapkanGrup()
	PhysicsService:RegisterCollisionGroup("Petarung")
	PhysicsService:CollisionGroupSetCollidable("Petarung", "Petarung", false)
	-- wujud yang terlihat tidak boleh menabrak apa pun. Humanoid di dalamnya memaksa CanCollide menyala lagi,
	-- jadi mematikan CanCollide saja tidak cukup: badan fisik akan terlempar oleh wujudnya sendiri.
	PhysicsService:RegisterCollisionGroup("Lobi") -- lobi dan arena berada di titik yang sama; bot tidak boleh tersandung benda lobi
	PhysicsService:CollisionGroupSetCollidable("Petarung", "Lobi", false)
	PhysicsService:RegisterCollisionGroup("Avatar") -- avatar di lobi: tidak saling dorong, dan tidak menghalangi petarung di arena
	PhysicsService:CollisionGroupSetCollidable("Avatar", "Avatar", false)
	PhysicsService:CollisionGroupSetCollidable("Avatar", "Petarung", false)
	PhysicsService:RegisterCollisionGroup("Wujud")
	for _, g in { "Default", "Petarung", "Wujud", "Lobi", "Avatar" } do
		PhysicsService:CollisionGroupSetCollidable("Wujud", g, false)
	end
end

function Badan.baru(karakter, nama, cf, induk)
	local B = Config.Badan
	local m = Instance.new("Model")
	m.Name = nama
	m:SetAttribute("Karakter", karakter)

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = B.UkuranRoot
	root.Transparency = 1
	root.CanCollide = false
	root.CFrame = cf
	root.CollisionGroup = "Petarung"
	root.CustomPhysicalProperties = PhysicalProperties.new(1, 0.3, 0)
	root.Parent = m
	m.PrimaryPart = root

	local function tempel(n, ukuran, geser, tabrak)
		local p = Instance.new("Part")
		p.Name = n
		p.Size = ukuran
		p.Transparency = 1
		p.CanCollide = tabrak
		p.CanQuery = false
		p.Massless = true
		p.CollisionGroup = "Petarung"
		p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1)
		p.CFrame = cf * geser
		p.Parent = m
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = root, p
		w.C0 = geser
		w.Parent = root
		return p
	end
	local tinggiRoot = B.UkuranRoot.Y / 2 + B.TinggiPinggul
	tempel("Hitbox", B.UkuranHitbox, CFrame.new(0, B.UkuranHitbox.Y / 2 + 0.45 - tinggiRoot, 0), true)
	tempel("Head", Vector3.new(0.6, 0.6, 0.6), CFrame.new(0, 1.2, 0), false)

	local at = Instance.new("Attachment")
	at.Name = "PusatPutar"
	at.Parent = root
	local ao = Instance.new("AlignOrientation")
	ao.Name = "Hadap"
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = at
	ao.MaxTorque = 1e6
	ao.MaxAngularVelocity = 40
	ao.Responsiveness = 42
	ao.CFrame = cf.Rotation
	ao.Parent = root

	local h = Instance.new("Humanoid")
	h.RigType = Enum.HumanoidRigType.R15
	h.AutomaticScalingEnabled = false
	h.RequiresNeck = false
	h.BreakJointsOnDeath = false
	h.HipHeight = B.TinggiPinggul
	h.AutoRotate = false
	h.UseJumpPower = false
	h.JumpHeight = 0
	h.WalkSpeed = 0
	h.MaxHealth = 100
	h.Health = 100
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	h.Parent = m
	for _, s in { "FallingDown", "Ragdoll", "Climbing", "Swimming", "Seated", "Jumping", "Dead" } do
		h:SetStateEnabled(Enum.HumanoidStateType[s], false)
	end
	m.Parent = induk
	return m
end

function Badan.tinggi()
	return Config.Badan.UkuranRoot.Y / 2 + Config.Badan.TinggiPinggul
end

return Badan
