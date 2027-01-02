--!nonstrict
-- LAGA — satu pertandingan: arena, dua badan, wasit (Duel), bot bila perlu, dan kabar ke pemain.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Duel = require(Shared.Duel)
local Bot = require(Shared.Bot)
local Penggerak = require(Shared.Penggerak)
local Badan = require(script.Parent.Badan)
local Latihan = require(script.Parent.Latihan)

local Laga = {}
Laga.__index = Laga

-- peserta: { {pemain = Player?, karakter = "Pocong", nama = "...", tingkat = "Sedang"}, {...} }
-- opsi: { peta = "Candi", hadiah = fn(pemain, info), saatPulang = fn(pemain), saatSkor = fn(laga) }
function Laga.baru(peserta, kabarRemote, saatSelesai, opsi)
	local self = setmetatable({}, Laga)
	self.peserta = peserta
	self.remote = kabarRemote
	self.saatSelesai = saatSelesai
	self.opsi = opsi or {}
	self.peta = Config.Peta[self.opsi.peta] and self.opsi.peta or "Candi"
	self.mulaiPada = os.clock()
	self.penonton = {}
	-- Match di arena yang sama boleh berjalan bersamaan. Badan fisik tidak terlihat dan tidak saling tabrak, dan tiap client
	-- hanya menggambar wujud match-nya sendiri. Jadi 20 match pun memori arenanya tetap satu.
	self.pusat = workspace:WaitForChild(Config.Peta[self.peta].Folder):WaitForChild("Pusat").Position
	self.badan, self.gerak, self.bot, self.sah = {}, {}, {}, {}
	for i, p in peserta do
		local b = Badan.baru(p.karakter, p.nama, self:_awal(i), workspace)
		self.badan[i] = b
		if p.pemain then
			p.pemain.Character = b
			b.HumanoidRootPart:SetNetworkOwner(p.pemain)
		else
			b.HumanoidRootPart:SetNetworkOwner(nil)
			self.gerak[i] = Penggerak.baru(b, self.pusat)
			self.gerak[i]:aturRapat(peserta[1].karakter, peserta[2].karakter)
		end
	end
	for i, p in peserta do
		if p.pemain then
			self.remote:FireClient(p.pemain, "Laga", {
				saya = i, peta = self.peta, masuk = Config.Masuk.Aktif, duaPemain = peserta[1].pemain ~= nil and peserta[2].pemain ~= nil, badan = self.badan, pusat = self.pusat,
				karakter = { peserta[1].karakter, peserta[2].karakter }, nama = { peserta[1].nama, peserta[2].nama },
			})
		end
	end
	local function akar(i)
		return self.badan[i].HumanoidRootPart
	end
	self.duel = Duel.baru(peserta[1].karakter, peserta[2].karakter, {
		posisi = function(i) return self.sah[i] or akar(i).Position end,
		hadap = function(i) return akar(i).CFrame.LookVector end,
		kabar = function(n, d) self:_kabar(n, d) end,
	}, workspace:GetServerTimeNow())
	for i, p in peserta do
		if not p.pemain then
			self.bot[i] = Bot.baru(self.duel, i, p.gaya or p.tingkat)
		end
	end
	self.latihan = self.opsi.latihan and Latihan.baru(self) or nil
	self.putus = RunService.PreSimulation:Connect(function(dt)
		self:_langkah(dt)
	end)
	return self
end

--[[ POSISI SAH — badan pemain digerakkan komputernya sendiri, jadi letaknya bisa dipalsukan. Wasit memakai letak yang
	mengejar badan itu dengan kecepatan paling tinggi yang masuk akal: lompatan curang tidak langsung dianggap sampai,
	sedangkan jaringan yang tersendat hanya tertinggal sepersekian detik. ]]
local LAJU_SAH, LONGGAR = 95, 3
function Laga:_periksaPosisi(dt)
	for i, p in self.peserta do
		local a = self.badan[i]:FindFirstChild("HumanoidRootPart")
		if a and p.pemain then
			local asli = a.Position
			local r = Vector3.new(asli.X - self.pusat.X, 0, asli.Z - self.pusat.Z)
			if r.Magnitude > Config.Umum.RadiusArena then
				r = r.Unit * Config.Umum.RadiusArena
			end
			asli = Vector3.new(self.pusat.X + r.X, math.clamp(asli.Y, self.pusat.Y, self.pusat.Y + 8), self.pusat.Z + r.Z)
			local lama = self.sah[i]
			local beda = lama and asli - lama
			if not lama or beda.Magnitude <= LONGGAR + LAJU_SAH * dt or os.clock() < (self.pindahSah or 0) then
				self.sah[i] = asli
			else
				self.sah[i] = lama + beda.Unit * LAJU_SAH * dt
			end
		end
	end
