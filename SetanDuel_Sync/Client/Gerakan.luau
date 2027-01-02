--!nonstrict
--[[
	GERAKAN — efek yang mengikuti gerakan badan: sabetan melengkung, bayangan saat mengelak, jejak langkah,
	dan debu saat roboh. Bentuk dan warnanya berbeda untuk tiap karakter. Hanya tampilan, tidak memengaruhi kena atau tidak.
	Semua objek dipakai ulang; jumlahnya mengikuti "Efek gerakan" di menu Pengaturan.
]]
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Rakit = require(Shared.Rakit)
local Efek = require(script.Parent.Efek)
local Hemat = require(script.Parent.Hemat)
local V = require(script.Parent.Setelan).nilai
local Gerakan = {}
Gerakan.__index = Gerakan
local V3, CF, SUDUT = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, pi, tan = math.rad, math.sin, math.cos, math.pi, math.tan
local rgb = Color3.fromRGB
local PUTIH = Color3.new(1, 1, 1)
local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
local ASAP = "rbxasset://textures/particles/smoke_main.dds"

------------------------------------------------------------------ sabetan
-- { sudut awal, sudut akhir, miring, jari-jari, tinggi, lebar }: 0 = kanan, 90 = depan, 180 = kiri. miring 90 = dari atas ke bawah
local KANAN, KIRI, PUTAR = { 10, 172, -16, 3.3, 1.1, 1.5 }, { 170, 8, 16, 3.3, 1.1, 1.5 }, { 20, 380, -6, 3.7, 0.9, 1.7 }
local BELAH = { -10, 128, 84, 3.6, 1.2, 1.9 } -- dari atas kepala turun ke depan
local NAIK = { 130, 10, 80, 3.4, 1.0, 1.8 } -- dari bawah naik ke atas
local SABET = {
	Pocong = { Ringan1 = { { 4, 104, 86, 2.9, 1.5, 1.4 } }, Ringan2 = { { 168, 30, 24, 2.8, 1.2, 1.4 } }, Ringan3 = { PUTAR }, Berat = { { -6, 112, -84, 3, 0.9, 1.9 } } },
	Kuntilanak = { cakar = 3, Ringan1 = { { 14, 166, -26, 3.5, 1.3, 0.55 } }, Ringan2 = { { 166, 14, 26, 3.5, 1.3, 0.55 } }, Ringan3 = { { 14, 166, -42, 3.6, 1.2, 0.6 }, { 166, 14, 42, 3.6, 1.2, 0.6 } }, Berat = { { 40, 140, -8, 4.6, 1.3, 0.6 } }, Ultimate = { { 14, 166, -30, 3.7, 1.3, 0.6 }, { 166, 14, 30, 3.7, 1.3, 0.6 } } },
	Genderuwo = { Ringan1 = { { 20, 160, -10, 3.4, 1.3, 2.1 } }, Ringan2 = { { 160, 20, 10, 3.4, 1.3, 2.1 } }, Ringan3 = { NAIK }, Berat = { { -20, 130, 86, 3.9, 1.3, 2.6 } }, Ultimate = { { 14, 166, -14, 3.8, 1.3, 2.2 }, { 166, 14, 14, 3.8, 1.3, 2.2 } } },
	TungTung = { Ringan1 = { { 4, 176, -14, 4.1, 1.2, 1.5 } }, Ringan2 = { { 176, 4, 14, 4.1, 1.2, 1.5 } }, Ringan3 = { { 20, 380, -6, 4.3, 1.0, 1.7 } }, Berat = { { -24, 128, 86, 4.4, 1.3, 2 } }, Jurus = { { 4, 176, -20, 4.1, 1.2, 1.5 }, { 176, 4, 20, 4.1, 1.2, 1.5 }, { -24, 128, 86, 4.4, 1.3, 2.2 } }, Ultimate = { { 4, 176, -16, 4.3, 1.2, 1.7 }, { 176, 4, 16, 4.3, 1.2, 1.7 } } },
	Ustadz = { Ringan1 = { { 36, 118, -4, 3, 1.4, 1.2 } }, Ringan2 = { { 144, 62, 4, 3, 1.4, 1.2 } }, Ringan3 = { { 6, 176, -8, 3.4, 1.2, 1.7 } } },
	Dukun = { Ringan1 = { { 10, 168, -34, 3.2, 1.2, 0.9 } }, Ringan2 = { { 168, 10, 34, 3.2, 1.2, 0.9 } }, Ringan3 = { { 60, 120, 4, 4, 1.2, 0.9 } } },
}
SABET.Tuyul = { Ringan1 = { { 16, 164, -28, 2.6, 0.4, 0.9 } }, Ringan2 = { { 164, 16, 28, 2.6, 0.4, 0.9 } }, Ringan3 = { { 20, 380, 4, 3, 0.7, 1.2 } }, Ultimate = { { 14, 166, -24, 2.9, 0.5, 1.2 }, { 166, 14, 24, 2.9, 0.5, 1.2 } } }
SABET.Jawara = { cakar = { Jurus = 3, Sinema = 3 }, Ringan1 = { { 40, 122, -4, 3.2, 1.3, 1.1 } }, Ringan2 = { { 172, 40, -8, 2.9, 1.5, 1.3 } }, Ringan3 = { { -10, 150, -10, 3.9, 0.9, 1.7 } }, Jurus = { { 14, 166, -38, 3.8, 1.2, 0.62 }, { 166, 14, 38, 3.8, 1.2, 0.62 } }, Sinema = { { 166, 14, 32, 3.9, 1.2, 0.6 }, { 14, 166, -32, 3.9, 1.2, 0.6 } } }
SABET.Zeus = { Ringan1 = { { 12, 168, -10, 3.5, 1.4, 1.2 } }, Ringan2 = { { 168, 2, 6, 3.6, 1.4, 1.2 } }, Ringan3 = { BELAH }, Sinema = {} }
SABET.Rasdi = { -- M2 dan E-nya punya efek sendiri, jadi tanpa sabetan
	Ringan1 = { { 44, 118, -4, 3.3, 1.4, 1.1 } }, Ringan2 = { { 172, 30, -4, 3.1, 1.5, 1.3 } }, Ringan3 = { NAIK }, Berat = {}, Sinema = { { 172, 30, -8, 3.4, 1.4, 1.3 }, { 10, 168, 6, 3.4, 1.4, 1.3 } } }
