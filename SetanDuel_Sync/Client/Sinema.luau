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
local Sorot = require(script.Parent.Sorot)
local Panggung = require(script.Parent.Panggung)
local V3 = Vector3.new
local Sinema = { aktif = false }
local kini

local function tinggiBadan(nama)
	local s = RigSpec[nama]
	return s.Atas - s.Bawah + (Config.Karakter[nama].Gaya == "Melayang" and 1 or 0)
end

-- letak kamera pada detik t setelah adegan mulai: mengikuti badan keduanya (juga saat terbang) dan benda di panggungnya
local function kamera(o)
	local a, b = o.wujud[o.oleh], o.wujud[3 - o.oleh]
	local k = o.sudut
	k.pa, k.pb = a.dasar * a.gerak:pusat(), b.dasar * b.gerak:pusat()
	k.kepala = (a.dasar * a.gerak:letak("Head")).Position
	return o.sorot:letak(math.max(workspace:GetServerTimeNow() - o.t0, 0), k)
end

-- o = { saya, oleh, t0, sampai, cf = { CFrame, CFrame }, karakter, wujud, pusat, gerak }
function Sinema.mulai(o, now)
	Sinema.batal()
	if now >= o.sampai - 0.2 then
		return -- kabarnya terlambat sekali: adegannya sudah lewat
	end
	local nama = o.karakter[o.oleh]
	local K = Config.Karakter[nama]
	o.sorot = Sorot.baru(K.KameraUlti or K.Serangan.Sinema.Kamera or Config.Ultimate.Kamera, o.sampai - o.t0)
	local a, b = o.cf[o.oleh].Position, o.cf[3 - o.oleh].Position
	-- kamera di sisi kanan penyerang; kalau sisi itu mentok pagar, pindah ke sisi satunya
	local ke = V3(b.X - a.X, 0, b.Z - a.Z)
	ke = ke.Magnitude > 0.1 and ke.Unit or V3(0, 0, -1)
	local pinggir = (a + b) / 2 + V3(-ke.Z, 0, ke.X) * 12 - o.pusat
	o.sudut = {
		lantai = o.pusat.Y, pusat = o.pusat, radius = Config.Umum.RadiusArena + 1, a = a, b = b, benda = {}, sisi = V3(pinggir.X, 0, pinggir.Z).Magnitude > Config.Umum.RadiusArena - 2 and -1 or 1,
		ha = tinggiBadan(nama), hb = tinggiBadan(o.karakter[3 - o.oleh]),
	}
	kini = o
	Sinema.aktif = true
	o.gerak:pindah(o.cf[o.saya])
	for i, w in o.wujud do
		w:letakkan(o.cf[i])
	end
	o.panggung = Panggung.mulai(o, ke)
	Kamera.sinema = function()
		return kamera(o)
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
	if not kini then
		return
	end
	if now >= kini.sampai - 0.12 then
		Sinema.batal(true)
	elseif kini.panggung then
		kini.panggung.langkah(math.max(now - kini.t0, 0))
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
	if o.panggung then
		o.panggung.selesai(not tuntas)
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
