--!nonstrict
--[[
	LATIHAN — tutorial untuk pemain baru: duel dengan boneka latihan yang tidak bisa menang, dibagi menjadi langkah-langkah pendek.
	Langkah maju hanya kalau pemainnya benar-benar melakukan gerakannya; server yang menilai. Tidak ada koin dan tidak masuk catatan menang.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Aturan = require(Shared.Aturan)
local Latihan = {}
Latihan.__index = Latihan

local LANGKAH = { -- urutannya sama dengan tulisan di client/Tutorial
	{ id = "Gerak", butuh = 1 }, { id = "Ringan", butuh = 3 }, { id = "Berat", butuh = 1 }, { id = "Tangkis", butuh = 2 }, { id = "Elak", butuh = 1 }, { id = "Jurus", butuh = 1 }, { id = "Ultimate", butuh = 1 },
}

function Latihan.baru(laga)
	return setmetatable({ laga = laga, ke = 0, maju = 0, jarak = 0, serangPada = 0, tunda = nil, usai = nil }, Latihan)
end
function Latihan:_kirim(selesai)
	local L = LANGKAH[self.ke]
	self.laga.remote:FireClient(self.laga.peserta[1].pemain, "Latihan", { ke = self.ke, dari = #LANGKAH, id = L and L.id, maju = self.maju, butuh = L and L.butuh, selesai = selesai })
end
function Latihan:_berikut(now)
	self.ke += 1
	self.maju, self.jarak = 0, 0
	self.serangPada = now + 1.6
	self:_kirim(self.ke > #LANGKAH)
	if self.ke > #LANGKAH then
		self.usai = now + 3.4
	end
end
function Latihan:_catat(n)
	local L = LANGKAH[self.ke]
	if not L or self.tunda then
		return
	end
	self.maju = math.min(self.maju + (n or 1), L.butuh)
	self:_kirim()
	if self.maju >= L.butuh then
		self.tunda = workspace:GetServerTimeNow() + 0.9 -- jeda sebentar supaya centangnya sempat terlihat
	end
end
function Latihan:kabar(nama, d) -- dipanggil untuk setiap kejadian di duel
	local L = LANGKAH[self.ke]
	if not L then
		return
	end
	if nama == "Pukulan" and d.oleh == 1 and d.hasil == "Kena" then
		if L.id == "Ringan" and string.sub(d.gerak, 1, 6) == "Ringan" or L.id == "Berat" and d.gerak == "Berat" then
			self:_catat()
		elseif L.id == "Ultimate" and d.gerak == "Sinema" and d.akhir then
			self:_catat()
		end
	elseif nama == "Pukulan" and d.i == 1 and L.id == "Tangkis" and (d.hasil == "Blok" or d.hasil == "Parry") then
		self:_catat()
	elseif nama == "Status" and d.i == 1 then
		if L.id == "Elak" and d.state == "Elak" or L.id == "Jurus" and d.state == "Serang" and d.id == "Jurus" and d.t0 ~= self.jurusT0 then
			self.jurusT0 = d.t0
			self:_catat()
		end
	end
end
-- boneka latihan: mendekat pelan, dan hanya memukul saat pelajaran menangkis dan mengelak. -> arah, laju
function Latihan:bot(now, a, b)
	local duel = self.laga.duel
	local f, L = duel.p[2], LANGKAH[self.ke]
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if duel.fase ~= "Main" or f.state ~= "Bebas" or d.Magnitude < 0.05 then
		return Vector3.zero, 0
	end
	local menyerang = L ~= nil and (L.id == "Tangkis" or L.id == "Elak") and not self.tunda
	local dekat = menyerang and 4.6 or 7.5
	if menyerang and d.Magnitude <= 6.2 and now >= self.serangPada then
		self.serangPada = now + 2.3
		duel:minta(2, "Ringan", now)
		return Vector3.zero, 0
	end
	if d.Magnitude <= dekat then
		return Vector3.zero, 0
	end
	return d.Unit, Aturan.laju(f.karakter, f.state, 1) * 0.55
end
function Latihan:langkah(now, dt)
	local duel = self.laga.duel
	if duel.fase ~= "Main" then
		return
	end
	if self.ke == 0 then
		self:_berikut(now)
	end
	duel.waktuHabis = now + Config.Umum.WaktuRonde -- waktunya tidak pernah habis
	for i, f in duel.p do -- dan tidak ada yang bisa tumbang
		if f.hp < 60 and f.state ~= "Korban" and f.state ~= "Dieksekusi" then
			f.hp = Config.Umum.NyawaMaks
			duel:_status(i)
		elseif f.hp < 36 then
			f.hp = 36
		end
		if f.postur > 60 then
			f.postur = 20
		end
	end
	local p = duel.p[1]
	local L = LANGKAH[self.ke]
	if L and L.id == "Gerak" then
		local pos = self.laga.badan[1].HumanoidRootPart.Position
		if self.posLama and p.state == "Bebas" then
			self.jarak += math.min((pos - self.posLama).Magnitude, 2)
			if self.jarak > 14 and self.maju == 0 then
				self:_catat()
			end
		end
		self.posLama = pos
	elseif L and L.id == "Jurus" and p.jurusSiap > now + 1 and self.maju == 0 then
		p.jurusSiap = now
		duel:_status(1)
	elseif L and L.id == "Ultimate" and self.maju == 0 and p.state == "Bebas" and p.meter < Config.Umum.MeterMaks then
		p.ultiPakai, p.meter = 0, Config.Umum.MeterMaks -- meter langsung penuh, dan boleh diulang kalau meleset
		duel:_status(1)
	end
	if self.tunda and now >= self.tunda and p.state ~= "Sinema" then
		self.tunda = nil
		self:_berikut(now)
	end
	if self.usai and now >= self.usai then
		self.usai = nil
		self.laga:tutupLatihan()
	end
end

return Latihan