SABET.Emak = { Ringan1 = { { 10, 172, -8, 3.3, 1.4, 1.2 } }, Ringan2 = { { 172, 20, 8, 3.3, 1.4, 1.1 } }, Ringan3 = {}, Berat = { { 128, 20, 82, 3.4, 0.8, 1.6 } }, Jurus = {}, Sinema = {} }
SABET.Buto = { Ringan1 = { { 50, 118, -6, 3.4, 1.5, 2 } }, Ringan2 = { { 130, 62, 6, 3.4, 1.5, 2 } }, Ringan3 = { BELAH }, Berat = {}, Jurus = { { -20, 130, 86, 3.9, 1.3, 2.4 } }, Sinema = {} }
SABET.Dukun.Sinema, SABET.Ustadz.Sinema = {}, {}
for _, S in SABET do -- adegan penutup memakai sabetan yang dulu dipakai ultimate; ultimate sendiri memakai jejak merah
	S.Sinema = S.Sinema or S.Ultimate
	S.Ultimate = nil
end
Config.turun(SABET)
local MERAH = Config.Ultimate.Jejak
local JUMLAH_BUSUR = 4
local function busur(induk)
	local o = { beam = {} }
	o.a, o.b = Instance.new("Attachment"), Instance.new("Attachment")
	o.a.Parent, o.b.Parent = induk, induk
	for k = 1, 2 do
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = o.a, o.b
		b.FaceCamera = true
		b.Segments = 14
		b.LightInfluence = 0
		b.LightEmission = k == 1 and 0.65 or 1
		b.Brightness = k == 1 and 1.2 or 2.2
		b.ZOffset = k * 0.05
		b.Enabled = false
		b.Parent = induk
		o.beam[k] = b
	end
	return o
