--!nonstrict
-- LENCANA — badge Roblox. ID diatur di Config.Badge. Diberikan oleh server, dan tiap pemain hanya mendapatkannya sekali.
local BadgeService = game:GetService("BadgeService")
local RunService = game:GetService("RunService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local Lencana = {}

function Lencana.beri(p, nama)
	local id = Config.Badge[nama] or 0
	if id == 0 or p.UserId <= 0 or RunService:IsStudio() then -- Roblox tidak memberikan badge saat Play di Studio
		return
	end
	for k = 1, 3 do
		if not p.Parent then
			return
		end
		local ok, sudah = pcall(function()
			return BadgeService:UserHasBadgeAsync(p.UserId, id)
		end)
		if ok and sudah then
			return
		elseif ok then
			local jalan, dapat = pcall(function()
				return BadgeService:AwardBadge(p.UserId, id)
			end)
			if jalan then
				if not dapat then
					warn(`[SetanDuel] Badge {nama} ({id}) tidak diberikan. Pastikan badge-nya aktif dan milik game ini.`)
				end
				return
			end
		end
		task.wait(k * 3) -- layanan badge sedang sibuk: coba lagi
	end
end

return Lencana
