--!nonstrict
--[[
	PATUNG — karakter tiga pemain teratas untuk papan juara di lobi. Server membuat badannya dari avatar Roblox mereka
	dan menaruhnya di ReplicatedStorage/StatusLobi/Patung; client yang mendirikannya di podium (lihat client/Podium.luau).
	Badan hanya dibuat ulang kalau urutan juaranya berubah.
]]
local Players = game:GetService("Players")
local Patung = {}
local JUMLAH = 3
local wadah -- Folder Patung
local sibuk = {}

local function buatBadan(id)
	local ok, m = pcall(function()
		return Players:CreateHumanoidModelFromUserIdAsync(id)
	end)
	if not ok or typeof(m) ~= "Instance" then
		return nil
	end
	for _, d in m:GetDescendants() do -- hanya rupa: tanpa skrip, suara, partikel, atau alat
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Tool") or d:IsA("ForceField") or d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Light") or d:IsA("BillboardGui") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow, d.Massless = false, false, false, false, true
			d.Anchored = d.Name == "HumanoidRootPart"
		end
	end
	local h = m:FindFirstChildOfClass("Humanoid")
	if not h or not m:FindFirstChild("HumanoidRootPart") then
		m:Destroy()
		return nil
	end
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	h.EvaluateStateMachine = false
	return m
end

function Patung.mulai(status)
	wadah = Instance.new("Folder")
	wadah.Name = "Patung"
	wadah.Parent = status
end
-- daftar = { { nama, jumlah, idPemain }, ... } urut dari yang teratas
function Patung.atur(papan, daftar)
	if not wadah or sibuk[papan] then
		return
	end
	sibuk[papan] = true
	local f = wadah:FindFirstChild(papan)
	if not f then
		f = Instance.new("Folder")
		f.Name = papan
		f.Parent = wadah
	end
	local ok, galat = pcall(function()
		local lama = {} -- badan yang sudah ada dipakai lagi walau peringkatnya bergeser
		for _, m in f:GetChildren() do
			lama[m:GetAttribute("Id")] = m
		end
		for i = 1, JUMLAH do
			local id = daftar[i] and daftar[i][3]
			if type(id) == "number" and id > 0 then
				local m = lama[id]
				lama[id] = nil
				if m then
					m:SetAttribute("Urut", i)
				else
					m = buatBadan(id)
					if m then
						m.Name = tostring(id)
						m:SetAttribute("Id", id)
						m:SetAttribute("Urut", i)
						m:SetAttribute("Isi", #m:GetDescendants()) -- client menunggu sampai semuanya sampai
						m.Parent = f
					end
				end
			end
		end
		for _, m in lama do
			m:Destroy()
		end
	end)
	sibuk[papan] = nil
	if not ok then
		warn("[SetanDuel] Patung juara: " .. tostring(galat))
	end
end

return Patung
