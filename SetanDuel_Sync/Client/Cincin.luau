--!nonstrict
--[[
	CINCIN — penunjuk cooldown & meter di kartu skill PC. Tiap karakter punya bentuk dan gerak sendiri.
	Pakai: Cincin.pilih(karakter, id) -> pembuat(induk, aura) -> perbarui(u, t, dt)
	  u = kesiapan 0..1 (1 = siap), t = waktu, dt = lama satu frame
	Pocong    : tali terlepas satu per satu        | ultimate: lilin kubur menyala
	Kuntilanak: rambut tumbuh, kabut berputar      | ultimate: bulan menjadi purnama
	Genderuwo : tiga cakaran menyala bergantian    | ultimate: lidah bara mengelilingi kartu
	Tung Tung : retakan kayu menyala, kayu bergetar | ultimate: tiga ketukan kentongan
	Ustadz    : segel geometris berputar lalu diam  | ultimate: sinar fajar memanjang
	Tuyul     : jejak kaki kecil berkeliling      | ultimate: koin menyala, lalu dikejar jejak merah
	Akang     : angklung terisi lalu bergoyang      | ultimate: wajah macan putih menyala
	Zeus      : cincin petir berliku                | ultimate: awan badai dan lima petir
	Akang Rungkad (skin): tiga gulungan slot berhenti satu per satu
	Kunti Merah (skin): mawar mekar lalu gugur     | ultimate: gerhana bulan darah
	Dukun     : lingkaran ritual tergambar kembali  | ultimate: lima lilin sesajen tersambung
]]
local A = require(script.Parent.Alat)
local Gambar = require(script.Parent.Gambar)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local C, buat, kotak, tween = A.C, A.buat, A.kotak, A.tween
local Cincin = {}

local D = 150 -- wadah persegi; titik tengahnya = tengah cincin
local T = D / 2
local R = 60
local sin, cos, pi, abs, floor, clamp = math.sin, math.cos, math.pi, math.abs, math.floor, math.clamp
local rgb = Color3.fromRGB
local PUTIH = Color3.new(1, 1, 1)
local TENGAH = Vector2.new(0.5, 0.5)

local function wadah(induk)
	return kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.new(0.5, 0, 0, 76), Size = UDim2.fromOffset(D, D), Parent = induk })
end
local function batang(induk, x, y, p, l, putar, warna, tembus, bulat, z)
	return kotak({ BackgroundColor3 = warna, BackgroundTransparency = tembus or 0, AnchorPoint = TENGAH, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(p, l), Rotation = putar or 0, ZIndex = z or 1, Parent = induk }, bulat and { buat("UICorner", { CornerRadius = UDim.new(0, bulat) }) } or nil)
end
local function garis(induk, x1, y1, x2, y2, tebal, warna, z) -- garis dari titik 1 ke 2; bisa memanjang dari titik 1
	local dx, dy = x2 - x1, y2 - y1
	local pj = math.sqrt(dx * dx + dy * dy)
	local sudut = math.deg(math.atan2(dy, dx))
	local g = batang(induk, x1, y1, pj, tebal, sudut, warna, 0, 2, z)
	return g, function(u)
		g.Position = UDim2.fromOffset(x1 + dx * u / 2, y1 + dy * u / 2)
		g.Size = UDim2.fromOffset(pj * u, tebal)
	end
end
local function lingkaran(induk, r, tebal, warna, tembus)
	local s = buat("UIStroke", { Color = warna, Thickness = tebal, Transparency = tembus or 0 })
	local o = kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T, T), Size = UDim2.fromOffset(r * 2, r * 2), Parent = induk }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }), s })
	return s, o
end
local function gradasi(induk, putar, a, b)
	return buat("UIGradient", { Rotation = putar, Color = ColorSequence.new(a, b), Parent = induk })
end
local function dekat(lama, tuju, laju, dt)
	return lama + (tuju - lama) * (1 - math.exp(-dt * laju))
end
-- jalankan hanya saat angka bulat berubah: hemat, tidak menulis ulang tiap frame
local function bertahap(n, saatGanti)
	local lama = -1
	return function(u)
		local k = floor(clamp(u, 0, 1) * n + 0.001)
		if k ~= lama then
			saatGanti(k, lama)
			lama = k
		end
	end
end
local function api(induk, x, y, atas, bawah) -- lidah api yang bisa membesar
	local a = kotak({ BackgroundColor3 = PUTIH, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(0, 0), Parent = induk }, {
		buat("UICorner", { CornerRadius = UDim.new(1, 0) }),
		buat("UIGradient", { Rotation = 90, Color = ColorSequence.new(atas, bawah) }),
	})
	local besar, acak = 0, math.random() * 10
	return function(tuju, t, dt, p, l)
		besar = dekat(besar, tuju, 9, dt)
		local g = besar < 0.03 and 0 or besar * (1 + 0.13 * sin(t * 13 + acak) + 0.08 * sin(t * 23 + acak * 2))
		a.Size = UDim2.fromOffset(p * g, l * g)
		return a, acak
	end
end

------------------------------------------------------------------ serangan berat: putaran singkat, bentuk butirnya ikut karakter
local BUTIR = {
	Pocong = { 18, 15, 6, 14, rgb(205, 190, 158) }, Kuntilanak = { 26, 3, 11, 62, rgb(176, 160, 232) }, Genderuwo = { 15, 17, 4, 40, rgb(214, 74, 40) },
	TungTung = { 14, 20, 9, 0, rgb(198, 128, 66) }, Ustadz = { 16, 8, 8, 45, rgb(255, 222, 150) }, Dukun = { 20, 9, 3, 90, rgb(150, 214, 120) },
	Tuyul = { 13, 13, 13, 0, rgb(255, 200, 72) },
	Jawara = { 16, 14, 5, 34, rgb(150, 240, 210) }, Zeus = { 18, 16, 4, 52, rgb(130, 196, 255) }, KuntilanakMerah = { 26, 3, 11, 62, rgb(240, 60, 76) },
	Rasdi = { 14, 16, 11, 0, rgb(255, 120, 110) }, MayorDauf = { 14, 16, 11, 0, rgb(176, 220, 96) },
	ZeusHades = { 18, 16, 4, 52, rgb(255, 90, 60) }, JawaraSlot = { 14, 12, 12, 0, rgb(255, 200, 74) }, KuntilanakHitam = { 26, 3, 11, 62, rgb(196, 40, 72) }, TuyulNinja = { 13, 13, 13, 45, rgb(236, 70, 78) },
	Emak = { 15, 16, 9, 20, rgb(226, 108, 190) }, EmakMatic = { 15, 16, 9, 20, rgb(255, 176, 46) }, Buto = { 13, 20, 8, 40, rgb(146, 226, 74) },
	PocongGosong = { 18, 15, 6, 14, rgb(255, 120, 44) }, PocongRacing = { 18, 10, 10, 0, rgb(255, 150, 50) }, GenderuwoNatal = { 15, 17, 4, 40, rgb(236, 244, 255) }, UstadzSilat = { 16, 8, 8, 45, rgb(255, 92, 64) }, DukunBanaspati = { 20, 9, 3, 90, rgb(255, 130, 50) },
}
Config.turun(BUTIR)
local function butir(karakter)
	local n, p, l, miring, warna = table.unpack(BUTIR[karakter])
	return function(induk)
		local w = wadah(induk)
		local daftar = {}
		for i = 1, n do
			local a = (i - 0.5) / n * 2 * pi - pi / 2
			daftar[i] = batang(w, T + cos(a) * R, T + sin(a) * R, p, l, math.deg(a) + 90 + miring, C.arang, 0, 3)
		end
		return bertahap(n, function(k)
			for i, o in daftar do
				o.BackgroundColor3 = i <= k and warna or C.arang
			end
		end)
	end
