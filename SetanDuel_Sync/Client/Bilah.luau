--!nonstrict
--[[
	BILAH — bar darah bergaya besi tempa: medali wajah berhias kepala naga, dua bola ronde, papan nama gelap, darah merah dengan sisa jingga, permata merah di ujung.
	Semuanya digambar lewat kode (tanpa aset). Hiasannya diam, jadi hanya digambar ulang saat isinya berubah.
	Ukurannya dalam satuan rancangan 1280 x 720. Bar kanan adalah cerminan bar kiri: X(x) membalik letaknya.
]]
local A = require(script.Parent.Alat)
local Panel = require(script.Parent.Panel)
local C, buat, kotak, teks = A.C, A.buat, A.kotak, A.teks
local V2, PX, rgb = Vector2.new, UDim2.fromOffset, Color3.fromRGB
local CS, CK = ColorSequence.new, ColorSequenceKeypoint.new
local TENGAH = V2(0.5, 0.5)
local LEBAR = 426
local Bilah = { luar = 582 } -- luar = jarak dari tengah layar sampai ujung hiasan paling luar

local BESI = CS({ CK(0, rgb(150, 146, 138)), CK(0.1, rgb(92, 90, 86)), CK(0.45, rgb(56, 55, 54)), CK(0.8, rgb(34, 33, 34)), CK(1, rgb(72, 69, 64)) })
local BESI_TERANG = CS({ CK(0, rgb(196, 190, 176)), CK(0.35, rgb(112, 108, 102)), CK(0.7, rgb(48, 47, 47)), CK(1, rgb(104, 99, 90)) })
local CEKUNG = CS({ CK(0, rgb(6, 6, 7)), CK(0.35, rgb(20, 20, 21)), CK(1, rgb(38, 37, 37)) })
local DARAH = CS({ CK(0, rgb(255, 128, 104)), CK(0.16, rgb(240, 48, 40)), CK(0.55, rgb(196, 20, 24)), CK(1, rgb(104, 6, 14)) })
local JINGGA = CS({ CK(0, rgb(255, 214, 130)), CK(0.3, rgb(246, 156, 46)), CK(1, rgb(158, 74, 14)) })