end
local function gambarBusur(o, s, u, lebar)
	-- kepala bergerak cepat, ekor menyusul: bagian yang terlihat selalu di bawah 125 derajat supaya lengkungnya halus
	local a0, a1 = rad(s[1]), rad(s[2])
	local arah = a1 > a0 and 1 or -1
	local h = a0 + (a1 - a0) * (1 - (1 - math.min(u * 1.7, 1)) ^ 2)
	local e = a0 + (a1 - a0) * math.clamp((u - 0.22) / 0.78, 0, 1) ^ 1.4
	if (h - e) * arah > rad(125) then
		e = h - arah * rad(125)
	end
	local bidang = CF(0, s[5], -0.2) * SUDUT(0, 0, rad(s[3]))
	local r = s[4]
	local function taruh(at, t)
		local p = V3(cos(t) * r, 0, -sin(t) * r)
		local singgung = V3(-sin(t), 0, -cos(t))
		at.CFrame = bidang * CFrame.fromMatrix(p, singgung, V3(0, 1, 0))
	end
	taruh(o.a, e)
	taruh(o.b, h)
	local lengkung = 4 / 3 * tan((h - e) / 4) * r
	local pudar = 1 - math.clamp((u - 0.5) / 0.5, 0, 1)
	for k, b in o.beam do
		b.CurveSize0, b.CurveSize1 = lengkung, lengkung
		local l = s[6] * lebar * (k == 1 and 1 or 0.3) * (0.35 + 0.65 * pudar)
		b.Width0, b.Width1 = l * 0.05, l
		local t = k == 1 and 1 - 0.5 * pudar or 1 - 0.85 * pudar
		b.Transparency = NS({ NK(0, 1), NK(0.6, 1 - (1 - t) * 0.55), NK(0.93, t), NK(1, 1) })
		b.Enabled = pudar > 0.02
	end
end

