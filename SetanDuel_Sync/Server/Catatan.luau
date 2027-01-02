--!nonstrict
--[[
	CATATAN — perilaku pemain baru, dikirim ke Analytics bawaan Roblox. Dilihat di Creator Dashboard > game > Analytics (Funnels > Onboarding, dan Custom).
	Isinya hanya langkah umum: sampai di lobi, mencari lawan, duel pertama, dan di mana pemain berhenti. Di Studio tidak dikirim.
]]
local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")
local Catatan = {}

local LANGKAH = { "Masuk lobi", "Mulai mencari lawan", "Duel pertama dimulai", "Duel pertama selesai", "Duel kedua dimulai", "Duel kedua selesai" }
local sesi = {} -- [pemain] = { baru, langkah, tempat, sejak, duel }
local function kirim(fn)
	if not RunService:IsStudio() then
		task.spawn(pcall, fn)
	end
end
function Catatan.mulai(p, baru) -- data pemain sudah dimuat
	sesi[p] = { baru = baru, langkah = 0, tempat = "Lobi", sejak = os.clock(), duel = 0 }
	Catatan.langkah(p, 1)
end
function Catatan.langkah(p, n)
	local s = sesi[p]
	if s and s.baru and n == s.langkah + 1 then
		s.langkah = n
		kirim(function()
			AnalyticsService:LogOnboardingFunnelStepEvent(p, n, LANGKAH[n])
		end)
	end
end
function Catatan.tempat(p, nama) -- "Lobi", "Antrean", "Duel"
	local s = sesi[p]
	if s then
		s.tempat, s.sejak = nama, os.clock()
		if nama == "Antrean" then
			Catatan.langkah(p, 2)
		elseif nama == "Duel" then
			Catatan.langkah(p, 2) -- lewat gerbang atau tantangan: langkah mencari dianggap sudah
			Catatan.langkah(p, s.duel == 0 and 3 or 5)
		end
	end
end
function Catatan.selesai(p, lawan) -- satu duel tuntas. lawan = "Pemain", "Penunggu", atau "Latihan"
	local s = sesi[p]
	if s then
		s.duel += 1
		Catatan.langkah(p, s.duel == 1 and 4 or 6)
		kirim(function()
			AnalyticsService:LogCustomEvent(p, "DuelSelesai", 1, { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = lawan })
		end)
	end
end
function Catatan.keluar(p) -- pemain meninggalkan game: di mana, dan sudah berapa duel
	local s = sesi[p]
	sesi[p] = nil
	if s then
		local tempat = s.tempat == "Lobi" and s.duel == 1 and "Lobi setelah duel pertama" or s.tempat
		kirim(function()
			AnalyticsService:LogCustomEvent(p, "BerhentiDi", math.floor(os.clock() - s.sejak), {
				[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = tempat,
				[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = s.baru and "Pemain baru" or "Pemain lama",
			})
		end)
	end
end

return Catatan
