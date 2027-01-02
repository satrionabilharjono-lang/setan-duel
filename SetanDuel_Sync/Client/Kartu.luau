--!nonstrict
--[[
	KARTU — indikator skill untuk PC (tidak pernah dibuat di HP).
	Tiap kartu berlatar hitam yang memudar dan berisi TANGAN SETAN 3D yang jarinya hidup (lihat Tangan.luau):
	turun dan gelap saat belum siap, bangkit dan menyala saat siap, menyerang saat dipakai.
	Penunjuk cooldown dan meter di sekeliling tangan berbeda untuk tiap karakter (lihat Cincin.luau).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Aturan = require(Shared.Aturan)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Tangan = require(script.Parent.Tangan)
local Skill = require(script.Parent.Skill)
local Cincin = require(script.Parent.Cincin)
local Ikon = require(script.Parent.Ikon)
local Perisai = require(script.Parent.Perisai)
local Panel = require(script.Parent.Panel)
local V = require(script.Parent.Setelan).nilai
local C, buat, kotak, teks, garis, tween = A.C, A.buat, A.kotak, A.teks, A.garis, A.tween
local Kartu = {}

local L, T = 150, 184 -- ukuran satu kartu
local PUSAT = 76 -- tengah lingkaran, dari atas kartu
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles

-- sikap tangan tiap kartu: { nama sikap di Tangan.luau, jumlah tangan }
local SIKAP = {
	Pocong = { Berat = { "tali", 1 }, Jurus = { "kubur", 1 }, Ultimate = { "kubur", 2 } },
	Kuntilanak = { Berat = { "tusuk", 1 }, Jurus = { "jerit", 2 }, Ultimate = { "cakar", 2 } },
	Genderuwo = { Berat = { "godam", 1 }, Jurus = { "hentak", 1 }, Ultimate = { "amuk", 2 } },
	TungTung = { Berat = { "pentung", 1 }, Jurus = { "irama", 1 }, Ultimate = { "sahur", 1 } },
	Ustadz = { Berat = { "telapak", 1 }, Jurus = { "bacaan", 1 }, Ultimate = { "tadah", 2 } },
	Tuyul = { Berat = { "koin", 1 }, Jurus = { "kembar", 0 }, Ultimate = { "pesta", 0 } }, -- 0 = tanpa tangan, gambarnya di HIAS
	Dukun = { Berat = { "sembur", 1 }, Jurus = { "santet", 1 }, Ultimate = { "keris", 1 } },
	Jawara = { Berat = { "tepak", 1 }, Jurus = { "terkam", 2 }, Ultimate = { "maung", 0 } },
	Zeus = { Berat = { "lembing", 1 }, Jurus = { "langit", 1 }, Ultimate = { "olympus", 2 } },
	Rasdi = { Berat = { "sleding", 0 }, Jurus = { "tinta", 1 }, Ultimate = { "rudal", 0 } },
	MayorDauf = { Berat = { "ranjau", 0 }, Jurus = { "roket", 0 }, Ultimate = { "nuklir", 0 } },
	JawaraSlot = { Berat = { "koin", 1 }, Jurus = { "tepak", 1 }, Ultimate = { "pesta", 0 } },
	Emak = { Berat = { "guling", 0 }, Jurus = { "sandal", 0 }, Ultimate = { "sapu", 0 } },
	Buto = { Berat = { "bahu", 0 }, Jurus = { "hentak", 1 }, Ultimate = { "amuk", 2 } },
	KuntilanakMerah = { Berat = { "tusuk", 1 }, Jurus = { "mawar", 2 }, Ultimate = { "cakar", 2 } },
}
Config.turun(SIKAP)
local CERMIN = { jerit = 1, cakar = 1, amuk = 1, kubur = 2, tadah = 1, terkam = 1, olympus = 1, mawar = 1 } -- tangan ke berapa yang kiri

local function prop(induk, bentuk, ukuran, warna, bahan)
	local p = Instance.new("Part")
	p.Shape = bentuk
	p.Size = ukuran
	p.Color = warna
	p.Material = bahan or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Parent = induk
	return p
end

------------------------------------------------------------------ hiasan 3D di sekitar tangan
local TANAH = Color3.fromRGB(84, 66, 50)
local function gundukan(vp, y, lebar)
	local g = prop(vp, Enum.PartType.Ball, V3(1, 1, 1), TANAH, Enum.Material.Ground)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Scale = V3(lebar, 1.5, 2.4)
	m.Parent = g
	g.CFrame = CF(0, y, 0.5)
end
local function cincinNeon(vp, warna, n) -- lingkaran dari ruas neon yang bisa melebar
	local ruas = {}
	for i = 1, n do
		ruas[i] = prop(vp, Enum.PartType.Block, V3(0.1, 0.1, 0.1), warna, Enum.Material.Neon)
		ruas[i].Transparency = 1
	end
	return function(pusat, r, tebal, tembus)
		for i, p in ruas do
			p.Transparency = tembus
			if tembus < 1 then
				p.Size = V3(2 * pi * r / n * 1.05, tebal, tebal)
				p.CFrame = pusat * SUDUT(0, 0, i / n * 2 * pi) * CF(0, r, 0)
			end
		end
	end
end
local HIAS = {}
function HIAS.kubur(vp) -- gundukan kubur, tanah berhamburan saat tangan melompat
	gundukan(vp, -2.05, 4.6)
	local bongkah = {}
	for i = 1, 6 do
		bongkah[i] = prop(vp, Enum.PartType.Block, V3(0.2, 0.17, 0.2), TANAH, Enum.Material.Ground)
	end
	return function(_, _, d)
		local u = 1 - d
		for i, b in bongkah do
			local a = (i - 3.5) * 0.52
			b.Transparency = d > 0.03 and 0 or 1
			b.CFrame = CF(a * (0.5 + 2.2 * u), -1.4 + 4.6 * u - 5.4 * u * u + (i % 2) * 0.5 * u, 1.1) * SUDUT(u * 7 + i, u * 5, i)
		end
	end
end
function HIAS.tali(vp) -- tali pocong yang digenggam, bergetar saat ditarik
	local kain = Color3.fromRGB(224, 212, 184)
	local ruas = {}
	for i = 1, 7 do
		ruas[i] = prop(vp, Enum.PartType.Cylinder, V3(0.72, 0.2, 0.2), kain, Enum.Material.Fabric)
	end
	return function(t, s, d)
		local cf = Tangan.sikap.tali(1, 1, t, s, d) * CF(0, 1.02, 0.34)
		for i, r in ruas do
			local x = (i - 4) * 0.66
			local getar = math.abs(x) * (0.02 + 0.10 * d) * sin(t * (9 + 40 * d) + x * 2.2)
			r.CFrame = CF(cf.Position) * SUDUT(0, 0, rad(-14 + 10 * d)) * CF(x, getar - 0.05 * (1 - d) * x * x * 0.5, 0) * SUDUT(0, 0, -0.05 * (1 - d) * x)
		end
	end
end
function HIAS.jerit(vp, aura) -- gelombang suara keluar dari antara dua telapak
	local a, b = cincinNeon(vp, aura:Lerp(C.putih, 0.35), 16), cincinNeon(vp, aura, 16)
	return function(t, s, d)
		local tengah = CF(0, 0.05, -0.9)
		if d > 0.03 then
			local u = 1 - d
			a(tengah, 0.25 + 1.9 * u, 0.10 * d + 0.02, u)
			b(tengah, 0.12 + 1.25 * u, 0.13 * d + 0.02, u * 0.9)
		else
			local u = (t * 0.55) % 1
			a(tengah, 0.12 + 0.62 * u, 0.045, s > 0.9 and 0.25 + 0.75 * u or 1)
			b(tengah, 0.12, 0.04, 1)
		end
	end
end
function HIAS.cakar(vp, aura) -- tiga bekas cakaran menyala
	local garisan = {}
	for i = 1, 3 do
		garisan[i] = prop(vp, Enum.PartType.Block, V3(0.1, 0.1, 0.1), aura:Lerp(C.putih, 0.45), Enum.Material.Neon)
	end
	return function(_, _, d)
		for i, g in garisan do
			g.Transparency = d > 0.03 and 1 - d or 1
			g.Size = V3(0.11 * d + 0.01, 3.1 * math.min((1 - d) * 5, 1) + 0.05, 0.05)
			g.CFrame = CF((i - 2) * 0.62, 0.25, 1.35) * SUDUT(0, 0, rad(-32))
		end
	end
end
function HIAS.godam(vp, aura) -- retakan menyebar dari titik hantam
	local retak = {}
	for i = 1, 8 do
		retak[i] = prop(vp, Enum.PartType.Block, V3(0.1, 0.1, 0.1), aura, Enum.Material.Neon)
	end
	return function(_, _, d)
		local u = 1 - d
		for i, r in retak do
			local p = 0.9 + (i % 3) * 0.45
			r.Transparency = d > 0.03 and u or 1
			r.Size = V3(0.09 * d + 0.01, p, 0.05)
			r.CFrame = CF(0, 0.05, 0) * SUDUT(0, 0, i / 8 * 2 * pi + 0.3) * CF(0, 1.0 + u * 0.8, 0) * SUDUT(0, 0, (i % 2 - 0.5) * 0.5)
		end
	end
end
function HIAS.hentak(vp, aura) -- tanah dan gelombang gempa
	gundukan(vp, -2.1, 5)
	local g = cincinNeon(vp, aura, 18)
	return function(_, _, d)
		g(CF(0, -1.36, 0.3) * SUDUT(rad(-76), 0, 0), 0.35 + (1 - d) * 2.1, 0.09 * d + 0.02, d > 0.03 and 1 - d or 1)
	end
end
HIAS.amuk = HIAS.godam
HIAS.pentung = HIAS.godam
function HIAS.irama(vp, aura) -- tiga gelombang bunyi berurutan
	local g = {}
	for i = 1, 3 do
		g[i] = cincinNeon(vp, aura, 14)
	end
	return function(t, s, d)
		for i, atur in g do
			local u = d > 0.03 and math.clamp((1 - d) * 3 - (i - 1) * 0.8, 0, 1) or ((t * 0.62 + i / 3) % 1)
			local kuat = d > 0.03 and 1 or 0.4
			atur(CF(-0.35, 0.75, -0.8), 0.2 + 1.7 * u, 0.09 * (1 - u) * kuat + 0.02, (s > 0.9 and u > 0 and u < 1) and 1 - (1 - u) * kuat or 1)
		end
	end
end
function HIAS.sahur(vp, aura)
	local g = cincinNeon(vp, aura, 18)
	local h = cincinNeon(vp, aura:Lerp(C.putih, 0.4), 18)
	return function(_, _, d)
		local u = 1 - d
		g(CF(-0.6, 0, -0.7), 0.7 + 2.2 * u, 0.11 * d + 0.02, d > 0.03 and u or 1)
		h(CF(-0.6, 0, -0.7), 0.4 + 1.3 * u, 0.08 * d + 0.02, d > 0.03 and u or 1)
	end
end
function HIAS.telapak(vp, aura) -- cincin tenaga di depan telapak
	local a, b = cincinNeon(vp, aura, 18), cincinNeon(vp, aura:Lerp(C.putih, 0.5), 18)
	return function(t, s, d)
		local u = 1 - d
		if d > 0.03 then
			a(CF(0, 0.0, 0.2), 0.5 + 1.7 * u, 0.12 * d + 0.02, u)
			b(CF(0, 0.0, 0.6), 0.25 + 1.1 * u, 0.09 * d + 0.02, u)
		else
			a(CF(0, -0.15, -0.9) * SUDUT(0, 0, t * 0.5), 1.12 + 0.05 * sin(t * 2), 0.035, s > 0.9 and 0.45 or 1)
			b(CF(0, -0.15, -0.9) * SUDUT(0, 0, -t * 0.7), 0.92, 0.025, s > 0.9 and 0.6 or 1)
		end
	end
end
local function nyala(vp, n, warna) -- api kecil dari bola neon yang naik
	local bola = {}
	for i = 1, n do
		bola[i] = prop(vp, Enum.PartType.Ball, V3(0.3, 0.3, 0.3), warna:Lerp(Color3.fromRGB(255, 120, 40), (i % 3) / 2.4), Enum.Material.Neon)
	end
	return function(pusat, t, besar, tinggi)
		for i, b in bola do
			local u = (t * (0.9 + (i % 4) * 0.13) + i / n) % 1
			local r = 0.44 * (1 - u) ^ 0.8 * math.min(u * 6, 1) * besar
			b.Size = V3(1, 1, 1) * math.max(r, 0.01)
			b.Transparency = besar < 0.03 and 1 or 0.1 + 0.6 * u
			b.CFrame = CF(pusat + V3(sin(i * 2.4 + t * 2) * 0.2 * (1 - u), u * tinggi, cos(i * 1.7) * 0.12))
		end
	end
end
function HIAS.bacaan(vp, aura)
	local f = nyala(vp, 11, aura)
	return function(t, s, d)
		f(V3(0.02, -0.12 - (1 - s) * 0.8 + 0.3 * d, 0.25 + 1.2 * d), t * (1 + 0.6 * d), (0.35 + 0.65 * s) * (1 + 1.1 * d), 1.25 + 0.6 * d)
	end
end
function HIAS.tadah(vp, aura) -- fajar terbit di antara dua tangan
	local surya = prop(vp, Enum.PartType.Ball, V3(1, 1, 1), aura:Lerp(C.putih, 0.35), Enum.Material.Neon)
	local sinar = {}
	for i = 1, 9 do
		sinar[i] = prop(vp, Enum.PartType.Block, V3(0.1, 0.1, 0.1), aura, Enum.Material.Neon)
	end
	return function(t, s, d)
		local y = -1.0 + 1.35 * s + 0.05 * sin(t * 1.2) + 0.35 * d
		surya.Size = V3(1, 1, 1) * (0.55 + 0.22 * s + 0.7 * d)
		surya.CFrame = CF(0, y, -1.1)
		for i, r in sinar do
			local a = (i - 5) * 0.36
			local p = (0.35 + 0.3 * s + 0.08 * sin(t * 3 + i)) * (1 + 1.6 * d)
			r.Size = V3(0.06, p, 0.04)
			r.Transparency = s > 0.6 and 0.25 or 1
			r.CFrame = CF(0, y, -1.2) * SUDUT(0, 0, a) * CF(0, 0.62 + 0.5 * d + p / 2, 0)
		end
	end
end
function HIAS.sembur(vp) -- tetes air dan kelopak kembang
	local butir = {}
	for i = 1, 14 do
		local kelopak = i % 3 == 0
		butir[i] = prop(vp, Enum.PartType.Ball, V3(1, 1, 1), kelopak and Color3.fromRGB(238, 92, 146) or Color3.fromRGB(176, 218, 238), kelopak and Enum.Material.SmoothPlastic or Enum.Material.Glass)
	end
	return function(t, s, d)
		for i, b in butir do
			local acak = (i * 0.618) % 1
			if d > 0.03 then
				local u = 1 - d
				local a = (acak - 0.5) * 2.6
				b.Transparency = u > 0.8 and 1 or 0
				b.Size = V3(1, 1, 1) * (0.16 + 0.12 * acak + 0.25 * u)
				b.CFrame = CF(a * (0.2 + 1.6 * u), -0.1 + (1.4 + 1.6 * acak) * u - 2.6 * u * u, 0.4 + 3.4 * u * (0.5 + acak))
			else -- mengambang di atas telapak
				local a = i * 2.4 + t * 0.9
				b.Transparency = s > 0.5 and 0.05 or 1
				b.Size = V3(1, 1, 1) * (0.10 + 0.08 * acak)
				b.CFrame = CF(0.15 + cos(a) * (0.25 + 0.3 * acak), 0.05 + 0.5 * acak + 0.08 * sin(t * 2 + i), 0.3 + sin(a) * 0.3)
			end
		end
	end
end
function HIAS.santet(vp, aura)
	local g = cincinNeon(vp, aura, 16)
	return function(_, _, d)
		local u = 1 - d
		g(CF(0.0, 0.35, -0.6), 0.5 + 1.7 * u, 0.11 * d + 0.02, d > 0.03 and u or 1)
	end
end
function HIAS.keris(vp, aura)
	local g = cincinNeon(vp, aura, 18)
	return function(t, s, d)
		g(CF(0, -0.55, 0.1) * SUDUT(rad(-72), 0, t), 0.62 + 0.05 * sin(t * 2.4) + 1.2 * d, 0.05, s > 0.9 and 0.2 or 1)
	end
end

-- TUYUL
local EMAS, TUA = Color3.fromRGB(255, 200, 72), Color3.fromRGB(196, 124, 30)
local function lonjong(vp, warna, bahan) -- bola yang boleh gepeng
	local p = prop(vp, Enum.PartType.Ball, V3(1, 1, 1), warna, bahan)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return function(cf, ukuran, tembus)
		m.Scale = ukuran
		p.CFrame = cf
		p.Transparency = tembus or 0
	end
end
local function keping(vp) -- koin berlubang persegi
	local a = prop(vp, Enum.PartType.Cylinder, V3(1, 1, 1), EMAS, Enum.Material.Neon)
	local b = prop(vp, Enum.PartType.Cylinder, V3(1, 1, 1), TUA, Enum.Material.SmoothPlastic)
	local c = prop(vp, Enum.PartType.Block, V3(1, 1, 1), Color3.fromRGB(64, 36, 8))
	return function(cf, d, tembus) -- cf: sumbu X = arah muka koin
		a.Size, b.Size, c.Size = V3(0.12 * d, d, d), V3(0.15 * d, d * 0.76, d * 0.76), V3(0.18 * d, d * 0.25, d * 0.25)
		a.CFrame, b.CFrame, c.CFrame = cf, cf, cf
		a.Transparency, b.Transparency, c.Transparency = tembus or 0, tembus or 0, tembus or 0
	end
end
function HIAS.koin(vp)
	local k = keping(vp)
	local kecil = {}
	for i = 1, 3 do
		kecil[i] = keping(vp)
	end
	return function(t, s, d)
		local u = 1 - d
		if d > 0.03 then -- disentil ke arah layar
			k(CF(-0.1 - 1.5 * u, 0.9 + 1.3 * u - 1.4 * u * u, 1 + 2.6 * u) * SUDUT(0, t * 30, 0), 0.85 + 0.7 * u, u > 0.85 and 1 or 0)
		else
			local lompat = math.abs(sin(t * 2.4)) * s
			k(CF(0, -0.05 + 0.95 * s + 0.55 * lompat, 0.75) * SUDUT(0, t * (2 + 6 * lompat), rad(10)), 0.95, s < 0.4 and 0.4 or 0)
		end
		for i, q in kecil do
			local a = t * 1.1 + i * 2.1
			q(CF(cos(a) * 1.35, 0.1 + 0.35 * sin(t * 1.7 + i * 2), sin(a) * 0.7) * SUDUT(0, t * 3 + i, 0), 0.34, s > 0.85 and d < 0.03 and 0 or 1)
		end
	end
end
function HIAS.kembar(vp, aura) -- dua siluet bertumpuk; saat dipakai keduanya terbelah
	local function sosok(kulit, bahan, mata)
		local b = {}
		for i = 1, 8 do
			b[i] = lonjong(vp, kulit, bahan)
		end
		local m = { lonjong(vp, mata, Enum.Material.Neon), lonjong(vp, mata, Enum.Material.Neon) }
		return function(cf, tembus, t)
			local ayun = 0.12 * sin(t * 2.2)
			b[1](cf * CF(0, 0.72, 0), V3(1.12, 1.08, 1.0), tembus)
			b[2](cf * CF(-0.66, 0.78, 0) * SUDUT(0, 0, rad(-28)), V3(0.66, 0.28, 0.2), tembus)
			b[3](cf * CF(0.66, 0.78, 0) * SUDUT(0, 0, rad(28)), V3(0.66, 0.28, 0.2), tembus)
			b[4](cf * CF(0, -0.28, 0), V3(0.78, 1.05, 0.6), tembus)
			b[5](cf * CF(-0.5, -0.2 + ayun, 0.15) * SUDUT(rad(-20), 0, rad(-30)), V3(0.24, 0.85, 0.24), tembus)
			b[6](cf * CF(0.5, -0.2 - ayun, 0.15) * SUDUT(rad(-20), 0, rad(30)), V3(0.24, 0.85, 0.24), tembus)
			b[7](cf * CF(-0.22, -1.0, 0), V3(0.28, 0.85, 0.3), tembus)
			b[8](cf * CF(0.22, -1.0, 0), V3(0.28, 0.85, 0.3), tembus)
			m[1](cf * CF(-0.23, 0.72, 0.46), V3(0.2, 0.24, 0.12), tembus)
			m[2](cf * CF(0.23, 0.72, 0.46), V3(0.2, 0.24, 0.12), tembus)
		end
	end
	local asli = sosok(Color3.fromRGB(192, 206, 168), nil, EMAS)
	local bayang = sosok(aura:Lerp(EMAS, 0.35), Enum.Material.SmoothPlastic, C.putih)
	return function(t, s, d)
		local pisah = 0.42 * s + 0.75 * sin(d * pi)
		asli(CF(-pisah * 0.75, -0.2 + 0.05 * sin(t * 1.8), 0.3) * SUDUT(0, rad(12 + 8 * sin(t)), rad(4 * sin(t * 1.4))), 0, t)
		bayang(CF(pisah * 1.15, -0.12 + 0.05 * sin(t * 1.8 + 1), -0.7) * SUDUT(0, rad(-14 + 8 * sin(t + 1)), rad(-4 * sin(t * 1.4))), 1 - 0.62 * math.clamp((s - 0.35) * 1.8, 0, 1), t + 1.2)
	end
end
function HIAS.pesta(vp) -- kantong koin terbuka, jejak merah menyabet di sekelilingnya
	local kulit = Color3.fromRGB(134, 82, 46)
	local badan, leher, mulut = lonjong(vp, kulit, Enum.Material.Fabric), lonjong(vp, kulit:Lerp(C.malam, 0.25), Enum.Material.Fabric), lonjong(vp, Color3.fromRGB(38, 20, 10))
	local tali = { lonjong(vp, EMAS), lonjong(vp, EMAS) }
	local koin = {}
	for i = 1, 8 do
		koin[i] = keping(vp)
	end
	local ekor = {}
	for i = 1, 16 do
		ekor[i] = prop(vp, Enum.PartType.Block, V3(0.1, 0.1, 0.1), Color3.fromRGB(255, 40, 34), Enum.Material.Neon)
	end
	return function(t, s, d)
		local u = 1 - d
		local goyang = rad(5 * sin(t * 1.7) + 16 * sin(t * 34) * d)
		local cf = CF(0, -0.75 - 0.45 * (1 - s), 0) * SUDUT(0, 0, goyang)
		local gembung = 1 + 0.03 * sin(t * 2.6) * s + 0.16 * d
		badan(cf, V3(2.0 * gembung, 1.65 * gembung, 1.5))
		leher(cf * CF(0, 0.82, 0), V3(1.25, 0.42, 1.05))
		mulut(cf * CF(0, 0.94, 0.1), V3(0.98, 0.24, 0.85))
		tali[1](cf * CF(-0.62, 0.62, 0.45) * SUDUT(0, 0, rad(30)), V3(0.3, 0.12, 0.12))
		tali[2](cf * CF(0.62, 0.62, 0.45) * SUDUT(0, 0, rad(-30)), V3(0.3, 0.12, 0.12))
		for i, k in koin do
			local a = i * 2.4
			if d > 0.03 then -- menyembur keluar
				k(cf * CF(sin(a) * (0.3 + 2.1 * u), 1 + (2.4 + (i % 3) * 0.6) * u - 2.6 * u * u, 0.4 + 1.4 * u) * SUDUT(t * 8 + i, t * 12 + i, 0), 0.5, u > 0.85 and 1 or 0)
			elseif i <= 4 then -- mengintip dari mulut kantong
				k(cf * CF((i - 2.5) * 0.24, 0.92 + (i % 2) * 0.14 - 0.5 * (1 - s), 0.3 - (i % 2) * 0.2) * SUDUT(0, rad(70 + i * 14), rad(12 * (i - 2.5))), 0.5, s < 0.3 and 1 or 0)
			else -- mengambang saat siap
				k(CF(sin(a + t * 0.8) * 0.85, 0.75 + 0.2 * (i - 4) * 0.6 + 0.12 * sin(t * 2 + i), 0.2) * SUDUT(0, t * 3 + i, 0), 0.36, s > 0.9 and 0 or 1)
			end
		end
		for i, e in ekor do
			local maju = i / #ekor
			local a = d > 0.03 and rad(200) - rad(330) * (u * 1.5 - (1 - maju) * 0.55) or t * 2.4 - (1 - maju) * 1.5
			local terang = d > 0.03 and d or (s > 0.9 and 0.75 or 0)
			local r = 1.62 + 0.25 * d
			e.Size = V3(0.27, 0.03 + 0.16 * maju, 0.04)
			e.CFrame = CF(cos(a) * r, -0.1 + sin(a) * r * 0.92, -1.1 + 2.0 * (d > 0.03 and 1 or 0)) * SUDUT(0, 0, a + pi / 2)
			e.Transparency = 1 - terang * maju
		end
	end
end

-- AKANG: bekas cakar macan di sekitar telapak
HIAS.terkam = HIAS.cakar
function HIAS.tepak(vp, aura)
	local cincin, cakar = HIAS.telapak(vp, aura), HIAS.cakar(vp, aura)
	return function(t, s, d)
		cincin(t, s, d)
		cakar(t, s, d)
	end
end
-- ZEUS: petir dari ruas neon yang bentuknya berganti cepat
local function petirNeon(vp, warna, n, tebal)
	local ruas = {}
	for i = 1, n do
		ruas[i] = prop(vp, Enum.PartType.Block, V3(0.1, 0.1, 0.1), i % 2 == 0 and warna or warna:Lerp(C.putih, 0.55), Enum.Material.Neon)
	end
	return function(a, b, benih, terang)
		local acak = Random.new(benih)
		local lalu = a
		local arah = b - a
		local samping = V3(-arah.Y, arah.X, 0).Unit
		for i, r in ruas do
			local u = i / n
			local titik = a + arah * u + (i < n and samping * ((acak:NextNumber() - 0.5) * 0.62) or Vector3.zero)
			r.Transparency = terang > 0.02 and 1 - terang or 1
			r.Size = V3(tebal, tebal, (titik - lalu).Magnitude + 0.03)
			r.CFrame = CFrame.lookAt((lalu + titik) / 2, titik + V3(0, 0, 0.001))
			lalu = titik
		end
	end
end
function HIAS.lembing(vp, aura) -- lembing petir melayang di atas telapak, lalu melesat
	local lembing = petirNeon(vp, aura, 6, 0.13)
	return function(t, s, d)
		local u = d > 0.03 and 1 - d or 0
		local z = u < 0.5 and 5 * u or -2 + (u - 0.5) * 4
		local y = 0.55 - (1 - s) * 1.6 + 0.08 * sin(t * 1.8)
		local k = CF(0, y, z) * SUDUT(0, 0, rad(-28 + 4 * sin(t * 1.1)))
		lembing((k * CF(0, -1.0, 0)).Position, (k * CF(0, 1.15, 0)).Position, math.floor(t * 11), 0.35 + 0.65 * s)
	end
end
function HIAS.langit(vp, aura) -- petir turun ke telapak
	local a, b = petirNeon(vp, aura, 7, 0.1), petirNeon(vp, aura, 5, 0.06)
	return function(t, s, d)
		local kedip = d > 0.03 and d or (s > 0.9 and (sin(t * 2.3) > 0.35 and 0.9 or 0.12) or 0)
		local n = math.floor(t * 14)
		a(V3(0.55, 2.5, 0.4), V3(0.05, 0.05 + 0.3 * d, 0.5), n, kedip)
		b(V3(-0.8, 2.3, 0.2), V3(0, 0.1, 0.4), n + 7, kedip * 0.7)
	end
end
function HIAS.olympus(vp, aura) -- busur listrik di antara dua tangan
	local a, b = petirNeon(vp, aura, 7, 0.1), petirNeon(vp, C.kunyit, 7, 0.06)
	local bola = prop(vp, Enum.PartType.Ball, V3(1, 1, 1), aura:Lerp(C.putih, 0.4), Enum.Material.Neon)
	return function(t, s, d)
		local n, y = math.floor(t * 13), -0.15 - (1 - s) * 1.2 + 0.3 * d
		local nyala = d > 0.03 and 1 or s > 0.9 and 0.85 or 0
		a(V3(-0.85, y, 0.3), V3(0.85, y, 0.3), n, nyala)
		b(V3(-0.8, y + 0.15, 0.2), V3(0.8, y + 0.1, 0.2), n + 31, nyala * 0.8)
		bola.Size = V3(1, 1, 1) * (0.25 + 0.3 * s + 1.2 * d + 0.05 * sin(t * 17))
		bola.Transparency = s > 0.5 and 0.15 + 0.5 * d or 1
		bola.CFrame = CF(0, y + 0.55, -0.2)
	end
end
-- MAS RASDI & MAYOR DAUF: sepatu yang meluncur, tinta, ranjau, roket, dan rudal
local function susun(vp, isi) -- isi = { { bentuk ("Lonjong" = bola gepeng), ukuran, letak, warna, bahan } } -> fungsi(cf)
	local daftar = {}
	for i, r in isi do
		local lonjong2 = r[1] == "Lonjong"
		local p = prop(vp, lonjong2 and Enum.PartType.Block or r[1], r[2], r[4], r[5])
		if lonjong2 then
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = p
		end
		daftar[i] = { p = p, cf = r[3] }
	end
	return function(cf, tembus)
		for _, b in daftar do
			b.p.CFrame = cf * b.cf
			b.p.Transparency = tembus or 0
		end
	end
end
local BLK, SLD, BLA = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Ball
local TGK, KE_DEPAN = SUDUT(0, 0, rad(90)), SUDUT(0, rad(90), 0)
local HTM, BJA = Color3.fromRGB(30, 30, 33), Color3.fromRGB(84, 84, 90)
function HIAS.sleding(vp)
	local sepatu = susun(vp, { { BLK, V3(0.86, 0.16, 2.3), CF(0, -0.42, 0), HTM }, { "Lonjong", V3(0.9, 0.8, 1.3), CF(0, -0.16, -0.6), HTM }, { BLK, V3(0.84, 0.62, 1.1), CF(0, -0.08, 0.5), HTM }, { SLD, V3(1.7, 0.94, 0.94), CF(0, 0.95, 0.55) * SUDUT(rad(-18), 0, 0) * TGK, Color3.fromRGB(52, 52, 58), Enum.Material.Fabric }, { SLD, V3(0.2, 0.86, 0.86), CF(0, 0.24, 0.42) * TGK, Color3.fromRGB(226, 226, 230) } })
	local debu = {}
	for i = 1, 7 do
		debu[i] = prop(vp, BLA, V3(0.2, 0.2, 0.2), Color3.fromRGB(150, 148, 146))
	end
	return function(t, s, d)
		local e = sin(d * pi)
		sepatu(CF(0.1 - 0.5 * e, -0.55 - (1 - s) * 0.9 + 0.05 * sin(t * 2), 0.6 * e) * SUDUT(rad(10 + 16 * e), rad(58 - 26 * e), rad(-6)))
		for i, b in debu do
			local u = (t * 1.6 + i / 7) % 1
			b.Size = V3(1, 1, 1) * (0.12 + 0.36 * u)
			b.CFrame = CF(0.7 + 1.1 * u, -1.25 + 0.5 * u + 0.1 * sin(i * 3), 0.2 - 0.1 * i)
			b.Transparency = s > 0.6 and (d > 0.03 and 0.2 + 0.8 * u or 0.75 + 0.25 * u) or 1
		end
	end
end
function HIAS.tinta(vp) -- gumpalan tinta mengambang di atas telapak, lalu menyembur ke layar
	local TINTA, butir = Color3.fromRGB(12, 12, 16), {}
	for i = 1, 12 do
		butir[i] = prop(vp, BLA, V3(0.3, 0.3, 0.3), TINTA)
		butir[i].Reflectance = 0.18
	end
	return function(t, s, d)
		for i, b in butir do
			local acak = (i * 0.618) % 1
			b.Transparency = s > 0.4 and 0 or 0.6
			if d > 0.03 then
				local u = 1 - d
				b.Size = V3(1, 1, 1) * (0.3 + 0.5 * acak * u + 0.2 * u)
				b.CFrame = CF((acak - 0.5) * 3 * u, 0.2 + (1.2 + acak) * u - 2.2 * u * u, 0.4 + 3 * u * (0.4 + acak))
			else
				local a = i * 2.4 + t * 0.8
				local r = i <= 4 and 0.16 or 0.42 + 0.2 * acak
				b.Size = V3(1, 1, 1) * (i <= 4 and 0.62 or 0.16 + 0.16 * acak) * (0.6 + 0.4 * s)
				b.CFrame = CF(0.05 + cos(a) * r, 0.5 + 0.35 * acak * (i <= 4 and 0.4 or 1.6) + 0.06 * sin(t * 2 + i), 0.35 + sin(a) * r)
			end
		end
	end
end
------------------ EMAK-EMAK dan BUTO IJO
local BIRU, KRIM, DASTER, HIJAU = Color3.fromRGB(58, 98, 188), Color3.fromRGB(238, 230, 212), Color3.fromRGB(150, 40, 66), Color3.fromRGB(98, 146, 66)
local function sandalJepit() -- tapak di bidang datar, ujungnya ke arah -Z
	return { { "Lonjong", V3(0.98, 0.16, 2.3), CF(0, 0, 0), BIRU }, { "Lonjong", V3(0.9, 0.12, 2.16), CF(0, 0.1, 0), KRIM }, { BLK, V3(0.09, 0.14, 0.95), CF(-0.2, 0.26, -0.2) * SUDUT(rad(14), rad(-24), 0), BIRU }, { BLK, V3(0.09, 0.14, 0.95), CF(0.2, 0.26, -0.2) * SUDUT(rad(14), rad(24), 0), BIRU } }
end
function HIAS.sandal(vp, aura) -- sandal melayang berputar pelan, lalu melesat ke layar
	local sandal = susun(vp, sandalJepit())
	local asap = {}
	for i = 1, 8 do
		asap[i] = prop(vp, BLA, V3(0.3, 0.3, 0.3), aura:Lerp(Color3.fromRGB(24, 8, 30), i % 2 == 0 and 0.72 or 0.35))
	end
	return function(t, s, d)
		local e = d > 0.03 and 1 - d or 0
		sandal(CF(0, 0.05 + 0.1 * sin(t * 2) - (1 - s) * 0.8, 1.6 * e) * SUDUT(rad(62), 0, rad(-18 + 8 * sin(t * 1.3))) * SUDUT(0, rad(d > 0.03 and 900 * e or 12 * sin(t)), 0))
		for i, b in asap do
			local u = (t * 0.7 + i / 8) % 1
			local a = i * 2.4
			b.Size = V3(1, 1, 1) * (0.16 + 0.34 * u)
			b.CFrame = CF(cos(a) * (0.5 + 0.9 * u), -0.5 + 1.5 * u, -0.5 + 0.3 * sin(a))
			b.Transparency = s > 0.5 and 0.35 + 0.65 * u or 1
		end
	end
end
function HIAS.guling(vp) -- kaki bersandal menendang dari putaran daster
	local kaki = susun(vp, { { SLD, V3(1.9, 0.62, 0.62), CF(0, 0.2, 0.9) * SUDUT(0, rad(90), 0), Color3.fromRGB(196, 142, 104) }, { "Lonjong", V3(0.7, 0.5, 1.3), CF(0, 0.05, -0.5), Color3.fromRGB(196, 142, 104) }, { "Lonjong", V3(0.86, 0.14, 1.8), CF(0, -0.24, -0.4), BIRU }, { SLD, V3(0.9, 1.25, 1.25), CF(0, 0.2, 1.9) * SUDUT(0, rad(90), 0), DASTER } })
	local putaran = cincinNeon(vp, DASTER, 14)
	return function(t, s, d)
		local e = sin(d * pi)
		kaki(CF(-0.1 + 0.3 * e, -0.15 - (1 - s) * 0.9 + 0.05 * sin(t * 2), 0.7 * e) * SUDUT(rad(-26 - 20 * e), rad(-52 + 22 * e), 0))
		putaran(CF(-0.1, 0, -0.9) * SUDUT(0, rad(20), t * (d > 0.03 and 9 or 1.2)), 1.25 + 0.2 * e, 0.12, s > 0.6 and 0.15 or 0.75)
	end
end
function HIAS.sapu(vp, aura) -- sapu lidi raksasa di depan sepasang mata merah
	local isi = { { SLD, V3(2.1, 0.2, 0.2), CF(0, 1.1, 0) * TGK, Color3.fromRGB(128, 86, 48) }, { SLD, V3(0.26, 0.46, 0.46), CF(0, 0.02, 0) * TGK, Color3.fromRGB(196, 40, 48) } }
	for i = 1, 11 do
		local x = (i - 6) * 0.075
		table.insert(isi, { BLK, V3(0.06, 1.5, 0.06), CF(x * 1.7, -0.74, 0.05 * sin(i * 2)) * SUDUT(0, 0, rad(x * 34)), i % 2 == 0 and Color3.fromRGB(214, 176, 102) or Color3.fromRGB(178, 138, 74) })
	end
	local sapu = susun(vp, isi)
	local mata = {}
	for i = 1, 2 do
		mata[i] = prop(vp, BLA, V3(0.3, 0.3, 0.3), Color3.fromRGB(255, 34, 26), Enum.Material.Neon)
	end
	return function(t, s, d)
		local e = sin(d * pi)
		sapu(CF(0.5 - 1.1 * e, 0.05 - (1 - s) * 0.7, 0.5 * e) * SUDUT(0, rad(8 * sin(t)), rad(-32 + 84 * e + 2 * sin(t * 1.7))))
		for i, b in mata do
			b.Size = V3(0.34, 0.2 + 0.03 * sin(t * 9), 0.2) * (1 + 0.5 * e)
			b.CFrame = CF((i - 1.5) * 0.9 - 0.45, 0.75, -1) * SUDUT(0, 0, rad(i == 1 and -18 or 18))
			b.Transparency = s > 0.85 and 0 or 0.8
		end
	end
end
function HIAS.bahu(vp, aura) -- bahu besar menabrak
	local bahu = susun(vp, { { "Lonjong", V3(1.9, 1.7, 1.6), CF(0, 0, 0), HIJAU }, { SLD, V3(1.7, 1.0, 1.0), CF(-0.1, -0.95, 0.2) * TGK, HIJAU }, { SLD, V3(0.34, 1.16, 1.16), CF(-0.05, -0.6, 0.14) * TGK, Color3.fromRGB(226, 170, 62), Enum.Material.Metal }, { "Lonjong", V3(1.2, 1.1, 1.1), CF(1.2, 0.35, -0.5), HIJAU } })
	local benturan = cincinNeon(vp, aura, 14)
	return function(t, s, d)
		local e = sin(d * pi)
		bahu(CF(0.3 - 0.8 * e, -0.1 - (1 - s) * 0.8 + 0.06 * sin(t * 2), 0.5 * e) * SUDUT(0, rad(-16 + 20 * e), rad(6 + 10 * e)))
		benturan(CF(-1 - 0.3 * e, 0, 0.3) * SUDUT(0, rad(70), 0), 0.5 + 0.9 * e, 0.1, s > 0.6 and (e > 0.05 and 0 or 0.6) or 1)
	end
end
function HIAS.ranjau(vp)
	local isi = { { SLD, V3(0.44, 2.3, 2.3), CF(0, 0, 0) * TGK, Color3.fromRGB(74, 78, 64), Enum.Material.Metal }, { SLD, V3(0.3, 1.6, 1.6), CF(0, 0.32, 0) * TGK, HTM, Enum.Material.Metal } }
	for i = 1, 6 do
		local a = i / 6 * 2 * pi
		table.insert(isi, { BLK, V3(0.3, 0.5, 0.22), CF(sin(a) * 1.14, 0.02, cos(a) * 1.14) * SUDUT(0, a, 0), Color3.fromRGB(104, 108, 90), Enum.Material.Metal })
	end
	local badan, lampu = susun(vp, isi), prop(vp, SLD, V3(0.24, 0.62, 0.62), Color3.fromRGB(255, 70, 50), Enum.Material.Neon)
	local kilat = prop(vp, BLA, V3(1, 1, 1), Color3.fromRGB(255, 196, 120), Enum.Material.Neon)
	return function(t, s, d)
		local cf = CF(0, -0.35 - (1 - s) * 0.8 + 0.06 * sin(t * 1.8) - 0.7 * sin(d * pi), 0) * SUDUT(rad(32), t * 0.5, 0)
		badan(cf)
		lampu.CFrame = cf * CF(0, 0.52, 0) * TGK
		lampu.Color = (t * 2) % 1 < 0.4 and s > 0.6 and Color3.fromRGB(255, 80, 56) or Color3.fromRGB(80, 26, 20)
		kilat.Transparency = d > 0.03 and 1 - 0.8 * d or 1
		kilat.Size = V3(1, 1, 1) * (0.4 + 3 * (1 - d))
		kilat.CFrame = CF(0, 0, -0.6)
	end
end
function HIAS.roket(vp)
	local badan = susun(vp, { { SLD, V3(2.0, 0.62, 0.62), KE_DEPAN, Color3.fromRGB(86, 94, 70), Enum.Material.Metal }, { "Lonjong", V3(1.05, 1.05, 2.1), CF(0, 0, -1.3), Color3.fromRGB(58, 64, 50), Enum.Material.Metal }, { BLK, V3(0.07, 1.5, 0.6), CF(0, 0, 0.95), BJA }, { BLK, V3(1.5, 0.07, 0.6), CF(0, 0, 0.95), BJA }, { SLD, V3(0.3, 0.7, 0.7), CF(0, 0, 1.05) * KE_DEPAN, BJA } })
	local api2 = nyala(vp, 8, Color3.fromRGB(255, 190, 110))
	return function(t, s, d)
		local cf = CF(0.1 - 1.4 * d * (1 - d) * 4 * 0.3, -0.05 - (1 - s) * 1.1 + 0.07 * sin(t * 1.9), 0.2 + 2.4 * (d > 0.03 and 1 - d or 0)) * SUDUT(rad(24), rad(52), 0) * SUDUT(0, 0, t * (1 + 8 * d))
		badan(cf)
		api2((cf * CF(0, 0, 1.3)).Position, t * 2, d > 0.03 and 1 or 0, 0.7)
	end
end
local function rudal(pita) -- rudal hitam berdiri miring, bersiap; saat dipakai menukik ke bawah
	return function(vp)
		local isi = { { SLD, V3(2.1, 0.92, 0.92), TGK, HTM }, { "Lonjong", V3(0.92, 1.9, 0.92), CF(0, -1.05, 0), HTM }, { SLD, V3(0.16, 0.96, 0.96), CF(0, -0.8, 0) * TGK, pita }, { SLD, V3(0.16, 0.96, 0.96), CF(0, 0.8, 0) * TGK, pita }, { SLD, V3(0.34, 0.66, 0.66), CF(0, 1.2, 0) * TGK, BJA } }
		for i = 0, 3 do
			table.insert(isi, { BLK, V3(0.08, 0.85, 0.66), SUDUT(0, i * pi / 2 + 0.5, 0) * CF(0, 1.02, 0.66), HTM })
		end
		local badan, api2 = susun(vp, isi), nyala(vp, 9, Color3.fromRGB(255, 180, 100))
		return function(t, s, d)
			local jatuh = d > 0.03 and sin((1 - d) * pi) or 0
			local cf = CF(0, 0.05 - (1 - s) * 0.9 + 0.08 * sin(t * 1.6) - 1.7 * jatuh, 0) * SUDUT(rad(10), t * 0.7, rad(-16 + 16 * jatuh))
			badan(cf)
			api2((cf * CF(0, 1.45, 0)).Position, t * 1.6, s > 0.95 and 0.75 or 0, 0.9)
		end
	end
end
HIAS.rudal, HIAS.nuklir = rudal(Color3.fromRGB(226, 226, 230)), rudal(Color3.fromRGB(232, 186, 40))
-- KUNTI MERAH: jeritan yang menerbangkan kelopak
function HIAS.mawar(vp, aura)
	local gelombang, kelopak = HIAS.jerit(vp, aura), {}
	for i = 1, 9 do
		kelopak[i] = prop(vp, Enum.PartType.Ball, V3(0.3, 0.3, 0.3), i % 3 == 0 and Color3.fromRGB(255, 96, 96) or Color3.fromRGB(196, 16, 36), Enum.Material.SmoothPlastic)
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Scale = V3(1, 0.62, 0.22)
		m.Parent = kelopak[i]
	end
	return function(t, s, d)
		gelombang(t, s, d)
		for i, k in kelopak do
			local a = i / 9 * 2 * pi + t * 0.7
			local r = 1.25 + 0.15 * sin(t * 1.3 + i) + 1.5 * (d > 0.03 and 1 - d or 0)
			k.Transparency = s > 0.5 and (d > 0.03 and 1 - d or 0) or 1
			k.CFrame = CF(cos(a) * r, 0.1 + sin(a) * r * 0.9, 0.6) * SUDUT(t + i, t * 1.3 + i * 2, i)
		end
	end
end

------------------------------------------------------------------ satu kartu
local function tombolTikus(induk) -- gambar mouse dengan tombol kanan menyala
	local m = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(17, 24), Parent = induk }, { A.sudut(8), garis(C.tulang, 2, 0) })
	kotak({ BackgroundColor3 = C.tulang, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -1, 0, 1), Size = UDim2.fromOffset(7, 10), Parent = m }, { A.sudut(4) })
	kotak({ BackgroundColor3 = C.tulang, BackgroundTransparency = 0.3, Position = UDim2.fromOffset(0, 11), Size = UDim2.new(1, 0, 0, 1), Parent = m })
