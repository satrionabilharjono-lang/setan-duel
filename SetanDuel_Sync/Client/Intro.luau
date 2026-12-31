--!nonstrict
--[[
	INTRO — adegan sebelum ronde 1: lawan tampil, lalu kamu, layar VS, lalu kamera turun ke belakangmu.
	Garis waktunya mengikuti jam server (dihitung dari saat ronde dimulai), jadi kedua pemain selalu bareng.
	Lamanya diatur di Config.Masuk.
]]
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Aturan = require(Shared.Aturan)
local A = require(script.Parent.Alat)
local Kilau = require(script.Parent.Kilau)
local Efek = require(script.Parent.Efek)
local Kamera = require(script.Parent.Kamera)
local Adegan = require(script.Parent.Adegan)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween, sudut = A.buat, A.kotak, A.teks, A.garis, A.tween, A.sudut
local V2, V3 = Vector2.new, Vector3.new
local GAYA = Enum.EasingStyle
local PUTIH = Color3.new(1, 1, 1)
local M = Config.Masuk
local Intro = { aktif = false }

local layar = A.layar("SetanIntro", 6)
layar.Enabled = false

------------------------------------------------------------------ papan nama (kiri bawah)
local papan = A.wadah(layar, 0, 1, 0, 0.87, 900, 260)
papan.Position = UDim2.new(0.045, 0, 0.87, 0)
local bayang = kotak({ BackgroundColor3 = C.malam, AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, -140, 0.5, 0), Size = UDim2.fromOffset(980, 300), BackgroundTransparency = 1, ZIndex = 0, Parent = papan }, { buat("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(1, 1) }) }) })
local grupNama, bukaNama = Kilau.tabir(papan, { Position = UDim2.fromOffset(0, 40), Size = UDim2.fromOffset(900, 130) })
local nama = A.teksBesar({ Text = "", FontFace = JUDULB, TextSize = 128, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(4, 0), Size = UDim2.fromScale(1, 1), Parent = grupNama })
local garisNama = kotak({ BackgroundColor3 = C.kunyit, Position = UDim2.fromOffset(8, 176), Size = UDim2.fromOffset(0, 2), Parent = papan })
buat("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = garisNama })
local grupJulukan, bukaJulukan = Kilau.tabir(papan, { Position = UDim2.fromOffset(0, 186), Size = UDim2.fromOffset(900, 64) })
local julukan = teks({ Text = "", FontFace = JUDULB, TextSize = 34, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, 0, 0, 40), Parent = grupJulukan })
local pemilik = teks({ Text = "", TextSize = 21, TextColor3 = C.tulang:Lerp(C.abu, 0.35), TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(9, 38), Size = UDim2.new(1, 0, 0, 24), Parent = grupJulukan })

local function papanTampil(karakter, siapa)
	local K = Config.Karakter[karakter]
	nama.Text, julukan.Text, pemilik.Text = K.Nama, K.Julukan, siapa
	Kilau.logam(nama, C.tulang:Lerp(K.Aura, 0.3))
	papan.Visible = true
	bukaNama(false, 0, true)
	bukaJulukan(false, 0, true)
	garisNama.Size = UDim2.fromOffset(0, 2)
	garisNama.BackgroundTransparency = 0
	garisNama.BackgroundColor3 = K.Aura
	nama.Position = UDim2.fromOffset(44, 0)
	tween(nama, 0.7, { Position = UDim2.fromOffset(4, 0) })
	tween(bayang, 0.4, { BackgroundTransparency = 0 })
	tween(garisNama, 0.6, { Size = UDim2.fromOffset(520, 2) })
	bukaNama(true, 0.5)
	task.delay(0.16, bukaJulukan, true, 0.5)
	Efek.suara("PapanNama")
end
local function papanHilang()
	bukaNama(false, 0.22)
	bukaJulukan(false, 0.18)
	tween(garisNama, 0.25, { Size = UDim2.fromOffset(0, 2), BackgroundTransparency = 1 })
	tween(bayang, 0.3, { BackgroundTransparency = 1 })
end

------------------------------------------------------------------ layar VS
local vs = kotak({ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = layar })
local sisi = {}
for k = 1, 2 do
	local kiri = k == 1
	local s = {}
	s.latar = kotak({ BackgroundColor3 = C.malam, AnchorPoint = V2(kiri and 0 or 1, 0.5), Position = UDim2.new(kiri and 0 or 1, kiri and -120 or 120, 0.5, 0), Size = UDim2.new(0.5, 120, 1.2, 0), Parent = vs }, { buat("UIGradient", { Rotation = kiri and 0 or 180, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.55, 0.75), NumberSequenceKeypoint.new(1, 1) }) }) })
	s.wadah = A.wadah(vs, kiri and 0 or 1, 1, kiri and 0 or 1, 0.87, 620, 170)
	local rata = kiri and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
	s.nama = teks({ Text = "", FontFace = JUDULB, TextSize = 76, TextXAlignment = rata, Position = UDim2.fromOffset(0, 40), Size = UDim2.fromOffset(620, 84), Parent = s.wadah }, { buat("UIStroke", { Color = C.malam, Thickness = 3, Transparency = 0.35 }) })
	s.garis = kotak({ BackgroundColor3 = C.kunyit, AnchorPoint = V2(kiri and 0 or 1, 0), Position = UDim2.new(kiri and 0 or 1, 0, 0, 128), Size = UDim2.fromOffset(300, 3), Parent = s.wadah })
	s.pemilik = teks({ Text = "", FontFace = ISIB, TextSize = 21, TextXAlignment = rata, Position = UDim2.fromOffset(0, 134), Size = UDim2.fromOffset(620, 28), Parent = s.wadah })
	sisi[k] = s
