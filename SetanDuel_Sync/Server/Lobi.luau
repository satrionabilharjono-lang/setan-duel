--!nonstrict
--[[
	LOBI (server) — avatar pemain di lobi, pijakan duel di depan tiap gerbang, antrean "Main cepat", dan papan status.
	Server yang memutuskan siapa bertemu siapa. Satu pemain hanya bisa berada di satu tempat: pijakan, antrean, atau duel.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lobi = {}

local status = Instance.new("Folder") -- dibaca client untuk papan di lobi
status.Name = "StatusLobi"
Lobi.status = status
local daftarDuel = Instance.new("Folder")
daftarDuel.Name = "Duel"
daftarDuel.Parent = status

local pijakan = {} -- [peta] = { letak1, letak2 }
local isi = {} -- [peta] = { pemain1, pemain2, sejak }
local antre = {} -- { pemain, ... } urut kedatangan
local antreSejak, antreSabar = {}, {} -- [pemain] = kapan mulai mencari, dan berapa lama mau menunggu pemain asli
local Penunggu = require(Shared.ConfigPenunggu)
local dekat = 3.6
local fungsi -- { bebas = fn(p), pasangkan = fn(a, b, peta), kabar = fn(p, nama, data) }
local lokasi -- Model Lobi

for _, k in Config.UrutanPeta do
	local c = Instance.new("Configuration")
	c.Name = k
	c:SetAttribute("Tunggu", 0)
	c:SetAttribute("Duel", 0)
	c.Parent = status
	isi[k] = {}
end

------------------------------------------------------------------ avatar
local muncul = {}
function Lobi.hidupkan(p) -- pemain kembali berdiri di lobi memakai avatarnya sendiri
	if muncul[p] or not p.Parent then
		return
	end
	muncul[p] = true
	local ok, galat = pcall(function()
		p:LoadCharacterAsync()
	end)
	muncul[p] = nil
	if not ok then
		warn("[SetanDuel] Avatar " .. p.Name .. " gagal dimuat: " .. tostring(galat))
		task.delay(2, function()
			if p.Parent and not p.Character and fungsi.bebas(p) then
				Lobi.hidupkan(p)
			end
		end)
	end
end
local function siapkanAvatar(p, badan)
	if badan:GetAttribute("Karakter") then
		return -- ini badan petarung, bukan avatar
	end
	local function grup(d)
		if d:IsA("BasePart") then
			d.CollisionGroup = "Avatar"
		end
	end
	badan.DescendantAdded:Connect(grup)
	for _, d in badan:GetDescendants() do
		grup(d)
	end
	local h = badan:WaitForChild("Humanoid", 10)
	if not h then
		return
	end
	h.WalkSpeed = Config.Lobi.Jalan
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None -- papan nama dibuat sendiri
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	h.Died:Once(function()
		task.wait(2.5)
		if p.Parent and p.Character == badan and fungsi.bebas(p) then
			Lobi.hidupkan(p)
		end
	end)
end
function Lobi.singkirkan(p) -- avatar dilepas sebelum duel
	local b = p.Character
	if b and not b:GetAttribute("Karakter") then
		p.Character = nil
		b:Destroy()
	end
end

------------------------------------------------------------------ antrean & pijakan
function Lobi.buangAntre(p)
	local i = table.find(antre, p)
	if i then
		table.remove(antre, i)
	end
	antreSejak[p], antreSabar[p] = nil, nil
end
function Lobi.lepas(p) -- pemain meninggalkan semua tempat menunggu
	Lobi.buangAntre(p)
	for _, q in isi do
		for n = 1, 2 do
			if q[n] == p then
				q[n] = nil
			end
		end
	end
end
function Lobi.antre(p, sabar) -- sabar = detik menunggu sebelum diberi Penunggu Arena (kosong = aturan biasa)
	Lobi.lepas(p)
	table.insert(antre, p)
	antreSejak[p], antreSabar[p] = os.clock(), sabar
end
function Lobi.sedangMencari(kecuali) -- pemain yang menunggu lawan di antrean atau di gerbang -> pemain, arena
	for _, p in antre do
		if p ~= kecuali and p.Parent and fungsi.bebas(p) then
			return p, nil
		end
	end
	for peta, q in isi do
		for n = 1, 2 do
			local p = q[n]
			if p and not q[3 - n] and p ~= kecuali and p.Parent and fungsi.bebas(p) then
				return p, peta
			end
		end
	end
	return nil
end
function Lobi.diantre(p)
	return table.find(antre, p) ~= nil
end

local function berdiri(p, letak)
	local b = p.Character
	local a = b and not b:GetAttribute("Karakter") and b:FindFirstChild("HumanoidRootPart")
	if not a then
		return false
	end
	local d = a.Position - letak
	return d.X * d.X + d.Z * d.Z < dekat * dekat and math.abs(d.Y) < 8
end
local function periksa(now)
	local siap = {}
	for _, p in Players:GetPlayers() do
		if fungsi.bebas(p) then
			table.insert(siap, p)
		end
	end
	for peta, letak in pijakan do
		local q = isi[peta]
		for n = 1, 2 do
			local p = q[n]
			if p and (not p.Parent or not fungsi.bebas(p) or not berdiri(p, letak[n])) then
				q[n] = nil
				if p.Parent then
					fungsi.kabar(p, "Pijakan", {})
				end
			end
			if not q[n] then
				for _, r in siap do
					if q[3 - n] ~= r and berdiri(r, letak[n]) then
						Lobi.lepas(r)
						q[n] = r
						fungsi.kabar(r, "Pijakan", { peta = peta })
						break
					end
				end
			end
		end
		if q[1] and q[2] then
			q.sejak = q.sejak or now
			if now - q.sejak >= 0.8 then
				local a, b = q[1], q[2]
				q[1], q[2], q.sejak = nil, nil, nil
				fungsi.pasangkan(a, b, peta)
			end
		else
			q.sejak = nil
		end
	end
	-- "Main cepat": utamakan pemain yang sudah menunggu di sebuah arena, lalu sesama pengantre
	for i = #antre, 1, -1 do
		if not antre[i].Parent or not fungsi.bebas(antre[i]) then
			antreSejak[antre[i]], antreSabar[antre[i]] = nil, nil
			table.remove(antre, i)
		end
	end
	if antre[1] then
		for peta, q in isi do
			local p = (q[1] and not q[2]) and q[1] or (q[2] and not q[1]) and q[2]
			if p and antre[1] and p ~= antre[1] then
				local a = table.remove(antre, 1)
				q[1], q[2] = nil, nil
				fungsi.pasangkan(p, a, peta)
			end
		end
	end
	while #antre >= 2 do
		local a, b = table.remove(antre, 1), table.remove(antre, 1)
		fungsi.pasangkan(a, b, Config.UrutanPeta[math.random(#Config.UrutanPeta)])
	end
	if antre[1] then -- tidak ada pemain asli: setelah menunggu sebentar, Penunggu Arena yang melayani
		local p = antre[1]
		local batas = antreSabar[p] or #Players:GetPlayers() <= 1 and Penunggu.Tunggu.Sendiri or Penunggu.Tunggu.Ramai
		if now - (antreSejak[p] or now) >= batas then
			Lobi.buangAntre(p)
			fungsi.penunggu(p)
		end
	end
	for peta, q in isi do
		local c = status:FindFirstChild(peta)
		local n = (q[1] and 1 or 0) + (q[2] and 1 or 0)
		local p = q[1] or q[2]
		c:SetAttribute("Tunggu", n)
		c:SetAttribute("Isi1", q[1] ~= nil)
		c:SetAttribute("Isi2", q[2] ~= nil)
		c:SetAttribute("Penunggu", p and p.DisplayName or nil)
	end
	status:SetAttribute("Antre", #antre)
end

------------------------------------------------------------------ papan duel
local nomor = 0
function Lobi.catatDuel(laga)
	nomor += 1
	local c = Instance.new("Configuration")
	c.Name = "D" .. nomor
	c:SetAttribute("Id", nomor)
	c:SetAttribute("Peta", laga.peta)
	for i, q in laga.peserta do
		c:SetAttribute("Nama" .. i, q.nama)
		c:SetAttribute("Karakter" .. i, q.karakter)
	end
	c:SetAttribute("Skor", "0 - 0")
	c.Parent = daftarDuel
	laga.papan, laga.nomor = c, nomor
	local s = status:FindFirstChild(laga.peta)
	s:SetAttribute("Duel", s:GetAttribute("Duel") + 1)
end
function Lobi.skorDuel(laga)
	if laga.papan and laga.skor then
		laga.papan:SetAttribute("Skor", laga.skor[1] .. " - " .. laga.skor[2])
	end
end
function Lobi.hapusDuel(laga)
	if laga.papan then
		laga.papan:Destroy()
		laga.papan = nil
		local s = status:FindFirstChild(laga.peta)
		s:SetAttribute("Duel", math.max(s:GetAttribute("Duel") - 1, 0))
	end
end

function Lobi.mulai(f)
	fungsi = f
	lokasi = workspace:WaitForChild(Config.Lobi.Folder)
	for _, d in lokasi:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and d.Name ~= "LantaiLobi" then
			d.CollisionGroup = "Lobi"
		end
	end
	local st = lokasi:WaitForChild("Stasiun")
	for _, k in Config.UrutanPeta do
		local m = st:FindFirstChild(k)
		local a, b = m and m:FindFirstChild("Pijakan1"), m and m:FindFirstChild("Pijakan2")
		if a and b then
			pijakan[k] = { a.Position, b.Position }
		elseif not Config.Peta[k].TanpaGerbang then
			warn("[SetanDuel] Pijakan arena " .. k .. " tidak ditemukan di Lobi.")
		end
	end
	status.Parent = ReplicatedStorage
	local function pasang(p)
		p.CharacterAdded:Connect(function(b)
			siapkanAvatar(p, b)
		end)
		Lobi.hidupkan(p)
	end
	Players.PlayerAdded:Connect(pasang)
	for _, p in Players:GetPlayers() do
		task.spawn(pasang, p)
	end
	task.spawn(function()
		while true do
			task.wait(0.2)
			local ok, galat = pcall(periksa, os.clock())
			if ok then
				ok, galat = pcall(fungsi.tawaran)
			end
			if not ok then
				warn("[SetanDuel] Lobi: " .. tostring(galat))
				task.wait(1)
			end
		end
	end)
end

return Lobi