end

------------------------------------------------------------------ POCONG
local function tali(induk, aura)
	local w = wadah(induk)
	local cincin = lingkaran(w, R, 2, aura, 1)
	local n, daftar = 14, {}
	for i = 1, n do
		local a = (i - 0.5) / n * 2 * pi - pi / 2
		local o = batang(w, 0, 0, 27, 9, 0, rgb(222, 210, 182), 0, 4)
		gradasi(o, 90, PUTIH, rgb(128, 116, 96))
		daftar[i] = { o = o, a = a, lepas = 1 }
	end
	-- simpul di atas
	local simpul = {}
	for i, s in { -1, 1 } do
		simpul[i] = batang(w, T + s * 8, T - R - 2, 17, 9, s * 28, rgb(236, 224, 198), 0, 5, 2)
		gradasi(simpul[i], 90, PUTIH, rgb(140, 128, 106))
	end
	return function(u, t, dt)
		for i, k in daftar do
			local tuju = u * n >= i - 0.02 and 1 or 0
			if abs(k.lepas - tuju) > 0.002 or tuju == 0 then
				k.lepas = dekat(k.lepas, tuju, tuju == 1 and 5 or 16, dt)
				local l = k.lepas
				local r = R + 15 * l
				k.o.Position = UDim2.fromOffset(T + cos(k.a) * r, T + sin(k.a) * r + 16 * l * l)
				k.o.Rotation = math.deg(k.a) + 90 + 9 * (i % 2 == 0 and 1 or -1) * (1 - l) + 65 * l
				k.o.BackgroundTransparency = clamp(l * 1.25, 0, 1)
			end
		end
		local buka = clamp((u - 0.9) * 10, 0, 1)
		for i, s in simpul do
			s.Rotation = (i == 1 and -1 or 1) * (28 + 34 * buka + 3 * sin(t * 2.2))
		end
		cincin.Transparency = 1 - buka * (0.75 + 0.25 * sin(t * 3))
	end
end
local function lilin(warnaAtas, warnaBawah, warnaBatang)
	return function(induk)
		local w = wadah(induk)
		local n, daftar = 9, {}
		for i = 1, n do
			local a = math.rad(-90 + (i - (n + 1) / 2) * 31)
			local x, y = T + cos(a) * R, T + sin(a) * 58 + 8
			local b = kotak({ BackgroundColor3 = warnaBatang, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(x, y + 7), Size = UDim2.fromOffset(7, 13), Parent = w }, { A.sudut(2) })
			gradasi(b, 90, PUTIH, rgb(130, 120, 110))
			daftar[i] = api(w, x, y - 6, warnaBawah, warnaAtas)
		end
		return function(u, t, dt)
			local penuh = u >= 1 and 1.25 or 1
			for i, f in daftar do
				local o, acak = f(clamp(u * n - (i - 1), 0, 1) * penuh, t, dt, 9, 16)
				o.Rotation = 7 * sin(t * 6 + acak)
			end
		end
	end
end

------------------------------------------------------------------ KUNTILANAK
local function rambut(induk, aura)
	local w = wadah(induk)
	local kabut = {}
	for i = 1, 5 do
		kabut[i] = batang(w, T, T, 46, 30, 0, aura, 0.9, 30)
	end
	-- tirai rambut dari lengkung atas kartu, belah tengah: pendek di tengah, panjang di samping
	local n, helai = 38, {}
	for i = 1, n do
		local v = (i - (n + 1) / 2) / ((n - 1) / 2) -- -1..1
		local x = v * 68
		local y = T - math.sqrt(70 * 70 - x * x) + 2
		local o = kotak({ BackgroundColor3 = PUTIH, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(3, 0), Position = UDim2.fromOffset(T + x, y), Parent = w }, { A.sudut(2) })
		local p = math.min(16 + 74 * abs(v) ^ 1.5 + 13 * sin(i * 2.7), 126 - y)
		helai[i] = { o = o, v = v, p = p, n = 0, urut = floor((i * 17) % n), g = gradasi(o, 90, rgb(60, 46, 92), rgb(206, 190, 255)) }
	end
	return function(u, t, dt)
		for i, h in helai do
			h.n = dekat(h.n, clamp(u * 2.2 - h.urut / n * 1.2, 0, 1), 6, dt)
			h.o.Visible = h.n > 0.01
			h.o.Size = UDim2.fromOffset(2.4 + (i % 3) * 0.7, h.p * h.n)
			h.o.Rotation = -h.v * 5 + (4 * sin(t * 1.5 + h.v * 2.4) + 2 * sin(t * 2.7 + i)) * h.n * (1 - 0.6 * abs(h.v))
		end
		for i, k in kabut do
			local a = i / 5 * 2 * pi + t * 0.5
			k.Position = UDim2.fromOffset(T + cos(a) * 40, T + 6 + sin(a) * 34)
			k.Rotation = a * 40
			k.BackgroundTransparency = 0.95 - 0.09 * u
		end
	end
end
local function bulan(induk, aura)
	local w = wadah(induk)
	local jendela = kotak({ BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(4, 0), Size = UDim2.fromOffset(D - 8, D), Parent = w })
	local pusat = T - 4
	local halo = batang(jendela, pusat, T, 118, 118, 0, aura, 0.9, 60)
	local purnama = batang(jendela, pusat, T, 100, 100, 0, rgb(236, 230, 250), 0.1, 50)
	gradasi(purnama, 60, PUTIH, rgb(150, 138, 196))
	for _, k in { { -18, -20, 20 }, { 16, -8, 13 }, { -6, 20, 16 }, { 24, 18, 9 } } do
		batang(jendela, pusat + k[1], T + k[2], k[3], k[3], 0, rgb(120, 108, 160), 0.72, 12)
	end
	local gelap = batang(jendela, pusat, T, 106, 106, 0, C.malam, 0.03, 53, 2)
	local n, titik = 12, {}
	for i = 1, n do
		local a = i / n * 2 * pi - pi / 2
		titik[i] = batang(w, T + cos(a) * (R + 2), T + sin(a) * (R + 2), 6, 6, 45, C.arang, 0, 1, 3)
	end
	local tik = bertahap(n, function(k)
		for i, o in titik do
			o.BackgroundColor3 = i <= k and aura:Lerp(PUTIH, 0.5) or C.arang
		end
	end)
	local x = 0
	return function(u, t, dt)
		x = dekat(x, u, 6, dt)
		gelap.Position = UDim2.fromOffset(pusat + x * 104, T)
		gelap.Visible = x < 0.985
		halo.BackgroundTransparency = u >= 1 and 0.72 + 0.1 * sin(t * 2.6) or 0.95
		local s = u >= 1 and 124 + 8 * sin(t * 2.6) or 118
		halo.Size = UDim2.fromOffset(s, s)
		tik(u)
	end