end

function Laga:_awal(i)
	local z = (i == 1 and 0.5 or -0.5) * Config.Umum.JarakMulai
	local pos = self.pusat + Vector3.new(0, Badan.tinggi(), z)
	return CFrame.lookAt(pos, self.pusat + Vector3.new(0, Badan.tinggi(), 0))
end

function Laga:_kabar(nama, data)
	if self.latihan then
		self.latihan:kabar(nama, data)
	end
	local now = workspace:GetServerTimeNow()
	if nama == "Muncul" or nama == "Sinema" or (nama == "Ronde" and data.fase == "Siap") then
		self.pindahSah = os.clock() + 1.2 -- petarung memang dipindahkan oleh permainan
	end
	if nama == "Ronde" and data.fase == "Siap" then
		self.usaiSinema = nil
	end
	if nama == "Ronde" and data.fase == "Siap" and data.ronde > 1 then
		-- kembali ke titik awal; pemain memindahkan badannya sendiri, bot dipindah server
		data.awal = { self:_awal(1), self:_awal(2) }
		for i, g in self.gerak do
			g:pindah(data.awal[i])
		end
	elseif nama == "Pukulan" and self.gerak[data.i] and data.dorong ~= 0 and (data.hasil == "Kena" or data.hasil == "Blok") then
		local k = data.hasil == "Blok" and 0.5 or 1
		self.gerak[data.i]:dorong(data.arah, data.dorong * Config.Rasa.JarakDorong * k, Config.Rasa.LamaDorong, now)
	elseif nama == "Muncul" then
		local t = self.badan[3 - data.i].HumanoidRootPart.CFrame
		local l = Vector3.new(t.LookVector.X, 0, t.LookVector.Z)
		l = l.Magnitude > 0.01 and l.Unit or Vector3.new(0, 0, -1)
		local pos = t.Position - l * 4.4
		local r = Vector3.new(pos.X - self.pusat.X, 0, pos.Z - self.pusat.Z)
		if r.Magnitude > Config.Umum.RadiusArena - 3 then -- jangan sampai keluar arena
			pos = t.Position + l * 4.4
		end
		pos = Vector3.new(pos.X, self.pusat.Y + Badan.tinggi(), pos.Z)
		data.cf = CFrame.lookAt(pos, Vector3.new(t.Position.X, pos.Y, t.Position.Z))
		if self.gerak[data.i] then
			self.gerak[data.i]:pindah(data.cf)
		end
	elseif nama == "Sinema" then
		data.cf = self:_letakSinema(data.oleh, data.jarak)
		data.jatuh = self:_letakJatuh(data.oleh, data.cf)
		self.usaiSinema = { t = data.sampai - 0.12, i = 3 - data.oleh, cf = data.jatuh }
		for i, g in self.gerak do -- bot dipindah server; pemain memindahkan badannya sendiri
			g:pindah(data.cf[i])
		end
	elseif nama == "Tamat" and not data.keluar then
		data.ulang = self:semuaMauUlang()
	end
	if nama == "Pukulan" then -- hitungan untuk misi harian
		self.stat = self.stat or { { Kena = 0, Parry = 0, Ulti = 0, Damage = 0 }, { Kena = 0, Parry = 0, Ulti = 0, Damage = 0 } }
		local s = self.stat[data.oleh]
		if data.hasil == "Kena" or data.hasil == "Armor" then
			s.Kena += 1
			s.Ulti += data.gerak == "Ultimate" and 1 or 0
			s.Damage += data.damage or 0
		elseif data.hasil == "Parry" then
			self.stat[data.i].Parry += 1
		end
	end
	if nama == "Ronde" and data.skor then
		self.skor = data.skor
	end
	local usai = (nama == "Ronde" and data.tamat) or (nama == "Tamat" and data.keluar)
	for i, p in self.peserta do
		if p.pemain and not p.pulang then
			local kirim = data
			if usai and not self.dihadiahi and self.opsi.hadiah then
				kirim = table.clone(data)
				kirim.hadiah = self.opsi.hadiah(p.pemain, {
					menang = data.pemenang == i, bot = self.peserta[3 - i].tingkat, ronde = data.skor and data.skor[i] or 0,
					lama = os.clock() - self.mulaiPada, keluar = data.keluar and data.pemenang == i, kabur = data.keluar and data.pemenang ~= i,
					penunggu = self.peserta[3 - i].penunggu, teman = self.opsi.teman, trial = p.trial, karakter = p.karakter, rondeLawan = data.skor and data.skor[3 - i] or 0, stat = self.stat and self.stat[i],
				})
			end
			self.remote:FireClient(p.pemain, nama, kirim)
		end
	end
	if usai then
		self.dihadiahi = true
	end
	for q in self.penonton do
		if q.Parent then
			self.remote:FireClient(q, nama, data)
		end
	end
	if nama == "Ronde" and self.opsi.saatSkor then
		self.opsi.saatSkor(self)
	end
	if nama == "Tamat" then
		task.defer(function()
			self:bubar()
		end)
	end
