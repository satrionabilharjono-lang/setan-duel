--!nonstrict
--[[
	PENUNGGU (server) — memilih Penunggu Arena, mengatur kesulitannya untuk tiap pemain, dan menghitung koinnya.
	Selalu ditampilkan sebagai "Penunggu Arena", tidak pernah menyamar jadi pemain. Kemenangannya tidak dihitung untuk gelar dan papan juara.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Isi = require(Shared.ConfigPenunggu)
local Kemajuan = require(script.Parent.Kemajuan)
local Penunggu = { isi = Isi }

local terakhir = {} -- [pemain] = id Penunggu yang baru dilawan
function Penunggu.pilih(p) -- -> id. Yang belum pernah dikalahkan lebih sering muncul, dan tidak dua kali berturut-turut
	local d = Kemajuan.ambil(p)
	local buku = d and d.Penunggu.Buku or {}
	local kantong, jumlah = {}, 0
	for _, id in Isi.Urutan do
		local P = Isi.Daftar[id]
		if Config.Karakter[P.Karakter] and id ~= terakhir[p] then
			local berat = (buku[id] and 1 or 3) * (Config.dasar(P.Karakter) == p:GetAttribute("Karakter") and 0.4 or 1)
			jumlah += berat
			table.insert(kantong, { id, jumlah })
		end
	end
	local r = math.random() * jumlah
	for _, k in kantong do
		if r <= k[2] then
			terakhir[p] = k[1]
			return k[1]
		end
	end
	return Isi.Urutan[1]
end
function Penunggu.lupakan(p)
	terakhir[p] = nil
end

local MUDAH, SEDANG, SULIT = Config.Bot.Tingkat.Mudah, Config.Bot.Tingkat.Sedang, Config.Bot.Tingkat.Sulit
function Penunggu.gaya(p, id) -- -> angka untuk Bot: campuran tingkat kesulitan pemain ini dan kebiasaan Penunggu-nya
	local d = Kemajuan.ambil(p)
	local u = math.clamp(d and d.Penunggu.Kuat or Isi.Kuat.Awal, 0, 1) * 2
	local a, b = u < 1 and MUDAH or SEDANG, u < 1 and SEDANG or SULIT
	local t = u < 1 and u or u - 1
	local G = Isi.Daftar[id].Gaya or {}
	local function campur(k)
		return a[k] + (b[k] - a[k]) * t
	end
	return {
		Reaksi = math.clamp(campur("Reaksi") * (G.Reaksi or 1), 0.18, 0.6),
		PeluangParry = math.clamp(campur("PeluangParry") + (G.Parry or 0), 0, 0.55),
		PeluangBlok = math.clamp(campur("PeluangBlok") + (G.Blok or 0), 0, 0.6),
		PeluangElak = math.clamp(campur("PeluangElak") + (G.Elak or 0), 0, 0.35),
		Agresif = math.clamp(campur("Agresif") + (G.Agresif or 0), 0.2, 0.9),
		Jarak = G.Jarak,
	}
end
function Penunggu.peserta(p, id)
	local P = Isi.Daftar[id]
	return { karakter = P.Karakter, nama = P.Nama, tingkat = "Penunggu", penunggu = id, gaya = Penunggu.gaya(p, id) }
end

------------------------------------------------------------------ meminjamkan Zeus satu kali untuk pemain baru
function Penunggu.trial(p) -- -> karakter pinjaman, atau nil
	local d = Kemajuan.ambil(p)
	local id = Isi.Trial.Karakter
	if d and d.Trial == "Belum" and d.DuelSelesai >= 1 and not Kemajuan.punya(p, id) then
		return id
	end
	return nil
end

------------------------------------------------------------------ koin setelah melawan bot. Dipanggil Kemajuan.hadiah
Kemajuan.hadiahBot = function(p, info, d)
	local P = d.Penunggu
	if not info.penunggu then
		return not Isi.Koin.Latihan and { jumlah = 0, sebelum = d.Koin, rincian = {}, latihan = true } or nil -- nil = hitungan lama
	end
	local hari = Kemajuan.hariIni()
	if P.Hari ~= hari then
		P.Hari, P.Menang = hari, 0
	end
	local sebelum, baris, jumlah = d.Koin, {}, 0
	local sah = info.lama >= Config.Koin.MinimalDuel and not info.kabur
	local habis = P.Menang >= Isi.Koin.MenangSehari
	if sah and not habis then
		jumlah = info.menang and Isi.Koin.Menang or Isi.Koin.Kalah
		table.insert(baris, { info.menang and "Menang" or "Ikut bertarung", jumlah })
		if Kemajuan.duaKali(p) then
			table.insert(baris, { "Bonus 2x Koin", jumlah })
			jumlah *= 2
		end
	end
	if sah then
		local K = Isi.Kuat
		P.Kuat = math.clamp(P.Kuat + (info.menang and ((info.rondeLawan or 0) == 0 and K.MenangTelak or K.Menang) or K.Kalah), K.Min, K.Maks)
		if info.menang then
			P.Menang += 1
			P.Buku[info.penunggu] = (P.Buku[info.penunggu] or 0) + 1
		end
	end
	d.Koin += jumlah
	return { jumlah = jumlah, sebelum = sebelum, rincian = baris, penunggu = info.penunggu, habis = sah and habis, baru = sah and info.menang and P.Buku[info.penunggu] == 1 }
end

return Penunggu