end

------------------------------------------------------------------ GENDERUWO
local BARA_A, BARA_B = rgb(255, 214, 130), rgb(206, 44, 22)
local function cakaran(induk)
	local w = wadah(induk)
	w.ZIndex = 2 -- goresan ada di permukaan kartu, di depan tangan
	local luka = {}
	for i = 1, 3 do
		local ruas = {}
		local x0, y0 = T - 26 + (i - 1) * 40, T - 58 + abs(i - 2) * 12
		local pj = 112 - abs(i - 2) * 22
		for k = 1, 9 do -- meruncing di kedua ujung, sedikit melengkung
			local v = (k - 0.5) / 9
			local x = x0 - v * 36 + sin(v * pi) * -7
			local y = y0 + v * pj
			local tebal = 2 + 8 * sin(v * pi) ^ 0.7
			batang(w, x, y, tebal + 3, pj / 9 + 5, 17 + 9 * (v - 0.5), rgb(34, 16, 15), 0, 4)
			local o = batang(w, x, y, tebal, pj / 9 + 3, 17 + 9 * (v - 0.5), BARA_B, 1, 4, 2)
			ruas[k] = o
		end
		luka[i] = { ruas = ruas, x = x0, y = y0, pj = pj, isi = 0 }
	end
	local percik = {}
	for i = 1, 7 do
		percik[i] = batang(w, T, T, 4, 4, 45, BARA_A, 1, 1, 3)
	end
	return function(u, t, dt)
		for i, l in luka do
			l.isi = dekat(l.isi, clamp(u * 3 - (i - 1), 0, 1), 12, dt)
			for k, o in l.ruas do
				local nyala = clamp(l.isi * 9 - (k - 1), 0, 1)
				o.BackgroundTransparency = 1 - nyala
				if nyala > 0 then
					local ujung = clamp(1 - (l.isi * 9 - k), 0, 1) * (l.isi < 0.99 and 1 or 0)
					o.BackgroundColor3 = BARA_B:Lerp(BARA_A, clamp(0.12 + 0.88 * ujung + 0.16 * sin(t * 7 + k * 1.3 + i), 0, 1))
				end
			end
		end
		-- bara terlepas dari cakaran yang sudah menyala
		for i, p in percik do
			local l = luka[(i - 1) % 3 + 1]
			local v = (t * (0.5 + i * 0.05) + i * 0.37) % 1
			local ada = l.isi > 0.3
			p.BackgroundTransparency = ada and 0.15 + 0.85 * v or 1
			p.Position = UDim2.fromOffset(l.x - 16 + 10 * sin(i * 3 + t), l.y + l.pj * l.isi * 0.7 - 46 * v)
		end
	end
end
local function bara(induk)
	local w = wadah(induk)
	local n, lidah = 18, {}
	for i = 1, n do -- melengkung mengikuti atap kartu, bagian bawah kosong untuk judul
		local a = math.rad(-212 + (i - 1) * 244 / (n - 1))
		batang(w, T + cos(a) * 52, T + sin(a) * 52, 12, 5, math.deg(a) + 90, rgb(58, 26, 20), 0, 2)
		local poros = kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T + cos(a) * 51, T + sin(a) * 51), Size = UDim2.fromOffset(2, 2), Rotation = math.deg(a) + 90, Parent = w })
		lidah[i] = { api(poros, 1, 2, rgb(220, 46, 20), rgb(255, 206, 110)), 12 + 7 * abs(sin(i * 1.9)) }
	end
	return function(u, t, dt)
		local penuh = u >= 1 and 1.2 or 1
		for i, l in lidah do
			local o, acak = l[1](clamp(u * n - (i - 1), 0, 1) * penuh, t, dt, 11, l[2])
			o.Rotation = 10 * sin(t * 5 + acak)
		end
	end
end

------------------------------------------------------------------ TUNG TUNG
local JINGGA = rgb(255, 158, 58)
local function retakan(induk)
	local w = wadah(induk)
	local n, papan = 9, {}
	for i = 1, n do
		local a = (i - 0.5) / n * 2 * pi - pi / 2
		local b = kotak({ BackgroundColor3 = rgb(122, 80, 46), AnchorPoint = TENGAH, Position = UDim2.fromOffset(T + cos(a) * R, T + sin(a) * R), Size = UDim2.fromOffset(40, 17), Rotation = math.deg(a) + 90, Parent = w }, { A.sudut(4), buat("UIStroke", { Color = rgb(52, 32, 20), Thickness = 1.5 }) })
		gradasi(b, 90, PUTIH, rgb(118, 104, 96))
		for q = 1, 2 do -- serat kayu
			batang(b, 20 + (q * 7 % 5), q * 6, 30, 1, 0, rgb(70, 44, 26), 0.35)
		end
		local retak, x, y = {}, 3, 5 + (i * 5) % 8
		for q = 1, 4 do
			local x2, y2 = x + 9, 3 + (i * 7 + q * 5) % 11
			local _, atur = garis(b, x, y, x2, y2, 2.6, JINGGA, 3)
			atur(0)
			retak[q] = atur
			x, y = x2, y2
		end
		papan[i] = { b = b, a = a, retak = retak, n = 0 }
	end
	local sorot = lingkaran(w, R - 11, 1.5, JINGGA, 1)
	return function(u, t, dt)
		local getar = u < 1 and 0.7 or 0
		for i, p in papan do
			local tuju = clamp(u * n - (i - 1), 0, 1)
			if abs(p.n - tuju) > 0.004 then
				p.n = dekat(p.n, tuju, 12, dt)
				for q, atur in p.retak do
					atur(clamp(p.n * 4 - (q - 1), 0, 1))
				end
			end
			local sedang = tuju > 0 and tuju < 1 and 2.2 or getar * 0.4
			p.b.Position = UDim2.fromOffset(T + cos(p.a) * R + sin(t * 47 + i) * sedang, T + sin(p.a) * R + sin(t * 53 + i * 2) * sedang)
		end
		sorot.Transparency = u >= 1 and 0.35 + 0.3 * sin(t * 4) or 1
	end
