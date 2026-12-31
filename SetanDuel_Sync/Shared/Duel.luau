--!nonstrict
--[[
	DUEL — wasit pertarungan 1 lawan 1. Hanya berjalan di SERVER.
	Tidak menyentuh Instance: posisi diambil lewat fungsi, hasil dikirim lewat `kabar`.
]]
local Config = require(script.Parent.Config)
local Aturan = require(script.Parent.Aturan)

local Duel = {}
Duel.__index = Duel
local U = Config.Umum

local function petarung(karakter)
	return {
		karakter = karakter, hp = U.NyawaMaks, postur = 0, meter = 0, menang = 0,
		state = "Beku", id = nil, t0 = 0, sampai = math.huge,
		combo = 0, comboSampai = 0, jurusSiap = 0, elakSiap = 0,
		tangkisT0 = -10, tangkisLalu = -10, jendela = 0, posturDiam = 0, kebalSampai = 0, nomor = 0,
		bakarSampai = 0, bakarTik = 0, bakarDamage = 0, lambatSampai = 0, lukaTik = 0, lukaDamage = 0,
		ultiPakai = 0, tambah = 0, ulangJenis = nil, ulangN = 0,
	}
end

--[[ cb = { posisi = function(i) -> Vector3, hadap = function(i) -> Vector3, kabar = function(nama, data) } ]]
function Duel.baru(karakterA, karakterB, cb, now)
	local self = setmetatable({}, Duel)
	self.p = { petarung(karakterA), petarung(karakterB) }
	self.cb = cb
	self.ronde = 0
	self.fase = "Siap"
	self.selesai = false
	self.proyektil = {} -- benda terbang yang belum sampai
	self.kembaran = {} -- [pemilik] = ilusi Tuyul
	self.nomorBenda = 0
	self:_rondeBaru(now)
	return self
end

function Duel:_kabar(nama, data)
	self.cb.kabar(nama, data)
end

function Duel:ringkas(i) -- keadaan lengkap satu petarung
	local f = self.p[i]
	return {
		i = i, state = f.state, id = f.id, t0 = f.t0, sampai = f.sampai, hp = f.hp, postur = f.postur, meter = f.meter,
		jurusSiap = f.jurusSiap, elakSiap = f.elakSiap, combo = f.combo, comboSampai = f.comboSampai, nomor = f.nomor, varian = f.varian, arah = f.arah, menang = f.menang,
		bakarSampai = f.bakarSampai, lambatSampai = f.lambatSampai, ultiPakai = f.ultiPakai, tambah = f.tambah,
	}
end
function Duel:_status(i)
	self:_kabar("Status", self:ringkas(i))
end

function Duel:_ubah(i, state, id, t0, lama, tambahan)
	local f = self.p[i]
	f.nomor += 1
	f.state, f.id, f.t0, f.sampai = state, id, t0, t0 + lama
	f.varian = tambahan and tambahan.varian
	f.arah = tambahan and tambahan.arah
	f.hitKe = 0
	self:_status(i)
end

function Duel:_rondeBaru(now)
	self.ronde += 1
	self.fase = "Siap"
	local awal = self.ronde == 1 and Config.Masuk.Aktif
	local jeda = awal and Aturan.lamaMasuk(self.p[1].karakter, self.p[2].karakter) or U.JedaAwal
	self.faseSampai = now + jeda
	self:_buangBenda()
	for i, f in self.p do
		f.meter, f.ultiPakai = Config.Ultimate.MeterAwalRonde, 0
		f.tambah, f.kebalSampai = 0, 0
		f.ulangJenis, f.ulangN = nil, 0
		f.tangkisT0, f.tangkisLalu, f.jendela = -10, -10, 0
		f.hp, f.postur = U.NyawaMaks, 0
		f.combo, f.simpan, f.eksekusi = 0, nil, nil
		f.jurusSiap, f.elakSiap = 0, 0
		f.bakarSampai, f.lambatSampai = 0, 0
		f.tahanTangkis = false
		self:_ubah(i, "Beku", awal and "Masuk" or "Siap", now, jeda)
	end
	self:_kabar("Ronde", { ronde = self.ronde, fase = "Siap", mulai = self.faseSampai, masuk = awal })
end