end

-- tempat korban bangun setelah terpental: lurus menjauhi penyerangnya, berhenti sebelum tepi arena
function Laga:_letakJatuh(oleh, cf)
	local K = Config.Karakter[self.peserta[oleh].karakter]
	local jauh = (K.PentalUlti or K.Serangan.Sinema.Pental or Config.Ultimate.Pental).Jauh
	local b = cf[3 - oleh]
	local ke = -b.LookVector
	local p = Vector3.new(b.X - self.pusat.X, 0, b.Z - self.pusat.Z)
	local R = Config.Umum.RadiusArena - Config.Umum.JarakPagar - 1
	local d = p:Dot(ke) -- jarak ke lingkaran arena sepanjang arah lemparannya
	local batas = -d + math.sqrt(math.max(d * d - p:Dot(p) + R * R, 0))
	return b + ke * math.clamp(jauh, 0, math.max(batas, 0))
end

-- letak kedua petarung selama adegan penutup: berhadapan pas sejauh jarak gerakannya, dan cukup jauh dari pagar supaya kamera leluasa
function Laga:_letakSinema(oleh, jarak)
	local a = self.badan[oleh].HumanoidRootPart
	local b = self.badan[3 - oleh].HumanoidRootPart
	local ke = Vector3.new(b.Position.X - a.Position.X, 0, b.Position.Z - a.Position.Z)
	if ke.Magnitude < 0.3 then
		ke = Vector3.new(a.CFrame.LookVector.X, 0, a.CFrame.LookVector.Z)
	end
	ke = ke.Magnitude > 0.01 and ke.Unit or Vector3.new(0, 0, -1)
	local t = (a.Position + b.Position) / 2 - self.pusat
	t = Vector3.new(t.X, 0, t.Z)
	local batas = Config.Umum.RadiusArena - 8
	if t.Magnitude > batas then
		t = t.Unit * batas
	end
	t += self.pusat + Vector3.new(0, Badan.tinggi(), 0)
	local cf = {}
	cf[oleh] = CFrame.lookAlong(t - ke * (jarak / 2), ke)
	cf[3 - oleh] = CFrame.lookAlong(t + ke * (jarak / 2), -ke)
	return cf
end

-- TANDING ULANG: jalan kalau semua pemain di pertandingan ini setuju saat layar hasil tampil
function Laga:semuaMauUlang()
	local ada = false
	for _, p in self.peserta do
		if p.pemain then
			if p.pergi or not (self.ulang and self.ulang[p.pemain]) then
				return false
			end
			ada = true
		end
	end
	return ada
end
function Laga:mauUlang(pemain)
	if not self.duel or not self.duel.tamat or self.duel.selesai then
		return
	end
	for _, p in self.peserta do
		if p.pulang then
			return
		end
	end
	self.ulang = self.ulang or {}
	if self.ulang[pemain] then
		return
	end
	self.ulang[pemain] = true
	if self:semuaMauUlang() then
		self.duel.faseSampai = math.min(self.duel.faseSampai, workspace:GetServerTimeNow() + 0.45)
	end
	self:_kabar("Ulang", { oleh = pemain.UserId })
end

-- KEMBALI KE LOBI dari layar hasil: pemain ini pulang sekarang, lawannya boleh tetap melihat hasilnya
function Laga:pulang(pemain)
	if not self.duel or not self.duel.tamat or self.duel.selesai then
		return
	end
	local sisa = 0
	for i, p in self.peserta do
		if p.pemain == pemain and not p.pulang then
			p.pulang, p.pergi = true, true
			self.remote:FireClient(pemain, "Tamat", { pulang = true })
			local a = self.badan[i]:FindFirstChild("HumanoidRootPart")
			if a then
				a.Anchored = true -- badannya tetap berdiri sampai lawannya selesai melihat hasil
			end
			task.delay(0.6, function()
				if pemain.Character == self.badan[i] then
					pemain.Character = nil
				end
				if self.opsi.saatPulang then
					self.opsi.saatPulang(pemain, self)
				end
			end)
		elseif p.pemain and not p.pergi then
			sisa += 1
			self.remote:FireClient(p.pemain, "LawanPulang")
		end
	end
	if sisa == 0 then
		self.duel.faseSampai = 0
	end