end

local function satuKartu(induk, urut, karakter, id, tuts)
	local K = Config.Karakter[karakter]
	local S = K.Serangan[id]
	local aura = K.Aura
	local gaya, jumlah = SIKAP[karakter][id][1], SIKAP[karakter][id][2]
	local skala = buat("UIScale", {})
	local k = kotak({ Name = id, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((urut - 1) * (L + 14) + L / 2, T / 2 + 14), Size = UDim2.fromOffset(L, T), Parent = induk }, { skala })
	local tepi = Panel.kuas(k, "kartu", nil, { z = 1, lebih = 14, tembus = 0.1 })
	tepi.ImageColor3 = C.malam:Lerp(aura, 0.10)
	-- lapisan depan
	local isi = kotak({ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = k })
	local cahaya = kotak({ BackgroundColor3 = aura, BackgroundTransparency = 0.8, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, PUSAT), Size = UDim2.fromOffset(100, 100), Parent = isi }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }), buat("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.75, 0) }) })
	local cincin = Cincin.pilih(karakter, id)(isi, aura)
	-- denyut saat skill siap: lingkaran cahaya melebar lalu hilang
	local garisDenyut = buat("UIStroke", { Color = aura:Lerp(C.putih, 0.4), Thickness = 3, Transparency = 1 })
	local denyut = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, PUSAT), Size = UDim2.fromOffset(100, 100), Parent = isi }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }), garisDenyut })
	-- jendela 3D lebih besar dari cincin, jadi tangan tampak keluar dari kartu
	local vp = buat("ViewportFrame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 139), Size = UDim2.fromOffset(L, L), Ambient = Color3.fromRGB(104, 104, 124), LightColor = Color3.fromRGB(255, 242, 222), LightDirection = V3(-0.6, -1, -0.9), Parent = isi })
	local kam = Instance.new("Camera")
	kam.FieldOfView = 36
	kam.CFrame = CFrame.lookAt(V3(0, 0.35, 6.4), V3(0, 0.1, 0))
	kam.Parent = vp
	vp.CurrentCamera = kam
	local gudang = ReplicatedStorage:FindFirstChild("ModelKarakter")
	local tangan = {}
	for i = 1, jumlah do
		tangan[i] = Tangan.baru(karakter, CERMIN[gaya] == i, vp, gudang)
	end
	local hias = HIAS[gaya] and HIAS[gaya](vp, aura)
	local benda, pegangan = Tangan.alat[gaya], {}
	-- tirai gelap yang surut ke atas seiring cooldown
	local jendela = kotak({ BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0), ZIndex = 3, Parent = isi })
	local gelap = Panel.kuas(jendela, "kartu", nil, { z = 1 }) -- ukurannya tetap sebesar kartu, dipotong jendelanya
	gelap.ImageColor3, gelap.ImageTransparency, gelap.AnchorPoint, gelap.Position, gelap.Size = C.malam, 0.45, Vector2.new(0.5, 0.5), UDim2.fromOffset(L / 2, T / 2), UDim2.fromOffset(L + 24, T + 24)
	local tepiTirai = kotak({ BackgroundColor3 = aura:Lerp(C.putih, 0.3), BackgroundTransparency = 0.35, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2), ZIndex = 2, Parent = jendela }, { buat("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }) })
	-- tuts
	local t = kotak({ BackgroundColor3 = C.arang, Position = UDim2.fromOffset(-8, -6), Size = UDim2.fromOffset(tuts and 34 or 38, 34), ZIndex = 4, Parent = isi }, { A.sudut(4) })
	if tuts then
		teks({ Text = tuts, FontFace = A.ISIB, TextSize = 21, Size = UDim2.fromScale(1, 1), Parent = t })
	else
		tombolTikus(t)
	end
	local hitung = teks({ Text = "", FontFace = A.JUDULB, TextSize = id == "Ultimate" and 30 or 46, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, PUSAT), Size = UDim2.fromOffset(100, 60), ZIndex = 4, Parent = isi }, { buat("UIStroke", { Color = C.malam, Thickness = 3, Transparency = 0.2 }) })
	local judul = S.Judul
	judul = string.upper(string.sub(judul, 1, 1)) .. string.lower(string.sub(judul, 2))
	teks({ Text = judul, FontFace = A.JUDULB, TextSize = #judul > 15 and 17 or 20, Position = UDim2.fromOffset(4, 141), Size = UDim2.new(1, -8, 0, 22), Parent = isi })
	teks({ Text = S.Info or "", TextSize = 13, TextColor3 = aura:Lerp(C.tulang, 0.5), Position = UDim2.fromOffset(4, 161), Size = UDim2.new(1, -8, 0, 16), Parent = isi })

	local o = { id = id, siap = 0, dorong = 0, lamaSiap = nil, waktu = math.random() * 9 }
	function o.langkah(u, sisa, dt)
		o.waktu += dt
		local penuh = u >= 0.999
		o.siap += ((penuh and 1 or 0.12 + 0.35 * u) - o.siap) * (1 - math.exp(-dt * (penuh and 9 or 6)))
		o.dorong *= math.exp(-dt * 5.2)
		for i, atur in tangan do
			local cf, jari = Tangan.sikap[gaya](i, jumlah, o.waktu, o.siap, o.dorong)
			atur(cf, jari, o.waktu + i * 1.3)
		end
		if benda then
			for i, b in benda(o.waktu, o.siap, o.dorong) do
				pegangan[i] = pegangan[i] or Skill.alat(b[1], vp, b[3])
				pegangan[i](b[2])
			end
		end
		if hias then
			hias(o.waktu, o.siap, o.dorong)
		end
		cincin(u, o.waktu, dt)
		local g = 0.42 + 0.58 * o.siap
		vp.ImageColor3 = Color3.new(g, g, g)
		cahaya.BackgroundTransparency = penuh and 0.62 + 0.1 * sin(o.waktu * 3) - 0.35 * o.dorong or 0.92
		skala.Scale = 1 - 0.07 * o.dorong + (o.bangkit or 0) * 0.09
		if o.bangkit then
			o.bangkit = o.bangkit > 0.01 and o.bangkit * math.exp(-dt * 7) or nil
		end
		local h = sisa and sisa > 0 and tostring(math.ceil(sisa)) or ""
		if id == "Ultimate" and not penuh then
			h = o.terpakai and "Terpakai" or math.floor(u * 100) .. "%"
		end
		if hitung.Text ~= h then
			hitung.TextSize = o.terpakai and 21 or id == "Ultimate" and 30 or 46
			hitung.Text = h
		end
		-- tirai hanya untuk cooldown & meter; pukulan berat terlalu singkat
		local turun = id ~= "Berat" and not penuh and (1 - u) or 0
		if o.tirai ~= turun then
			o.tirai = turun
			jendela.Size = UDim2.new(1, 0, 0, 138 * turun)
			tepiTirai.Visible = turun > 0.02
		end
		if penuh and o.lamaSiap == false then
			o.bangkit = 1
			if id ~= "Berat" then
				denyut.Size = UDim2.fromOffset(96, 96)
				garisDenyut.Transparency = 0
				tween(denyut, 0.6, { Size = UDim2.fromOffset(196, 196) })
				tween(garisDenyut, 0.6, { Transparency = 1 })
				Efek.suara(id == "Ultimate" and "UltimateSiap" or "JurusSiap")
			end
		end
		o.lamaSiap = penuh
	end
	o.tepi = tepi
	return o
end

------------------------------------------------------------------ pil kecil: tangkis & elak
local function pil(induk, y, tuts, label, warna, ikon)
	local p = kotak({ BackgroundColor3 = C.malam, BackgroundTransparency = 0.25, Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(118, 32), Parent = induk }, { buat("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
	local latar = kotak({ BackgroundColor3 = warna, BackgroundTransparency = 0.55, Size = UDim2.fromScale(1, 1), Parent = p }, { buat("UIGradient", { Transparency = NumberSequence.new(0.25, 1) }) })
	teks({ Text = tuts, FontFace = A.ISIB, TextSize = 18, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 20, 1, 0), Parent = p })
	local tulisan = teks({ Text = label, TextSize = 16, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -44, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = p })
	if ikon then
		Ikon.buat(p, ikon, 26).Position = UDim2.new(1, -18, 0.5, 0)
	end
	return function(u, sisa)
		-- jeda yang panjang memakai hitungan angka, sama seperti kartu lain
		local t = sisa and sisa > 0 and string.format("%.1f", sisa) or label
		if tulisan.Text ~= t then
			tulisan.Text = t
		end
		latar.Size = UDim2.fromScale(math.clamp(u, 0.27, 1), 1)
		latar.BackgroundTransparency = u >= 1 and 0.55 or 0.8
	end
end

local aktif
function Kartu.pasang(hud, karakter)
	if aktif and aktif.karakter == karakter then
		aktif.papan.Visible = true
		return
	end
	if aktif then
		aktif.papan:Destroy()
		aktif = nil
	end
	local lebar = 3 * L + 28
	local papan = A.wadah(hud, 1, 1, 1, 1, lebar + 150, T + 60)
	papan.Name = "KartuSkill"
	local deret = kotak({ BackgroundTransparency = 1, Position = UDim2.fromOffset(126, 0), Size = UDim2.fromOffset(lebar, T + 28), Parent = papan })
	local samping = kotak({ BackgroundTransparency = 1, Position = UDim2.fromOffset(-8, T - 62), Size = UDim2.fromOffset(120, 76), Parent = papan })
	aktif = {
		karakter = karakter, papan = papan,
		Berat = satuKartu(deret, 1, karakter, "Berat", nil),
		Jurus = satuKartu(deret, 2, karakter, "Jurus", "E"),
		Ultimate = satuKartu(deret, 3, karakter, "Ultimate", "R"),
		tangkis = pil(samping, 0, "F", "Tangkis", C.kunyit),
		elak = pil(samping, 38, "Q", Aturan.elak(karakter).Judul or "Elak", Config.Karakter[karakter].Aura, Ikon.untuk(karakter, "Elak")),
	}
end
function Kartu.masuk() -- kartu naik satu per satu
	if not aktif then
		return
	end
	aktif.papan.Position = UDim2.new(1, 0, 1, 300)
	tween(aktif.papan, 0.75, { Position = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Back)
end
function Kartu.geser(turun) -- adegan penutup: kartu menepi ke bawah lalu kembali
	if aktif then
		tween(aktif.papan, turun and 0.25 or 0.5, { Position = turun and UDim2.new(1, 0, 1, 300) or UDim2.fromScale(1, 1) })
	end
end
function Kartu.lepas()
	if aktif then
		aktif.papan.Visible = false
	end
end
function Kartu.dipakai(id)
	local k = aktif and aktif[id]
	if k and k.langkah then
		k.dorong = 1
	end
end
-- menggambar tangan 3D cukup berat, jadi tiap frame hanya satu kartu yang digerakkan bergantian
local URUT = { "Berat", "Jurus", "Ultimate" }
local giliran, tunggu = 0, 0
function Kartu.tiapFrame(now, f, dt)
	if not aktif or not aktif.papan.Visible then
		return
	end
	for _, id in URUT do
		aktif[id].dt = (aktif[id].dt or 0) + dt
	end
	tunggu += 1
	local ringan = V.Efek == "Sedikit"
	local gerakkan
	if not ringan or tunggu % 2 == 0 then
		giliran = giliran % 3 + 1
		gerakkan = URUT[giliran]
	end
	local function langkah(id, u, sisa)
		if id == gerakkan then
			local k = aktif[id]
			k.langkah(u, sisa, math.min(k.dt, 0.12))
			k.dt = 0
		end
	end
	local S = Config.Karakter[aktif.karakter].Serangan
	-- berat: tali mengencang selama gerakan serang berjalan
	local u = 1
	if f.state == "Serang" and f.id ~= nil and S[f.id] then
		u = math.clamp((now - f.t0) / (S[f.id].Lanjut or S[f.id].Selesai), 0, 1)
	elseif f.state ~= "Bebas" and f.state ~= "Tangkis" and f.state ~= "Elak" then
		u = 0
	end
	langkah("Berat", u, nil)
	local sisa = math.max((f.jurusSiap or 0) - now, 0)
	langkah("Jurus", 1 - math.clamp(sisa / S.Jurus.Jeda, 0, 1), sisa)
	aktif.Ultimate.terpakai = (f.ultiPakai or 0) >= Config.Ultimate.MaksPerRonde
	langkah("Ultimate", math.clamp((f.meter or 0) / Config.Umum.MeterMaks, 0, 1), nil)
	local sisaElak = (f.elakSiap or 0) - now
	aktif.elak(1 - math.clamp(sisaElak / Aturan.jedaElak(aktif.karakter), 0, 1), Aturan.jedaElak(aktif.karakter) > 1 and sisaElak or nil)
	aktif.tangkis(Perisai.pecahkah(f) and 0 or Perisai.siapParry(f, now)) -- penuh = parry siap
end

return Kartu
