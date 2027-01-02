--!nonstrict
-- MILIK — satu-satunya tempat client membaca apa yang dimiliki dan dipakai pemain. Shop, Wardrobe, Profil, dan menu semuanya bertanya ke sini.
-- Sumbernya atribut yang ditulis server (Kemajuan), jadi client tidak pernah menentukan sendiri.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local saya = Players.LocalPlayer
local Milik = {}

local function ada(daftar, id)
	return string.find("," .. (saya:GetAttribute(daftar) or "") .. ",", "," .. id .. ",", 1, true) ~= nil
end
function Milik.punya(id) -- karakter gratis, atau karakter/skin yang sudah didapat
	local K = Config.Karakter[id]
	return K ~= nil and (not Config.Skin[id] and not K.Harga and not K.Khusus or ada("Punya", id))
end
function Milik.rupa(karakter) -- karakter beserta skin yang sedang dipakai
	return Config.rupa(karakter, saya:GetAttribute("Skin"))
end
function Milik.dipakai(id) -- tampilan ini yang sedang dipasang di karakternya
	return Milik.rupa(Config.dasar(id)) == id
end
function Milik.karakter() -- karakter yang dibawa bertarung. Pemain baru yang belum memilih memakai yang pertama, sama seperti di server
	local k = saya:GetAttribute("Karakter")
	return k and Config.Karakter[k] and k or Config.Urutan[1]
end
function Milik.dibawa(id) -- tampilan ini yang benar-benar masuk duel: skinnya terpasang dan karakternya sedang dipilih
	local dasar = Config.dasar(id)
	return Milik.dipakai(id) and (Milik.karakter() == dasar or not Milik.punya(dasar))
end
function Milik.koin()
	return saya:GetAttribute("Koin") or 0
end
function Milik.jumlah() -- karakter dan skin yang dimiliki, dan semua yang ada
	local n, m = 0, 0
	for _, daftar in { Config.Urutan, Config.UrutanSkin } do
		for _, id in daftar do
			m += 1
			n += Milik.punya(id) and 1 or 0
		end
	end
	return n, m
end
function Milik.ribuan(n) -- 3000 -> 3.000
	local s, k = tostring(math.floor(n)), nil
	repeat
		s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1.%2")
	until k == 0
	return s
end
function Milik.dengar(fn) -- fn() tiap koin, kepemilikan, atau yang dipakai berubah
	for _, n in { "Koin", "Punya", "Skin", "Karakter" } do
		saya:GetAttributeChangedSignal(n):Connect(fn)
	end
end
-- HARIAN: login, misi, dan Penunggu Arena. Satu atribut JSON dari server (Server > Hadiah)
local harian, mentah = { hari = 1, boleh = false, misi = {}, buku = {}, bukuAmbil = {}, ganti = 0, sisa = 0 }, nil
function Milik.harian()
	local s = saya:GetAttribute("Hadiah")
	if s and s ~= mentah then
		mentah = s
		local ok, t = pcall(function()
			return HttpService:JSONDecode(s)
		end)
		if ok and type(t) == "table" then
			harian = t
		end
	end
	return harian
end
function Milik.sisaHari() -- jam:menit:detik sampai hari berganti (00.00 WIB)
	local s = math.max(Milik.harian().ganti - DateTime.now().UnixTimestamp, 0)
	return string.format("%02d:%02d:%02d", s // 3600, s % 3600 // 60, s % 60)
end
function Milik.dengarHarian(fn)
	saya:GetAttributeChangedSignal("Hadiah"):Connect(fn)
end

return Milik