end
local function ketukan(induk)
	local w = wadah(induk)
	local n, manik = 21, {}
	for i = 1, n do
		local lipat = floor((i - 1) / 7) -- tiga busur: tung, tung, tung
		local a = math.rad(-90 + lipat * 120 + 12 + ((i - 1) % 7) * 16)
		local o = batang(w, T + cos(a) * R, T + sin(a) * R, 11, 14, math.deg(a) + 90, rgb(58, 40, 28), 0, 3)
		gradasi(o, 90, PUTIH, rgb(130, 112, 100))
		manik[i] = o
	end
	local ombak = {}
	for i = 1, 3 do
		local s, o = lingkaran(w, 30, 2.5, JINGGA, 1)
		ombak[i] = { s = s, o = o }
	end
	local tik = bertahap(n, function(k, lama)
		for i, o in manik do
			o.BackgroundColor3 = i <= k and rgb(236, 160, 74) or rgb(58, 40, 28)
		end
		if lama >= 0 and k > lama and k % 7 == 0 then -- satu busur selesai: ketukan
			for i = k - 6, k do
				manik[i].Size = UDim2.fromOffset(15, 21)
				tween(manik[i], 0.4, { Size = UDim2.fromOffset(11, 14) }, Enum.EasingStyle.Back)
			end
		end
	end)
	return function(u, t)
		tik(u)
		for i, q in ombak do
			if u >= 1 then
				local v = (t * 0.8 - i * 0.16) % 1
				q.o.Size = UDim2.fromOffset(40 + 104 * v, 40 + 104 * v)
				q.s.Transparency = clamp(0.25 + v, 0, 1)
			else
				q.s.Transparency = 1
			end
		end
	end
end

------------------------------------------------------------------ USTADZ
local function segel(induk, aura)
	local w = wadah(induk)
	local terang = aura:Lerp(PUTIH, 0.45)
	local luar = lingkaran(w, R + 3, 1.5, terang, 0.5)
	local putar = {}
	for i = 1, 3 do
		local s = buat("UIStroke", { Color = i == 3 and terang or aura, Thickness = i == 3 and 1.2 or 2, Transparency = 0.5, LineJoinMode = Enum.LineJoinMode.Miter })
		local r = i == 3 and 60 or 84
		local o = kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T, T), Size = UDim2.fromOffset(r, r), Rotation = i * 45, Parent = w }, { s })
		putar[i] = { o = o, s = s }
	end
	local n, permata = 16, {}
	for i = 1, n do
		local a = i / n * 2 * pi - pi / 2
		local besar = i % 2 == 0 and 9 or 5
		permata[i] = batang(w, T + cos(a) * (R + 3), T + sin(a) * (R + 3), besar, besar, math.deg(a) + 45, C.arang, 0, 1, 3)
	end
	local tik = bertahap(n, function(k, lama)
		for i, o in permata do
			o.BackgroundColor3 = i <= k and terang or C.arang
		end
		local o = lama >= 0 and k > lama and permata[k]
		if o then
			local asli = k % 2 == 0 and 9 or 5
			o.Size = UDim2.fromOffset(asli * 2, asli * 2)
			tween(o, 0.35, { Size = UDim2.fromOffset(asli, asli) }, Enum.EasingStyle.Back)
		end
	end)
	local sudut = 0
	return function(u, t, dt)
		sudut = u >= 1 and dekat(sudut, floor(sudut / 90 + 0.5) * 90, 6, dt) or sudut + dt * (26 + 70 * u)
		local denyut = 0.5 + 0.5 * sin(t * 2.8)
		for i, p in putar do
			p.o.Rotation = i * 45 + (i == 2 and -sudut or sudut)
			p.s.Transparency = u >= 1 and 0.05 + 0.3 * denyut or 0.82 - 0.45 * u
		end
		luar.Transparency = u >= 1 and 0.1 + 0.3 * denyut or 0.75
		tik(u)
	end
end
local function sinar(induk, aura)
	local w = wadah(induk)
	local n, daftar = 24, {}
	lingkaran(w, 47, 1.5, aura, 0.45)
	local putar = kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T, T), Size = UDim2.fromOffset(D, D), Parent = w })
	for i = 1, n do
		local a = i / n * 2 * pi - pi / 2
		local panjang = i % 2 == 0 and 21 or 13
		local x1, y1 = T + cos(a) * 50, T + sin(a) * 50
		garis(putar, x1, y1, T + cos(a) * (50 + panjang), T + sin(a) * (50 + panjang), 3, C.arang)
		local g, atur = garis(putar, x1, y1, T + cos(a) * (50 + panjang), T + sin(a) * (50 + panjang), 3.5, PUTIH, 2)
		gradasi(g, 0, rgb(255, 250, 226), aura)
		daftar[i] = { atur = atur, n = -1 }
	end
	local sudut = 0
	return function(u, t, dt)
		for i, s in daftar do
			local tuju = clamp(u * n - (i - 1), 0, 1)
			if u >= 1 then
				tuju = 0.86 + 0.14 * sin(t * 4 + i * 1.5)
			end
			if abs(s.n - tuju) > 0.004 then
				s.n = dekat(math.max(s.n, 0), tuju, 10, dt)
				s.atur(s.n)
			end
		end
		sudut = u >= 1 and sudut + dt * 9 or dekat(sudut % 15, 0, 5, dt)
		putar.Rotation = sudut
	end
end

------------------------------------------------------------------ DUKUN
local HIJAU = rgb(150, 224, 116)
local function ritual(induk, aura)
	local w = wadah(induk)
	local ungu = rgb(170, 92, 216)
	lingkaran(w, R + 6, 1.5, ungu, 0.35)
	local dalam = lingkaran(w, R - 7, 1.5, ungu, 0.55)
	local n = 7
	local titik = {}
	for i = 0, n - 1 do
		local a = i / n * 2 * pi - pi / 2
		titik[i] = { T + cos(a) * (R - 7), T + sin(a) * (R - 7) }
	end
	local garisan = {}
	for i = 1, n do -- bintang tujuh, digambar satu tarikan
		local p, q = titik[(i - 1) * 3 % n], titik[i * 3 % n]
		local g, atur = garis(w, p[1], p[2], q[1], q[2], 2, HIJAU)
		garisan[i] = { g = g, atur = atur, n = -1 }
	end
	local cincin = kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T, T), Size = UDim2.fromOffset(D, D), Parent = w })
	local aksara = {}
	for i = 1, 14 do -- tanda-tanda kecil di antara dua lingkaran
		local a = i / 14 * 2 * pi
		local x, y, r = T + cos(a) * (R - 0.5), T + sin(a) * (R - 0.5), math.deg(a) + 90
		local k = i % 3
		aksara[i] = { batang(cincin, x, y, k == 0 and 7 or 9, k == 0 and 7 or 2, r + (k == 0 and 45 or 0), ungu, 0, 1), k > 0 and batang(cincin, x, y, 2, k == 1 and 9 or 6, r + (k == 2 and 35 or 0), ungu, 0, 1) or nil }
	end
	local asap = {}
	for i = 1, 4 do
		asap[i] = batang(w, T, T, 30, 24, 0, aura:Lerp(HIJAU, 0.4), 1, 16)
	end
	local tik = bertahap(14, function(k)
		for i, d in aksara do
			for _, o in d do
				o.BackgroundColor3 = i <= k and HIJAU or rgb(70, 40, 84)
			end
		end
	end)
	return function(u, t, dt)
		cincin.Rotation = t * (u >= 1 and 14 or 48)
		tik(u)
		for i, g in garisan do
			local tuju = clamp(u * n - (i - 1), 0, 1)
			if abs(g.n - tuju) > 0.004 then
				g.n = dekat(math.max(g.n, 0), tuju, 11, dt)
				g.atur(g.n)
			end
			g.g.BackgroundTransparency = u >= 1 and 0.1 + 0.25 * sin(t * 3 + i) or 0.35
		end
		dalam.Transparency = u >= 1 and 0.2 or 0.6
		for i, s in asap do
			local v = (t * 0.3 + i / 4) % 1
			s.Position = UDim2.fromOffset(T + sin(i * 2.4 + t * 0.7) * 34, T + 46 - 92 * v)
			s.Size = UDim2.fromOffset(20 + 26 * v, 16 + 20 * v)
			s.BackgroundTransparency = 1 - 0.13 * sin(v * pi) * (0.4 + 0.6 * u)
		end
	end