end
local belah = kotak({ BackgroundColor3 = PUTIH, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 4, 0, 0), Rotation = 14, Parent = vs }, { buat("UIGradient", { Rotation = 90, Transparency = Kilau.TEPI_HALUS }) })
local pusatVS = A.wadah(vs, 0.5, 0.5, 0.5, 0.46, 520, 320)
local skalaVS = buat("UIScale", {})
local isiVS = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Parent = pusatVS }, { skalaVS })
local hurufV = A.teksBesar({ Text = "V", FontFace = JUDULB, TextSize = 250, AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, -80, 0.5, -26), Size = UDim2.fromOffset(240, 240), Parent = isiVS }, { buat("UIStroke", { Color = C.malam, Thickness = 5, Transparency = 0.2 }) })
local hurufS = A.teksBesar({ Text = "S", FontFace = JUDULB, TextSize = 250, AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, 78, 0.5, 26), Size = UDim2.fromOffset(240, 240), Parent = isiVS }, { buat("UIStroke", { Color = C.malam, Thickness = 5, Transparency = 0.2 }) })
local cincin = {}
for i = 1, 2 do
	local g = buat("UIStroke", { Color = PUTIH, Thickness = 4, Transparency = 1 })
	cincin[i] = { f = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(200, 200), Parent = pusatVS }, { buat("UICorner", { CornerRadius = UDim.new(1, 0) }), g }), g = g }