function Bilah.buat(atas, kiri, geser, y, hemat)
	local M = kiri and 1 or -1
	local ax = kiri and 0 or 1 -- sisi medali: darahnya habis dari sisi jam menuju medali
	local induk = kotak({ Name = kiri and "Kiri" or "Kanan", BackgroundTransparency = 1, AnchorPoint = V2(1 - ax, 0), Position = UDim2.new(0.5, geser, 0, y), Size = PX(LEBAR, 74), Parent = atas })
	local function X(x)
		return kiri and x or LEBAR - x
	end
	-- lempeng: kotak di titik tengah (x, y), berputar r derajat
	local function lempeng(x, yy, l, t, warna, z, r, o)
		local f = kotak({ BackgroundColor3 = typeof(warna) == "Color3" and warna or Color3.new(1, 1, 1), AnchorPoint = TENGAH, Position = PX(X(x), yy), Size = PX(l, t), Rotation = (r or 0) * M, ZIndex = z, Parent = o and o.induk or induk })
		if typeof(warna) ~= "Color3" then
			buat("UIGradient", { Rotation = o and o.arah or 90, Color = warna, Parent = f })
		end
		if o and o.bulat then
			buat("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
		elseif o and o.sudut then
			buat("UICorner", { CornerRadius = UDim.new(0, o.sudut), Parent = f })
		end
		if o and o.tepi then
			buat("UIStroke", { Color = o.tepi, Thickness = o.tebal or 1.5, Transparency = o.tembus or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
		end
		return f
	end
	local HITAM = rgb(8, 8, 9)

	-- bayangan lembut di belakang, supaya terbaca di arena terang
	local bayang = Panel.kuas(induk, "jendela", nil, { z = 0, tembus = 0.5 })
	bayang.Position, bayang.Size = UDim2.new(0.5, -24 * M, 0, 36), PX(LEBAR + 190, 150)

	-------------------------------------------------------------- rangka bar darah (di HP lebih tebal, karena seluruh HUD mengecil)
	local TB = hemat and 21 or 16
	local yb = 42 + TB / 2
	lempeng(390, yb, 13, TB + 13, BESI, 1, 34, { tepi = HITAM, sudut = 2 }) -- ujung miring
	lempeng(203, yb, 362, TB + 10, BESI, 1, 0, { tepi = HITAM })
	lempeng(385, yb, 14, TB + 13, BESI, 1, 34)
	lempeng(208, 38.5, 372, 1.5, rgb(206, 200, 186), 2) -- kilap tepi atas
	local latar = kotak({ BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = V2(ax, 0), Position = PX(X(36), 42), Size = PX(344, TB), ZIndex = 2, Parent = induk }, { buat("UIGradient", { Rotation = 90, Color = CEKUNG }), buat("UIStroke", { Color = HITAM, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	local dalam = kotak({ BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), Parent = latar })
	local function isi(warna, z)
		local f = kotak({ BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = V2(ax, 0), Position = UDim2.fromScale(ax, 0), Size = UDim2.fromScale(1, 1), ZIndex = z, Parent = dalam })
		if warna then
			buat("UIGradient", { Rotation = 90, Color = warna, Parent = f })
		end
		return f
	end
	local bekas, nyawa = isi(JINGGA, 2), isi(DARAH, 3)
	kotak({ BackgroundColor3 = rgb(255, 222, 190), AnchorPoint = V2(1 - ax, 0), Position = UDim2.fromScale(1 - ax, 0), Size = UDim2.new(0, 2, 1, 0), ZIndex = 2, Parent = nyawa }) -- ujungnya menyala
	local putih = isi(nil, 5)
	putih.BackgroundTransparency = 1
	for k = 1, 3 do -- takik halus tiap seperempat nyawa
		kotak({ BackgroundColor3 = HITAM, BackgroundTransparency = 0.45, AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale(k / 4, 1), Size = PX(2, 6), ZIndex = 6, Parent = dalam })
	end
	-- postur: garis tipis di bawahnya
	local pLatar = kotak({ BackgroundColor3 = rgb(16, 16, 17), AnchorPoint = V2(ax, 0), Position = PX(X(36), 50 + TB), Size = PX(334, 4), ZIndex = 1, Parent = induk }, { buat("UIStroke", { Color = HITAM, Thickness = 1, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	local postur = kotak({ BackgroundColor3 = C.emas, AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0, 1), Parent = pLatar })

	-------------------------------------------------------------- papan nama
	lempeng(409, 16, 14, 36, BESI, 2, 34, { tepi = HITAM, sudut = 2 })
	lempeng(207, 16, 384, 32, BESI, 2, 0, { tepi = HITAM })
	lempeng(404.5, 16, 15, 36, BESI, 2, 34)
	lempeng(209, 1.5, 400, 1.5, rgb(214, 208, 194), 3)
	lempeng(190, 16, 326, 22, CEKUNG, 3, 0, { tepi = HITAM })
	lempeng(190, 27.5, 326, 1, rgb(120, 116, 108), 3)
	-- permata merah bersilang di ujungnya
	lempeng(383, 16, 34, 18, HITAM, 3, 0, { sudut = 3 })
	lempeng(383, 16, 30, 14, CS({ CK(0, rgb(255, 122, 84)), CK(0.4, rgb(204, 38, 26)), CK(1, rgb(96, 12, 10)) }), 4, 0, { sudut = 2, tepi = rgb(236, 150, 82), tebal = 1, tembus = 0.45 })
	lempeng(383, 16, 14, 2.4, rgb(255, 224, 186), 5, 42)
	lempeng(383, 16, 14, 2.4, rgb(255, 224, 186), 5, -42)
	for _, x in { 22, 360 } do -- paku keling
		lempeng(x, 16, 6, 6, BESI_TERANG, 4, 0, { bulat = true, tepi = HITAM, tebal = 1 })
	end

	-------------------------------------------------------------- medali wajah
	local mx, my = -22, 36
	lempeng(16, 34, 40, 46, BESI, 3, 0, { tepi = HITAM, sudut = 6 }) -- sambungan medali ke papan
	lempeng(mx, my, 98, 98, BESI, 4, 0, { bulat = true, tepi = HITAM, tebal = 2 })
	lempeng(mx, my, 91, 91, BESI_TERANG, 4, 0, { bulat = true, arah = kiri and 60 or 120 })
	lempeng(mx, my, 84, 84, HITAM, 5, 0, { bulat = true })
	local muka = lempeng(mx, my, 80, 80, CS({ CK(0, rgb(96, 22, 24)), CK(0.55, rgb(48, 10, 13)), CK(1, rgb(14, 5, 7)) }), 6, 0, { bulat = true })
	for i = 0, 5 do -- keling kecil di lingkarannya
		local a = math.rad(30 + i * 60)
		lempeng(mx + math.cos(a) * 45.4, my + math.sin(a) * 45.4, 5, 5, BESI_TERANG, 7, 0, { bulat = true, tepi = HITAM, tebal = 1 })
	end
	lempeng(mx, my, 80, 80, HITAM, 8, 0, { bulat = true, tepi = rgb(196, 190, 176), tebal = 1.2, tembus = 0.55 }).BackgroundTransparency = 1

	-- hiasan naga: lengkung besi yang meruncing (garis luar gelap, badan besi, kilap). lancip = bagian yang tebal lalu menipis ke ujung
	-- Path2D tidak ikut UIScale. Titiknya ditulis sebagai pecahan ukuran bar, dan tebalnya disesuaikan tiap ukuran bar berubah
	local garis = {}
	local function SKALA(x, y)
		return UDim2.fromScale(x / LEBAR, y / 74)
	end
	local function garisLengkung(titik, tebal, warna, z, geser)
		local p = Instance.new("Path2D")
		p.Color3, p.Thickness, p.ZIndex = warna, tebal, z
		p.Parent = induk
		table.insert(garis, { p = p, t = tebal })
		local daftar = {}
		for i, t in titik do
			local a, b = titik[i - 1] or t, titik[i + 1] or t
			local gx, gy = (b[1] - a[1]) / 6 * M, (b[2] - a[2]) / 6
			daftar[i] = Path2DControlPoint.new(SKALA(X(t[1] + geser), t[2] + geser), SKALA(-gx, -gy), SKALA(gx, gy))
		end
		p:SetControlPoints(daftar)
	end
	local LANCIP = hemat and { { 1, 0.55 }, { 0.6, 1 } } or { { 1, 0.34 }, { 0.8, 0.62 }, { 0.55, 1 } } -- { seberapa panjang, seberapa tebal }
	local function lengkung(titik, tebal, z, rata)
		-- dihaluskan jadi 9 titik, supaya bisa dipotong menurut panjangnya
		local rapat, n = {}, #titik
		for k = 0, 8 do
			local x = k / 8 * (n - 1) + 1
			local q = math.min(math.floor(x), n - 1)
			local u = x - q
			local a, b, c, d = titik[q - 1] or titik[q], titik[q], titik[q + 1], titik[q + 2] or titik[q + 1]
			local r = {}
			for h = 1, 2 do
				r[h] = 0.5 * (2 * b[h] + (c[h] - a[h]) * u + (2 * a[h] - 5 * b[h] + 4 * c[h] - d[h]) * u * u + (3 * b[h] - a[h] - 3 * c[h] + d[h]) * u * u * u)
			end
			rapat[k + 1] = r
		end
		local daftar = rata and { { 1, 1 } } or LANCIP
		for _, lapis in { { 2.4, HITAM, 0 }, { 0, rgb(96, 93, 87), 0 } } do
			for _, l in daftar do
				garisLengkung(table.move(rapat, 1, math.floor(8 * l[1] + 0.5) + 1, 1, {}), tebal * l[2] + lapis[1], lapis[2], z, lapis[3])
			end
		end
		garisLengkung(table.move(rapat, 1, rata and 9 or 7, 1, {}), math.max(tebal * 0.22, 1), rgb(196, 190, 176), z, -tebal * 0.18)
	end
	local function m(a, r) -- titik di sekeliling medali: sudut (0 = kanan, 90 = atas), jari-jari
		return { mx + math.cos(math.rad(a)) * r, my - math.sin(math.rad(a)) * r }
	end
	local ada, galat = pcall(function()
		-- surai yang tersapu ke belakang, dari tengkuk sampai ekor
		for i, q in hemat and { { 150, 9 }, { 122, 10 }, { 94, 9 } } or { { 176, 7 }, { 160, 8.5 }, { 143, 9.5 }, { 125, 10 }, { 106, 9.5 }, { 88, 8.5 } } do
			local a, b = q[1], q[2]
			lengkung({ m(a - 14, 47), m(a - 2, 54), m(a + 9, 60), m(a + 20, 58 + b * 0.75) }, b, 5 - i % 2)
		end
		lengkung({ m(192, 49), m(166, 51), m(134, 52), m(104, 51), m(76, 51), m(58, 54) }, 7, 6, true) -- badannya memeluk medali
		-- kepala menghadap jam, moncongnya bertumpu di papan nama
		lengkung({ { 2, -12 }, { 14, -15 }, { 28, -11 }, { 42, -4 }, { 50, -5 } }, 11, 7)
		lengkung({ { 14, -6 }, { 26, -2 }, { 38, 1 }, { 46, 0 } }, 6, 6) -- rahang
		lengkung({ { 12, -16 }, { 4, -23 }, { -8, -27 }, { -20, -26 } }, 6, 8) -- tanduk
		lengkung({ { 20, -14 }, { 18, -22 }, { 10, -28 } }, 4, 8)
		lengkung({ { 40, -5 }, { 50, -10 }, { 60, -8 }, { 64, -13 } }, 2.6, 8) -- sungut
		lempeng(22, -10.5, 4.5, 4.5, rgb(255, 92, 52), 9, 0, { bulat = true, tepi = HITAM, tebal = 1 }) -- mata
		-- sulur di ujung papan nama
		lengkung({ { 410, 6 }, { 424, 2 }, { 430, -8 }, { 424, -16 } }, 6, 3)
		lengkung({ { 414, 14 }, { 428, 13 }, { 437, 6 }, { 438, -3 } }, 5, 3)
		lengkung({ { 410, 24 }, { 424, 26 }, { 434, 20 } }, 4, 3)
	end)
	if not ada then -- versi Roblox tanpa Path2D: tanpa hiasan, barnya tetap utuh
		warn("[SetanDuel] Hiasan bar darah: " .. tostring(galat))
	end

	local function tebalkan()
		local k = induk.AbsoluteSize.X / LEBAR
		if k > 0 then
			for _, g in garis do
				g.p.Thickness = math.max(g.t * k, 0.6)
			end
		end
	end
	induk:GetPropertyChangedSignal("AbsoluteSize"):Connect(tebalkan)
	tebalkan()

	-------------------------------------------------------------- dua bola ronde di kiri bawah medali
	local ronde = {}
	for k, q in { m(187, 58), m(222, 62) } do
		lempeng(q[1], q[2], 30, 30, BESI, 5, 0, { bulat = true, tepi = HITAM, tebal = 1.5 })
		lempeng(q[1], q[2], 24, 24, BESI_TERANG, 5, 0, { bulat = true })
		lempeng(q[1], q[2], 20, 20, HITAM, 6, 0, { bulat = true })
		ronde[k] = lempeng(q[1], q[2], Bilah.BOLA, Bilah.BOLA, C.arang, 7, 0, { bulat = true })
		buat("UIGradient", { Rotation = 60, Color = CS({ CK(0, Color3.new(1, 1, 1)), CK(1, rgb(120, 110, 104)) }), Parent = ronde[k] })
		lempeng(q[1] - 3, q[2] - 4, 5, 4, Color3.new(1, 1, 1), 8, 0, { bulat = true }).BackgroundTransparency = 0.45 -- pantulan kecil
	end

	local rata = kiri and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
	local nama = teks({ Text = "", FontFace = A.JUDULB, TextSize = 22, AnchorPoint = V2(ax, 0.5), Position = PX(X(42), 15.5), Size = PX(300, 26), TextXAlignment = rata, ZIndex = 5, Parent = induk }, { buat("UIStroke", { Color = HITAM, Thickness = 1.5, Transparency = 0.3 }) })
	local pemilik = teks({ Text = "", TextSize = 14, TextColor3 = C.tulang:Lerp(C.abu, 0.6), AnchorPoint = V2(1 - ax, 0.5), Position = PX(X(346), 16), Size = PX(170, 20), TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = kiri and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left, ZIndex = 5, Parent = induk })
	return { induk = induk, posisi = induk.Position, nyawa = nyawa, bekas = bekas, putih = putih, postur = postur, nama = nama, pemilik = pemilik, ronde = ronde, lambang = { jendela = muka } }
end
Bilah.BOLA = 17 -- garis tengah bola ronde

return Bilah
