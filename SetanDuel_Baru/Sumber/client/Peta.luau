--!nonstrict
--[[
	PETA — hanya satu tempat yang digambar di layar pemain: lobi, atau arena yang sedang dipakai. Sisanya dilepas dari dunia
	(di komputer pemain ini saja), jadi menambah arena tidak menambah beban. Cahaya, kabut, dan tanah ikut berganti.
	Saat bermain semua tempat berada di titik yang sama (0, 0, 0), disatukan oleh server: kalau berjauhan, Roblox menghitung ulang cahaya dari nol
	tiap kali berpindah, jadi tempat barunya gelap beberapa detik.
]]
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Medan = require(script.Parent.Medan)
local Peta = { kini = nil, pusat = Vector3.zero, model = nil }

local semua = {} -- [nama] = { model, pusat }
for nama, d in Config.Peta do
	semua[nama] = { folder = d.Folder, isi = d }
end
semua.Lobi = { folder = Config.Lobi.Folder, isi = Config.Lobi }
for nama, q in semua do
	q.model = workspace:WaitForChild(q.folder, 30)
	if q.model then
		q.pusat = q.model:WaitForChild("Pusat").Position
	else
		warn("[SetanDuel] Map " .. nama .. " (" .. q.folder .. ") tidak ada di Workspace.")
	end
end
Peta.semua = semua
do -- lantai dasar tak terlihat yang selalu ada: badan tidak pernah jatuh selagi tempatnya berganti di balik tirai
	local p = Instance.new("Part")
	p.Name = "LantaiDasar"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, true, false, false, false, 1
	p.Size = Vector3.new(400, 8, 400)
	p.CFrame = CFrame.new(0, -4.35, 0)
	p.Parent = workspace
end

-- cahaya asli di place dipakai Candi, dan menjadi dasar bagi yang lain
local atmosfer = Lighting:FindFirstChildOfClass("Atmosphere")
local warna = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local asli = {
	Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
	Tint = warna and warna.TintColor, Jenuh = warna and warna.Saturation or 0,
	Kabut = atmosfer and atmosfer.Color, Peluruhan = atmosfer and atmosfer.Decay, Tebal = atmosfer and atmosfer.Density,
}
local function cahaya(c)
	Lighting.Ambient = c.Ambient or asli.Ambient
	Lighting.OutdoorAmbient = c.OutdoorAmbient or asli.OutdoorAmbient
	if warna then
		warna.TintColor = c.Tint or asli.Tint
		warna.Saturation = asli.Jenuh + (c.Jenuh or 0)
	end
	if atmosfer then
		atmosfer.Color, atmosfer.Decay, atmosfer.Density = c.Kabut or asli.Kabut, c.Peluruhan or asli.Peluruhan, c.Tebal or asli.Tebal
	end
end

local saatGanti = {}
function Peta.dengar(fn) -- fn(nama, model, pusat, isi)
	table.insert(saatGanti, fn)
end
function Peta.tampil(nama)
	local q = semua[nama]
	if not q or not q.model then
		nama = "Candi"
		q = semua.Candi
	end
	if Peta.kini == nama then
		return
	end
	Peta.kini, Peta.model, Peta.pusat = nama, q.model, q.pusat
	q.model.Parent = workspace
	for n, o in semua do
		if n ~= nama and o.model then
			o.model.Parent = nil
		end
	end
	cahaya(q.isi.Cahaya or {})
	Medan.tampil(nama)
	for _, fn in saatGanti do
		local ok, galat = xpcall(fn, debug.traceback, nama, q.model, q.pusat, q.isi)
		if not ok then
			warn("[SetanDuel] Suasana " .. nama .. ": " .. tostring(galat))
		end
	end
end

return Peta
