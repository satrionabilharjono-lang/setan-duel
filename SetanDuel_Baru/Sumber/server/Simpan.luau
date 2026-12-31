--!nonstrict
-- SIMPAN — pilihan menu Pengaturan tiap pemain. Disimpan bersama data lain di profil pemain (lihat Kemajuan).
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local SetelanSpec = require(Shared.SetelanSpec)
local Kemajuan = require(script.Parent.Kemajuan)
local Simpan = {}
local terakhir = {}

function Simpan.mulai(remote) -- dipanggil setelah Kemajuan.mulai
	remote.OnServerEvent:Connect(function(p, isi)
		local now = os.clock()
		if type(isi) ~= "table" or now - (terakhir[p] or -10) < 0.5 then
			return
		end
		terakhir[p] = now
		local sah = {}
		for nama in SetelanSpec.Spec do
			local v = isi[nama]
			if v ~= nil and SetelanSpec.sah(nama, v) then
				sah[nama] = v
			end
		end
		Kemajuan.saatSiap(p, function(d)
			for nama, v in sah do
				d.Pengaturan[nama] = v
			end
		end)
	end)
	local function kirim(p)
		Kemajuan.saatSiap(p, function(d)
			for k, v in d.Pengaturan do
				if SetelanSpec.sah(k, v) then
					p:SetAttribute("S_" .. k, v)
				end
			end
			p:SetAttribute("S_Siap", true)
		end)
	end
	Players.PlayerAdded:Connect(function(p)
		task.defer(kirim, p)
	end)
	for _, p in Players:GetPlayers() do
		task.defer(kirim, p)
	end
	Players.PlayerRemoving:Connect(function(p)
		terakhir[p] = nil
	end)
end

return Simpan
