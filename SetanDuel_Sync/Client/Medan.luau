--!nonstrict
--[[
	MEDAN — tanah di luar arena (rumput, jalan setapak, perbukitan) dari Terrain bawaan Roblox.
	Dibuat di layar pemain tiap berganti tempat (server tidak memerlukannya). Lantai duel dan lobi tetap Part datar, jadi langkah dan pukulan tidak terpengaruh.
]]
local Medan = {}
local RES = 4
local SETENGAH, BAWAH, ATAS = 232, -12, 68
local DALAM = 35.5 -- di dalam jari-jari ini kosong: tempat lantai duel

local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local function tinggi(x, z)
	local r = math.sqrt(x * x + z * z)
	local h = -0.25 + (math.noise(x / 23, z / 23, 3.1) + 0.25) * 1.1 * halus(40, 62, r)
	-- bukit: naik pelan dari jarak 74, puncaknya tidak seragam
	local b = halus(74, 200, r)
	h += b * (17 + 25 * (math.noise(x / 74, z / 74, 7.7) + 0.5) + 6 * math.noise(x / 21, z / 21, 1.3))
	-- jalan setapak dari dua gapura
	local jalan = (1 - halus(3.2, 7.5, math.abs(x + 3.5 * math.sin(z / 24)))) * (1 - halus(70, 120, r))
	return h * (1 - 0.75 * jalan) - 0.12 * jalan, jalan, r
end


------------------------------------------------ tanah untuk arena lain dan lobi: bentuknya lebih sederhana, bahannya berbeda
local M = Enum.Material
local LUAS = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config).Lobi.Luas or 0 -- rumput dan bukit mulai di luar tembok lobi
local LAIN = {
	Desa = { benih = 1.77, dalam = 35.5, bukit = 92, tinggi = 30, dasar = M.Grass, corak = M.LeafyGrass, basah = M.Ground, jalan = true },
	Pasar = { benih = 3.14, dalam = 35.5, bukit = 104, tinggi = 26, dasar = M.Ground, corak = M.Grass, basah = M.Mud, jalan = true },
	Hutan = { benih = 4.51, dalam = 35.5, bukit = 70, tinggi = 44, dasar = M.LeafyGrass, corak = M.Grass, basah = M.Mud },
	Sakit = { benih = 5.88, dalam = 44.5, bukit = 96, tinggi = 28, dasar = M.Grass, corak = M.Ground, basah = M.Mud },
	Pantai = { benih = 8.62, dalam = 35.5, bukit = 96, tinggi = 26, dasar = M.Sand, corak = M.Sand, basah = M.Ground, laut = true },
	Kuburan = { benih = 9.99, dalam = 35.5, bukit = 90, tinggi = 34, dasar = M.Grass, corak = M.LeafyGrass, basah = M.Mud, jalan = true },
	Stasiun = { benih = 11.36, dalam = 35.5, bukit = 112, tinggi = 30, dasar = M.Ground, corak = M.Grass, basah = M.Mud },
	Kost = { benih = 12.73, dalam = 35.5, bukit = 116, tinggi = 24, dasar = M.Ground, corak = M.Grass, basah = M.Mud, jalan = true },
	Lobi = { benih = 7.25, dalam = 50.5 + LUAS, bukit = 72 + LUAS, tinggi = 46, dasar = M.Grass, corak = M.LeafyGrass, basah = M.Ground },
}
local LAUT = -1.1 -- tinggi permukaan air di pantai
local function buatLain(q)
	local benih = q.benih
	local S, RENDAH, PUNCAK = 164, -12, 60
	local n, ny = S * 2 / RES, (PUNCAK - RENDAH) / RES
	local bahan, isi = table.create(n), table.create(n)
	for i = 1, n do
		bahan[i], isi[i] = table.create(ny), table.create(ny)
		for j = 1, ny do
			bahan[i][j], isi[i][j] = table.create(n, M.Air), table.create(n, 0)
		end
		local x = -S + (i - 0.5) * RES
		for k = 1, n do
			local z = -S + (k - 0.5) * RES
			local r = math.sqrt(x * x + z * z)
			if r > q.dalam then
				local jalan = q.jalan and z > 0 and (1 - halus(3.4, 7.5, math.abs(x + 3 * math.sin(z / 22)))) or 0
				local h = -0.3 + (math.noise(x / 23, z / 23, benih) + 0.2) * 1 * halus(q.dalam + 5, q.dalam + 28, r)
				h += halus(q.bukit, 158, r) * (q.tinggi * 0.45 + q.tinggi * (math.noise(x / 66, z / 66, benih * 1.7) + 0.4) + 5 * math.noise(x / 19, z / 19, benih))
				h = h * (1 - 0.7 * jalan) - 0.1 * jalan
				if q.laut then -- sisi utara turun ke laut
					local u = halus(-38, -74, z + 4 * math.sin(x / 26))
					h = h * (1 - u) - 9 * u
				end
				local corak = math.noise(x / 13, z / 13, benih * 2.3)
				local m = jalan > 0.5 and M.Ground or corak > 0.26 and q.corak or corak < -0.34 and q.basah or q.dasar
				if r > q.bukit and h > 30 + corak * 12 then
					m = M.Rock
				end
				for j = 1, ny do
					local o = math.clamp((h - (RENDAH + (j - 1) * RES)) / RES, 0, 1)
					if o <= 0 then
						local air = q.laut and z < -30 and math.clamp((LAUT - (RENDAH + (j - 1) * RES)) / RES, 0, 1) or 0
						if air > 0 then
							bahan[i][j][k], isi[i][j][k] = M.Water, air
							continue
						end
						break
					end
					bahan[i][j][k], isi[i][j][k] = m, o
				end
			end
		end
	end
	workspace.Terrain:WriteVoxels(Region3.new(Vector3.new(-S, RENDAH, -S), Vector3.new(S, PUNCAK, S)), RES, bahan, isi)