-- adegan masuk dilewati: ronde 1 dimulai begitu kamera sampai di belakang pemain
function Duel:lewati(now)
	local M = Config.Masuk
	if self.fase == "Siap" and self.ronde == 1 and M.Aktif and M.BolehLewati and self.faseSampai - now > M.Turun + 0.2 then
		self.faseSampai = now + M.Turun
		self:_kabar("Lewati", { mulai = self.faseSampai })
	end
end

------------------------------------------------------------------ permintaan pemain / bot
function Duel:minta(i, aksi, now, info)
	local f = self.p[i]
	info = info or {}
	if self.fase ~= "Main" then
		return false
	end
	if aksi == "Lepas" then
		f.tahanTangkis = false
		if f.state == "Tangkis" then
			if now - f.t0 >= Config.Tangkis.MinimalTahan then
				self:_ubah(i, "Bebas", nil, now, math.huge)
			else
				f.lepasPada = f.t0 + Config.Tangkis.MinimalTahan
			end
		end
		return true
	end
	local mundur = math.clamp((info.ping or 0) * 0.5, 0, Config.Tangkis.KompensasiPing)
	local t0 = now - mundur
	if aksi == "Tangkis" then
		f.tahanTangkis = true
	end
	if not Aturan.boleh(f, aksi, now) then
		local sebab = select(2, Aturan.boleh(f, aksi, now))
		if sebab == "sibuk" then
			f.simpan = { aksi = aksi, t = now, arah = info.arah }
		end
		return false
	end
	t0 = math.max(t0, f.t0)
	self:_jalankan(i, aksi, t0, now, info)
	return true
end

function Duel:_jarak(i)
	local a, b = self.cb.posisi(i), self.cb.posisi(3 - i)
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	return d.Magnitude, d
end

function Duel:_jalankan(i, aksi, t0, now, info)
	local f, l = self.p[i], self.p[3 - i]
	f.simpan = nil
	if aksi == "Tangkis" then
		if f.state == "Tangkis" then
			return
		end
		local spam = t0 - f.tangkisLalu < Config.Tangkis.JedaSpam
		f.tangkisLalu = t0
		f.tangkisT0 = t0
		f.jendela = spam and Config.Tangkis.JendelaSpam or Config.Tangkis.JendelaParry
		f.lepasPada = nil
		self:_ubah(i, "Tangkis", "Tangkis", t0, math.huge)
	elseif aksi == "Elak" then
		Aturan.mulaiElak(f, t0)
		f.nomor += 1
		f.arah = info.arah
		f.varian = nil
		self:_status(i)
	else
		if (aksi == "Berat" or aksi == "Ringan") and l.state == "Pecah" and self:_jarak(i) <= Config.Eksekusi.Jarak then
			self:_eksekusi(i, now)
			return
		end
		local id, n = Aturan.pilih(f, aksi, now)
		Aturan.mulaiSerang(f, id, n, t0)
		f.nomor += 1
		f.hitKe = 0
		f.sudahMuncul = false
		f.varian, f.arah = nil, nil
		self:_status(i)
	end
end

------------------------------------------------------------------ kena / tidak
function Duel:_tambahMeter(f, n)
	if f.ultiPakai >= Config.Ultimate.MaksPerRonde then
		return -- jatah ronde ini sudah dipakai
	end
	f.meter = math.clamp(f.meter + n, 0, U.MeterMaks)
end

function Duel:_tambahPostur(i, n, now)
	local f = self.p[i]
	f.postur = math.min(f.postur + n, U.PosturMaks)
	f.posturDiam = now + Config.Postur.JedaPulih
	return f.postur >= U.PosturMaks
end

function Duel:_pecah(i, now)
	local f = self.p[i]
	f.postur = U.PosturMaks
	f.simpan = nil
	self:_ubah(i, "Pecah", "Pecah", now, Config.Postur.LamaPecah)
	self:_kabar("Efek", { jenis = "Pecah", i = i, oleh = 3 - i })
end

-- meter dari serangan yang masuk; mengulang jenis yang sama terus-menerus hasilnya makin sedikit
function Duel:_meterSerang(f, id, n)
	local jenis = string.sub(id, 1, 6) == "Ringan" and "Ringan" or id
	if f.ulangJenis == jenis then
		f.ulangN += 1
	else
		f.ulangJenis, f.ulangN = jenis, 1
	end
	self:_tambahMeter(f, n * (f.ulangN > Config.Meter.BatasUlang and Config.Meter.PengaliUlang or 1))
end