end
local function sesajen(induk)
	local w = wadah(induk)
	local n, titik, garisan, nyala = 5, {}, {}, {}
	lingkaran(w, 50, 1.5, rgb(120, 66, 150), 0.4)
	for i = 0, n - 1 do
		local a = i / n * 2 * pi - pi / 2
		titik[i] = { T + cos(a) * 52, T + 4 + sin(a) * 50 }
	end
	for i = 1, n do
		local p, q = titik[i - 1], titik[i % n]
		garis(w, p[1], p[2], q[1], q[2], 1.5, rgb(58, 36, 70))
		local _, atur = garis(w, p[1], p[2], q[1], q[2], 2.5, HIJAU, 2)
		garisan[i] = { atur = atur, n = -1 }
	end
	for i = 0, n - 1 do
		local x, y = titik[i][1], titik[i][2]
		batang(w, x, y + 9, 20, 6, 0, rgb(96, 66, 40), 0, 3, 3) -- tampah kecil
		local b = kotak({ BackgroundColor3 = rgb(214, 198, 222), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(x, y + 8), Size = UDim2.fromOffset(9, 16), ZIndex = 3, Parent = w }, { A.sudut(2) })
		gradasi(b, 90, PUTIH, rgb(120, 100, 130))
		local atas = kotak({ BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y - 7), Size = UDim2.fromOffset(1, 1), ZIndex = 4, Parent = w })
		nyala[i + 1] = api(atas, 0, 0, rgb(120, 220, 96), rgb(232, 255, 200))
	end
	return function(u, t, dt)
		for i = 1, n do
			local v = clamp(u * n - (i - 1), 0, 1)
			local o, acak = nyala[i](v * (u >= 1 and 1.25 or 1), t, dt, 11, 18)
			o.Rotation = 6 * sin(t * 6 + acak)
			local g = garisan[i]
			if abs(g.n - v) > 0.004 then
				g.n = dekat(math.max(g.n, 0), v, 9, dt)
				g.atur(g.n)
			end
		end
	end
end

------------------------------------------------------------------ TUYUL
local EMAS, LUMUT = rgb(255, 200, 72), rgb(206, 224, 150)
local function jejakKaki(induk) -- langkah kecil mengelilingi kartu, satu per satu
	local w = wadah(induk)
	local n, daftar = 12, {}
	for i = 1, n do
		local a = (i - 1) / n * 2 * pi - pi / 2
		local r = R + (i % 2 == 0 and 7 or -5)
		local poros = kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T + cos(a) * r, T + sin(a) * r), Size = UDim2.fromOffset(20, 24), Rotation = math.deg(a) + 180, Parent = w })
		local skala = buat("UIScale", { Parent = poros })
		local isi = { batang(poros, 10, 16, 8, 13, 0, C.arang, 0, 6), batang(poros, 10, 11, 11, 9, 0, C.arang, 0, 6) }
		for k = 1, 4 do
			table.insert(isi, batang(poros, 10 + (k - 2.5) * 3.6, 4.5 + abs(k - 2.5) * 0.9, 3.4, 4, 0, C.arang, 0, 3))
		end
		daftar[i] = { isi = isi, skala = skala }
	end
	local terang = -1
	local tik = bertahap(n, function(k, lama)
		terang = k
		for i, d in daftar do
			for _, o in d.isi do
				o.BackgroundColor3 = i <= k and LUMUT or C.arang
			end
		end
		if lama >= 0 and k > lama and daftar[k] then
			daftar[k].skala.Scale = 1.7
			tween(daftar[k].skala, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end)
	return function(u, t)
		tik(u)
		for i, d in daftar do -- setelah siap: cahaya emas berlari dari jejak ke jejak
			if u >= 1 then
				local v = (t * 0.7 - i / n) % 1
				for _, o in d.isi do
					o.BackgroundColor3 = LUMUT:Lerp(EMAS, v < 0.3 and 1 - v / 0.3 or 0)
				end
			end
		end
	end
end
local function koinMerah(induk)
	local w = wadah(induk)
	local n, koin = 12, {}
	for i = 1, n do
		local a = i / n * 2 * pi - pi / 2
		local o = batang(w, T + cos(a) * R, T + sin(a) * R, 18, 18, 0, rgb(66, 48, 26), 0, 9)
		buat("UIStroke", { Color = rgb(110, 74, 24), Thickness = 1.5, Parent = o })
		batang(o, 9, 9, 5, 5, 0, C.malam, 0.2)
		koin[i] = { o = o, a = a, n = 0 }
	end
	local ekor = {}
	for i = 1, 11 do
		ekor[i] = batang(w, T, T, 21, 1.5 + i * 0.55, 0, rgb(255, 46, 40), 1, 4, 3)
	end
	return function(u, t, dt)
		for i, k in koin do
			local v = clamp(u * n - (i - 1), 0, 1)
			k.n = dekat(k.n, v, 9, dt)
			k.o.BackgroundColor3 = rgb(66, 48, 26):Lerp(EMAS, k.n)
			local putar = u >= 1 and abs(cos(t * 2.6 + i * 0.5)) or v > 0 and v < 1 and abs(cos(t * 6)) or 1 -- koin berputar di tempat
			k.o.Size = UDim2.fromOffset(4 + 14 * putar, 18)
		end
		for i, e in ekor do
			local a = t * 2.8 - (#ekor - i) * 0.16
			e.Position = UDim2.fromOffset(T + cos(a) * (R + 13), T + sin(a) * (R + 13))
			e.Rotation = math.deg(a) + 90
			e.BackgroundTransparency = u >= 1 and 0.85 - 0.8 * i / #ekor or 1
		end
	end
end

------------------------------------------------------------------ AKANG
local TOSKA, BAMBU, BAMBU_T = rgb(96, 226, 190), rgb(214, 196, 120), rgb(110, 92, 44)
local function angklung(induk) -- tabung bambu berjajar mengelilingi kartu: berisi satu per satu, lalu bergoyang saat siap
	local w = wadah(induk)
	local n, tabung = 11, {}
	for i = 1, n do
		local a = math.rad(-90 + (i - (n + 1) / 2) * 27)
		local tinggi = 22 + 6 * ((i % 3) - 1)
		local poros = kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T + cos(a) * R, T + sin(a) * R), Size = UDim2.fromOffset(12, 40), Rotation = math.deg(a) + 90, Parent = w })
		local luar = batang(poros, 6, 20, 9, tinggi, 0, C.arang, 0, 4)
		local isi = kotak({ BackgroundColor3 = PUTIH, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromScale(1, 0), Parent = luar }, { A.sudut(4) })
		gradasi(isi, 0, BAMBU, BAMBU_T)
		local ruas = batang(poros, 6, 20, 11, 3, 0, rgb(70, 58, 30), 0, 1, 2)
		tabung[i] = { poros = poros, isi = isi, ruas = ruas, a = math.deg(a) + 90, n = 0, bunyi = 0 }
	end
	return function(u, t, dt)
		for i, k in tabung do
			local v = clamp(u * n - (i - 1), 0, 1)
			if abs(k.n - v) > 0.003 then
				if v >= 1 and k.n < 0.98 then
					k.bunyi = 1
				end
				k.n = dekat(k.n, v, 12, dt)
				if v >= 1 and k.n > 0.98 then
					k.n = 1
				end
				k.isi.Size = UDim2.fromScale(1, k.n)
			end
			k.bunyi = math.max(k.bunyi - dt * 2.4, 0)
			local irama = u >= 1 and math.max(0, sin(t * 3.2 - i * 0.55)) ^ 6 or 0 -- bergantian seperti dimainkan
			local goyang = math.max(k.bunyi, irama)
			k.poros.Rotation = k.a + 9 * goyang * sin(t * 46)
			k.ruas.BackgroundColor3 = rgb(70, 58, 30):Lerp(TOSKA, goyang)
		end
	end
