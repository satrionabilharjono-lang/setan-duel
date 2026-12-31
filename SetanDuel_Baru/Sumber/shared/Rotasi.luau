--!nonstrict
--[[
	ROTASI — isi etalase Shop: 4 skin unggulan berganti tiap 12 jam (00.00 dan 12.00 WIB) dan 1 skin pilihan tiap Senin 00.00 WIB.
	Hasilnya murni dihitung dari jam, tanpa acak dan tanpa database: semua server dan semua pemain pasti melihat isi yang sama.
	Server dan client memakai modul yang sama ini.
]]
local Config = require(script.Parent.Config)
local Rotasi = {}

local WIB, SETENGAH, PEKAN = 7 * 3600, 12 * 3600, 7 * 86400
local SENIN = 4 * 86400 -- 1 Januari 1970 jatuh hari Kamis; Senin pertamanya 5 Januari
local MULAI = 2973 -- pekan 28 Desember 2026, titik awal hitungan
local BANYAK = Config.Shop.Unggulan

local daftar -- semua skin dengan urutan kocokan yang tetap
local function semua()
	if not daftar then
		daftar = table.clone(Config.UrutanSkin)
		table.sort(daftar)
		local r = Config.Shop.Benih
		for i = #daftar, 2, -1 do -- kocokan sendiri (bukan math.random) supaya hasilnya sama di mana pun
			r = (r * 16807) % 2147483647
			local j = r % i + 1
			daftar[i], daftar[j] = daftar[j], daftar[i]
		end
	end
	return daftar
end
local pekan = {} -- [nomor pekan] = { spotlight, geser, isi }
local function jendela(p, k) -- isi etalase ke-k (0-13) di pekan p
	local n, hasil = #p.isi, {}
	for i = 0, math.min(BANYAK, n) - 1 do
		hasil[i + 1] = p.isi[(p.geser + k * BANYAK + i) % n + 1]
	end
	return hasil
end
local function siapkan(w)
	if pekan[w] then
		return pekan[w]
	end
	local lalu
	for q = math.min(MULAI, w), w do
		if not pekan[q] then
			local s = semua()
			local p = { spotlight = s[q % #s + 1], isi = {}, geser = 0 }
			for _, id in s do
				if id ~= p.spotlight then -- yang sedang jadi pilihan pekan ini tidak dipajang dua kali
					table.insert(p.isi, id)
				end
			end
			if lalu then -- pergantian pekan: pilih awal yang tidak mengulang etalase terakhir
				local akhir, terbaik = {}, math.huge
				for _, id in jendela(lalu, 13) do
					akhir[id] = true
				end
				for g = 0, #p.isi - 1 do
					local calon, sama = { isi = p.isi, geser = (lalu.geser + g) % math.max(#p.isi, 1) }, 0
					for _, id in jendela(calon, 0) do
						sama += akhir[id] and 1 or 0
					end
					if sama < terbaik then
						terbaik, p.geser = sama, calon.geser
					end
				end
			end
			pekan[q] = p
		end
		lalu = pekan[q]
	end
	return pekan[w]
end

function Rotasi.kini(t) -- t = jam dunia (detik) -> { nomor, unggulan, spotlight, habis, habisPekan }
	local lokal = t + WIB
	local nomor = lokal // SETENGAH
	local w = (lokal - SENIN) // PEKAN
	local awalPekan = w * PEKAN + SENIN
	local p = siapkan(w)
	return {
		nomor = nomor, unggulan = jendela(p, (lokal - awalPekan) // SETENGAH), spotlight = p.spotlight,
		habis = (nomor + 1) * SETENGAH - lokal, habisPekan = awalPekan + PEKAN - lokal,
	}
end
function Rotasi.dijual(id, t) -- skin permanen selalu dijual; yang tidak permanen hanya selama ada di etalase
	local S = Config.Skin[id]
	if not S or S.Permanen ~= false then
		return true
	end
	local r = Rotasi.kini(t)
	return r.spotlight == id or table.find(r.unggulan, id) ~= nil
end
function Rotasi.jam(d) -- 45296 -> "12:34:56"
	d = math.max(math.floor(d), 0)
	return string.format("%02d:%02d:%02d", d // 3600, d // 60 % 60, d % 60)
end

return Rotasi