------------------------------------------------------------------ retakan tanah (dipakai langkah berat dan hantaman)
local kolamRetak, giliranRetak = {}, 0
function Gerakan.retak(pos, radius, lama, bara) -- bara: warna retakan yang menyala lalu padam (boleh kosong)
	if V.Efek == "Sedikit" and radius < 4 then
		return
	end
	giliranRetak = giliranRetak % 6 + 1
	local k = kolamRetak[giliranRetak]
	if not k then
		local p = Instance.new("Part")
		p.Name = "Retak"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		local g = Instance.new("SurfaceGui")
		g.Face = Enum.NormalId.Top
		g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		g.CanvasSize = Vector2.new(400, 400)
		g.LightInfluence = 0
		local grup = Instance.new("CanvasGroup")
		grup.BackgroundTransparency = 1
		grup.Size = UDim2.fromScale(1, 1)
		grup.Parent = g
		k = { p = p, g = g, grup = grup, garis = {} }
		for i = 1, 9 do
			local a = i / 9 * 2 * pi + math.random() * 0.4
			local r = 12
			for q = 1, 4 do
				local pj = (56 - q * 7) * (0.7 + 0.6 * math.random())
				local a2 = a + (math.random() - 0.5) * 0.9
				local x, y = 200 + cos(a) * r, 200 + sin(a) * r
				local f = Instance.new("Frame")
				f.BorderSizePixel = 0
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position = UDim2.fromOffset(x + cos(a2) * pj / 2, y + sin(a2) * pj / 2)
				f.Size = UDim2.fromOffset(pj + 2, 6.4 - q * 1.3)
				f.Rotation = math.deg(a2)
				f.Parent = grup
				k.garis[#k.garis + 1] = f
				r += pj * 0.93
			end
		end
		g.Parent = p
		kolamRetak[giliranRetak] = k
	end
	local gelap = rgb(16, 12, 10)
	k.p.Size = V3(radius * 2, 0.05, radius * 2)
	k.p.CFrame = CF(pos.X, pos.Y + 0.07 + giliranRetak * 0.004, pos.Z) * SUDUT(0, math.random() * 6.28, 0)
	k.p.Parent = Efek.wadah
	k.g.Brightness = bara and 3 or 1
	k.grup.GroupTransparency = bara and 0 or 0.25
	for _, f in k.garis do
		f.BackgroundColor3 = bara or gelap
		if bara then
			TweenService:Create(f, TweenInfo.new(lama * 0.55, Enum.EasingStyle.Quad), { BackgroundColor3 = gelap }):Play()
		end
	end
	k.nomor = (k.nomor or 0) + 1
	local n = k.nomor
	task.delay(lama * 0.55, function()
		if k.nomor ~= n then
			return
		end
		TweenService:Create(k.grup, TweenInfo.new(lama * 0.45), { GroupTransparency = 1 }):Play()
		task.wait(lama * 0.45 + 0.05)
		if k.nomor == n then
			k.p.Parent = nil
		end
	end)
end

------------------------------------------------------------------ ciri khas tiap karakter: elak & langkah
local function percik(pos, warna, n, laju, besar)
	Efek.semburan(pos, { umur = 0.7, laju = laju or 9, sebar = 180, besar = besar or 0.26, warna = warna, jumlah = n, jatuh = 2, hambat = 3 })
end
local function kepul(pos, warna, kuat, tembus)
	Efek.semburan(pos, { tekstur = ASAP, umur = 0.8, laju = 6 * kuat, sebar = 180, besar = 0.8 * kuat, akhir = 2.6 * kuat, tembus = tembus or 0.7, warna = warna, jumlah = math.ceil(7 * kuat), jatuh = 2, terang = 0.1, pengaruh = 0.7, hambat = 5 })
end
local KHAS = {
	Pocong = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 1.1); percik(k + V3(0, 1.4, 0), a, 8) end,
		langkah = function(k, a, j)
			Efek.debu(k, 0.6 * j)
			Efek.gelombang(k + V3(0, 0.04, 0), 1.9, a, 0.35, 0.8)
		end,
	},
	Kuntilanak = {
		elak = function(k, a) kepul(k + V3(0, 2, 0), a:Lerp(rgb(60, 50, 90), 0.5), 1.3, 0.62); percik(k + V3(0, 2.6, 0), a:Lerp(PUTIH, 0.3), 14) end,
		langkah = function(k, a) kepul(k + V3(0, 0.3, 0), a:Lerp(rgb(200, 205, 230), 0.4), 0.6, 0.82) end,
	},
	Genderuwo = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 1.9); Gerakan.retak(k, 2.6, 2.4); percik(k + V3(0, 0.6, 0), a, 10, 13) end,
		langkah = function(k, _, j)
			Efek.debu(k, 0.85 * j)
			Gerakan.retak(k, 1.5, 1.8)
			Efek.getar(0.16 * j)
		end,
	},
	TungTung = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 1.2); percik(k + V3(0, 1.5, 0), rgb(214, 160, 96), 10, 12, 0.2); Efek.gelombang(k + V3(0, 0.05, 0), 2.6, a, 0.4, 0.7) end,
		langkah = function(k, a, j) Efek.debu(k, 0.45 * j); Efek.gelombang(k + V3(0, 0.04, 0), 1.3, a, 0.3, 0.84) end,
	},
	Ustadz = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 0.8); percik(k + V3(0, 2, 0), a, 18, 10, 0.3); Efek.gelombang(k + V3(0, 0.05, 0), 3, a, 0.5, 0.62) end,
		langkah = function(k, a, j) Efek.debu(k, 0.3 * j); Efek.gelombang(k + V3(0, 0.04, 0), 0.95, a, 0.7, 0.6) end,
	},
	Dukun = {
		elak = function(k, a) kepul(k + V3(0, 1.6, 0), a:Lerp(rgb(30, 10, 34), 0.62), 1.5, 0.5); percik(k + V3(0, 2, 0), rgb(236, 88, 142), 12, 9, 0.3) end,
		langkah = function(k, a, j) Efek.debu(k, 0.3 * j); kepul(k + V3(0, 0.2, 0), a:Lerp(rgb(40, 16, 44), 0.6), 0.45, 0.76) end,
	},
	Tuyul = {
		elak = function(k, a) kepul(k + V3(0, 1, 0), a:Lerp(rgb(30, 40, 26), 0.6), 1.2, 0.55); percik(k + V3(0, 1.2, 0), rgb(255, 200, 72), 12, 12, 0.26) end,
		langkah = function(k, a, j) Efek.debu(k, 0.22 * j); Efek.gelombang(k + V3(0, 0.04, 0), 0.6, a, 0.55, 0.62) end, -- jejak kaki kecil
	},
	Jawara = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 1); percik(k + V3(0, 1.4, 0), rgb(150, 214, 120), 14, 12, 0.32); Efek.gelombang(k + V3(0, 0.05, 0), 2.6, a, 0.4, 0.6) end, -- daun bambu tersapu
		langkah = function(k, _, j) Efek.debu(k, 0.32 * j) end,
	},
	Zeus = {
		elak = function(k, a)
			for i = 1, 3 do
				Efek.petir(k + V3(0, 0.6 + i, 0), k + V3((math.random() - 0.5) * 4, i * 1.4, (math.random() - 0.5) * 4), a, 0.08, 0.2, 0)
			end
			percik(k + V3(0, 1.8, 0), a:Lerp(PUTIH, 0.4), 16, 16, 0.26)
		end,
		langkah = function(k, a, j) Efek.debu(k, 0.3 * j); percik(k + V3(0, 0.2, 0), a:Lerp(PUTIH, 0.3), 3, 7, 0.16) end,
	},
	Rasdi = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 0.9); kepul(k + V3(0, 1.6, 0), rgb(226, 226, 232), 0.9, 0.62); percik(k + V3(0, 2, 0), a, 8, 12, 0.24) end,
		langkah = function(k, _, j) Efek.debu(k, 0.3 * j) end,
	},
	MayorDauf = {
		elak = function(k, a) kepul(k + V3(0, 0.8, 0), rgb(150, 150, 128), 1.4, 0.5); Efek.debu(k + V3(0, 0.3, 0), 1.3); percik(k + V3(0, 1.6, 0), a, 8, 12, 0.24) end,
		langkah = function(k, _, j) Efek.debu(k, 0.55 * j); Efek.getar(0.05 * j) end,
	},
	JawaraSlot = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 1); percik(k + V3(0, 1.4, 0), a, 18, 13, 0.32); Efek.gelombang(k + V3(0, 0.05, 0), 2.6, a, 0.4, 0.6) end, -- receh berceceran
		langkah = function(k, a, j) Efek.debu(k, 0.32 * j); percik(k + V3(0, 0.2, 0), a, 1, 5, 0.2) end,
	},
	TuyulNinja = {
		elak = function(k) kepul(k + V3(0, 1, 0), rgb(44, 42, 54), 1.9, 0.35) end,
		langkah = function() end, -- tanpa suara, tanpa jejak
	},
	PocongRacing = {
		elak = function(k, a) kepul(k + V3(0, 0.6, 0), rgb(186, 186, 192), 1.6, 0.45); percik(k + V3(0, 0.6, 0), a, 14, 16, 0.28) end,
		langkah = function(k, _, j) kepul(k + V3(0, 0.2, 0), rgb(170, 170, 176), 0.7, 0.6); Efek.debu(k, 0.4 * j) end,
	},
	PocongGosong = {
		elak = function(k, a) kepul(k + V3(0, 1.4, 0), rgb(34, 28, 28), 1.5, 0.45); percik(k + V3(0, 1.4, 0), a, 18, 11, 0.3) end,
		langkah = function(k, a, j) Efek.debu(k, 0.5 * j); percik(k + V3(0, 0.3, 0), a, 5, 8, 0.24); Efek.gelombang(k + V3(0, 0.04, 0), 1.7, a, 0.5, 0.6) end,
	},
	GenderuwoNatal = {
		elak = function(k) Efek.debu(k + V3(0, 0.3, 0), 1.6); Gerakan.retak(k, 2.6, 2.4); percik(k + V3(0, 1.6, 0), rgb(240, 248, 255), 20, 11, 0.32) end,
		langkah = function(k, _, j) percik(k + V3(0, 0.3, 0), rgb(236, 244, 252), 5, 6, 0.26); Gerakan.retak(k, 1.5, 1.8); Efek.getar(0.16 * j) end,
	},
	KuntilanakHitam = {
		elak = function(k) kepul(k + V3(0, 2, 0), rgb(20, 12, 24), 2, 0.3) end,
		langkah = function(k) kepul(k + V3(0, 0.3, 0), rgb(20, 12, 24), 0.8, 0.55) end,
	},
	KuntilanakMerah = {
		elak = function(k, a) kepul(k + V3(0, 2, 0), a:Lerp(rgb(60, 6, 12), 0.6), 1.3, 0.6); percik(k + V3(0, 2.6, 0), rgb(226, 20, 44), 18, 9, 0.4) end,
		langkah = function(k, a) kepul(k + V3(0, 0.3, 0), a:Lerp(rgb(80, 20, 28), 0.5), 0.6, 0.8); percik(k + V3(0, 0.6, 0), rgb(226, 20, 44), 2, 4, 0.3) end,
	},
	Emak = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 1.1); kepul(k + V3(0, 1.2, 0), a:Lerp(rgb(24, 8, 30), 0.6), 1, 0.6); percik(k + V3(0, 1.6, 0), a, 10, 11, 0.28) end,
		langkah = function(k, _, j) Efek.debu(k, 0.42 * j) end,
	},
	EmakMatic = {
		elak = function(k, a) kepul(k + V3(0, 0.6, 0), rgb(176, 176, 182), 1.5, 0.45); percik(k + V3(0, 1, 0), a, 16, 15, 0.3) end, -- tarik gas
		langkah = function(k, _, j) kepul(k + V3(0, 0.25, 0), rgb(170, 170, 176), 0.6, 0.66); Efek.debu(k, 0.35 * j) end,
	},
	Buto = {
		elak = function(k, a) Efek.debu(k + V3(0, 0.3, 0), 1.9); Gerakan.retak(k, 2.6, 2.4); percik(k + V3(0, 0.6, 0), a, 10, 13) end,
		langkah = function(k, _, j)
			Efek.debu(k, 0.9 * j)
			Gerakan.retak(k, 1.4, 1.6)
			Efek.getar(0.18 * j)
		end,
	},
}
Config.turun(KHAS)

