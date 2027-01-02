--!nonstrict
-- HEMAT — penyesuaian untuk HP: karakter memakai satu gambar warna saja (tanpa peta normal & kekasaran), jadi memorinya kecil.
-- Bayangan, efek, dan detail map diatur terpisah lewat menu Pengaturan (lihat Grafik.luau).
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Hemat = {}

Hemat.aktif = Config.HP.Hemat and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local BAHAN = { Pocong = Enum.Material.Fabric, Kuntilanak = Enum.Material.Plaster, Genderuwo = Enum.Material.Rubber, TungTung = Enum.Material.Wood, Ustadz = Enum.Material.Fabric, Dukun = Enum.Material.Fabric, Tuyul = Enum.Material.Rubber, Jawara = Enum.Material.Fabric, Zeus = Enum.Material.Plaster, Rasdi = Enum.Material.Fabric, Emak = Enum.Material.Fabric, Buto = Enum.Material.Rubber }
Config.turun(BAHAN)
function Hemat.ringan(nama, p) -- gambar versi ringan untuk satu bagian badan (aksesori skin memakai gambar bersama)
	local K = Config.Karakter[nama]
	if K and K.TeksturHP and not p:GetAttribute("Sendi") then -- ditulis langsung di config karakternya
		return K.TeksturHP
	end
	local w = ReplicatedStorage:FindFirstChild("ModelKarakter")
	local r = w and w:FindFirstChild("TeksturHP")
	r = r and (p:GetAttribute("Sendi") and r:FindFirstChild("Aksesori") or not p:GetAttribute("Sendi") and (r:FindFirstChild(nama) or r:FindFirstChild(Config.dasar(nama))))
	return r and r.Value or nil
end
function Hemat.alat(p) -- alat skill bertekstur (mesin slot)
	local s = Hemat.aktif and p:FindFirstChildOfClass("SurfaceAppearance")
	local w = ReplicatedStorage:FindFirstChild("ModelKarakter")
	local r = s and w and w:FindFirstChild("TeksturHP") and w.TeksturHP:FindFirstChild("Aksesori")
	if r then
		s:Destroy()
		p.TextureID, p.Material = r.Value, Enum.Material.SmoothPlastic
	end
end
function Hemat.model(nama, model)
	if not Hemat.aktif then
		return
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CastShadow = d.CastShadow and (d.Name == "UpperTorso" or d.Name == "LowerTorso" or d.Name == "Head" or d:FindFirstChildWhichIsA("Bone") ~= nil)
			local s = d:FindFirstChildOfClass("SurfaceAppearance")
			local ringan = s and Hemat.ringan(nama, d)
			if ringan and d:IsA("MeshPart") then
				s:Destroy()
				d.TextureID = ringan
				d.Material = d:GetAttribute("Sendi") and Enum.Material.SmoothPlastic or BAHAN[nama] or Enum.Material.Fabric
			end
		end
	end
end

return Hemat