end
local function vsTampil(I)
	local urut = { I.saya, 3 - I.saya }
	for k, i in urut do
		local s, K = sisi[k], Config.Karakter[I.karakter[i]]
		local kiri = k == 1
		s.nama.Text, s.pemilik.Text = K.Nama, I.nama[i]
		Kilau.logam(s.nama, C.tulang:Lerp(K.Aura, 0.3))
		s.latar.BackgroundColor3, s.garis.BackgroundColor3 = K.Aura:Lerp(C.malam, 0.45), K.Aura
		s.latar.BackgroundTransparency = 1
		tween(s.latar, 0.3, { BackgroundTransparency = 0 })
		local x, luar = kiri and 0.05 or 0.95, kiri and -0.55 or 1.55
		s.wadah.Position = UDim2.fromScale(luar, 0.87)
		tween(s.wadah, 0.45, { Position = UDim2.fromScale(x, 0.87) }, GAYA.Quint)
		s.garis.Size = UDim2.fromOffset(0, 2)
		task.delay(0.25, tween, s.garis, 0.6, { Size = UDim2.fromOffset(330, 2) })
	end
	Kilau.logam(hurufV, C.tulang:Lerp(Config.Karakter[I.karakter[urut[1]]].Aura, 0.35))
	Kilau.logam(hurufS, C.tulang:Lerp(Config.Karakter[I.karakter[urut[2]]].Aura, 0.35))
	for _, h in { hurufV, hurufS } do
		h.TextTransparency, h.UIStroke.Transparency = 1, 1
	end
	belah.Size, belah.BackgroundTransparency = UDim2.new(0, 4, 0, 0), 0
	tween(belah, 0.25, { Size = UDim2.new(0, 4, 1.5, 0) })
	skalaVS.Scale = 3.2
	vs.Visible = true
	task.delay(0.2, function()
		if not vs.Visible then
			return
		end
		for _, h in { hurufV, hurufS } do
			tween(h, 0.1, { TextTransparency = 0 })
			tween(h.UIStroke, 0.1, { Transparency = 0.2 })
		end
		tween(skalaVS, 0.2, { Scale = 1 }, GAYA.Quart)
		task.wait(0.15)
		if not vs.Visible then
			return
		end
		Efek.suara("Versus")
		Efek.getar(1.1)
		Kilau.kilat(PUTIH, 0.75, 0.4)
		Kilau.garisLaju(C.emas, 0.8)
		Kilau.sentak(0.35, 0.2, nil, 0.5)
		for i, c in cincin do
			c.f.Size = UDim2.fromOffset(180, 180)
			c.g.Transparency, c.g.Thickness = 0.1, 7 - i * 2
			tween(c.f, 0.6 + i * 0.15, { Size = UDim2.fromOffset(620 + i * 240, 620 + i * 240) }, GAYA.Quint)
			tween(c.g, 0.6 + i * 0.15, { Transparency = 1, Thickness = 1 }, GAYA.Quad)
		end
		tween(skalaVS, M.VS, { Scale = 1.08 }, GAYA.Linear)
	end)
end
local function vsHilang()
	if not vs.Visible then
		return
	end
	for k, s in sisi do
		tween(s.wadah, 0.35, { Position = UDim2.fromScale(k == 1 and -0.6 or 1.6, 0.87) }, GAYA.Quart)
		tween(s.latar, 0.35, { BackgroundTransparency = 1 })
	end
	tween(belah, 0.3, { BackgroundTransparency = 1 })
	tween(skalaVS, 0.3, { Scale = 1.7 }, GAYA.Quad)
	for _, h in { hurufV, hurufS } do
		tween(h, 0.22, { TextTransparency = 1 })
		tween(h.UIStroke, 0.18, { Transparency = 1 })
	end
	task.delay(0.4, function()
		vs.Visible = false
	end)
end

------------------------------------------------------------------ tombol lewati
local layarLewati = A.layar("SetanLewati", 9)
layarLewati.Enabled = false
local wLewati = A.wadah(layarLewati, 1, 1, 1, 1, 330, 100)
local bLewati = buat("TextButton", { Name = "Lewati", Text = "", AutoButtonColor = false, BackgroundColor3 = C.malam, BackgroundTransparency = 0.35, AnchorPoint = V2(1, 1), Position = UDim2.new(1, -34, 1, -16), Size = UDim2.fromOffset(150, 46), Parent = wLewati }, { sudut(2) })
local tLewati = teks({ Text = "Lewati", FontFace = ISIB, TextSize = 19, Size = UDim2.fromScale(1, 1), Parent = bLewati })
local SENTUH = not UserInputService.KeyboardEnabled -- HP: tombolnya lebih besar supaya mudah dijangkau
local function ukurLewati(lebar)
	bLewati.Size = SENTUH and UDim2.fromOffset(lebar * 1.55, 72) or UDim2.fromOffset(lebar, 46)
	tLewati.TextSize = SENTUH and 31 or 19