------------------------------------------------------------------ satu wujud
function Gerakan.baru(w)
	local self = setmetatable({ w = w, lalu = 0, busur = {}, giliran = 0, hidup = {}, langkahLalu = 0 }, Gerakan)
	self.K = Config.Karakter[w.nama]
	self.S = SABET[w.nama]
	local p = Instance.new("Part")
	p.Name = "Sabetan"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	p.Size = V3(0.2, 0.2, 0.2)
	p.Parent = w.model
	self.part = p
	return self
end
function Gerakan:_sabet(s, lebar, merah, lama)
	if not s then -- gerakan ini memang tanpa sabetan (keris terbang, telapak)
		return
	end
	if V.Efek == "Sedikit" and not merah and next(self.hidup) then
		return
	end
	self.giliran = self.giliran % JUMLAH_BUSUR + 1
	local o = self.busur[self.giliran]
	if not o then
		o = busur(self.part)
		self.busur[self.giliran] = o
	end
	o.beam[1].Color = ColorSequence.new(merah and merah.Warna or self.K.Aura:Lerp(PUTIH, 0.12))
	o.beam[2].Color = ColorSequence.new(merah and merah.Inti or self.K.Aura:Lerp(PUTIH, 0.8))
	o.t, o.s, o.lebar, o.lama = 0, s, lebar or 1, lama or 0.26
	self.hidup[o] = true
