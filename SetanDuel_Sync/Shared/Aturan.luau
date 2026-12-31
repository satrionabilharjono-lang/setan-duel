--!nonstrict
--[[ ATURAN — dipakai SERVER (memutuskan) dan CLIENT (menampilkan langsung tanpa menunggu), jadi keduanya selalu sepakat. ]]
local Config = require(script.Parent.Config)
local Aturan = {}

function Aturan.gerak(karakter, id)
	if id == "Eksekusi" then
		return Config.Eksekusi
	end
	return Config.Karakter[karakter].Serangan[id]
end

-- lama jeda sebelum ronde 1 (adegan masuk kedua petarung + layar VS)
function Aturan.lamaMasuk(a, b)
	local M = Config.Masuk
	if not M.Aktif then
		return Config.Umum.JedaAwal
	end
	return M.Gelap + M.Lama[a] + M.Lama[b] + M.VS + M.Turun
end

-- angka elakan tiap karakter (Tuyul punya sendiri), sisanya dari Config.Elak
local elakan = {}
function Aturan.elak(karakter)
	local e = elakan[karakter]
	if not e then
		e = setmetatable(table.clone(Config.Karakter[karakter].Elak or {}), { __index = Config.Elak })
		elakan[karakter] = e
	end
	return e
end
function Aturan.jedaElak(karakter)
	local e = Aturan.elak(karakter)
	return e.Lama + e.Jeda - e.Lanjut
end

local SERANG = { Ringan = true, Berat = true, Jurus = true, Ultimate = true }

-- f: {karakter, state, id, t0, sampai, combo, comboSampai, jurusSiap, elakSiap, meter}
function Aturan.boleh(f, aksi, now)
	local s = f.state
	if aksi == "Jurus" and now < (f.jurusSiap or 0) then
		return false, "jeda"
	end
	if aksi == "Ultimate" and ((f.ultiPakai or 0) >= Config.Ultimate.MaksPerRonde or (f.meter or 0) < Config.Umum.MeterMaks) then
		return false, "meter"
	end
	if aksi == "Elak" and now < (f.elakSiap or 0) then
		return false, "sibuk"
	end
	if s == "Bebas" or s == "Tangkis" then
		return true
	elseif s == "Serang" then
		local g = Aturan.gerak(f.karakter, f.id)
		if not g then
			return false, "sibuk"
		end
		local t = now - f.t0
		if t >= (g.Lanjut or g.Selesai) + (f.tambah or 0) then
			return true
		end
		-- batal di awal ancang-ancang (tipuan): hanya ke tangkis / elak
		if not SERANG[aksi] and (f.id == "Berat" or string.sub(f.id, 1, 6) == "Ringan") and t < g.Kena[1] * 0.42 then
			return true
		end
		return false, "sibuk"
	elseif s == "Elak" then
		if now - f.t0 >= Aturan.elak(f.karakter).Lanjut then
			return true
		end
		return false, "sibuk"
	end
	return false, "sibuk"
end

function Aturan.pilih(f, aksi, now)
	if aksi == "Ringan" then
		local n = 1
		if f.combo and f.combo > 0 and now <= (f.comboSampai or 0) then
			n = f.combo % 3 + 1
		end
		return "Ringan" .. n, n
	end
	return aksi, 0
end

-- catat dimulainya serangan (server & prediksi client memakai fungsi yang sama)
function Aturan.mulaiSerang(f, id, n, t0)
	local g = Aturan.gerak(f.karakter, id)
	f.state, f.id, f.t0, f.sampai = "Serang", id, t0, t0 + (g.Selesai or g.Lama)
	f.combo = n
	f.tambah = 0 -- waktu terbuka tambahan kalau meleset
	f.comboSampai = t0 + (g.Selesai or 0) + 0.35
	if g.Jeda then
		f.jurusSiap = t0 + g.Jeda
	end
	if id == "Ultimate" then
		f.meter = 0
		f.ultiPakai = (f.ultiPakai or 0) + 1
	end
end

function Aturan.mulaiElak(f, t0)
	f.state, f.id, f.t0, f.sampai = "Elak", "Elak", t0, t0 + Aturan.elak(f.karakter).Lama
	f.elakSiap = t0 + Aturan.jedaElak(f.karakter)
end

-- pengali laju saat terkena santet (1 = normal)
function Aturan.lambat(f, now)
	return now < (f.lambatSampai or 0) and Config.Santet.Laju or 1
end

function Aturan.laju(karakter, state, arahDepan) -- arahDepan: 1 maju .. -1 mundur
	local L = Config.Karakter[karakter].Laju
	if state == "Tangkis" then
		return L.Blok
	elseif state ~= "Bebas" then
		return 0
	end
	if arahDepan > 0 then
		return L.Samping + (L.Maju - L.Samping) * arahDepan
	end
	return L.Samping + (L.Mundur - L.Samping) * -arahDepan
end

--[[ KEMBARAN — ilusi Tuyul. Server memakai ini untuk memutuskan, client untuk menggambar, jadi letaknya selalu sama.
	k = { pos, putar }. Ia berlari memutari lawan sampai tepat di seberang Tuyul yang asli. ]]
function Aturan.langkahKembaran(k, tuan, lawan, dt, jarak)
	local d = Vector3.new(k.pos.X - lawan.X, 0, k.pos.Z - lawan.Z)
	local e = Vector3.new(lawan.X - tuan.X, 0, lawan.Z - tuan.Z)
	local r = d.Magnitude
	local a, b = math.atan2(d.Z, d.X), math.atan2(e.Z, e.X)
	local beda = (b - a) % (2 * math.pi) -- sudut yang harus ditempuh, searah putar
	if k.putar < 0 then
		beda = beda - 2 * math.pi
	end
	if math.abs(beda) > 1.75 * math.pi then -- sudah lewat sedikit: jangan mengulang satu putaran
		beda = 0
	end
	local laju = 5.2 -- radian per detik
	a += math.clamp(beda, -laju * dt, laju * dt)
	r += math.clamp(jarak - r, -16 * dt, 16 * dt)
	k.pos = Vector3.new(lawan.X + math.cos(a) * r, k.pos.Y, lawan.Z + math.sin(a) * r)
	return k.pos
end

return Aturan