end
local pencet = function() end
local function lewati()
	if Intro.aktif and not Intro.minta and Intro.tahap and Intro.tahap < 4 then
		Intro.minta = true
		tLewati.Text = Intro.bot and "Melewati…" or "Menunggu lawan"
		ukurLewati(190)
		Efek.suara("Lewati")
		pencet()
	end
end
bLewati.Activated:Connect(lewati)
UserInputService.InputBegan:Connect(function(input, dipakai)
	if not dipakai and Intro.aktif and (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.ButtonA) then
		lewati()
	end
end)
function Intro.setuju(d) -- lawan ingin melewati
	if Intro.aktif and not Intro.minta then
		tLewati.Text = `Lewati ({d.n}/{d.semua})`
	end
end
function Intro.pasang(fn)
	pencet = fn
end

------------------------------------------------------------------ garis waktu
local I
local function tunjukkan(i, lewat)
	local w = I.wujud[i]
	w:sembunyi(false)
	w:main("Masuk", { Selesai = M.Lama[w.nama], Lewat = lewat, Blend = 0.01, Adegan = "Duel" })
	I.lantai[i] = Adegan.lantai(w)
	Efek.suara("Masuk", w.root.Position, nil, w.nama)
end
local function tahap(n, lewat)
	Intro.tahap = n
	if n == 1 or n == 2 then
		local i = n == 1 and 3 - I.saya or I.saya
		if n == 2 then
			I.wujud[3 - I.saya]:sembunyi(false)
			papanHilang()
			Kilau.kilat(C.malam, 1, 0.3)
		end
		I.papan = false
		tunjukkan(i, lewat)
	elseif n == 3 then
		papanHilang()
		for _, w in I.wujud do
			w:sembunyi(false)
			w:berhenti(0.3)
		end
		Kilau.kilat(C.malam, 1, 0.25)
		vsTampil(I)
	elseif n == 4 then
		vsHilang()
		papanHilang()
		layarLewati.Enabled = false
		for _, w in I.wujud do
			w:sembunyi(false)
			w:pudar(0)
			w:berhenti(0.3)
		end
		Kamera.mode = "Laga"
		Kamera.lembut = M.Turun
		Kilau.bingkai(false, 0.6)
		I.turun()
	end
end

function Intro.mulai(o) -- { saya, karakter, nama, wujud, pusat, mulai, bot, turun = fn }
	I = o
	I.lantai = {}
	Intro.aktif, Intro.minta, Intro.tahap, Intro.bot = true, false, 0, o.bot
	local a, b = M.Lama[o.karakter[3 - o.saya]], M.Lama[o.karakter[o.saya]]
	local awal = o.mulai - Aturan.lamaMasuk(o.karakter[1], o.karakter[2])
	I.batas = { awal + M.Gelap - 0.12, awal + M.Gelap + a, awal + M.Gelap + a + b, awal + M.Gelap + a + b + M.VS, o.mulai }
	for i, w in I.wujud do
		w:sembunyi(true)
		I.lantai[i] = Adegan.lantai(w)
	end
	layar.Enabled = true
	A.stik(false)
	papan.Visible, vs.Visible = false, false
	Kilau.bingkai(true, 0.01)
	tLewati.Text = UserInputService.KeyboardEnabled and "Spasi: lewati" or "Lewati"
	ukurLewati(150)
	layarLewati.Enabled = M.BolehLewati
	-- arah sumbu duel untuk layar VS: kamu selalu di kiri
	local ke = I.lantai[3 - o.saya].Position - I.lantai[o.saya].Position
	ke = V3(ke.X, 0, ke.Z)
	I.sumbu = ke.Magnitude > 0.1 and ke.Unit or V3(0, 0, -1)
	Kamera.sinema = Intro.kamera
	Kamera.mode = "Sinema"
	Kamera.reset()
	Intro.langkah(workspace:GetServerTimeNow())
	Kilau.buka()