end

-- JEJAK MERAH ULTIMATE: pita yang mengikuti tangan/senjata + pita di badan yang menggambar lintasan terjangan.
-- Warna, lama, lebar, dan bagian badannya diatur di Config (Config.Ultimate.Jejak dan Jejak di tiap Ultimate)
function Gerakan:_siapkanMerah()
	local J = (self.K.Serangan.Ultimate or {}).Jejak or {}
	local U = self.K.JejakUlti or {} -- skin boleh punya warna jejak sendiri
	local gaya = { Warna = U.Warna or J.Warna or MERAH.Warna, Inti = U.Inti or J.Inti or MERAH.Inti, Lama = J.Lama or MERAH.Lama, Lebar = (J.Lebar or 1) * MERAH.Lebar, Busur = J.Busur or {} }
	local pita = {}
	local function pasang(induk, a, b, warna, lama, tembus, terang)
		local x, y = Instance.new("Attachment"), Instance.new("Attachment")
		x.Position, y.Position = a, b
		x.Parent, y.Parent = induk, induk
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = x, y
		t.Lifetime, t.MinLength = lama, 0.04
		t.LightEmission, t.LightInfluence, t.Brightness = terang, 0, 2.4
		t.Color = ColorSequence.new(warna, gaya.Warna)
		t.Transparency = NS({ NK(0, tembus), NK(0.35, tembus + (1 - tembus) * 0.25), NK(1, 1) })
		t.WidthScale = NS(1, 0.25)
		t.Enabled = false
		t.Parent = induk
		table.insert(pita, t)
	end
	for _, n in J.Bagian or { "RightHand" } do
		local l = gaya.Lebar
		if n == "Senjata" and self.w.skill.jejakPart then
			pasang(self.w.skill.jejakPart, V3(0, 0.2, 0), V3(0, 2.7 * l, 0), gaya.Inti, gaya.Lama * 0.7, 0.05, 0.9)
			pasang(self.w.skill.jejakPart, V3(0, -0.2, 0), V3(0, 3.3 * l, 0), gaya.Warna, gaya.Lama, 0.35, 0.5)
		else
			local p = self.w:bagianSendi(n)
			pasang(p, V3(0, 0.35 * l, 0), V3(0, -0.45 * l, 0), gaya.Inti, gaya.Lama * 0.7, 0.05, 0.9)
			pasang(p, V3(0, 0.75 * l, 0), V3(0, -0.95 * l, 0), gaya.Warna, gaya.Lama, 0.3, 0.5)
		end
	end
	if not self.K.Serangan.Ultimate.MunculDetik then -- yang berpindah tempat sekejap (Pocong, Kuntilanak) tidak memakainya: pitanya jadi bidang merah kosong
		local s = self.w.spec
		pasang(self.w.akar, V3(0, s.Sendi.Head.Y * 0.7, 0.5), V3(0, s.Bawah * 0.55, 0.5), gaya.Warna, gaya.Lama * 1.25, 0.62, 0.4) -- lintasan badan
	end
	self.merah = { pita = pita, gaya = gaya, nyala = false }