-- serangan tidak mengenai apa-apa: penyerang terbuka sedikit lebih lama, jadi lawan punya kesempatan membalas
function Duel:_meleset(i, id)
	local f = self.p[i]
	local t = Config.Meleset[id] or 0
	if t > 0 and f.state == "Serang" and f.id == id and f.tambah == 0 then
		f.tambah = t
		f.sampai += t
		self:_status(i)
	end
end

local function dalamJangkauan(g, dari, ke, hadap)
	local d = Vector3.new(ke.X - dari.X, 0, ke.Z - dari.Z)
	local jarak = d.Magnitude
	local arah = jarak > 0.05 and d / jarak or hadap
	local kena = jarak <= g.Jangkauan
	if kena and g.Sudut < 180 then
		local h = Vector3.new(hadap.X, 0, hadap.Z)
		if h.Magnitude > 0.01 then
			local sudut = math.deg(math.acos(math.clamp(h.Unit:Dot(arah), -1, 1)))
			kena = sudut <= g.Sudut or jarak < 1.5
		end
	end
	return kena, arah
end

function Duel:_pukul(i, g, id, ke, now)
	local f = self.p[i]
	if g.Proyektil then
		self:_lempar(i, g, id, ke, now)
		return
	elseif g.Kembaran then
		self:_buatKembaran(i, g.Kembaran, now)
		return
	end
	local dari, hadap = self.cb.posisi(i), self.cb.hadap(i)
	-- kembaran lawan yang terkena langsung buyar
	local k = self.kembaran[3 - i]
	local kenaKembaran = k and dalamJangkauan(g, dari, k.pos, hadap)
	if kenaKembaran then
		self:_buyarkan(3 - i, "Dipukul")
	end
	local kena, arah = dalamJangkauan(g, dari, self.cb.posisi(3 - i), hadap)
	if not self:_terapkan(i, g, id, ke, now, kena, arah) and not kenaKembaran and ke == #g.Kena then
		self:_meleset(i, id)
	end
end