end
local function macan(induk, aura) -- wajah macan putih terisi cahaya dari bawah; matanya menyala saat siap
	local w = wadah(induk)
	local besar = 132
	local id = Gambar.id("Maung")
	local function wajah(p, warna, tembus, z)
		return buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T, T), Size = UDim2.fromOffset(besar, besar), Image = id, ImageColor3 = warna, ImageTransparency = tembus, ZIndex = z, Parent = p })
	end
	wajah(w, rgb(58, 74, 72), 0.1, 1)
	local jendela = kotak({ BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromOffset(0, T + besar / 2), Size = UDim2.new(1, 0, 0, 0), ZIndex = 2, Parent = w })
	local terang = wajah(jendela, PUTIH:Lerp(aura, 0.35), 0, 2)
	terang.AnchorPoint, terang.Position = Vector2.new(0.5, 1), UDim2.new(0, T, 1, 0)
	local garisIsi = kotak({ BackgroundColor3 = aura, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.8, 0, 0, 2), ZIndex = 3, Parent = jendela })
	gradasi(garisIsi, 0, aura, aura).Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
	local gema = wajah(w, aura, 1, 1)
	local x = 0
	return function(u, t, dt)
		x = dekat(x, u, 7, dt)
		jendela.Size = UDim2.new(1, 0, 0, besar * x)
		garisIsi.Visible = x > 0.02 and x < 0.985
		if u >= 1 then
			local v = (t * 0.7) % 1 -- gema wajah membesar lalu hilang, seperti auman
			gema.Size = UDim2.fromOffset(besar * (1 + 0.34 * v), besar * (1 + 0.34 * v))
			gema.ImageTransparency = 0.45 + 0.55 * v
			terang.ImageColor3 = PUTIH:Lerp(aura, 0.25 + 0.2 * sin(t * 4))
		else
			gema.ImageTransparency = 1
			terang.ImageColor3 = PUTIH:Lerp(aura, 0.45)
		end
	end
end

------------------------------------------------------------------ ZEUS
local BIRU, KUNING = rgb(104, 178, 255), rgb(255, 226, 130)
local function lingkarPetir(induk, aura) -- cincin petir berliku: menyala ruas demi ruas, lalu melompat-lompat liar
	local w = wadah(induk)
	local n, ruas = 26, {}
	for i = 1, n do
		local function titik(k)
			local a = k / n * 2 * pi - pi / 2
			local r = R + (k % 2 == 0 and 6 or -5)
			return T + cos(a) * r, T + sin(a) * r
		end
		local x1, y1 = titik(i - 1)
		local x2, y2 = titik(i)
		local g = garis(w, x1, y1, x2, y2, 4, C.arang, 1)
		local inti = garis(w, x1, y1, x2, y2, 1.6, PUTIH, 2)
		inti.BackgroundTransparency = 1
		ruas[i] = { g = g, inti = inti, x = (x1 + x2) / 2, y = (y1 + y2) / 2 }
	end
	local tik = bertahap(n, function(k)
		for i, r in ruas do
			r.g.BackgroundColor3 = i <= k and aura or C.arang
			r.inti.BackgroundTransparency = i <= k and 0.15 or 1
		end
	end)
	local jeda, kepala = 0, 0
	return function(u, t, dt)
		tik(u)
		jeda -= dt
		if jeda <= 0 then
			jeda = 0.05
			kepala = (kepala + 1) % n
			for i, r in ruas do
				if u >= 1 then
					local v = (kepala - i) % n
					local panas = v < 5 and 1 - v / 5 or math.random() < 0.07 and 0.8 or 0
					r.g.BackgroundColor3 = aura:Lerp(KUNING, panas)
					local s = 2.2 * panas
					r.g.Position = UDim2.fromOffset(r.x + (math.random() - 0.5) * s * 2, r.y + (math.random() - 0.5) * s * 2)
				elseif i == floor(u * n) + 1 then
					r.g.BackgroundColor3 = math.random() < 0.5 and aura or C.arang -- ruas yang sedang mengisi berkedip
				end
			end
		end
	end
end
local function badai(induk, aura) -- awan berkumpul, lalu petir turun satu per satu
	local w = wadah(induk)
	local n, petir = 5, {}
	for i = 1, n do
		local v = i - (n + 1) / 2
		local x, y = T + v * 25, T + 2 - abs(v) * 5
		local pj = 64 - abs(v) * 8
		local ruas = {}
		local t = { { 5, 0 }, { -7, 0.42 }, { 6, 0.42 }, { -5, 1 } }
		for k = 1, 3 do
			local a, b = t[k], t[k + 1]
			ruas[k] = garis(w, x + a[1], y + a[2] * pj, x + b[1], y + b[2] * pj, 4.5, C.arang, 1)
		end
		petir[i] = { ruas = ruas, n = -1, urut = ({ 3, 2, 4, 1, 5 })[i], kilat = 0 }
	end
	local awan = {}
	for i, k in { { -46, -40, 44 }, { -22, -54, 56 }, { 8, -58, 62 }, { 36, -48, 52 }, { 56, -34, 38 }, { 0, -36, 104 } } do
		local o = batang(w, T + k[1], T + k[2], k[3], k[3] * 0.72, 0, rgb(96, 108, 146), 0.05, 40, 2)
		gradasi(o, 90, rgb(236, 240, 255), rgb(92, 100, 136))
		awan[i] = { o = o, x = k[1], y = k[2] }
	end
	return function(u, t, dt)
		for i, k in awan do
			local jauh = 1 + 0.55 * (1 - clamp(u * 1.6, 0, 1)) -- awan merapat selama meter terisi
			k.o.Position = UDim2.fromOffset(T + k.x * jauh + 2 * sin(t * 0.9 + i), T + k.y + 1.5 * sin(t * 1.2 + i * 2))
			k.o.BackgroundColor3 = rgb(96, 108, 146):Lerp(rgb(214, 226, 255), u >= 1 and math.max(0, sin(t * 5 + i * 1.7)) ^ 8 or 0.25 * u)
		end
		for _, p in petir do
			local v = clamp(u * n - (p.urut - 1), 0, 1)
			if u >= 1 and math.random() < dt * 1.6 then
				p.kilat = 1
			end
			p.kilat = math.max(p.kilat - dt * 3.4, 0)
			local warna = v >= 1 and aura:Lerp(KUNING, 0.35 + 0.65 * p.kilat) or C.arang:Lerp(aura, v * 0.7)
			if p.warna ~= warna then
				p.warna = warna
				for _, r in p.ruas do
					r.BackgroundColor3 = warna
				end
			end
		end
	end
