--!nonstrict
--[[
	GRAFIK — menerapkan tingkat grafik ke arena, cahaya, dan efek, langsung tanpa memuat ulang.
	Benda yang disembunyikan hanya dilepas dari dunia, jadi menaikkan grafik lagi mengembalikannya.
]]
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Setelan = require(script.Parent.Setelan)
local Suara = require(script.Parent.Suara)
local Efek = require(script.Parent.Efek)
local V = Setelan.nilai
local Grafik = { fps = 60, awas = true }

local PADAT = { Sedikit = 0.45, Sedang = 0.75, Penuh = 1 }
-- kelompok benda di map: berapa bagian yang dipertahankan di tiap tingkat detail
local SISA = {
	Kerikil = { Rendah = 0, Sedang = 0.5, Tinggi = 1 },
	Semak = { Rendah = 0.3, Sedang = 0.65, Tinggi = 1 },
	BatuBesar = { Rendah = 0.5, Sedang = 1, Tinggi = 1 },
	Hiasan = { Rendah = 0.35, Sedang = 1, Tinggi = 1 },
	Lilin = { Rendah = 0.4, Sedang = 1, Tinggi = 1 },
}
local bayangan, lampu, pancaran, kelompok = {}, {}, {}, {}

function Grafik.arena(arena)
	for nama in SISA do
		local f = arena:FindFirstChild(nama)
		if f then
			local isi = f:GetChildren()
			-- urutan tetap tapi tersebar merata: benda yang hilang tidak menggerombol di satu sisi
			local k = {}
			for i, d in isi do
				table.insert(k, { d = d, u = (i * 0.6180339) % 1 })
			end
			table.insert(kelompok, { nama = nama, induk = f, isi = k })
		end
	end
	for _, d in arena:GetDescendants() do
		if d:IsA("BasePart") then
			if d.CastShadow and d.Transparency < 1 then
				local s = d.Size
				table.insert(bayangan, { d = d, besar = math.max(s.X, s.Y, s.Z) > 5 })
			end
		elseif d:IsA("Light") then
			table.insert(lampu, { d = d, bayang = d.Shadows, kecil = d:GetAttribute("Kecil") == true })
		elseif d:IsA("ParticleEmitter") then
			table.insert(pancaran, { d = d, rate = d.Rate, suasana = d:GetAttribute("Suasana") == true })
		end
	end
end

local saatSuasana = {}
function Grafik.suasana(fn) -- fn(nyala, padat)
	table.insert(saatSuasana, fn)
end

function Grafik.terapkan()
	local b, detail = V.Bayangan, V.Detail
	local padat = PADAT[V.Efek]
	Efek.padat = padat
	Efek.guncangan = V.Guncangan / 100
	Lighting.GlobalShadows = b ~= "Mati"
	for _, q in bayangan do
		q.d.CastShadow = b == "Penuh" or (b == "Sedang" and q.besar)
	end
	for _, q in lampu do
		q.d.Shadows = b == "Penuh" and q.bayang
		if q.kecil then
			q.d.Enabled = detail ~= "Rendah"
		end
	end
	for _, q in pancaran do
		q.d.Rate = q.rate * padat
		if q.suasana then
			q.d.Enabled = V.Suasana
		end
	end
	for _, g in kelompok do
		local s = SISA[g.nama][detail]
		for _, q in g.isi do
			local induk = q.u < s and g.induk or nil
			if q.d.Parent ~= induk then
				q.d.Parent = induk
			end
		end
	end
	for _, e in Lighting:GetChildren() do
		if e:IsA("BloomEffect") or e:IsA("SunRaysEffect") then
			e.Enabled = V.EfekLayar
		elseif e:IsA("DepthOfFieldEffect") then
			e.Enabled = V.EfekLayar and detail == "Tinggi"
		end
	end
	local awan = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if awan then
		awan.Enabled = V.Suasana
	end
	for _, fn in saatSuasana do
		fn(V.Suasana, padat)
	end
end
function Grafik.terapkanSuara()
	Suara.volume(V.Bisu and 0 or V.VolumeUtama / 100, V.VolumeMusik / 100, V.VolumeEfek / 100, V.VolumeSuasana / 100)
end
local GAMBAR = { Grafik = true, Bayangan = true, Efek = true, Detail = true, Suasana = true, EfekLayar = true, Guncangan = true }
Setelan.dengar(function(nama)
	if nama == nil or GAMBAR[nama] then
		Grafik.terapkan()
	end
	if nama == nil or nama == "Bisu" or string.sub(nama, 1, 6) == "Volume" then
		Grafik.terapkanSuara()
	end
end)

------------------------------------------------------------------ pemantau FPS
local waktu, bingkai, sejak = 0, 0, 0
local jeda = 12 -- detik awal dilewati: game masih memuat
RunService.PreRender:Connect(function(dt)
	waktu += dt
	bingkai += 1
	if waktu < 1 then
		return
	end
	local f = bingkai / waktu
	waktu, bingkai = 0, 0
	Grafik.fps = f
	jeda = math.max(jeda - 1, 0)
	if not Grafik.awas or jeda > 0 or f >= Config.FPSMinimal then
		sejak = 0
		return
	end
	sejak += 1
	if sejak >= 5 then -- lima detik berturut-turut tersendat
		sejak = 0
		if Setelan.turunkan() then
			jeda = 8
		end
	end
end)

return Grafik