-- hasil satu pukulan. kena = sudah masuk jangkauan; arah = dari penyerang ke korban. -> true kalau bersentuhan (kena, ditangkis, atau diparry)
function Duel:_terapkan(i, g, id, ke, now, kena, arah, dariPos)
	local t = 3 - i
	local f, l = self.p[i], self.p[t]
	local jauh = g.Proyektil ~= nil or id == "Kembaran" -- bukan badan penyerang sendiri yang menyentuh
	local function lapor(hasil, dmg, balas)
		self:_kabar("Pukulan", { oleh = i, i = t, hasil = hasil, damage = dmg or 0, gerak = id, ke = ke, arah = arah, dorong = g.Tarik and hasil == "Kena" and -g.Tarik or g.Dorong, akhir = ke == #(g.Kena or { 0 }), dari = dariPos, balas = balas })
	end
	if not kena or l.state == "Kalah" or l.state == "Dieksekusi" or l.state == "Beku" or l.state == "Sinema" or l.state == "Korban" then
		lapor("Luput")
		return false
	end
	if l.state == "Elak" then
		local te = now - l.t0
		local E = Aturan.elak(l.karakter)
		if te >= E.KebalMulai and te <= E.KebalSelesai then
			if te <= E.SempurnaDetik then
				self:_tambahMeter(l, Config.Elak.MeterSempurna)
				lapor("Sempurna")
				self:_status(t)
			else
				lapor("Luput")
			end
			return false
		end
	end
	if now < l.kebalSampai then
		lapor("Luput")
		return false
	end
	-- tangkis
	if l.state == "Tangkis" then
		local hadap = self.cb.hadap(t)
		hadap = Vector3.new(hadap.X, 0, hadap.Z)
		local sudut = hadap.Magnitude > 0.01 and math.deg(math.acos(math.clamp(hadap.Unit:Dot(-arah), -1, 1))) or 0
		if sudut <= Config.Tangkis.SudutDepan then
			if g.BisaParry ~= false and now - l.tangkisT0 <= l.jendela then
				self:_tambahMeter(l, Config.Tangkis.MeterParry)
				l.postur = math.max(0, l.postur - 8)
				l.tangkisLalu = -10 -- parry berhasil: boleh parry beruntun
				lapor("Parry")
				if jauh then -- yang ditepis cuma bendanya, pelemparnya tidak ikut terpental
					self:_tambahPostur(i, Config.Tangkis.PosturKenaParry * 0.5, now)
					self:_status(i)
				elseif self:_tambahPostur(i, Config.Tangkis.PosturKenaParry + g.Postur * 0.35, now) then
					self:_pecah(i, now)
				else
					self:_ubah(i, "Terpental", "Terpental", now, Config.Tangkis.StunParry)
				end
				self:_ubah(t, "Bebas", "Parry", now, math.huge)
				return true
			elseif g.BisaBlok ~= false then
				local dmg = math.max(1, math.floor(g.Damage * Config.Tangkis.DamageTembus + 0.5))
				l.hp = math.max(1, l.hp - dmg) -- block tidak bisa membunuh
				self:_tambahMeter(f, dmg)
				lapor("Blok", dmg)
				if self:_tambahPostur(t, g.Postur * Config.Tangkis.PosturBlok, now) then
					self:_pecah(t, now)
				else
					self:_status(t)
				end
				self:_status(i)
				return true
			end
		end
	end
	-- kena telak
	local dmg = g.Damage
	local armor, balas = false, false
	if l.state == "Serang" then
		local gl = Aturan.gerak(l.karakter, l.id)
		armor = gl and gl.Kebal and l.hitKe < #gl.Kena and id ~= "Ultimate" or false
		balas = not armor -- lawan sedang ancang-ancang atau belum pulih dari serangannya
	end
	if l.state == "Pecah" then
		dmg = math.floor(dmg * 1.3)
	elseif balas then
		dmg = math.floor(dmg * Config.Balasan.Damage + 0.5)
	end
	l.hp = math.max(0, l.hp - dmg)
	if id ~= "Ultimate" then
		self:_meterSerang(f, id, dmg * Config.Meter.PerDamage)
	end
	self:_tambahMeter(l, dmg * Config.Meter.PerDamageDiterima)
	if id == "Ultimate" then
		l.hp = math.max(1, l.hp) -- yang menghabisi adalah adegan penutupnya
	end
	lapor(armor and "Armor" or "Kena", dmg, balas)
	self:_buyarkan(t, "Tuannya") -- Tuyul yang kena pukul kehilangan kembarannya
	if l.hp <= 0 then
		self:_tumbang(t, now)
		return true
	end
	if id == "Ultimate" then
		self:_sinema(i, now)
		return true
	end
	-- efek susulan: api dan santet (hanya kalau kena telak, tidak lewat tangkisan)
	if g.Bakar then
		l.bakarSampai = now + g.Bakar.Lama
		l.bakarTik = now + Config.Bakar.Jeda
		l.bakarDamage = g.Bakar.Damage
	end
	if g.Luka then -- santet: luka gaib yang terus menguras nyawa, dan postur tidak pulih selama itu
		l.lambatSampai = now + g.Luka.Lama
		l.lukaTik = now + Config.Santet.Jeda
		l.lukaDamage = g.Luka.Damage
	end
	if g.Tinta then
		self:_kabar("Efek", { jenis = "Tinta", i = t, lama = g.Tinta })
	end
	local penuh = self:_tambahPostur(t, g.Postur * Config.Postur.PengaliSaatKena, now)
	if armor then
		self:_status(t)
	elseif penuh and l.state ~= "Pecah" then
		self:_pecah(t, now)
	elseif l.state ~= "Pecah" then
		local berat = g.Dorong >= 13 or g.Damage >= 14
		l.varianKena = l.varianKena == 1 and 2 or 1
		self:_ubah(t, "Kena", berat and "KenaBerat" or "KenaRingan", now, g.Stun * (balas and Config.Balasan.Stun or 1), { varian = l.varianKena, arah = arah })
	else
		self:_status(t)
	end
	self:_status(i)
	return true
end

------------------------------------------------------------------ benda terbang (koin, lembing, roket) dan benda tanam (ranjau)
function Duel:_lempar(i, g, id, ke, now)
	local P = g.Proyektil
	local h = self.cb.hadap(i)
	h = Vector3.new(h.X, 0, h.Z)
	h = h.Magnitude > 0.01 and h.Unit or Vector3.new(0, 0, -1)
	self.nomorBenda += 1
	local b = { nomor = self.nomorBenda, i = i, g = g, id = id, ke = ke, pos = self.cb.posisi(i) + h * (P.Depan or 1.2), arah = h, siap = now + (P.Siap or 0), habis = now + P.Umur }
	if P.Tanam then -- ranjau lama diganti yang baru
		for k = #self.proyektil, 1, -1 do
			local lama = self.proyektil[k]
			if lama.i == i and lama.g.Proyektil.Tanam then
				table.remove(self.proyektil, k)
				self:_kabar("LemparHabis", { nomor = lama.nomor, pos = lama.pos })
			end
		end
	end
	table.insert(self.proyektil, b)
	self:_kabar("Lempar", { nomor = b.nomor, i = i, jenis = P.Jenis, gerak = id, pos = b.pos, arah = h, laju = P.Laju, t0 = now, umur = P.Umur, siap = P.Siap, radius = P.Tanam and P.Radius or nil })
end

function Duel:_langkahBenda(now, dt)
	for k = #self.proyektil, 1, -1 do
		local b = self.proyektil[k]
		if not b then -- semua benda baru saja dibuang karena ultimate kena
			break
		end
		local P = b.g.Proyektil
		local dari = b.pos
		b.pos += b.arah * (P.Laju * dt)
		-- jarak terdekat lawan (dan kembaran lawan) ke lintasan langkah ini
		local function sentuh(titik)
			local d = Vector3.new(titik.X - dari.X, 0, titik.Z - dari.Z)
			local u = math.clamp(d:Dot(b.arah), 0, P.Laju * dt)
			return (d - b.arah * u).Magnitude <= P.Radius
		end
		local t = 3 - b.i
		local l = self.p[t]
		local palsu = self.kembaran[t]
		if now < b.siap then
			continue -- ranjau yang baru ditanam belum aktif
		elseif palsu and sentuh(palsu.pos) then
			table.remove(self.proyektil, k)
			self:_kabar("LemparHabis", { nomor = b.nomor, pos = b.pos, kena = true })
			self:_buyarkan(t, "Dipukul")
		elseif sentuh(self.cb.posisi(t)) and not (l.state == "Elak" and now - l.t0 >= Aturan.elak(l.karakter).KebalMulai and now - l.t0 <= Aturan.elak(l.karakter).KebalSelesai and b.lewat) then
			local arah = b.arah
			if P.Tanam then -- terpental menjauhi ranjaunya
				local d = self.cb.posisi(t) - b.pos
				d = Vector3.new(d.X, 0, d.Z)
				arah = d.Magnitude > 0.6 and d.Unit or arah
			end
			local kena = self:_terapkan(b.i, b.g, b.id, b.ke, now, true, arah, b.pos)
			if kena then
				if self.proyektil[k] == b then
					table.remove(self.proyektil, k)
				end
				self:_kabar("LemparHabis", { nomor = b.nomor, pos = b.pos, kena = true })
			else
				b.lewat = true -- dielak: bendanya terus melaju, dihitung elak sempurna sekali saja
			end
			if self.fase ~= "Main" then
				return
			end
		elseif now >= b.habis then
			table.remove(self.proyektil, k)
			self:_kabar("LemparHabis", { nomor = b.nomor, pos = b.pos })
			if P.Tanam then
				continue -- ranjau yang tidak diinjak hilang begitu saja
			end
			if not b.lewat then
				self:_kabar("Pukulan", { oleh = b.i, i = t, hasil = "Luput", damage = 0, gerak = b.id, ke = b.ke, arah = b.arah, dorong = 0, akhir = true, dari = b.pos })
			end
			self:_meleset(b.i, b.id)
		end
	end
end

------------------------------------------------------------------ kembaran Tuyul
function Duel:_buatKembaran(i, g, now)
	self:_buyarkan(i, "Ganti")
	local pos = self.cb.posisi(i)
	self.nomorBenda += 1
	local k = { nomor = self.nomorBenda, pos = pos, g = g, putar = math.random() < 0.5 and 1 or -1, serang = now + g.Serang, habis = now + g.Habis }
	self.kembaran[i] = k
	self:_kabar("Kembaran", { i = i, muncul = true, nomor = k.nomor, pos = pos, putar = k.putar, serang = k.serang, habis = k.habis, jarak = g.Jarak, t0 = now })
end

function Duel:_buyarkan(i, sebab)
	local k = self.kembaran[i]
	if k then
		self.kembaran[i] = nil
		self:_kabar("Kembaran", { i = i, nomor = k.nomor, pos = k.pos, sebab = sebab })
	end
end

function Duel:_langkahKembaran(now, dt)
	for i, k in pairs(table.clone(self.kembaran)) do
		if not k.sudah then
			Aturan.langkahKembaran(k, self.cb.posisi(i), self.cb.posisi(3 - i), dt, k.g.Jarak)
		end
		if not k.sudah and now >= k.serang then
			k.sudah = true
			local ke = self.cb.posisi(3 - i)
			local d = Vector3.new(ke.X - k.pos.X, 0, ke.Z - k.pos.Z)
			local arah = d.Magnitude > 0.05 and d.Unit or Vector3.new(0, 0, -1)
			self:_terapkan(i, k.g, "Kembaran", 1, now, d.Magnitude <= k.g.Jangkauan, arah, k.pos)
			if self.fase ~= "Main" then
				return
			end
		elseif now >= k.habis then
			self:_buyarkan(i, "Habis")
		end
	end
end

function Duel:_buangBenda()
	for k = #self.proyektil, 1, -1 do
		local b = self.proyektil[k]
		self.proyektil[k] = nil
		self:_kabar("LemparHabis", { nomor = b.nomor, pos = b.pos })
	end
	for i = 1, 2 do
		self:_buyarkan(i, "Habis")
	end
end

------------------------------------------------------------------ adegan penutup ultimate
-- hanya dipanggil dari _terapkan, setelah server memastikan serangan pembukanya masuk
function Duel:_sinema(i, now)
	local f, l = self.p[i], self.p[3 - i]
	local g = Config.Karakter[f.karakter].Serangan.Sinema
	self:_buangBenda()
	f.combo, f.simpan, l.simpan, l.eksekusi = 0, nil, nil, nil
	l.tahanTangkis, l.lepasPada = false, nil
	l.bakarSampai = 0
	l.postur = 0
	self.waktuHabis += g.Lama -- waktu ronde tidak berjalan selama adegan
	self:_ubah(i, "Sinema", "Sinema", now, g.Lama)
	self:_ubah(3 - i, "Korban", "Korban", now, g.Lama)
	self:_kabar("Sinema", { oleh = i, t0 = now, sampai = now + g.Lama, jarak = g.Jarak, habis = self.waktuHabis })
end

function Duel:_langkahSinema(i, now)
	local f, l = self.p[i], self.p[3 - i]
	local g = Config.Karakter[f.karakter].Serangan.Sinema
	while f.hitKe < #g.Kena and now >= f.t0 + g.Kena[f.hitKe + 1] do
		f.hitKe += 1
		local akhir = f.hitKe == #g.Kena
		local dmg = g.Damage[f.hitKe] or 5
		l.hp = math.max(akhir and 0 or 1, l.hp - dmg)
		if not akhir then
			self:_tambahMeter(l, dmg * Config.Meter.PerDamageDiterima)
		end
		self:_kabar("Pukulan", { oleh = i, i = 3 - i, hasil = "Kena", damage = dmg, gerak = "Sinema", ke = f.hitKe, arah = Vector3.zero, dorong = 0, akhir = akhir })
		if l.hp <= 0 then
			self:_tumbang(3 - i, now)
			return
		end
		if akhir and g.Bakar then
			l.bakarSampai, l.bakarTik, l.bakarDamage = f.sampai + g.Bakar.Lama, f.sampai + Config.Bakar.Jeda, g.Bakar.Damage
		end
		self:_status(3 - i)
	end
end

------------------------------------------------------------------ finisher & akhir ronde
function Duel:_eksekusi(i, now)
	local E = Config.Eksekusi
	local f, l = self.p[i], self.p[3 - i]
	f.combo = 0
	f.eksekusi = { ke = 0, tamat = l.hp <= E.Damage }
	self:_ubah(i, "Eksekusi", "Eksekusi", now, E.Lama)
	self:_ubah(3 - i, "Dieksekusi", "Dieksekusi", now, E.Lama)
	self:_kabar("Efek", { jenis = "Eksekusi", i = i, tamat = f.eksekusi.tamat })
end

function Duel:_tumbang(t, now)
	local f, l = self.p[3 - t], self.p[t]
	l.simpan, f.simpan = nil, nil
	if l.state ~= "Dieksekusi" and l.state ~= "Korban" then
		self:_ubah(t, "Kalah", "Kalah", now, 1.5)
	else -- sudah roboh di akhir adegan
		l.id = l.state
		l.state = "Kalah"
		self:_status(t)
	end
	self:_akhiriRonde(3 - t, now)
end

function Duel:_akhiriRonde(pemenang, now)
	self.fase = "Jeda"
	self.pemenangRonde = pemenang
	if pemenang then
		self.p[pemenang].menang += 1
	end
	local tamat = pemenang and self.p[pemenang].menang >= U.RondeMenang
	if not pemenang then -- seri: diulang, tapi seri kedua langsung diputuskan untuk yang sedang unggul supaya duel tidak berlarut
		self.seri = (self.seri or 0) + 1
		local a, b = self.p[1].menang, self.p[2].menang
		if self.seri >= 2 and a ~= b then
			pemenang, tamat = a > b and 1 or 2, true
			self.pemenangRonde = pemenang
		end
	end
	self.faseSampai = now + (tamat and U.JedaTamat or U.JedaAkhir)
	self:_kabar("Ronde", { ronde = self.ronde, fase = "Akhir", pemenang = pemenang, skor = { self.p[1].menang, self.p[2].menang }, tamat = tamat })
	self.tamat = tamat
	self.rayaPada = now + ((self.p[1].state == "Sinema" or self.p[2].state == "Sinema") and 1.2 or 0.9)
	self:_buangBenda()
end

------------------------------------------------------------------ tiap langkah server
function Duel:langkah(now, dt)
	if self.selesai then
		return
	end
	if self.fase == "Siap" then
		if now >= self.faseSampai then
			self.fase = "Main"
			self.waktuHabis = now + U.WaktuRonde
			for i in self.p do
				self:_ubah(i, "Bebas", nil, now, math.huge)
			end
			self:_kabar("Ronde", { ronde = self.ronde, fase = "Main", habis = self.waktuHabis })
		end
		return
	elseif self.fase == "Jeda" then
		local w = self.pemenangRonde
		if self.rayaPada and now >= self.rayaPada then
			self.rayaPada = nil
			for i, f in self.p do
				if f.state ~= "Kalah" then
					self:_ubah(i, "Menang", (i == w) and "Menang" or nil, now, math.huge)
				end
			end
		end
		if now >= self.faseSampai then
			if self.tamat then
				self.selesai = true
				self.fase = "Tamat"
				self:_kabar("Tamat", { pemenang = w, skor = { self.p[1].menang, self.p[2].menang } })
			else
				self:_rondeBaru(now)
			end
		end
		return
	end

	self:_langkahBenda(now, dt)
	if self.fase == "Main" then
		self:_langkahKembaran(now, dt)
	end
	if self.fase ~= "Main" then
		return
	end
	for i, f in self.p do
		-- pukulan yang waktunya tiba
		if f.state == "Serang" then
			local g = Aturan.gerak(f.karakter, f.id)
			local id, nomor = f.id, f.nomor
			if g.MunculDetik and not f.sudahMuncul and now >= f.t0 + g.MunculDetik then
				f.sudahMuncul = true
				self:_kabar("Muncul", { i = i })
			end
			while f.nomor == nomor and f.hitKe < #g.Kena and now >= f.t0 + g.Kena[f.hitKe + 1] do
				f.hitKe += 1
				self:_pukul(i, g, id, f.hitKe, now)
				if self.fase ~= "Main" then
					return
				end
			end
		elseif f.state == "Sinema" then
			self:_langkahSinema(i, now)
			if self.fase ~= "Main" then
				return
			end
		elseif f.state == "Eksekusi" and f.eksekusi then
			local E, e, l = Config.Eksekusi, f.eksekusi, self.p[3 - i]
			while e.ke < #E.Kena and now >= f.t0 + E.Kena[e.ke + 1] do
				e.ke += 1
				local akhir = e.ke == #E.Kena
				local dmg = akhir and E.Damage - 2 * math.floor(E.Damage * 0.2) or math.floor(E.Damage * 0.2)
				l.hp = math.max(e.tamat and akhir and 0 or 1, l.hp - dmg)
				if e.tamat and akhir then
					l.hp = 0
				end
				self:_kabar("Pukulan", { oleh = i, i = 3 - i, hasil = "Kena", damage = dmg, gerak = "Eksekusi", ke = e.ke, arah = Vector3.zero, dorong = 0, akhir = akhir })
				if l.hp <= 0 then
					self:_tumbang(3 - i, now)
					return
				end
				self:_status(3 - i)
			end
		end
	end

	for i, f in self.p do
		-- luka santet: sama seperti api, tidak pernah menghabisi
		if now < f.lambatSampai + 0.02 and f.lukaDamage > 0 and now >= f.lukaTik then
			f.lukaTik += Config.Santet.Jeda
			if f.state ~= "Dieksekusi" and f.state ~= "Kalah" and f.state ~= "Korban" and f.state ~= "Sinema" and now >= f.kebalSampai then
				local dmg = math.min(f.lukaDamage, f.hp - 1)
				if dmg > 0 then
					f.hp -= dmg
					self:_kabar("Efek", { jenis = "Luka", i = i, damage = dmg })
					self:_status(i)
				end
			end
		end
		-- terbakar: nyawa berkurang pelan, tapi api tidak pernah menghabisi
		if now < f.bakarSampai and now >= f.bakarTik then
			f.bakarTik += Config.Bakar.Jeda
			if f.state ~= "Dieksekusi" and f.state ~= "Kalah" and f.state ~= "Korban" and f.state ~= "Sinema" and now >= f.kebalSampai then
				local dmg = math.min(f.bakarDamage, f.hp - 1)
				if dmg > 0 then
					f.hp -= dmg
					self:_kabar("Efek", { jenis = "Bakar", i = i, damage = dmg })
					self:_status(i)
				end
			end
		end
		-- keadaan yang habis waktunya
		if now >= f.sampai then
			if f.state == "Dieksekusi" then
				f.postur = Config.Postur.SetelahPecah
				self:_ubah(i, "Bangun", "Bangun", now, 0.75)
				f.kebalSampai = now + 1.1
			elseif f.state == "Korban" then
				self:_ubah(i, "Bangun", "Bangun", now, 0.75)
				f.kebalSampai = now + Config.Ultimate.JedaBangun
			elseif f.state == "Pecah" then
				f.postur = Config.Postur.SetelahPecah
				self:_ubah(i, "Bebas", nil, now, math.huge)
				f.kebalSampai = now + 0.35
			elseif f.state ~= "Bebas" and f.state ~= "Tangkis" then
				f.eksekusi = nil
				self:_ubah(i, "Bebas", nil, now, math.huge)
			end
		end
		if f.state == "Tangkis" and f.lepasPada and now >= f.lepasPada and not f.tahanTangkis then
			f.lepasPada = nil
			self:_ubah(i, "Bebas", nil, now, math.huge)
		end
		-- input tersimpan
		local s = f.simpan
		if s then
			if now - s.t > Config.Penyangga then
				f.simpan = nil
			elseif Aturan.boleh(f, s.aksi, now) and not (s.aksi == "Tangkis" and not f.tahanTangkis) then
				self:_jalankan(i, s.aksi, now, now, s)
			end
		elseif f.state == "Bebas" and f.tahanTangkis then
			self:_jalankan(i, "Tangkis", now, now, {})
			f.jendela = 0 -- lanjut menahan F bukan parry baru
		end
		-- postur pulih
		if f.postur > 0 and now >= f.posturDiam and f.state ~= "Pecah" and now >= f.lambatSampai then
			local r = f.state == "Tangkis" and Config.Postur.PulihSaatBlok or Config.Postur.PulihPerDetik
			local lama = f.postur
			f.postur = math.max(0, f.postur - r * (0.5 + 0.5 * f.hp / U.NyawaMaks) * dt)
			if math.floor(lama / 4) ~= math.floor(f.postur / 4) or f.postur == 0 then
				self:_kabar("Postur", { i = i, postur = f.postur })
			end
		end
	end

	if now >= self.waktuHabis and self.p[1].state ~= "Sinema" and self.p[2].state ~= "Sinema" then
		local a, b = self.p[1].hp, self.p[2].hp
		for i, f in self.p do
			f.simpan = nil
			self:_ubah(i, "Beku", nil, now, math.huge)
		end
		self:_akhiriRonde(a > b and 1 or b > a and 2 or nil, now)
	end
end

function Duel:menyerah(i, now) -- pemain keluar
	if not self.selesai then
		self.selesai = true
		self.fase = "Tamat"
		self:_kabar("Tamat", { pemenang = 3 - i, keluar = true, skor = { self.p[1].menang, self.p[2].menang } })
	end
end

return Duel