end

------------------------------------------------------------------ penonton
function Laga:tonton(pemain) -- -> alasan kalau belum bisa
	local d = self.duel
	if self.mati or not d or d.tamat or d.selesai then
		return "Duelnya sudah selesai."
	elseif d.fase ~= "Main" then
		return "Tunggu ronde dimulai, lalu coba lagi."
	end
	self.penonton[pemain] = true
	local s = {}
	for i = 1, 2 do
		s[i] = d:ringkas(i)
	end
	self.remote:FireClient(pemain, "Laga", {
		saya = 1, nonton = true, peta = self.peta, masuk = false, duaPemain = true, badan = self.badan, pusat = self.pusat, status = s, habis = d.waktuHabis, skor = { d.p[1].menang, d.p[2].menang },
		karakter = { self.peserta[1].karakter, self.peserta[2].karakter }, nama = { self.peserta[1].nama, self.peserta[2].nama },
	})
	return nil
end

function Laga:_langkah(dt)
	local now = workspace:GetServerTimeNow()
	local duel = self.duel
	if not duel or self.mati then
		return
	end
	local U = self.usaiSinema
	if U and now >= U.t then -- adegannya selesai: korban bangun di tempat jatuhnya
		self.usaiSinema = nil
		self.pindahSah = os.clock() + 1.2
		if self.gerak[U.i] then
			self.gerak[U.i]:pindah(U.cf)
		end
	end
	self:_periksaPosisi(dt)
	for i, bot in self.bot do
		local a = self.badan[i].HumanoidRootPart.Position
		local b = self.badan[3 - i].HumanoidRootPart.Position
		local arah, laju
		if self.latihan then
			arah, laju = self.latihan:bot(now, a, b)
		else
			arah, laju = bot:langkah(now, a, b)
		end
		-- jangan mundur menabrak pagar
		local keluar = Vector3.new(a.X - self.pusat.X, 0, a.Z - self.pusat.Z)
		if keluar.Magnitude > Config.Umum.RadiusArena - 5 and arah:Dot(keluar.Unit) > 0 then
			arah = (arah - keluar.Unit * (arah:Dot(keluar.Unit) + 0.4))
		end
		self.gerak[i]:langkah(dt, now, duel.p[i], laju > 0 and arah or Vector3.zero, b, true)
	end
	if self.latihan then
		self.latihan:langkah(now, dt)
		if self.mati then
			return
		end
	end
	duel:langkah(now, dt)
end

function Laga:lewati(pemain) -- semua pemain harus setuju; bot tidak dihitung
	self.setuju = self.setuju or {}
	local setuju, semua = 0, 0
	for _, p in self.peserta do
		if p.pemain then
			semua += 1
			if p.pemain == pemain then
				self.setuju[p.pemain] = true
			end
			setuju += self.setuju[p.pemain] and 1 or 0
		end
	end
	if setuju >= semua then
		self.duel:lewati(workspace:GetServerTimeNow())
	elseif self.duel.fase == "Siap" and self.duel.ronde == 1 then
		self:_kabar("Setuju", { n = setuju, semua = semua })
	end
end

function Laga:minta(pemain, aksi, info)
	if aksi == "Lewati" then
		self:lewati(pemain)
		return
	end
	for i, p in self.peserta do
		if p.pemain == pemain then
			self.duel:minta(i, aksi, workspace:GetServerTimeNow(), info)
			return
		end
	end
end

function Laga:keluar(pemain)
	for i, p in self.peserta do
		if p.pemain == pemain then
			p.pergi = true
			if self.duel.tamat then -- hasilnya sudah ada; keluar sekarang sama dengan pulang
				self:pulang(pemain)
				return
			end
			self.duel:menyerah(i, workspace:GetServerTimeNow())
		end
	end
end

function Laga:tutupLatihan() -- tutorial selesai: langsung kembali ke lobi, tanpa layar hasil
	self.duel.selesai, self.duel.fase = true, "Tamat"
	self.remote:FireClient(self.peserta[1].pemain, "Tamat", { pulang = true })
	self:bubar()
end

function Laga:bubar()
	if self.mati then
		return
	end
	self.mati = true
	self.putus:Disconnect()
	task.delay(0.6, function()
		for i, b in self.badan do
			local p = self.peserta[i].pemain
			if p and p.Character == b then
				p.Character = nil
			end
			b:Destroy()
		end
	end)
	self.saatSelesai(self)
end

return Laga
