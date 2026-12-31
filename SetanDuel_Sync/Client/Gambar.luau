--!nonstrict
-- GAMBAR — mencari gambar tampilan: punyamu di Config.Gambar dulu, kalau kosong pakai Config.GambarBawaan.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Gambar = {}

local function baca(isi)
	if isi == nil or isi == "" or isi == 0 then
		return nil
	elseif isi == "polos" then
		return { polos = true }
	end
	local t = type(isi) == "table" and isi or { Id = isi }
	local id = tostring(t.Id or "")
	if id == "" then
		return nil
	end
	return { id = string.match(id, "^%d+$") and "rbxassetid://" .. id or id, tembus = t.Tembus, warna = t.Warna }
end
function Gambar.cari(nama) -- -> { id, tembus, warna } atau nil kalau memang tanpa gambar
	local milik, bawaan = baca(Config.Gambar[nama]), baca(Config.GambarBawaan[nama])
	local g = milik or bawaan
	if not g or g.polos then
		return nil
	end
	return { id = g.id, tembus = g.tembus or bawaan and bawaan.tembus or 0, warna = g.warna or Color3.new(1, 1, 1) }
end
function Gambar.milik(nama) -- hanya kalau diisi pemilik game di Isian
	local g = baca(Config.Gambar[nama])
	return g and not g.polos and g or nil
end
function Gambar.id(nama)
	local g = Gambar.cari(nama)
	return g and g.id or ""
end
for nama in Config.Gambar do
	if not Config.GambarBawaan[nama] then
		warn(`[SetanDuel] Config.Gambar.{nama} tidak dikenal, cek ejaannya.`)
	end
end

return Gambar