end

------------------------------------------------------------------ SKIN KUNTI MERAH
local function mawar(induk, aura) -- kelopak mekar satu per satu mengelilingi kartu, lalu gugur pelan saat siap
	local w = wadah(induk)
	local kelopak = {}
	for lapis = 1, 2 do
		local n = lapis == 1 and 12 or 9
		for i = 1, n do
			local a = (i - 1 + (lapis - 1) * 0.5) / n * 2 * pi - pi / 2
			local o = batang(w, 0, 0, 20, 30, 0, PUTIH, 1, 12, lapis)
			gradasi(o, 90, lapis == 1 and rgb(255, 92, 100) or rgb(232, 40, 58), rgb(92, 6, 20))
			table.insert(kelopak, { o = o, a = a, r = lapis == 1 and R + 4 or R - 11, n = 0, lapis = lapis, urut = lapis == 1 and i or 12 + i })
		end
	end
	local jumlah = #kelopak
	local gugur = {}
	for i = 1, 5 do
		gugur[i] = { o = batang(w, T, T, 9, 13, 0, rgb(226, 26, 46), 1, 6, 4), f = i / 5, x = (i - 3) * 24 }
	end
	return function(u, t, dt)
		for i, k in kelopak do
			local v = clamp(u * jumlah - (k.urut - 1), 0, 1)
			k.n = dekat(k.n, v, 10, dt)
			local napas = u >= 1 and 0.06 * sin(t * 2.4 + k.a * 2) or 0
			local r = k.r * (0.72 + 0.28 * k.n + napas)
			local a = k.a + (u >= 1 and t * (k.lapis == 1 and 0.16 or -0.22) or 0)
			k.o.Position = UDim2.fromOffset(T + cos(a) * r, T + sin(a) * r)
			k.o.Size = UDim2.fromOffset((k.lapis == 1 and 21 or 17) * k.n, (k.lapis == 1 and 30 or 24) * k.n)
			k.o.Rotation = math.deg(a) + 90 + 10 * (1 - k.n)
			k.o.BackgroundTransparency = 1 - 0.95 * k.n
			k.o.Visible = k.n > 0.02
		end
		for _, g in gugur do
			local v = (t * 0.22 + g.f) % 1
			g.o.Visible = u >= 1
			g.o.Position = UDim2.fromOffset(T + g.x + 10 * sin(t * 1.7 + g.f * 9), T - 50 + 118 * v)
			g.o.Rotation = 120 * sin(t * 1.2 + g.f * 7)
			g.o.BackgroundTransparency = 0.1 + 0.9 * abs(v * 2 - 1) ^ 3
		end
	end
end
local function gerhana(induk, aura) -- bulan darah: korona merah memanjang selama meter terisi
	local w = wadah(induk)
	local n, sinar = 30, {}
	for i = 1, n do
		local a = i / n * 2 * pi - pi / 2
		local o = batang(w, T, T, 3, 10, math.deg(a) + 90, PUTIH, 0, 2)
		gradasi(o, 90, rgb(255, 190, 120), aura)
		sinar[i] = { o = o, a = a, n = 0 }
	end
	local halo = batang(w, T, T, 112, 112, 0, aura, 0.9, 60)
	local cakram = batang(w, T, T, 96, 96, 0, rgb(34, 6, 12), 0, 48, 2)
	local g = gradasi(cakram, 45, rgb(190, 24, 34), rgb(36, 4, 12))
	for _, k in { { -16, -16, 18 }, { 14, 8, 14 }, { -4, 22, 10 }, { 22, -18, 8 } } do
		batang(cakram, 48 + k[1], 48 + k[2], k[3], k[3], 0, rgb(20, 2, 8), 0.7, 12, 3)
	end
	local tepi = lingkaran(w, 48, 2.5, aura, 0.2)
	return function(u, t, dt)
		for i, s in sinar do
			local v = clamp(u * n - (i - 1), 0, 1)
			s.n = dekat(s.n, v, 9, dt)
			local pj = 5 + 14 * s.n * (0.72 + 0.28 * sin(t * 3.4 + i * 1.9)) + (u >= 1 and 5 * math.max(0, sin(t * 2.2 - i * 0.42)) or 0)
			s.o.Size = UDim2.fromOffset(3, pj)
			s.o.Position = UDim2.fromOffset(T + cos(s.a) * (52 + pj / 2), T + sin(s.a) * (52 + pj / 2))
			s.o.BackgroundTransparency = 0.8 - 0.8 * s.n
		end
		g.Rotation = 45 + 20 * sin(t * 0.5)
		cakram.BackgroundColor3 = rgb(120, 96, 100):Lerp(PUTIH, u)
		halo.BackgroundTransparency = u >= 1 and 0.62 + 0.12 * sin(t * 3) or 0.95
		tepi.Transparency = u >= 1 and 0.05 + 0.2 * abs(sin(t * 3)) or 0.55
	end
end

