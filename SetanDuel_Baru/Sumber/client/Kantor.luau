--!nonstrict
--[[
	KANTOR — jam lembur dan kertas kerja MAS RASDI (adegan masuk dan menangnya), dan pengatur gerak tiap frame yang dipakai Rudal dan Naga.
	Hanya tampilan. Kena atau tidaknya tetap diputuskan server.
]]
local Efek = require(script.Parent.Efek)
local V3, CF, SUDUT, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local Kantor = {}

local function bagian(induk, bentuk, ukuran, warna, bahan, tembus)
	local p = Instance.new("Part")
	p.Shape, p.Size, p.Color, p.Material, p.Transparency = bentuk, ukuran, warna, bahan or Enum.Material.SmoothPlastic, tembus or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.CFrame = CF(0, -500, 0)
	p.Parent = induk
	return p
end
local BALOK, SILINDER, BOLA = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Ball
-- rakit = { { bentuk, ukuran, letak, warna, bahan }, ... } -> model, fungsi(cf, tembus)
local function rakit(nama, isi, skala)
	local m = Instance.new("Model")
	m.Name = nama
	local daftar = {}
	for i, r in isi do
		daftar[i] = { p = bagian(m, r[1], r[2] * skala, r[4], r[5]), cf = r[3].Rotation + r[3].Position * skala }
	end
	m.Parent = Efek.wadah
	return m, function(cf, tembus)
		for _, b in daftar do
			b.p.CFrame = cf * b.cf
			if tembus then
				b.p.Transparency = tembus
			end
		end
	end
end
local jalan = {}
local RunService = game:GetService("RunService")
local putar
local function tiapFrame(lama, fn, usai) -- fn(u, t, dt) selama lama detik
	table.insert(jalan, { t = 0, lama = lama, fn = fn, usai = usai })
	if not putar then
		putar = RunService.PreRender:Connect(function(dt)
			for i = #jalan, 1, -1 do
				local j = jalan[i]
				j.t += dt
				j.fn(math.clamp(j.t / j.lama, 0, 1), j.t, dt)
				if j.t >= j.lama then
					table.remove(jalan, i)
					if j.usai then
						j.usai()
					end
				end
			end
			if #jalan == 0 then
				putar:Disconnect()
				putar = nil
			end
		end)
	end
end
Kantor.tiapFrame = tiapFrame
local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end

function Kantor.kertas(pos, n, arah) -- lembar kerja beterbangan
	Efek.semburan(pos, { arah = arah, umur = 1.3, laju = 15, sebar = arah and 40 or 180, besar = 0.5, akhir = 0.36, warna = rgb(244, 240, 226), jumlah = n, jatuh = -4, hambat = 2.6, terang = 0.12, pengaruh = 0.8 })
end

------------------------------------------------------------------ jam lembur di belakangnya: jarumnya ngebut, lalu berhenti mendadak
function Kantor.jam(cf, jari, warna, lama, mayor)
	local isi = {}
	local TEBAL = 0.22
	table.insert(isi, { SILINDER, V3(TEBAL, 2, 2), SUDUT(0, rad(90), 0), mayor and rgb(66, 74, 50) or rgb(238, 232, 216), Enum.Material.SmoothPlastic })
	table.insert(isi, { SILINDER, V3(TEBAL * 0.8, 2.24, 2.24), CF(0, 0, 0.06) * SUDUT(0, rad(90), 0), warna, Enum.Material.Neon })
	table.insert(isi, { SILINDER, V3(TEBAL * 0.6, 2.2, 2.2), CF(0, 0, 0.12) * SUDUT(0, rad(90), 0), rgb(30, 22, 24), Enum.Material.SmoothPlastic }) -- punggungnya gelap
	for i = 1, 12 do
		local a = i / 12 * 2 * pi
		local b = i % 3 == 0
		table.insert(isi, { BALOK, V3(b and 0.1 or 0.05, b and 0.24 or 0.13, 0.05), CF(sin(a) * 0.84, cos(a) * 0.84, -TEBAL / 2 - 0.02) * SUDUT(0, 0, a), mayor and rgb(220, 226, 180) or rgb(44, 34, 38), Enum.Material.SmoothPlastic })
	end
	for i, r in isi do -- satuan jari-jari -> stud (tebalnya tetap)
		r[2] = V3(r[2].X, r[2].Y, r[2].Z)
	end
	local m, atur = rakit("Jam", isi, jari)
	local jarum = {}
	for i, j in { { 0.07, 0.78 }, { 0.1, 0.5 } } do
		jarum[i] = { p = bagian(m, BALOK, V3(j[1], j[2], 0.05) * jari, i == 1 and warna or rgb(30, 24, 28), i == 1 and Enum.Material.Neon or nil), l = j[2] * jari }
	end
	local a, laju = 0, 0
	tiapFrame(lama, function(u, t, dt)
		laju = 4 + 46 * halus(0.05, 0.4, u) * (1 - halus(0.52, 0.56, u))
		if u > 0.56 then
			laju = 0
		end
		a += laju * dt
		local tampak = math.min(halus(0, 0.12, u), 1 - halus(0.82, 1, u))
		local besar = u > 0.52 and 1 + 0.06 * sin(t * 60) * (1 - halus(0.56, 0.68, u)) or 1
		local c = cf * SUDUT(0, 0, rad(3 * (besar - 1) * 20)) * CF(0, -1.2 * (1 - tampak), 0)
		atur(c, 1 - tampak)
		for i, j in jarum do
			local s = i == 1 and a or a / 12
			j.p.CFrame = c * CF(sin(s) * j.l * 0.44, cos(s) * j.l * 0.44, -(TEBAL / 2 + 0.03 * i) * jari) * SUDUT(0, 0, s)
			j.p.Transparency = 1 - tampak
		end
	end, function()
		m:Destroy()
	end)
end

return Kantor
