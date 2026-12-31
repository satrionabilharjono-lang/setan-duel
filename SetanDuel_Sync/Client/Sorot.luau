--!nonstrict
--[[
	SOROT — menghitung letak kamera adegan penutup dari daftar potongan di Config (Sinema.Kamera). Isinya hitungan saja, tanpa menyentuh layar.
	Kamera mengikuti badan yang sedang terbang atau terlempar, bergerak halus di dalam tiap potongan, dan sedikit "bernapas" seperti dipegang tangan.
	k = { lantai, pusat, radius, a, b = letak kaki kedua petarung, pa, pb = pinggangnya saat ini, kepala = kepala penyerang, ha, hb = tinggi badan, benda = { Naga, Pesawat } }
]]
local V3 = Vector3.new
local sin, cos, rad, exp = math.sin, math.cos, math.rad, math.exp
local ATAS = Vector3.yAxis
local Sorot = {}
Sorot.__index = Sorot

function Sorot.baru(daftar, lama)
	return setmetatable({ daftar = daftar, lama = lama, fokus = {}, waktu = nil }, Sorot)
end

local function halus(u)
	u = math.clamp(u, 0, 1)
	return u * u * u * (u * (6 * u - 15) + 10)
end

function Sorot:_potongan(n, t, dt, k) -- satu potongan pada detik t -> letak, titik pandang, fov, miring
	local s = self.daftar[n]
	local sejak = t - s.t * self.lama
	local jeda = V3(k.b.X - k.a.X, 0, k.b.Z - k.a.Z)
	local ke = jeda.Magnitude > 0.1 and jeda.Unit or V3(0, 0, -1)
	local kanan = V3(-ke.Z, 0, ke.X)
	local lihat = s.lihat
	local dasar, tatap
	local pa = V3(k.pa.X, math.max(k.pa.Y, k.lantai + k.ha * 0.3), k.pa.Z) -- yang masuk ke dalam tanah tidak diikuti sampai ke bawah
	if lihat == "Korban" then
		dasar = k.pb + ATAS * (k.hb * 0.05)
	elseif lihat == "Wajah" then
		dasar = k.kepala + ATAS * (s.angkat or 0)
	elseif lihat == "Tengah" then
		dasar = (pa + k.pb) / 2 + ATAS * (math.max(k.ha, k.hb) * 0.06)
	elseif lihat == "Ledakan" then
		dasar = V3(k.b.X, k.lantai + 8, k.b.Z)
	elseif lihat == "Langit" then -- mendongak, lalu mengikuti benda yang jatuh sampai ke korban
		dasar = V3((k.a.X + k.b.X) / 2, k.lantai + k.ha * 0.56, (k.a.Z + k.b.Z) / 2)
		local habis = (self.daftar[n + 1] and self.daftar[n + 1].t or 1) * self.lama - s.t * self.lama
		tatap = V3(k.b.X, k.lantai + 2.5 + 17 * (1 - math.clamp(sejak / habis, 0, 1) ^ 1.8), k.b.Z)
	else -- Serang, Atas, dan benda (Naga, Pesawat): kameranya di dekat penyerang
		dasar = pa + ATAS * (k.ha * 0.22)
		if lihat == "Atas" then
			tatap = pa + ke * 3 + ATAS * (7 + 1.2 * sejak)
		elseif lihat ~= "Serang" then
			tatap = k.benda and k.benda[lihat] or dasar + ATAS * 6
		end
	end
	-- titik pandang menyusul sasarannya, jadi gerakan mendadak tidak membuat kamera tersentak
	local f = self.fokus[n]
	if not f then
		f = { dasar = dasar, tatap = tatap or dasar }
		self.fokus[n] = f
	else
		f.dasar = f.dasar:Lerp(dasar, 1 - exp(-11 * dt))
		f.tatap = f.tatap:Lerp(tatap or dasar, 1 - exp(-(tatap and 7 or 16) * dt))
	end
	local sudut = rad(s.sudut + (s.putar or 0) * sejak) * (k.sisi or 1)
	local jarak = math.max(s.jarak - (s.maju or 0) * sejak, 2.8)
	local pos = f.dasar + (kanan * sin(sudut) - ke * cos(sudut)) * jarak + ATAS * (s.tinggi + (s.naik or 0) * sejak)
	local panjang = (self.daftar[n + 1] and self.daftar[n + 1].t or 1) * self.lama - s.t * self.lama
	local fov = s.fov + ((s.keFov or s.fov) - s.fov) * halus(sejak / math.max(panjang, 0.1)) + (s.halus and 0 or 3.5 * exp(-9 * sejak))
	return pos, tatap and f.tatap or f.dasar, fov, rad((s.gulir or 0) * (0.55 + 0.45 * halus(sejak / 0.9))) * (k.sisi or 1)
end

function Sorot:letak(t, k) -- -> letak, titik pandang, fov, miring (radian)
	local dt = math.clamp(self.waktu and t - self.waktu or 0, 0, 0.1)
	self.waktu = t
	local n = 1
	for i, s in self.daftar do
		if t >= s.t * self.lama then
			n = i
		end
	end
	local pos, lihat, fov, gulir = self:_potongan(n, t, dt, k)
	local s = self.daftar[n]
	local sejak = t - s.t * self.lama
	if n > 1 and s.halus and sejak < s.halus then
		local p2, l2, f2, g2 = self:_potongan(n - 1, t, dt, k)
		local u = halus(sejak / s.halus)
		pos, lihat, fov, gulir = p2:Lerp(pos, u), l2:Lerp(lihat, u), f2 + (fov - f2) * u, g2 + (gulir - g2) * u
	end
	-- goyangan tangan yang sangat halus
	pos += V3(math.noise(t * 0.9, 3.1), math.noise(7.7, t * 0.8), math.noise(t * 0.85, 11.3)) * 0.28
	-- tetap di dalam arena dan di atas tanah
	local r = V3(pos.X - k.pusat.X, 0, pos.Z - k.pusat.Z)
	if r.Magnitude > k.radius then
		pos -= r.Unit * (r.Magnitude - k.radius)
	end
	pos = V3(pos.X, math.max(pos.Y, k.lantai + 0.9), pos.Z)
	return pos, lihat, fov, gulir
end

return Sorot
