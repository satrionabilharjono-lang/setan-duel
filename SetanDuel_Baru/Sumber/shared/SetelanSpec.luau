--!nonstrict
-- SETELAN SPEC — pilihan yang sah untuk menu Pengaturan. Dipakai client (tampilan) dan server (memeriksa sebelum menyimpan).
local Spec = {
	Grafik = { "Otomatis", "Rendah", "Sedang", "Tinggi", "Khusus" },
	Bayangan = { "Mati", "Sedang", "Penuh" },
	Efek = { "Sedikit", "Sedang", "Penuh" },
	Detail = { "Rendah", "Sedang", "Tinggi" },
	Suasana = "saklar",
	EfekLayar = "saklar",
	TampilFPS = "saklar",
	Bisu = "saklar",
	VolumeUtama = "angka",
	VolumeMusik = "angka",
	VolumeEfek = "angka",
	VolumeSuasana = "angka",
	Guncangan = "angka",
	Kilatan = "angka",
	KepekaanMouse = "angka",
}
local M = { Spec = Spec }
function M.sah(nama, nilai)
	local s = Spec[nama]
	if s == "saklar" then
		return type(nilai) == "boolean"
	elseif s == "angka" then
		return type(nilai) == "number" and nilai == nilai and nilai >= 0 and nilai <= 200
	end
	return s ~= nil and table.find(s, nilai) ~= nil
end
return M
