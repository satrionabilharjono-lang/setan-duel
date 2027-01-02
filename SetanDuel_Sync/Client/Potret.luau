--!nonstrict
--[[
	POTRET — gambar karakter/skin dan ikon menu dari lembar gambar bersama (atlas). Semuanya hasil render model game yang sebenarnya.
	Satu lembar dipakai banyak kartu, jadi galeri berisi 20 kartu hanya memuat 4 gambar. Jauh lebih ringan daripada 20 jendela 3D.
]]
local Gambar = require(script.Parent.Gambar)
local Potret = {}
local L, T, KOLOM, BARIS = 341, 512, 3, 2
-- urutan di lembar gambar (6 per lembar). Skin baru ditambahkan di belakang, jangan mengubah urutan yang sudah ada
local ISI = {
	"Pocong", "Kuntilanak", "Genderuwo", "TungTung", "Ustadz", "Dukun",
	"Tuyul", "Jawara", "Zeus", "JawaraSlot", "UstadzSilat", "TuyulNinja",
	"TungTungPromax", "GenderuwoNatal", "PocongRacing", "ZeusHades", "DukunBanaspati", "PocongGosong",
	"KuntilanakHitam", "KuntilanakMerah", "Rasdi", "MayorDauf", "-", "-", -- dua petak terakhir Kartu4 kosong
	"Emak", "EmakMatic", "Buto",
}
-- ikon menu: 5 kolom x 5 baris
local PX, IKON = 204, {}
for i, n in { "lemari0", "lemari1", "lemari2", "lemari3", "lemari4", "peti0", "peti1", "peti2", "peti3", "peti4", "main", "cepat", "bot", "teman", "nonton", "profil", "atur", "skin", "arwah", "koin", "gembok", "profil1", "profil2", "profil3", "profil4" } do
	IKON[n] = Vector2.new((i - 1) % 5 * PX, (i - 1) // 5 * PX)
end
IKON.profil0 = IKON.profil
-- ikon hadiah koin dan gulungan misi: 4 kolom, 256 piksel
local KOIN = {}
for i, n in { "koin2", "koin3", "tumpuk1", "tumpuk2", "kantong1", "kantong2", "petikoin", "petiisi", "petiharta", "misi" } do
	KOIN[n] = Vector2.new((i - 1) % 4 * 256, (i - 1) // 4 * 256)
end
-- lembar besar (hanya PC): 9 gambar per lembar, untuk ikon yang terbang ke tengah layar
local BESAR = {}
for i, n in { "lemari0", "lemari1", "lemari2", "lemari3", "lemari4", "peti0", "peti1", "peti2", "peti3", "peti4", "profil0", "profil1", "profil2", "profil3", "profil4", "atur", "main", "skin" } do
	BESAR[n] = i - 1
end
Potret.BINGKAI = { lemari = 5, peti = 5, profil = 5 } -- ikon yang punya gerakan: pintu terbuka, tutup peti terangkat, alis naik

function Potret.ada(id)
	return table.find(ISI, id) ~= nil
end
-- pasang gambar karakter ke ImageLabel berukuran l x t. Tempat yang pendek menampilkan kepala sampai pinggang, yang tinggi seluruh badan
function Potret.pasang(img, id, l, t)
	local i = table.find(ISI, id)
	if not i then
		img.Image = ""
		return
	end
	local lembar, k = (i - 1) // (KOLOM * BARIS) + 1, (i - 1) % (KOLOM * BARIS)
	local w, h = L, L * t / l
	if h > T then
		w, h = T * l / t, T
	end
	img.Image = Gambar.id("Kartu" .. lembar)
	img.ImageRectOffset = Vector2.new(k % KOLOM * L + (L - w) / 2, k // KOLOM * T)
	img.ImageRectSize = Vector2.new(w, h)
end
function Potret.ikon(img, nama, bingkai, besar) -- bingkai 0-4 untuk ikon yang bergerak. besar = pakai lembar resolusi tinggi
	local isi = Potret.BINGKAI[nama] and nama .. (bingkai or 0) or nama
	local b = besar and Potret.besarSiap and BESAR[isi]
	if b then
		img.Image = Gambar.id("IkonBesar" .. b // 9 + 1)
		img.ImageRectOffset, img.ImageRectSize = Vector2.new(b % 9 % 3 * 341, b % 9 // 3 * 341), Vector2.new(341, 341)
		return
	end
	if nama == "hadiah" then -- gambar sendiri, di luar lembar ikon
		img.Image, img.ImageRectOffset, img.ImageRectSize = Gambar.id("IkonHadiah"), Vector2.zero, Vector2.zero
		return
	end
	if KOIN[nama] then
		img.Image, img.ImageRectOffset, img.ImageRectSize = Gambar.id("IkonKoin"), KOIN[nama], Vector2.new(256, 256)
		return
	end
	img.Image = Gambar.id("IkonMenu")
	img.ImageRectOffset = IKON[isi]
	img.ImageRectSize = Vector2.new(PX, PX)
end
function Potret.panaskan() -- dimuat diam-diam setelah pemain berada di lobi, supaya galeri tidak kosong saat pertama dibuka
	local daftar = {}
	for i = 1, math.ceil(#ISI / (KOLOM * BARIS)) do
		table.insert(daftar, Gambar.id("Kartu" .. i))
	end
	table.insert(daftar, Gambar.id("IkonKoin"))
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(daftar)
	end)
end

return Potret