------------------------------------------------------------------
-- AKANG RUNGKAD (skin): tiga gulungan slot berhenti satu per satu selama jeda; lengkap = 7 7 7 berkedip
local function mesinSlot(simbol, warna)
	return function(induk)
		local w = wadah(induk)
		local lampu, kotakS = {}, {}
		for i = 1, 14 do -- lampu berjalan di sekeliling
			local a = i / 14 * 2 * pi - pi / 2
			lampu[i] = batang(w, T + cos(a) * (R + 2), T + sin(a) * (R + 2), 9, 9, 0, rgb(80, 54, 24), 0, 5)
		end
		for i = 1, 3 do
			local k = buat("TextLabel", { BackgroundColor3 = rgb(250, 240, 214), BorderSizePixel = 0, Text = "", TextColor3 = warna, TextScaled = true, Font = Enum.Font.Bangers, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T + (i - 2) * 25, T - R + 6), Size = UDim2.fromOffset(23, 27), ZIndex = 6, Parent = w }, { buat("UICorner", { CornerRadius = UDim.new(0, 4) }), buat("UIStroke", { Color = rgb(255, 200, 74), Thickness = 1.5 }) })
			kotakS[i] = { k = k, lama = "" }
		end
		local ACAK = { "🍒", "🍋", "🔔", "💎" }
		return function(u, t)
			local nyala = floor(t * (u >= 1 and 9 or 4))
			for i, l in lampu do
				l.BackgroundColor3 = (i <= u * #lampu + 0.01) and ((i + nyala) % 2 == 0 and rgb(255, 236, 170) or rgb(255, 176, 50)) or rgb(80, 54, 24)
			end
			for i, o in kotakS do
				local s = u * 3 >= i - 0.001 and simbol or ACAK[(floor(t * 7) + i * 2) % #ACAK + 1]
				if s ~= o.lama then
					o.lama, o.k.Text = s, s
				end
				o.k.BackgroundColor3 = u >= 1 and nyala % 4 < 2 and rgb(255, 214, 110) or rgb(250, 240, 214)
			end
		end
	end
end
-- MAS RASDI: jam dinding. Tiap angka menyala selama terisi, jarumnya ikut berputar
local function jamDinding(kuat)
	return function(induk, aura)
		local w = wadah(induk)
		local n, tanda = 12, {}
		for i = 1, n do
			local a = i / n * 2 * pi - pi / 2
			local besar = i % 3 == 0
			tanda[i] = { o = batang(w, T + cos(a) * (R + 1), T + sin(a) * (R + 1), besar and 6 or 4, besar and 17 or 11, math.deg(a) + 90, PUTIH, 0.7, 2), n = 0 }
		end
		local jarum = batang(w, T, T, 3, R - 6, 0, aura, 0.1, 2, 3)
		local lingkar = lingkaran(w, R - 12, 2, aura, 0.5)
		return function(u, t, dt)
			for i, s in tanda do
				s.n = dekat(s.n, clamp(u * n - (i - 1), 0, 1), 10, dt)
				s.o.BackgroundColor3 = rgb(96, 90, 94):Lerp(u >= 1 and kuat and aura:Lerp(PUTIH, 0.3 + 0.3 * sin(t * 6 - i)) or aura:Lerp(PUTIH, 0.55), s.n)
				s.o.BackgroundTransparency = 0.65 - 0.65 * s.n
			end
			local a = u * 2 * pi + (u >= 1 and t * (kuat and 5 or 1.2) or 0) - pi / 2
			jarum.Position, jarum.Rotation = UDim2.fromOffset(T + cos(a) * (R - 6) / 2, T + sin(a) * (R - 6) / 2), math.deg(a) + 90
			lingkar.Transparency = u >= 1 and 0.15 + 0.2 * abs(sin(t * 3)) or 0.65
		end
	end
end
local function jejakSandal(induk, aura) -- sandal jepit berjejer mengelilingi kartu, lalu berjalan sendiri saat siap
	local w = wadah(induk)
	local n, daftar = 10, {}
	for i = 1, n do
		local a = (i - 0.5) / n * 2 * pi - pi / 2
		local r = R + (i % 2 == 0 and 5 or -5)
		local poros = kotak({ BackgroundTransparency = 1, AnchorPoint = TENGAH, Position = UDim2.fromOffset(T + cos(a) * r, T + sin(a) * r), Size = UDim2.fromOffset(20, 28), Rotation = math.deg(a) + 180, Parent = w })
		local tapak = batang(poros, 10, 14, 15, 26, 0, C.arang, 0, 8)
		for k = -1, 1, 2 do
			batang(poros, 10 + k * 2.6, 9, 2.4, 10, k * -26, rgb(20, 20, 24), 0.1, 1, 3)
		end
		daftar[i] = { p = poros, t = tapak, a = a, r = r }
	end
	local tik = bertahap(n, function(k)
		for i, d in daftar do
			d.t.BackgroundColor3 = i <= k and aura:Lerp(PUTIH, 0.15) or C.arang
		end
	end)
	return function(u, t)
		tik(u)
		for i, d in daftar do
			local x = u >= 1 and math.max(0, sin(t * 7 + i * pi)) * 5 or 0
			d.p.Position = UDim2.fromOffset(T + cos(d.a) * (d.r + x), T + sin(d.a) * (d.r + x))
		end
	end
end
local function jeruji(n, panjang, tebal, terang, redup) -- batang mengelilingi kartu yang menyala satu per satu, lalu bergoyang saat siap: lidi sapu atau taring
	return function(induk, aura)
		local w = wadah(induk)
		local daftar = {}
		for i = 1, n do
			local a = (i - 0.5) / n * 2 * pi - pi / 2
			local p = panjang * (0.8 + 0.35 * abs(sin(i * 2.3)))
			daftar[i] = { o = batang(w, T, T, p, tebal, 0, C.arang, 0, 2, 3), a = a, p = p, warna = (i % 2 == 0 and terang or redup) or aura }
		end
		local nyala = 0
		local tik = bertahap(n, function(k)
			nyala = k
			for i, d in daftar do
				d.o.BackgroundColor3 = i <= k and d.warna or C.arang
			end
		end)
		return function(u, t)
			tik(u)
			for i, d in daftar do
				local r = R - 7 + d.p / 2
				local g = u >= 1 and sin(t * 6 + i * 0.9) or 0
				local a = d.a + g * 0.03
				d.o.Position = UDim2.fromOffset(T + cos(a) * r, T + sin(a) * r)
				d.o.Rotation = math.deg(a) + g * 6
				if u >= 1 then
					d.o.BackgroundColor3 = d.warna:Lerp(aura, 0.5 + 0.5 * sin(t * 4 - i * 0.5))
				end
			end
		end
	end
end
local PILIHAN = {
	Emak = { Jurus = jejakSandal, Ultimate = jeruji(44, 19, 2.6, rgb(226, 190, 116), rgb(190, 148, 78)) },
	Buto = { Jurus = jeruji(18, 21, 9, rgb(150, 126, 96), rgb(176, 150, 112)), Ultimate = jeruji(24, 22, 6.5, rgb(238, 226, 196), rgb(126, 184, 84)) },
	Rasdi = { Jurus = jamDinding(false), Ultimate = jamDinding(true) },
	JawaraSlot = { Jurus = mesinSlot("7", rgb(214, 24, 36)), Ultimate = mesinSlot("💀", rgb(255, 255, 255)) },
	Pocong = { Jurus = tali, Ultimate = lilin(rgb(255, 236, 160), rgb(255, 122, 30), rgb(222, 212, 188)) },
	Kuntilanak = { Jurus = rambut, Ultimate = bulan },
	Genderuwo = { Jurus = cakaran, Ultimate = bara },
	TungTung = { Jurus = retakan, Ultimate = ketukan },
	Ustadz = { Jurus = segel, Ultimate = sinar },
	Dukun = { Jurus = ritual, Ultimate = sesajen },
	Tuyul = { Jurus = jejakKaki, Ultimate = koinMerah },
	Jawara = { Jurus = angklung, Ultimate = macan },
	Zeus = { Jurus = lingkarPetir, Ultimate = badai },
	KuntilanakMerah = { Jurus = mawar, Ultimate = gerhana },
}
Config.turun(PILIHAN)
function Cincin.pilih(karakter, id)
	return PILIHAN[karakter] and PILIHAN[karakter][id] or butir(karakter)
end

return Cincin
