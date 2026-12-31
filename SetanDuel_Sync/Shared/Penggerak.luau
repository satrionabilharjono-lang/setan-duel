--!nonstrict
--[[
	PENGGERAK — menggerakkan badan fisik (jalan, menerjang, mengelak, terdorong, menghadap lawan).
	Dipakai client untuk pemain sendiri dan server untuk bot. Terjangan dihitung sebagai laju jalan Humanoid,
	jadi tidak ada BodyMover yang saling tarik-menarik.
]]
local Config = require(script.Parent.Config)
local Aturan = require(script.Parent.Aturan)
local Penggerak = {}
Penggerak.__index = Penggerak

local function datar(v)
	return Vector3.new(v.X, 0, v.Z)
end

function Penggerak.baru(badan, pusat)
	local self = setmetatable({}, Penggerak)
	self.pusat = pusat
	self.badan = badan
	self.root = badan:WaitForChild("HumanoidRootPart")
	self.hum = badan:WaitForChild("Humanoid")
	self.putar = self.root:WaitForChild("Hadap")
	self.dorongan = nil
	self.rapat = Config.Badan.JarakRapat
	local l = datar(self.root.CFrame.LookVector)
	self.hadap = l.Magnitude > 0.01 and l.Unit or Vector3.new(0, 0, -1)
	return self
end

-- karakter lebar (Genderuwo) butuh jarak lebih supaya tubuhnya tidak menembus lawan
function Penggerak:aturRapat(a, b)
	self.rapat = Config.Badan.JarakRapat + (Config.Karakter[a].Lebar or 0) + (Config.Karakter[b].Lebar or 0)
end

function Penggerak:dorong(arah, jarak, lama, now)
	if arah.Magnitude > 0.01 and jarak ~= 0 then -- jarak negatif = ditarik mendekat
		self.dorongan = { arah = datar(arah).Unit, jarak = jarak, t0 = now, lama = lama }
	end
end

function Penggerak:pindah(cf)
	self.dorongan = nil
	self.root.CFrame = cf
	self.root.AssemblyLinearVelocity = Vector3.zero
	self.hadap = datar(cf.LookVector).Unit
	self.putar.CFrame = CFrame.lookAlong(Vector3.zero, self.hadap)
end

--[[ f = keadaan petarung (state, id, t0, arah, karakter)
	arahJalan = vektor dunia 0..1, target = posisi lawan (atau nil), kunci = menghadap lawan terus ]]
function Penggerak:langkah(dt, now, f, arahJalan, target, kunci)
	local pos = self.root.Position
	local ke = target and datar(target - pos) or nil
	local jarak = ke and ke.Magnitude or math.huge
	local keArah = ke and jarak > 0.05 and ke / jarak or self.hadap
	local v = Vector3.zero
	local bolehPutar = true
	local s = f.state

	if s == "Bebas" or s == "Tangkis" then
		local a = datar(arahJalan)
		if a.Magnitude > 0.05 then
			local depan = kunci and a.Unit:Dot(keArah) or 1
			v = a * (Aturan.laju(f.karakter, s, depan) * (self.denyut or 1) * Aturan.lambat(f, now))
			if not kunci then
				self.hadap = a.Unit
			end
		end
	elseif s == "Serang" then
		local g = Aturan.gerak(f.karakter, f.id)
		if g then
			local t = now - f.t0
			local n = #g.Kena
			bolehPutar = t < g.Kena[1] * 0.92 or (n > 1 and t < g.Kena[n])
			if g.Maju and g.Maju > 0 and jarak > self.rapat then
				for k = 1, n do
					local akhir = g.Kena[k]
					local mulai = math.max(k > 1 and g.Kena[k - 1] or 0, akhir - math.max(0.2, akhir * 0.62))
					if t >= mulai and t < akhir then
						local u = (t - mulai) / (akhir - mulai)
						local laju = g.Maju / n / (akhir - mulai) * 1.5 * (1 - (2 * u - 1) ^ 2)
						v = keArah * math.min(laju, (jarak - self.rapat) / math.max(dt, 1 / 60))
						break
					end
				end
			end
		end
	elseif s == "Elak" then
		local t = now - f.t0
		local E = Aturan.elak(f.karakter)
		local L = E.Lama
		if t < L then
			local u = math.clamp(t / L, 0, 1)
			local arah = f.arah and datar(f.arah) or -self.hadap
			if arah.Magnitude > 0.01 then
				v = arah.Unit * (E.Jarak / L * 2 * (1 - u) ^ 1.0)
				if arah.Unit:Dot(keArah) > 0.5 and jarak < self.rapat + 0.4 then
					v = Vector3.zero -- jangan menembus lawan
				end
			end
		end
	elseif s == "Eksekusi" then
		if jarak > 4.2 then
			v = keArah * math.min(26, (jarak - 4.2) / 0.12)
		elseif jarak < 3.7 then
			v = -keArah * 8
		end
	elseif s == "Sinema" or s == "Korban" then
		bolehPutar = false -- letak kedua badan sudah diatur server di awal adegan
	elseif s == "Kalah" or s == "Beku" then
		bolehPutar = s == "Beku"
	end

	local d = self.dorongan
	if d then
		local u = (now - d.t0) / d.lama
		if u >= 1 then
			self.dorongan = nil
		elseif u >= 0 then
			local laju = d.jarak / d.lama * 2 * (1 - u)
			if laju < 0 and jarak < self.rapat + 0.6 then
				laju = 0 -- ditarik sampai di depan lawan, tidak menembusnya
			end
			v += d.arah * laju
		end
	end
	-- pemisah halus supaya badan tidak saling tembus
	if jarak < self.rapat - 0.4 and s ~= "Kalah" and s ~= "Dieksekusi" and s ~= "Sinema" and s ~= "Korban" then
		v -= keArah * (math.min((self.rapat - 0.4 - jarak) * 9, 14))
	end

	-- batas arena: laju ke luar direm halus, jadi mustahil keluar walau terdorong atau mengelak ke pagar.
	-- Remnya harus lembut (REM kecil): badan butuh waktu untuk berhenti, dan rem yang keras membuatnya memantul keluar-masuk
	-- dengan cepat di tepi arena, sehingga kakinya tampak ngebut saat mundur.
	if self.pusat then
		local keluar = datar(pos - self.pusat)
		local r = keluar.Magnitude
		local batas = Config.Umum.RadiusArena - Config.Umum.JarakPagar
		if r > 1 then
			local n = keluar / r
			local kini = v:Dot(n)
			local rem = 8 + 14 * math.clamp((kini - 13) / 20, 0, 1) -- terpental atau mengelak: baru direm saat sudah dekat tepi
			local boleh = math.max((batas - r) * rem, -12)
			if kini > boleh then
				local asal = math.max(v.Magnitude, 4)
				v += n * (boleh - kini)
				if v.Magnitude > asal then -- ditahan tepi tidak boleh membuat jalannya lebih cepat
					v = v.Unit * asal
				end
			end
		end
	end

	local laju = v.Magnitude
	self.hum.WalkSpeed = laju
	self.hum:Move(laju > 0.05 and v / laju or Vector3.zero, false)

	if kunci and ke and bolehPutar and s ~= "Elak" and s ~= "Kalah" then
		self.hadap = keArah
	end
	self.putar.CFrame = CFrame.lookAlong(Vector3.zero, self.hadap)
	self.kecepatan = v
end

return Penggerak
