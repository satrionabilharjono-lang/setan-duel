--!nonstrict
-- SETELAN — nilai menu Pengaturan di sisi pemain: tingkat grafik, volume, kamera. Modul lain membaca dari sini.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local SetelanSpec = require(Shared.SetelanSpec)
local Hemat = require(script.Parent.Hemat)
local Setelan = { nilai = {}, otomatis = Hemat.aktif and Config.GrafikAwalHP or "Tinggi" }
local V = Setelan.nilai
local TURUNAN = { "Bayangan", "Efek", "Detail", "Suasana", "EfekLayar" } -- diisi oleh tingkat grafik
local pendengar = {}
local saya = Players.LocalPlayer

local function isiTingkat(nama)
	for k, v in Config.TingkatGrafik[nama] do
		V[k] = v
	end
end
local function awal()
	for k, v in Config.Pengaturan do
		V[k] = v
	end
	isiTingkat(Config.TingkatGrafik[V.Grafik] and V.Grafik or Setelan.otomatis)
end
awal()

local function kabari(nama)
	for _, fn in pendengar do
		fn(nama)
	end
end
function Setelan.dengar(fn) -- fn(nama) tiap ada perubahan; nama kosong = semuanya
	table.insert(pendengar, fn)
end

-- simpan ke server setelah pemain berhenti menggeser
local nomor = 0
local function simpan()
	nomor += 1
	local n = nomor
	task.delay(1.2, function()
		if n ~= nomor then
			return
		end
		local r = ReplicatedStorage:FindFirstChild("Remotes")
		r = r and r:FindFirstChild("Simpan")
		if r then
			r:FireServer(table.clone(V))
		end
	end)
end
function Setelan.atur(nama, nilai)
	if V[nama] == nilai or not SetelanSpec.sah(nama, nilai) then
		return
	end
	V[nama] = nilai
	if nama == "Grafik" then
		if nilai ~= "Khusus" then
			isiTingkat(nilai == "Otomatis" and Setelan.otomatis or nilai)
		end
	elseif table.find(TURUNAN, nama) then -- diubah satu-satu: cocokkan dengan tingkat yang ada
		V.Grafik = "Khusus"
		for t, isi in Config.TingkatGrafik do
			local sama = true
			for k, v in isi do
				sama = sama and V[k] == v
			end
			if sama then
				V.Grafik = t
			end
		end
	end
	kabari(nama)
	simpan()
end
function Setelan.kembalikan()
	awal()
	kabari(nil)
	simpan()
end
-- mode Otomatis: turun satu tingkat kalau tersendat
function Setelan.turunkan()
	local ke = Setelan.otomatis == "Tinggi" and "Sedang" or Setelan.otomatis == "Sedang" and "Rendah" or nil
	if V.Grafik ~= "Otomatis" or not ke then
		return false
	end
	Setelan.otomatis = ke
	isiTingkat(ke)
	kabari("Grafik")
	return true
end

-- pilihan yang tersimpan dari kunjungan sebelumnya
task.spawn(function()
	local batas = os.clock() + 12
	while not saya:GetAttribute("S_Siap") and os.clock() < batas do
		task.wait(0.2)
	end
	local ada = false
	for k in SetelanSpec.Spec do
		local v = saya:GetAttribute("S_" .. k)
		if v ~= nil and SetelanSpec.sah(k, v) then
			V[k] = v
			ada = true
		end
	end
	if ada then
		if V.Grafik ~= "Khusus" then
			isiTingkat(V.Grafik == "Otomatis" and Setelan.otomatis or V.Grafik)
		end
		kabari(nil)
	end
end)

return Setelan