end
local function buatCandi()
	local T = workspace.Terrain
	local n = SETENGAH * 2 / RES
	local ny = (ATAS - BAWAH) / RES
	local bahan, isi = table.create(n), table.create(n)
	for i = 1, n do
		bahan[i], isi[i] = table.create(ny), table.create(ny)
		for j = 1, ny do
			bahan[i][j], isi[i][j] = table.create(n, M.Air), table.create(n, 0)
		end
	end
	for i = 1, n do
		local x = -SETENGAH + (i - 0.5) * RES
		for k = 1, n do
			local z = -SETENGAH + (k - 0.5) * RES
			local h, jalan, r = tinggi(x, z)
			if r > DALAM then
				local corak = math.noise(x / 13, z / 13, 9.2)
				local m = M.Grass
				if jalan > 0.5 then
					m = M.Ground
				elseif r > 74 and h > 34 + corak * 14 then
					m = M.Rock
				elseif corak > 0.28 then
					m = M.LeafyGrass
				elseif corak < -0.36 then
					m = r < 74 and M.Mud or M.Ground
				end
				for j = 1, ny do
					local alas = BAWAH + (j - 1) * RES
					local o = math.clamp((h - alas) / RES, 0, 1)
					if o <= 0 then
						break
					end
					bahan[i][j][k], isi[i][j][k] = m, o
				end
			end
		end
	end
	T:WriteVoxels(Region3.new(Vector3.new(-SETENGAH, BAWAH, -SETENGAH), Vector3.new(SETENGAH, ATAS, SETENGAH)), RES, bahan, isi)
end

function Medan.tampil(nama) -- ganti tanah sesuai tempatnya
	local T = workspace.Terrain
	T:SetMaterialColor(M.Grass, Color3.fromRGB(52, 62, 38))
	T:SetMaterialColor(M.LeafyGrass, Color3.fromRGB(56, 58, 34))
	T:SetMaterialColor(M.Ground, Color3.fromRGB(76, 64, 48))
	T:SetMaterialColor(M.Mud, Color3.fromRGB(58, 48, 38))
	T:SetMaterialColor(M.Rock, Color3.fromRGB(70, 70, 68))
	T:SetMaterialColor(M.Sand, Color3.fromRGB(112, 98, 76))
	T.WaterColor, T.WaterTransparency, T.WaterReflectance = Color3.fromRGB(22, 58, 74), 0.35, 0.6
	T.WaterWaveSize, T.WaterWaveSpeed = 0.22, 9
	T:Clear()
	if LAIN[nama] then
		buatLain(LAIN[nama])
	else
		buatCandi()
	end
end

return Medan
