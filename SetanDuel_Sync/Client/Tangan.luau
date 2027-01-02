--!nonstrict
--[[
	TANGAN — tangan setan dengan jari yang bisa ditekuk, dipakai kartu skill di PC.
	Rangka: pergelangan di titik nol, jari ke +Y, telapak menghadap +Z (ke kamera). Kiri = cermin dari kanan.
	Tangan.sikap[gaya](i, n, t, s, d) -> letak pergelangan, bentuk jari
	  i = tangan ke berapa, n = jumlah tangan, t = waktu, s = kesiapan 0..1, d = dorongan saat dipakai 1..0
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Spec = require(Shared.TanganSpec)
local AlatSpec = require(Shared.AlatSpec)
local Config = require(Shared.Config)
local Tangan = {}
local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, pi = math.rad, math.sin, math.pi

-- bentuk tangan tiap karakter
Tangan.Bentuk = {
	Pocong = { Kulit = Color3.fromRGB(186, 192, 170), Tebal = 0.94, Panjang = 1.0, Kuku = 0.8, Lebar = 0.95, Manset = "Kafan", WarnaManset = Color3.fromRGB(226, 215, 190) },
	Kuntilanak = { Kulit = Color3.fromRGB(214, 208, 218), Tebal = 0.82, Panjang = 1.16, Kuku = 1.3, Lebar = 0.86, Manset = "Robek", WarnaManset = Color3.fromRGB(190, 184, 192) },
	Genderuwo = { Kulit = Color3.fromRGB(138, 142, 160), Tebal = 1.38, Panjang = 0.98, Kuku = 1.0, Lebar = 1.26, Manset = "Bulu", WarnaManset = Color3.fromRGB(92, 90, 104) },
	TungTung = { Kulit = Color3.fromRGB(178, 118, 68), Tebal = 1.18, Panjang = 0.96, Kuku = 1, Lebar = 0.92, Ujung = "UjungManusia" },
	Ustadz = { Kulit = Color3.fromRGB(206, 154, 118), Tebal = 1.16, Panjang = 1.0, Kuku = 1, Lebar = 0.96, Ujung = "UjungManusia", Manset = "LenganKoko", WarnaManset = Color3.fromRGB(240, 238, 230) },
	Tuyul = { Kulit = Color3.fromRGB(192, 206, 168), Tebal = 0.98, Panjang = 0.92, Kuku = 1.22, Lebar = 0.94 },
	Dukun = { Kulit = Color3.fromRGB(158, 110, 80), Tebal = 1.04, Panjang = 1.06, Kuku = 1.1, Lebar = 0.9, Ujung = "UjungManusia", Manset = "LenganBatik", WarnaManset = Color3.new(1, 1, 1) },
	Jawara = { Kulit = Color3.fromRGB(196, 140, 100), Tebal = 1.1, Panjang = 1.0, Kuku = 1, Lebar = 0.96, Ujung = "UjungManusia", Manset = "LenganKoko", WarnaManset = Color3.fromRGB(236, 236, 230) },
	Zeus = { Kulit = Color3.fromRGB(222, 172, 136), Tebal = 1.2, Panjang = 1.0, Kuku = 1, Lebar = 1.02, Ujung = "UjungManusia", Manset = "LenganKoko", WarnaManset = Color3.fromRGB(230, 178, 70) },
	Rasdi = { Kulit = Color3.fromRGB(118, 78, 55), Tebal = 1.1, Panjang = 1.0, Kuku = 1, Lebar = 0.98, Ujung = "UjungManusia", Manset = "LenganKoko", WarnaManset = Color3.fromRGB(236, 238, 244) },
	MayorDauf = { Kulit = Color3.fromRGB(118, 78, 55), Tebal = 1.1, Panjang = 1.0, Kuku = 1, Lebar = 0.98, Ujung = "UjungManusia", Manset = "LenganKoko", WarnaManset = Color3.fromRGB(92, 104, 64) },
	Emak = { Kulit = Color3.fromRGB(196, 142, 104), Tebal = 1.14, Panjang = 0.92, Kuku = 1, Lebar = 1.02, Ujung = "UjungManusia" },
	Buto = { Kulit = Color3.fromRGB(96, 142, 64), Tebal = 1.4, Panjang = 0.98, Kuku = 1.05, Lebar = 1.28 },
	KuntilanakMerah = { Kulit = Color3.fromRGB(214, 200, 200), Tebal = 0.82, Panjang = 1.16, Kuku = 1.3, Lebar = 0.86, Manset = "Robek", WarnaManset = Color3.fromRGB(150, 18, 30) },
}
Config.turun(Tangan.Bentuk)
Tangan.Skala = 1.32

local PANGKAL = { V3(0.30, 0.86, -0.01), V3(0.10, 0.92, -0.01), V3(-0.10, 0.89, -0.01), V3(-0.285, 0.80, -0.01) }
local SEBAR = { -9, -2.5, 4, 12 }
local PANJANG = { 0.95, 1.06, 0.98, 0.78 }
local TEBAL = { 1, 1.02, 0.97, 0.86 }

------------------------------------------------------------------ bentuk jari: { pangkal, tengah, ujung, sebar, jempol1, jempol2, jempolKeDalam }
local J = {
	santai = { 16, 26, 16, 1, 10, 18, 0 },
	cakar = { -16, 58, 44, 1.7, -6, 48, -8 },
	kepal = { 80, 98, 58, 0.1, 12, 62, 52 },
	buka = { -10, 8, 6, 1.9, -14, 4, -14 },
	tusuk = { 6, 7, 6, 0.15, 24, 34, 30 },
	genggam = { 62, 84, 50, 0.3, 10, 46, 40 },
	tadah = { 14, 20, 14, 0.35, 6, 16, 6 }, -- menengadah, jari rapat
	telapak = { -4, 5, 4, 0.7, -8, 8, -6 }, -- telapak terbuka rapi
	pegang = { 70, 88, 42, 0.2, 14, 40, 34 }, -- menggenggam gagang
}
Tangan.Jari = J
local function campur(a, b, u)
	local h = {}
	for i = 1, 7 do
		h[i] = a[i] + (b[i] - a[i]) * u
	end
	return h
end
local function halus(u)
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

------------------------------------------------------------------ rangka -> letak tiap potongan
-- daftar potongan: nama mesh, ukuran relatif
function Tangan.potongan(bentuk, cermin)
	local out = { { mesh = cermin and "TelapakKiri" or "Telapak", ukur = V3(bentuk.Lebar, 1, 0.5 + 0.5 * bentuk.Tebal) } }
	for i = 1, 4 do
		local w = TEBAL[i] * bentuk.Tebal
		local p = PANJANG[i] * bentuk.Panjang
		table.insert(out, { mesh = "Ruas1", ukur = V3(w, p, w) })
		table.insert(out, { mesh = "Ruas2", ukur = V3(w, p, w) })
		table.insert(out, { mesh = bentuk.Ujung or "Ujung", ukur = V3(w, p * (0.62 + 0.38 * bentuk.Kuku), w) })
	end
	local w = 1.16 * bentuk.Tebal
	table.insert(out, { mesh = "Ruas2", ukur = V3(w, 1.22 * bentuk.Panjang, w) })
	table.insert(out, { mesh = bentuk.Ujung or "Ujung", ukur = V3(w, 0.62 + 0.38 * bentuk.Kuku, w) })
	if not bentuk.Manset then
		return out
	end
	table.insert(out, { mesh = bentuk.Manset, ukur = V3(1, 1, 1) * (0.55 + 0.45 * bentuk.Lebar) + V3(0, 0.45 * (1 - bentuk.Lebar), 0), manset = true })
	return out
end

-- letak sendi tiap potongan, urutannya sama dengan Tangan.potongan
function Tangan.rangka(cf, jari, t, bentuk, cermin, k, hidup)
	local m = cermin and -1 or 1
	local out = { cf }
	local zP = 0.5 + 0.5 * bentuk.Tebal
	for i = 1, 4 do
		local b = PANGKAL[i]
		local g = (hidup or 1) * sin(t * 2.3 - i * 0.75) -- jari tidak pernah diam total
		local p = PANJANG[i] * bentuk.Panjang
		local c = cf * CF(V3(b.X * bentuk.Lebar * m, b.Y, b.Z * zP) * k) * SUDUT(0, 0, rad(SEBAR[i] * jari[4] * m)) * SUDUT(rad(jari[1] + 4 * g), 0, 0)
		table.insert(out, c)
		c = c * CF(0, 0.44 * p * k, 0) * SUDUT(rad(jari[2] + 6 * g), 0, 0)
		table.insert(out, c)
		c = c * CF(0, 0.29 * p * k, 0) * SUDUT(rad(jari[3] + 4 * g), 0, 0)
		table.insert(out, c)
	end
	local g = (hidup or 1) * sin(t * 1.9 + 0.6)
	local dalam = math.clamp(jari[7] / 52, 0, 1) -- 1 = jempol menyilang di depan kepalan
	local c = cf * CF(V3((0.335 - 0.02 * dalam) * bentuk.Lebar * m, 0.47 - 0.03 * dalam, (0.10 + 0.17 * dalam) * zP) * k)
		* SUDUT(rad(22 * dalam), 0, rad((-40 + jari[7] * 0.82) * m)) * SUDUT(0, rad((-62 - 28 * dalam) * m), 0) * SUDUT(rad(jari[5] + 3 * g), 0, 0)
	table.insert(out, c)
	c = c * CF(0, 0.29 * 1.22 * bentuk.Panjang * k, 0) * SUDUT(rad(jari[6] + 5 * g), 0, 0)
	table.insert(out, c)
	if bentuk.Manset then
		table.insert(out, cf)
	end
	return out
end

------------------------------------------------------------------ gerak tiap skill
local S = {}
Tangan.sikap = S
function S.koin(_, _, t, s, d) -- menimang koin di atas jari, lalu menyentilnya
	local timang = math.abs(sin(t * 2.4)) * s
	return CF(0.05, -1.35 - (1 - s) * 0.95 + 0.10 * timang + 0.35 * d, 0.2 + 0.9 * d) * SUDUT(rad(12 + 34 * d), rad(22 + 6 * sin(t * 0.9)), rad(8 + 5 * sin(t * 1.3) - 14 * d)),
		campur(campur(J.tadah, J.genggam, 0.55 - 0.2 * timang), J.tusuk, halus(d * 1.6))
end
function S.kubur(i, n, t, s, d) -- merayap keluar dari kubur; saat dipakai melompat dan mencengkeram
	local a = n == 1 and 0 or (i == 1 and 1 or -1)
	local x = n == 1 and 0.05 or a * 0.80
	local y = -1.5 - (1 - s) * 1.75 + d * 0.45 + 0.07 * sin(t * 1.7 + i * 2) - (n > 1 and (i == 2 and 0.3 or 0.1) or 0)
	local cengkeram = halus(0.5 + 0.5 * sin(t * 1.25 + i * 1.9)) * 0.45
	return CF(x, y, n > 1 and -0.5 or 0) * SUDUT(rad(6 + d * 24), rad((n == 1 and 16 or -a * 22) + 9 * sin(t * 0.9 + i)), rad((n == 1 and 6 or a * 1) + 7 * sin(t * 1.3 + i * 1.7))),
		campur(campur(J.cakar, J.santai, cengkeram), J.buka, halus(d * 1.4) * 0.55)
end
function S.tali(_, _, t, s, d) -- menggenggam tali pocong, lalu menyentaknya
	local e = sin(d * pi)
	return CF(-0.12 + 0.16 * e, -1.12 - (1 - s) * 0.75 + 0.04 * sin(t * 1.6) + 0.20 * e, 1.0 + d * 1.0) * SUDUT(rad(-6 + 26 * d), rad(14 + 5 * sin(t * 0.8) - 30 * d), rad(8 + 3 * sin(t * 1.1) - 26 * e)),
		campur(J.genggam, J.kepal, 0.35 * s + 0.65 * d)
end
function S.tusuk(_, _, t, s, d) -- kuku panjang mengincar layar
	local intai = halus(0.5 + 0.5 * sin(t * 1.1))
	return CF(0.12 - 0.12 * d, -1.55 - (1 - s) * 1.0 + 0.05 * sin(t * 1.4) + 0.75 * d, 1.5 * d) * SUDUT(rad(10 + 58 * d), rad(-24 + 7 * sin(t * 0.8) + 24 * d), rad(-9 + 4 * sin(t * 1.2))),
		campur(campur(J.cakar, J.santai, intai * 0.5), J.tusuk, halus(d * 1.6))
end
function S.jerit(i, _, t, s, d) -- dua telapak membingkai mulut, terbuka lebar saat menjerit
	local a = i == 1 and -1 or 1
	local buka = 1.0 + d * 0.06 + 0.05 * sin(t * 2.1)
	return CF(a * buka, -1.42 - (1 - s) * 1.0 - 0.15 * d, -0.4 * d) * SUDUT(rad(4), rad(-a * (46 - 20 * d)), rad(-a * (4 - 2 * d) + 2 * sin(t * 1.4 + i))),
		campur(campur(J.cakar, J.santai, 0.45 + 0.15 * sin(t * 1.5 + i)), J.buka, halus(d * 1.5))
end
function S.cakar(i, _, t, s, d) -- dua cakar yang saling menyilang
	local a = i == 1 and -1 or 1
	local ayun = sin(math.clamp(d, 0, 1) * pi)
	return CF(a * (0.82 - 1.25 * ayun), -1.62 - (1 - s) * 1.25 + 0.08 * sin(t * 1.6 + i * 1.4) + 0.25 * ayun, 0.7 * ayun - (i - 1) * 0.35) * SUDUT(rad(8 + 20 * ayun), rad(-a * 20), rad(-a * (2 - 38 * ayun) + 5 * sin(t * 1.2 + i))),
		campur(J.cakar, J.santai, (0.22 + 0.2 * sin(t * 1.3 + i * 2)) * (1 - ayun))
end
function S.godam(_, _, t, s, d) -- kepalan yang menegang, lalu menghantam layar
	local tegang = halus(0.5 + 0.5 * sin(t * 1.5))
	return CF(0.02, -0.95 - (1 - s) * 1.1 + 0.04 * sin(t * 1.3) - 0.10 * d, 0.9 + 1.2 * d) * SUDUT(rad(-4 + 20 * d), rad(-12 + 5 * sin(t * 0.9)), rad(3 * sin(t * 1.1))),
		campur(J.genggam, J.kepal, math.clamp(0.55 * s + 0.45 * tegang * s + d, 0, 1))
end
function S.hentak(_, _, t, s, d) -- telapak melayang di atas tanah, lalu menghentaknya
	return CF(0.05, 1.62 - (1 - s) * 0.35 + 0.10 * sin(t * 1.4) - 0.62 * math.min(d * 1.5, 1), -0.35) * SUDUT(rad(148 + 16 * d), rad(8 * sin(t * 0.7)), rad(5)) * SUDUT(0, 0, 0),
		campur(campur(J.cakar, J.santai, 0.4), J.buka, halus(d * 1.6))
end
function S.amuk(i, _, t, s, d) -- dua kepalan memukul bergantian
	local a = i == 1 and -1 or 1
	local ayun = sin(t * (1.6 + 11 * d) + (i == 1 and 0 or pi))
	return CF(a * 0.80, -1.05 - (1 - s) * 1.15 + ayun * (0.09 + 0.2 * d), 0.3 + (0.3 + 1.0 * math.max(0, ayun)) * d - (i - 1) * 0.1) * SUDUT(rad(-4 + 16 * d * math.max(0, ayun)), rad(-a * 14), rad(-a * 5)),
		campur(J.genggam, J.kepal, math.clamp(0.35 + 0.65 * s, 0, 1))
end

-- TUNG TUNG
local function berdiri(cf, miring) -- benda tegak di dalam genggaman: +Y benda = ke arah jempol
	return cf * CF(0, 0.66 * Tangan.Skala, 0.30 * Tangan.Skala) * SUDUT(0, 0, rad(-90 + (miring or 0)))
end
Tangan.alat = {} -- benda yang dipegang: gaya -> daftar { mesh, letak, skala }
function S.pentung(_, _, t, s, d) -- pentungan terangkat, lalu menghantam layar
	local e = sin(math.clamp(d, 0, 1) * pi)
	return CF(0.62, -1.15 - (1 - s) * 0.9 + 0.05 * sin(t * 1.6) + 0.35 * e, 0.2 + 0.7 * e) * SUDUT(rad(4 + 34 * e), rad(6 * sin(t * 0.8)), rad(76 + 4 * sin(t * 1.2) + 34 * e)),
		campur(J.pegang, J.kepal, 0.25 + 0.5 * d)
end
Tangan.alat.pentung = function(t, s, d)
	return { { "Pentungan", berdiri((S.pentung(1, 1, t, s, d))) * CF(0, 0.1, 0), 1.32 } }
end
function S.irama(_, _, t, s, d) -- bergoyang seperti metronom, tiga ketukan cepat saat dipakai
	local ayun = d > 0.03 and sin((1 - d) * pi * 6) * (0.35 + 0.65 * d) or 0.42 * sin(t * 2.6) * s
	return CF(0.55 + 0.1 * ayun, -1.12 - (1 - s) * 0.95, 0.3 + 0.35 * math.abs(ayun) * d) * SUDUT(rad(6 + 22 * d), 0, rad(80 + 26 * ayun)),
		campur(J.pegang, J.kepal, 0.3 + 0.4 * d)
end
Tangan.alat.irama = function(t, s, d)
	return { { "Pentungan", berdiri((S.irama(1, 1, t, s, d))) * CF(0, 0.1, 0), 1.25 } }
end
function S.sahur(_, _, t, s, d) -- memukul kentongan
	local irama = (t * 0.9) % 1
	local pukul = d > 0.03 and math.abs(sin((1 - d) * pi * 4)) or (s > 0.9 and math.max(0, sin(irama * pi * 4)) * (irama < 0.5 and 1 or 0) * 0.45 or 0)
	return CF(1.28 - 0.34 * pukul, -0.95 - (1 - s) * 0.9, 0.55) * SUDUT(rad(8), rad(-10), rad(62 + 24 * pukul)),
		campur(J.pegang, J.kepal, 0.35)
end
Tangan.alat.sahur = function(t, s, d)
	return {
		{ "Pentungan", berdiri((S.sahur(1, 1, t, s, d))) * CF(0, 0.1, 0), 0.92 },
		{ "Kentongan", CF(-0.62 - 0.05 * d * sin(t * 60), 0.02 - (1 - s) * 0.5 + 0.05 * sin(t * 1.1), -0.1) * SUDUT(rad(6), rad(24), rad(8 + 3 * sin(t * 1.3))), 1.5 },
	}
end

-- USTADZ
function S.telapak(_, _, t, s, d) -- telapak mendorong ke layar
	local e = sin(math.clamp(d, 0, 1) * pi)
	return CF(0.02, -1.35 - (1 - s) * 1.0 + 0.05 * sin(t * 1.3) - 0.12 * e, -0.35 + 0.12 * sin(t * 1.3) + 2.0 * e) * SUDUT(rad(-4 - 8 * e), rad(-6 + 4 * sin(t * 0.7)), rad(2 + 2 * sin(t * 0.9))),
		campur(campur(J.santai, J.telapak, s), J.buka, 0.25 * d)
end
function S.bacaan(_, _, t, s, d) -- cahaya menyala di atas telapak
	return CF(0.05, -0.95 - (1 - s) * 0.9 + 0.05 * sin(t * 1.4) + 0.2 * d, -0.2 + 0.5 * d) * SUDUT(rad(52 - 24 * d), rad(-8 + 4 * sin(t * 0.8)), rad(4)),
		campur(J.tadah, J.telapak, halus(d * 1.5))
end
function S.tadah(i, _, t, s, d) -- dua tangan menengadah
	local a = i == 1 and -1 or 1
	return CF(a * (0.60 + 0.42 * d), -1.38 - (1 - s) * 0.95 + 0.05 * sin(t * 1.3) + 0.25 * d, -0.1) * SUDUT(rad(26 - 16 * d), rad(-a * (20 - 12 * d)), rad(-a * (7 + 12 * d))),
		campur(J.tadah, J.telapak, halus(d * 1.4))
end

-- DUKUN
function S.sembur(_, _, t, s, d) -- memercikkan air kembang
	local e = sin(math.clamp(d, 0, 1) * pi)
	return CF(0.35 - 0.75 * e, -1.25 - (1 - s) * 0.95 + 0.05 * sin(t * 1.5) + 0.2 * e, 0.1 + 0.5 * e) * SUDUT(rad(34 - 40 * e), rad(-20 + 34 * e), rad(-10 + 34 * e + 3 * sin(t * 1.1))),
		campur(J.tadah, J.buka, halus(d * 1.8))
end
function S.santet(_, _, t, s, d) -- boneka dalam genggaman, ditusuk jarum
	local getar = d > 0.4 and 0.03 * sin(t * 70) or 0
	return CF(0.50 + getar, -0.92 - (1 - s) * 0.95 + 0.04 * sin(t * 1.4), 0.05 + 0.4 * d) * SUDUT(rad(4), rad(6 * sin(t * 0.7)), rad(82 + 3 * sin(t * 1.2))),
		campur(J.genggam, J.pegang, 0.35 + 0.65 * d)
end
Tangan.alat.santet = function(t, s, d)
	local b = berdiri(S.santet(1, 1, t, s, d), 2) * CF(0, 0.12, -0.05)
	local jauh = d > 0.03 and math.max(0, 1 - (1 - d) * 7) or 0.55 + 0.12 * sin(t * 1.8) -- jarum mengintai, lalu menancap
	return {
		{ "Boneka", b, 1.62 },
		{ "Jarum", b * CF(0.10 + 0.55 * jauh, 0.60 + 0.42 * jauh, 0.34 + 0.5 * jauh) * SUDUT(rad(42), 0, rad(-52)), 1.9 },
	}
end
function S.keris(_, _, t, s, d) -- keris melayang di atas telapak, lalu melesat
	return CF(0.05, -1.55 - (1 - s) * 0.8 + 0.05 * sin(t * 1.3) + 0.15 * d, -0.3) * SUDUT(rad(48 - 30 * d), rad(-10 + 5 * sin(t * 0.8)), rad(5)),
		campur(campur(J.cakar, J.tadah, 0.55), J.buka, halus(d * 1.5))
end
Tangan.alat.keris = function(t, s, d)
	local u = d > 0.03 and 1 - d or 0
	local naik = u < 0.5 and u * 2 or 0
	local y = -0.22 - (1 - s) * 0.9 + 0.09 * sin(t * 1.7)
	if u > 0.5 then -- keris baru muncul dari bawah
		y -= (1 - (u - 0.5) * 2) * 2.6
	end
	return { { "Keris", CF(0, y + 0.8 * naik, 0.1 + 5.2 * naik * naik) * SUDUT(rad(70 * naik), t * 1.5 + 9 * naik, rad(4 * sin(t))), 0.98 } }
end

-- AKANG, ZEUS, dan skin memakai sikap yang sudah ada; bendanya digambar di Kartu (HIAS)
S.tepak, S.terkam, S.mawar = S.telapak, S.cakar, S.jerit
S.lembing, S.langit, S.olympus = S.keris, S.bacaan, S.tadah
S.tinta = S.bacaan

------------------------------------------------------------------ pembuat tangan dari mesh
function Tangan.baru(karakter, kiri, induk, gudang)
	local bentuk = Tangan.Bentuk[karakter]
	local k = Tangan.Skala
	local bagian = {}
	for i, p in Tangan.potongan(bentuk, kiri) do
		local sp = Spec[p.mesh] or AlatSpec[p.mesh]
		local asal = gudang and gudang:FindFirstChild(p.mesh, true)
		local o
		if asal and asal:IsA("MeshPart") then
			o = asal:Clone()
			o:ClearAllChildren()
		else
			o = Instance.new("Part")
		end
		o.Size = sp.Ukuran * p.ukur * k
		o.Color = p.manset and bentuk.WarnaManset or bentuk.Kulit
		o.Material = Enum.Material.SmoothPlastic
		o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch, o.CastShadow = true, false, false, false, false
		o.Transparency = 0
		o.Parent = induk
		bagian[i] = { part = o, geser = CF(sp.Pusat * p.ukur * k) }
	end
	return function(cf, jari, t)
		for i, c in Tangan.rangka(cf, jari, t, bentuk, kiri, k) do
			local b = bagian[i]
			b.part.CFrame = c * b.geser
		end
	end
end

return Tangan