end

function Intro.langkah(now)
	if not Intro.aktif then
		return
	end
	local n = 1
	for k = 2, 4 do
		if now >= I.batas[k] then
			n = k
		end
	end
	if n > Intro.tahap then
		tahap(n, math.max(now - I.batas[n], 0))
	end
	if Intro.tahap <= 2 and not I.papan then -- papan nama muncul di tengah adegan
		local i = Intro.tahap == 1 and 3 - I.saya or I.saya
		local lama = M.Lama[I.karakter[i]]
		if now - I.batas[Intro.tahap] >= lama * 0.6 then
			I.papan = true
			papanTampil(I.karakter[i], (i == I.saya and "Kamu · " or "Lawan · ") .. I.nama[i])
		end
	end
	if Intro.tahap == 4 and now >= I.batas[5] then
		Intro.selesai()
	end
end

function Intro.kamera()
	local now = workspace:GetServerTimeNow()
	if Intro.tahap <= 2 then
		local t = math.max(Intro.tahap, 1)
		local i = t == 1 and 3 - I.saya or I.saya
		local p = math.clamp((now - I.batas[t]) / M.Lama[I.karakter[i]], 0, 1)
		-- arena selain Candi punya kios, dinding, dan pohon tepat di luar pagar: kamera ditahan di dalam lingkaran duel
		local pos, lihat, fov = Adegan.kamera(I.karakter[i], I.lantai[i], p)
		local r = V3(pos.X - I.pusat.X, 0, pos.Z - I.pusat.Z)
		if r.Magnitude > 33 then
			pos -= r.Unit * (r.Magnitude - 33)
		end
		return V3(pos.X, math.max(pos.Y, I.pusat.Y + 0.5), pos.Z), lihat, fov
	end
	-- VS: dari samping, mendekat pelan
	local u = math.clamp((now - I.batas[3]) / M.VS, 0, 1)
	local d = Vector3.yAxis:Cross(I.sumbu)
	local tengah = V3(I.pusat.X, I.lantai[I.saya].Position.Y, I.pusat.Z)
	local geser = I.sumbu * (1.2 - 2.4 * u)
	return tengah - d * (18.5 - 2.6 * u) + V3(0, 2.3 + 0.3 * u, 0) + geser, tengah + V3(0, 3.7, 0) + geser * 0.4, 50 - 3 * u
end

function Intro.lompat(mulai) -- server mengizinkan: langsung ke bagian akhir
	if not Intro.aktif then
		return
	end
	local now = workspace:GetServerTimeNow()
	I.batas = { now - 3, now - 2, now - 1, math.min(now, mulai - M.Turun), mulai }
	if Intro.tahap < 4 then
		Kilau.kilat(C.malam, 1, 0.35)
		tahap(4, 0)
	end
end

function Intro.selesai() -- aman dipanggil kapan saja
	if not Intro.aktif then
		return
	end
	Intro.aktif = false
	if Intro.tahap < 4 then
		tahap(4, 0)
	end
	layarLewati.Enabled = false
	Kilau.bingkai(false, 0.3)
	task.delay(0.5, function()
		if not Intro.aktif then
			layar.Enabled = false
		end
	end)
	I = nil
end
function Intro.batal() -- duel bubar di tengah adegan
	if not Intro.aktif then
		return
	end
	Intro.aktif = false
	vs.Visible, papan.Visible = false, false
	layar.Enabled, layarLewati.Enabled = false, false
	Kilau.bingkai(false, 0.3)
	I = nil
end

return Intro
