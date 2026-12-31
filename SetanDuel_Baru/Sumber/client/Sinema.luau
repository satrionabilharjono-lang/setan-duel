--!nonstrict
--[[
	SINEMA — adegan penutup ultimate. Dipakai semua karakter, dan HANYA jalan setelah server mengabarkan ultimate-nya kena.
	Semua dihitung dari jam server (t0 dan sampai), jadi kedua layar menampilkan saat yang sama walau ping berbeda.
	Urutan kameranya dari Config.Ultimate.Kamera, atau Kamera di dalam Sinema milik satu karakter.
	Selalu berakhir sendiri: waktunya habis, ronde berganti, lawan keluar, atau ada yang gagal.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local RigSpec = require(Shared.RigSpec)
local Kilau = require(script.Parent.Kilau)
local Efek = require(script.Parent.Efek)
local Kamera = require(script.Parent.Kamera)
local Layar = require(script.Parent.Layar)
local Suara = require(script.Parent.Suara)
local V3 = Vector3.new
local sin, cos, rad = math.sin, math.cos, math.rad
local Sinema = { aktif = false }
local kini

local function tinggiBadan(nama)
	local s = RigSpec[nama]
	return s.Atas - s.Bawah + (Config.Karakter[nama].Gaya == "Melayang" and 1 or 0)
end

-- letak kamera pada detik t setelah adegan mulai
local function kamera(o, t)
	local daftar, lama = o.kamera, o.sampai - o.t0
	local k = 1
	for i, s in daftar do
		if t >= s.t * lama then
			k = i
		end
	end
	local s = daftar[k]
	local sejak = t - s.t * lama
	local a, b = o.cf[o.oleh].Position, o.cf[3 - o.oleh].Position
	local ke = V3(b.X - a.X, 0, b.Z - a.Z).Unit
	local kanan = V3(-ke.Z, 0, ke.X)
	local ha, hb = tinggiBadan(o.karakter[o.oleh]), tinggiBadan(o.karakter[3 - o.oleh])
	local lantai = o.pusat.Y
	local fokus
	if s.lihat == "Serang" then
		fokus = V3(a.X, lantai + ha * 0.75, a.Z)
	elseif s.lihat == "Korban" then
		fokus = V3(b.X, lantai + hb * 0.55, b.Z)
	elseif s.lihat == "Ledakan" then
		fokus = V3(b.X, lantai + 8, b.Z)
	else
		fokus = V3((a.X + b.X) / 2, lantai + math.max(ha, hb) * 0.56, (a.Z + b.Z) / 2)
	end
	local sudut = rad(s.sudut + (s.putar or 0) * sejak) * o.sisi
	local jarak = math.max(s.jarak - (s.maju or 0) * sejak, 2.5)
	local pos = fokus + (kanan * sin(sudut) - ke * cos(sudut)) * jarak + V3(0, s.tinggi, 0)
	pos = V3(pos.X, math.max(pos.Y, lantai + 0.9), pos.Z)
	if s.lihat == "Langit" then -- mendongak ke langit, lalu mengikuti benda yang jatuh sampai ke korban
		local habis = (daftar[k + 1] and daftar[k + 1].t or 1) * lama - s.t * lama
		local u = math.clamp(sejak / habis, 0, 1)
		fokus = V3(b.X, lantai + 2.5 + 15 * (1 - u ^ 1.8), b.Z)
	end
	return pos, fokus, s.fov
end

-- o = { saya, oleh, t0, sampai, cf = { CFrame, CFrame }, karakter, wujud, pusat, gerak }
function Sinema.mulai(o, now)
	Sinema.batal()
	if now >= o.sampai - 0.2 then
		return -- kabarnya terlambat sekali: adegannya sudah lewat
	end
	local nama = o.karakter[o.oleh]
	local K = Config.Karakter[nama]
	o.kamera = K.Serangan.Sinema.Kamera or Config.Ultimate.Kamera
	o.sisi = 1
	kini = o
	Sinema.aktif = true
	o.gerak:pindah(o.cf[o.saya])
	for i, w in o.wujud do
		w:letakkan(o.cf[i])
	end
	Kamera.sinema = function()
		return kamera(o, workspace:GetServerTimeNow() - o.t0)
	end
	Kamera.mode = "Sinema"
	Kilau.bingkai(true, 0.18)
	Layar.sinema(true)
	Layar.sabet(K.Serangan.Ultimate.Judul, K.Aura, 1.3, 0.79) -- di bawah, supaya wajah keduanya tidak tertutup
	-- hentakan: dunia memucat sesaat, garis laju merah, musik mengecil
	local merah = Config.Ultimate.Jejak.Warna
	Kilau.kilat(Color3.new(1, 1, 1), 0.5, 0.28)
	Kilau.sentak(0.35, -0.6, Color3.new(1, 1, 1):Lerp(merah, 0.35), 0.8)
	Kilau.garisLaju(merah:Lerp(K.Aura, 0.35), 0.6)
	Kilau.tepi(merah, 0.6)
	Suara.redupkan(0.4, 0.12)
	Efek.suara("SinemaMulai")
end

function Sinema.langkah(now) -- tiap frame
	if kini and now >= kini.sampai - 0.12 then
		Sinema.batal(true)
	end
end

function Sinema.batal(tuntas) -- aman dipanggil kapan saja; tuntas = selesai dengan sendirinya
	local o = kini
	if not o then
		return
	end
	kini = nil
	Sinema.aktif = false
	for _, w in o.wujud do
		w:letakkan(nil)
	end
	Kamera.sinema = nil
	if Kamera.mode == "Sinema" then
		Kamera.mode = "Laga"
		local ke = o.cf[3 - o.saya].Position - o.cf[o.saya].Position
		Kamera.yaw = math.atan2(-ke.X, -ke.Z)
		Kamera.lembut = tuntas and 0.8 or 0.4
	end
	Kilau.bingkai(false, 0.3)
	Layar.sinema(false)
	if tuntas then
		Suara.redupkan(1, 0.6)
		Efek.suara("SinemaSelesai")
	end
end

return Sinema