end
function Gerakan:_nyalakanMerah(ya)
	local m = self.merah
	if ya and not m then
		self:_siapkanMerah()
		m = self.merah
	end
	if m and m.nyala ~= ya then
		m.nyala = ya
		for _, t in m.pita do
			t.Enabled = ya
		end
	end
end

-- bayangan yang tertinggal saat mengelak: salinan badan yang bercahaya di tepinya
function Gerakan:_bayangan(n)
	if Hemat.aktif or V.Efek == "Sedikit" then
		return
	end
	self.bayang = self.bayang or {}
	local b = self.bayang[n]
	if not b then
		local m = self.w.model:Clone()
		m.Name = "BayanganElak"
		for _, d in m:GetDescendants() do
			if d:IsA("SurfaceAppearance") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Light") or d:IsA("Highlight") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.CastShadow = false
				d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
				if d.Name == "Selubung" or d.Name == "Sabetan" or d.Name == "JejakSenjata" or string.sub(d.Name, 1, 4) == "Alat" or d.Transparency >= 1 then
					d.Transparency = 1
				elseif d.Name ~= "HumanoidRootPart" then
					d.Material = Enum.Material.ForceField
					d.Color = self.K.Aura:Lerp(PUTIH, 0.15)
					if d:IsA("MeshPart") then
						d.TextureID = ""
					end
				end
			end
		end
		b = { m = m, akar = m:FindFirstChild("HumanoidRootPart"), sendi = Rakit.sendi(m), bagian = {} }
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d.Material == Enum.Material.ForceField then
				table.insert(b.bagian, d)
			end
		end
		self.bayang[n] = b
	end
	b.m.Parent = Efek.wadah
	b.akar.CFrame = self.w.akar.CFrame
	for j, s in self.w.sendi do
		if b.sendi[j] then
			b.sendi[j].obj.Transform = s.obj.Transform
			if s.rok and b.sendi[j].rok then
				b.sendi[j].rok.Transform = s.rok.Transform
			end
		end
	end
	for _, d in b.bagian do
		d.Transparency = 0.15
		TweenService:Create(d, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
	end
	b.nomor = (b.nomor or 0) + 1
	local k = b.nomor
	task.delay(0.4, function()
		if b.nomor == k then
			b.m.Parent = nil
		end
	end)
end
function Gerakan:kaki(ikut) -- lantai di bawah badan. ikut = termasuk pergeseran badan di adegan penutup
	local p = ikut and self.w.gerak:pusat() or Vector3.zero
	return (self.w.dasar * CF(p.X, self.w.spec.Bawah * (self.w.besar or 1) + 0.05, p.Z)).Position
end
function Gerakan:elak(arah)
	local k = self:kaki()
	local kh = KHAS[self.w.nama]
	kh.elak(k, self.K.Aura)
	if arah and arah.Magnitude > 0.1 then
		local pusat = (self.w.dasar * CF(0, 0.8, 0)).Position
		Efek.cincin(CFrame.lookAlong(pusat, arah), 2.6, self.K.Aura:Lerp(PUTIH, 0.4), 0.35, 0.55, -arah * 1.6)
	end
	self.elakT = 0
	self.bayangKe = 0
	self.bayangMaks = Config.dasar(self.w.nama) == "Tuyul" and V.Efek ~= "Sedikit" and 5 or nil
end
function Gerakan:jejak(kaki, kuat)
	KHAS[self.w.nama].langkah(kaki, self.K.Aura, kuat)
end

function Gerakan:langkah(dt)
	local w = self.w
	local aksi = w.gerak.aksi
	local id = aksi and w.id or nil
	self.part.CFrame = id == "Sinema" and w.dasar * w.gerak.jalurKini or w.dasar -- di adegan penutup sabetannya ikut badan yang sedang terbang
	local p = aksi and aksi.p or 0
	if aksi ~= self.aksiLalu then
		self.aksiLalu, self.lalu = aksi, 0
	end
	-- sabetan muncul tepat sebelum pukulan mengenai lawan
	local S = id and self.S[id]
	if S and w.transparan < 0.5 then
		local n = #aksi.tonggak - 1
		for k = 1, math.max(n, 1) do
			local saat = k - 0.2
			if self.lalu < saat and p >= saat then
				local s = S[(k - 1) % #S + 1]
				local cakar = self.S.cakar
				cakar = type(cakar) == "table" and cakar[id] or type(cakar) == "number" and cakar or nil
				if cakar then -- Kuntilanak: tiga goresan sejajar
					for c = 1, V.Efek == "Sedikit" and 1 or cakar do
						local q = table.clone(s)
						q[5] += (c - 2) * 0.42
						q[4] += (2 - math.abs(c - 2)) * 0.14
						self:_sabet(q, 1)
					end
				else
					self:_sabet(s)
				end
				if id == "Ringan3" and #S > 1 and not cakar then
					self:_sabet(S[2])
				end
			end
		end
	elseif id == "Ultimate" and w.transparan < 0.5 then
		if self.lalu < 0.84 and p >= 0.84 then
			self:_nyalakanMerah(true)
			local g = self.merah.gaya
			for _, s in g.Busur do
				self:_sabet(s, 1.5 * g.Lebar, g, g.Lama)
			end
		end
	elseif id == "Kalah" or id == "Dieksekusi" or (id and string.sub(id, 1, 6) == "Korban") then -- badan menyentuh tanah
		local saat = id == "Kalah" and 0.7 or id == "Dieksekusi" and 3.48 or aksi.kurva.Info.Roboh or #aksi.tonggak - 1 + 0.48
		if self.lalu < saat and p >= saat then
			local k = self:kaki(true)
			Efek.debu(k + V3(0, 0.3, 0), 1.7)
			Efek.gelombang(k + V3(0, 0.08, 0), 4.5, self.K.Aura, 0.6, 0.7)
			Efek.suara("Jatuh", k, nil, w.nama)
			Efek.getar(0.45)
		end
	end
	-- jejak merah menyala dari akhir ancang-ancang sampai sesudah ayunan, dan lagi di hantaman terakhir adegan penutup
	local terakhir = aksi and #aksi.tonggak - 1 or 0
	self:_nyalakanMerah((id == "Ultimate" and p > 0.62 and p < 1.3) or (id == "Sinema" and Config.dasar(self.w.nama) ~= "Rasdi" and p > terakhir - 0.3 and p < terakhir + 0.15) or false)
	self.lalu = p
	for o in self.hidup do
		o.t += dt
		local u = o.t / o.lama
		if u >= 1 then
			self.hidup[o] = nil
			for _, b in o.beam do
				b.Enabled = false
			end
		else
			gambarBusur(o, o.s, u, o.lebar)
		end
	end
	if self.elakT then
		self.elakT += dt
		local banyak = self.bayangMaks or V.Efek == "Penuh" and 3 or 2
		if self.bayangKe < banyak and self.elakT >= 0.03 + self.bayangKe * 0.075 then
			self.bayangKe += 1
			self:_bayangan(self.bayangKe)
		elseif self.bayangKe >= banyak then
			self.elakT = nil
		end
	end
end
function Gerakan:hancur()
	for _, b in self.bayang or {} do
		b.m:Destroy()
	end
end

return Gerakan
