--!nonstrict
-- TEMBUS — benda di pinggir arena (obor, gapura, pagar, pohon) memudar saat menghalangi kamera.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Tembus = {}
local SEKTOR = 48
local RAD = Config.Umum.RadiusArena
local ember, aktif, asal = nil, {}, nil

local function sektor(x, z)
	return math.floor((math.atan2(z, x) / (2 * math.pi) % 1) * SEKTOR)
end

local function siapkan(pusat)
	asal = pusat
	ember = table.create(SEKTOR)
	for i = 0, SEKTOR - 1 do
		ember[i] = {}
	end
	-- arena yang sedang tampil
	local arena
	for _, m in workspace:GetChildren() do
		local t = m:IsA("Model") and m:FindFirstChild("Pusat")
		if t and (t.Position - pusat).Magnitude < 5 then
			arena = m
			break
		end
	end
	if not arena then
		ember = nil
		return
	end
	for _, d in arena:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "LantaiArena" and d.Name ~= "LantaiLuar" and d.Name ~= "Dinding" and d.Name ~= "Pusat" then
			local p = d.CFrame.Position - pusat
			local s = d.Size
			local besar = math.max(s.X, s.Y, s.Z)
			local r = math.sqrt(p.X * p.X + p.Z * p.Z)
			local api = d:FindFirstChildOfClass("Fire")
			local terlihat = d.Transparency < 1 or api
			if terlihat and besar < 30 and p.Y + besar / 2 > 0.8 and r > RAD - 3 and r < RAD + 22 then
				local isi = { part = d, cf = d.CFrame, h = s / 2, api = api, nilai = 0 }
				local lebar = math.ceil(math.atan2(besar / 2, r) / (2 * math.pi) * SEKTOR)
				local k = sektor(p.X, p.Z)
				for q = -lebar, lebar do
					table.insert(ember[(k + q) % SEKTOR], isi)
				end
			end
		end
	end
end

local function jarak(isi, p)
	local l = isi.cf:PointToObjectSpace(p)
	local h = isi.h
	local x = math.max(math.abs(l.X) - h.X, 0)
	local y = math.max(math.abs(l.Y) - h.Y, 0)
	local z = math.max(math.abs(l.Z) - h.Z, 0)
	return math.sqrt(x * x + y * y + z * z)
end

local function terapkan(isi, v)
	isi.nilai = v
	isi.part.LocalTransparencyModifier = v
	if isi.api then
		isi.api.Enabled = v < 0.02
	end
end

-- kam: posisi kamera, saya: posisi pemain, pusat: tengah arena (kosongkan untuk mengembalikan semuanya)
function Tembus.langkah(dt, kam, saya, pusat)
	if pusat and (not ember or asal ~= pusat) then
		for isi in aktif do
			terapkan(isi, 0)
		end
		table.clear(aktif)
		siapkan(pusat)
	end
	local tuju = {}
	local rel = kam and pusat and kam - pusat
	if ember and rel and saya and rel.X * rel.X + rel.Z * rel.Z > (RAD - 6) ^ 2 then
		local arah = saya - kam
		local pj = arah.Magnitude
		local u = pj > 0.1 and arah / pj or Vector3.zero
		local titik = { kam, kam + u * math.min(3, pj * 0.35), kam + u * math.min(6, pj * 0.7) }
		local k = sektor(rel.X, rel.Z)
		for q = -4, 4 do
			for _, isi in ember[(k + q) % SEKTOR] do
				if not tuju[isi] then
					local d = math.min(jarak(isi, titik[1]), jarak(isi, titik[2]), jarak(isi, titik[3]))
					if d < (isi.api and 5.5 or 2) then
						tuju[isi] = true
						aktif[isi] = true
					end
				end
			end
		end
	end
	local a = 1 - math.exp(-dt * 14)
	for isi in aktif do
		local t = tuju[isi] and 0.9 or 0
		local v = isi.nilai + (t - isi.nilai) * a
		if t == 0 and v < 0.02 then
			v = 0
			aktif[isi] = nil
		end
		terapkan(isi, v)
	end
end

return Tembus
