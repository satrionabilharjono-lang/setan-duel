--!nonstrict
--[[ BOT — lawan komputer. Memakai pintu yang sama dengan pemain (duel:minta), jadi tidak curang. ]]
local Config = require(script.Parent.Config)
local Aturan = require(script.Parent.Aturan)
local Bot = {}
Bot.__index = Bot

local function acak(a, b)
	return a + math.random() * (b - a)
end

function Bot.baru(duel, i, tingkat)
	return setmetatable({
		duel = duel, i = i, t = type(tingkat) == "table" and tingkat or Config.Bot.Tingkat[tingkat] or Config.Bot.Tingkat.Sedang, -- tabel = gaya Penunggu Arena
		nomorLihat = -1, rencana = {}, pikir = 0, putar = 1, gantiPutar = 0, sisaCombo = 0, jarakIdeal = 7,
	}, Bot)
end

function Bot:_rencanakan(aksi, pada, info)
	table.insert(self.rencana, { aksi = aksi, pada = pada, info = info })
end

-- mengembalikan arah jalan (dunia) + laju
function Bot:langkah(now, posSaya, posLawan)
	local duel, i, T = self.duel, self.i, self.t
	local f, l = duel.p[i], duel.p[3 - i]
	if duel.fase ~= "Main" then
		table.clear(self.rencana)
		self.pikir = now + acak(0.3, 0.8)
		return Vector3.zero, 0
	end
	local d = Vector3.new(posLawan.X - posSaya.X, 0, posLawan.Z - posSaya.Z)
	local jarak = d.Magnitude
	local ke = jarak > 0.05 and d / jarak or Vector3.new(0, 0, -1)
	local kanan = Vector3.new(-ke.Z, 0, ke.X)

	-- membaca serangan lawan (sekali per serangan)
	if l.nomor ~= self.nomorLihat then
		self.nomorLihat = l.nomor
		if l.state == "Serang" then
			local g = Aturan.gerak(l.karakter, l.id)
			local datang = l.t0 + g.Kena[1]
			local sempat = datang - now
			if not g.Kembaran and not (g.Proyektil and g.Proyektil.Tanam) and jarak <= g.Jangkauan + (g.Maju or 0) + 2 and sempat > T.Reaksi * acak(0.55, 1.0) then
				local r = math.random()
				if g.Proyektil then
					datang += math.max(jarak - 2, 0) / g.Proyektil.Laju
				end
				if g.BisaBlok == false or (g.BisaParry == false and r < 0.5) then
					if math.random() < T.PeluangElak * 2.6 then
						local arah = math.random() < 0.5 and -ke or kanan * (math.random() < 0.5 and 1 or -1)
						self:_rencanakan("Elak", datang - acak(0.10, 0.22), { arah = arah })
					end
				elseif g.BisaParry ~= false and r < T.PeluangParry then
					self:_rencanakan("Tangkis", datang - acak(0.02, 0.17))
					self:_rencanakan("Lepas", datang + acak(0.12, 0.3))
				elseif r < T.PeluangParry + T.PeluangBlok then
					self:_rencanakan("Tangkis", datang - acak(0.24, 0.32))
					self:_rencanakan("Lepas", datang + acak(0.25, 0.6))
				elseif r < T.PeluangParry + T.PeluangBlok + T.PeluangElak then
					local arah = math.random() < 0.45 and -ke or kanan * (math.random() < 0.5 and 1 or -1)
					self:_rencanakan("Elak", datang - acak(0.08, 0.25), { arah = arah })
				end
			end
		elseif l.state == "Terpental" then
			self.pikir = now + acak(0.08, 0.2) -- balas!
			self.sisaCombo = 3
		end
	end
	-- kembaran Tuyul menyerang dari sisi lain: tidak bisa ditangkis dari depan, jadi dielak saat ia hendak mencakar
	local kembar = duel.kembaran[3 - i]
	if kembar and kembar.nomor ~= self.kembarLihat then
		self.kembarLihat = kembar.nomor
		if math.random() < T.PeluangElak * 2.4 then
			self:_rencanakan("Elak", kembar.serang - acak(0.06, 0.2), { arah = kanan * (math.random() < 0.5 and 1 or -1) })
		end
	end
	for k = #self.rencana, 1, -1 do
		local r = self.rencana[k]
		if now >= r.pada then
			table.remove(self.rencana, k)
			duel:minta(i, r.aksi, now, r.info)
		end
	end

	-- menyerang
	if now >= self.pikir and (f.state == "Bebas" or (f.state == "Serang" and Aturan.boleh(f, "Ringan", now))) then
		local S = Config.Karakter[f.karakter].Serangan
		if l.state == "Pecah" then
			if jarak <= Config.Eksekusi.Jarak - 0.5 then
				duel:minta(i, "Berat", now)
			end
			self.pikir = now + 0.12
		elseif Aturan.boleh(f, "Ultimate", now) and l.state ~= "Dieksekusi" and jarak < S.Ultimate.Jangkauan + S.Ultimate.Maju * 0.75 - 0.5
			and math.random() < ((l.state == "Kena" or l.state == "Terpental" or l.state == "Serang") and 0.25 + T.Agresif * 0.5 or 0.02 + T.Agresif * 0.05) then
			duel:minta(i, "Ultimate", now)
			self.pikir = now + 1
		elseif S.Berat.Proyektil and jarak > 7.5 and jarak < 20 and math.random() < 0.03 + T.Agresif * 0.10 then
			duel:minta(i, "Berat", now)
			self.pikir = now + acak(0.9, 1.7) * (1.4 - T.Agresif)
		elseif now >= f.jurusSiap and jarak < S.Jurus.Jangkauan + S.Jurus.Maju * 0.8 and jarak > 4 and math.random() < 0.06 + T.Agresif * 0.12 then
			duel:minta(i, "Jurus", now)
			self.pikir = now + 0.8
		elseif self.sisaCombo > 0 and jarak <= 7.5 then
			duel:minta(i, "Ringan", now)
			self.sisaCombo -= 1
			self.pikir = now + (self.sisaCombo > 0 and 0.05 or acak(0.5, 1.3) * (1.4 - T.Agresif))
		elseif jarak <= 8 and math.random() < T.Agresif * 0.5 then
			if math.random() < 0.28 then
				duel:minta(i, "Berat", now)
				self.pikir = now + acak(0.9, 1.6) * (1.4 - T.Agresif)
			else
				self.sisaCombo = math.random(1, 3)
				self.pikir = now
			end
		else
			self.pikir = now + acak(0.10, 0.25)
		end
	end

	-- jalan: mendekat, mengitari, menjaga jarak
	if now >= self.gantiPutar then
		self.gantiPutar = now + acak(0.9, 2.4)
		self.putar = math.random() < 0.5 and 1 or -1
		if math.random() < 0.25 then
			self.putar = 0
		end
		self.jarakIdeal = acak(5.5, 9.5) - T.Agresif * 2 + (T.Jarak or 0)
	end
	local ideal = (self.sisaCombo > 0 or l.state == "Pecah" or l.state == "Terpental") and 4.2 or self.jarakIdeal
	local maju = math.clamp((jarak - ideal) / 3, -1, 1)
	local arah = ke * maju + kanan * self.putar * (math.abs(maju) > 0.8 and 0.25 or 0.75)
	-- ranjau lawan di dekatnya: bot yang jeli mengitarinya, yang lengah menginjaknya
	for _, b in duel.proyektil do
		if b.i ~= i and b.g.Proyektil.Tanam then
			if b.nomor ~= self.ranjauLihat then
				self.ranjauLihat, self.awas = b.nomor, math.random() < 0.25 + T.PeluangElak * 1.6
			end
			local r = Vector3.new(posSaya.X - b.pos.X, 0, posSaya.Z - b.pos.Z)
			if self.awas and r.Magnitude > 0.05 and r.Magnitude < b.g.Proyektil.Radius + 2.2 then
				arah += r.Unit * 1.3
			end
		end
	end
	if arah.Magnitude < 0.15 then
		return Vector3.zero, 0
	end
	arah = arah.Unit
	return arah, Aturan.laju(f.karakter, f.state, arah:Dot(ke)) * Aturan.lambat(f, now)
end

return Bot
