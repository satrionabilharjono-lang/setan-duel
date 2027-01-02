--!nonstrict
--[[
	HADIAH (server) — login harian, misi harian, redeem code, Buku Penunggu, dan bonus Tantang Teman.
	Semua keputusan dan hitungan hari ada di sini. Client hanya menampilkan atribut "Hadiah" (JSON) dan mengirim permintaan.
]]
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Isi = require(Shared.ConfigHadiah)
local Penunggu = require(Shared.ConfigPenunggu)
local Kode = require(script.Parent.ConfigKode)
local Kemajuan = require(script.Parent.Kemajuan)
local Hadiah = {}

local function nomorHari() -- berganti jam 00.00 WIB
	return math.floor((os.time() + 7 * 3600) / 86400)
end
local function misiHari(n) -- tiga misi hari ini, sama di semua server
	local t = {}
	for i, kelompok in Isi.Misi do
		t[i] = kelompok[(n * (2 * i + 1) + math.floor(n / #kelompok) + i) % #kelompok + 1]
	end
	return t
end
local function rapikan(d) -- ganti hari, dan isian yang rusak
	local n = nomorHari()
	if d.Misi.Hari ~= n then
		d.Misi.Hari, d.Misi.Maju, d.Misi.Ambil, d.Misi.Karakter = n, {}, {}, {}
	end
	if d.Teman.Hari ~= n then
		d.Teman.Hari, d.Teman.Jumlah = n, 0
	end
	return n
end
local function loginBerikut(d, n) -- -> hari ke berapa, boleh diambil
	local L = d.Login
	if L.Terakhir >= n then
		return math.max(L.Hari, 1), false
	end
	return L.Terakhir == n - 1 and L.Hari % #Isi.Login + 1 or 1, true
end
local function bukuJumlah(d)
	local j = 0
	for _, id in Penunggu.Urutan do
		j += (d.Penunggu.Buku[id] or 0) > 0 and 1 or 0
	end
	return j
end

function Hadiah.segar(p)
	local d = Kemajuan.ambil(p)
	if not d then
		return
	end
	local n = rapikan(d)
	local hari, boleh = loginBerikut(d, n)
	local misi = {}
	for i, m in misiHari(n) do
		misi[i] = { t = m.Teks, b = m.Butuh, k = m.Koin, m = math.min(d.Misi.Maju[m.Id] or 0, m.Butuh), a = d.Misi.Ambil[m.Id] == true }
	end
	p:SetAttribute("Hadiah", HttpService:JSONEncode({
		hari = hari, boleh = boleh, misi = misi, buku = d.Penunggu.Buku, bukuAmbil = d.Penunggu.Ambil,
		sisa = math.max(Penunggu.Koin.MenangSehari - (d.Penunggu.Hari == Kemajuan.hariIni() and d.Penunggu.Menang or 0), 0), ganti = (n + 1) * 86400 - 7 * 3600,
	}))
end
local function beri(p, d, h) -- -> tulisan hadiahnya
	if h.Karakter then
		local nama = Config.Karakter[h.Karakter].Nama
		if not Kemajuan.punya(p, h.Karakter) then
			d.Punya[h.Karakter] = true
			return nama .. " sekarang milikmu!", h.Karakter
		end
		d.Koin += h.Ganti or 0
		return nama .. " sudah kamu punya, diganti " .. (h.Ganti or 0) .. " koin."
	end
	d.Koin += h.Koin
	return "+" .. h.Koin .. " koin"
end

local aksi = {}
function aksi.Login(p, d, n)
	local hari, boleh = loginBerikut(d, n)
	if not boleh then
		return "Hadiah hari ini sudah diambil. Balik lagi besok ya.", false
	end
	local L = Isi.Login[hari]
	if L.Karakter and not Config.Karakter[L.Karakter] then
		L = { Koin = L.Ganti }
	end
	d.Login.Hari, d.Login.Terakhir = hari, n
	local teks, karakter = beri(p, d, L)
	return "Hari " .. hari .. ": " .. teks, true, karakter
end
function aksi.Misi(p, d, n, data)
	local m = misiHari(n)[data.n]
	if not m or d.Misi.Ambil[m.Id] then
		return nil
	elseif (d.Misi.Maju[m.Id] or 0) < m.Butuh then
		return "Misinya belum selesai.", false
	end
	d.Misi.Ambil[m.Id] = true
	return "Misi selesai: " .. beri(p, d, { Koin = m.Koin }), true
end
function aksi.Buku(p, d, _, data)
	local b = Penunggu.Buku[data.n]
	local k = tostring(data.n)
	if not b or d.Penunggu.Ambil[k] then
		return nil
	elseif bukuJumlah(d) < b.Jumlah then
		return "Kalahkan " .. b.Jumlah .. " Penunggu yang berbeda dulu.", false
	end
	d.Penunggu.Ambil[k] = true
	return "Buku Penunggu: " .. beri(p, d, { Koin = b.Koin }), true
end
local jedaKode = {}
function aksi.Kode(p, d, _, data)
	if type(data.kode) ~= "string" or #data.kode > 40 then
		return nil
	end
	local now = os.clock()
	if now < (jedaKode[p] or 0) then
		return "Tunggu sebentar sebelum mencoba lagi.", false
	end
	jedaKode[p] = now + 1.5
	local s = string.upper((string.gsub(data.kode, "%s+", "")))
	local k = Kode[s]
	if s == "" then
		return "Ketik kodenya dulu.", false
	elseif not k then
		return "Kode tidak ditemukan. Cek lagi tulisannya.", false
	elseif d.Kode[s] then
		return "Kode ini sudah pernah kamu pakai.", false
	elseif DateTime.now().UnixTimestamp >= DateTime.fromUniversalTime(k.Sampai[1], k.Sampai[2], k.Sampai[3], 17, 0, 0).UnixTimestamp then
		return "Kode ini sudah habis masa berlakunya.", false
	elseif k.Karakter and not Config.Karakter[k.Karakter] then
		return "Kode ini belum bisa dipakai. Coba lagi nanti.", false
	end
	d.Kode[s] = true
	local teks, karakter
	if k.Karakter then
		teks, karakter = beri(p, d, k)
	end
	if k.Koin then
		teks = (teks and teks .. " " or "") .. beri(p, d, { Koin = k.Koin })
	end
	return "Kode diterima. " .. teks, true, karakter
end
function Hadiah.minta(p, data) -- -> tulisan, berhasil, karakter baru
	local d = Kemajuan.ambil(p)
	local fn = type(data.aksi) == "string" and aksi[data.aksi]
	if not fn then
		return nil
	elseif not d then
		return "Datamu belum termuat. Coba lagi sebentar.", false
	end
	local teks, ok, karakter = fn(p, d, rapikan(d), data)
	if ok then
		Kemajuan.segar(p)
	end
	Hadiah.segar(p)
	return teks, ok, karakter
end

------------------------------------------------------------------ setiap duel selesai (bukan latihan, bukan tutorial)
-- info = isian yang sama dengan Kemajuan.hadiah. isi(teks, koin) menambah baris koin
Kemajuan.sesudahDuel = function(p, d, info, isi)
	if info.bot and not info.penunggu or info.kabur or info.lama < Config.Koin.MinimalDuel then
		return
	end
	rapikan(d)
	d.DuelSelesai += 1
	if info.trial then
		d.Trial = "Selesai"
	end
	local s, M = info.stat or {}, d.Misi
	local dasar = Config.dasar(info.karakter)
	local baru = not info.trial and not table.find(M.Karakter, dasar)
	if baru then
		table.insert(M.Karakter, dasar)
	end
	local tambah = { Duel = 1, Menang = info.menang and 1 or 0, Ronde = info.ronde or 0, Karakter = baru and 1 or 0, Kena = s.Kena, Parry = s.Parry, Ulti = s.Ulti, Damage = s.Damage }
	for _, m in misiHari(M.Hari) do
		M.Maju[m.Id] = math.min((M.Maju[m.Id] or 0) + (tambah[m.Hitung] or 0), m.Butuh)
	end
	if info.teman and not info.keluar and isi and d.Teman.Jumlah < Isi.Teman.Sehari then
		d.Teman.Jumlah += 1
		isi("Bonus teman", Isi.Teman.Bonus)
	end
	task.defer(Hadiah.segar, p)
end

-- dipanggil sekali tiap pemain, begitu datanya siap. -> true kalau pemain ini benar-benar baru
function Hadiah.siapkan(p, d)
	if d.VersiHadiah < 1 then
		local lama = d.Menang + d.Kalah + d.Koin > 0 or d.Tutorial or next(d.Punya) ~= nil
		d.VersiHadiah = 1
		if lama then
			d.Trial = "Lewat" -- trial Zeus hanya untuk pemain baru
		end
	end
	Hadiah.segar(p)
	return d.DuelSelesai == 0 and d.Trial == "Belum"
end
function Hadiah.mulai()
	Players.PlayerRemoving:Connect(function(p)
		jedaKode[p] = nil
	end)
	task.spawn(function()
		local lalu = nomorHari()
		while true do
			task.wait(20)
			if nomorHari() ~= lalu then
				lalu = nomorHari()
				for _, p in Players:GetPlayers() do
					pcall(Hadiah.segar, p)
				end
			end
		end
	end)
end

return Hadiah
