--!nonstrict
-- MAIN SERVER — menyiapkan model, menu, antrean PvP, dan menerima input pemain.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Rakit = require(Shared.Rakit)
local Badan = require(ServerScriptService.Server.Badan)
local Laga = require(ServerScriptService.Server.Laga)
local Lobi = require(ServerScriptService.Server.Lobi)
local Kemajuan = require(ServerScriptService.Server.Kemajuan)
local Lencana = require(ServerScriptService.Server.Lencana)

Players.CharacterAutoLoads = false
-- Di file, tiap map diletakkan terpisah supaya mudah diedit. Saat game mulai semuanya disatukan di titik (0, 0, 0):
-- tiap pemain hanya menggambar satu map (lihat client/Peta), dan cahayanya tidak perlu dihitung ulang tiap berpindah.
do
	local daftar = { Config.Lobi.Folder }
	for _, d in Config.Peta do
		table.insert(daftar, d.Folder)
	end
	for _, nama in daftar do
		local m = workspace:FindFirstChild(nama)
		local t = m and m:FindFirstChild("Pusat")
		if t and t.Position.Magnitude > 0.01 then
			m:PivotTo(m:GetPivot() - t.Position)
		elseif not t then
			warn("[SetanDuel] Map " .. nama .. " atau Part Pusat-nya tidak ada di Workspace.")
		end
	end
end
require(ServerScriptService.Server.Pelataran).bangun(workspace:FindFirstChild(Config.Lobi.Folder)) -- memperluas lobi
Badan.siapkanGrup()

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(n)
	local r = Instance.new("RemoteEvent")
	r.Name = n
	r.Parent = remotes
	return r
end
local Kabar, Minta, Menu = remote("Kabar"), remote("Minta"), remote("Menu")
Kemajuan.kabarBeli = function(p, teks)
	Kabar:FireClient(p, "Toko", { teks = teks, ok = true })
end
Kemajuan.mulai(Lobi.status)
require(ServerScriptService.Server.Simpan).mulai(remote("Simpan"))

-- kumpulkan model hasil impor: letaknya bebas (Workspace / ReplicatedStorage / ServerStorage)
local wadah = Instance.new("Folder")
wadah.Name = "ModelKarakter"
for _, nama in Config.Urutan do
	for putaran = 1, 2 do -- nama yang sama persis didahulukan
		for _, tempat in { ReplicatedStorage, workspace, game:GetService("ServerStorage") } do
			if wadah:FindFirstChild(nama) then
				break
			end
			local ketemu
			for _, d in tempat:GetDescendants() do
				if d:IsA("Model") and (string.lower(d.Name) == string.lower(nama) or (putaran == 2 and string.lower(d.Name):find(string.lower(nama), 1, true))) and Rakit.cocok(d) then
					ketemu = d
					break
				end
			end
			if ketemu then
				ketemu.Name = nama
				ketemu.Parent = wadah
				break
			end
		end
	end
	if wadah:FindFirstChild(nama) then
		print(`[SetanDuel] Model {nama} ditemukan.`)
	else
		warn(`[SetanDuel] Model {nama} tidak ada di ServerStorage. Sementara memakai boneka balok.`)
	end
end
local teksturHP = game:GetService("ServerStorage"):FindFirstChild("TeksturHP") -- versi ringan untuk HP (hanya peta warna)
if teksturHP then
	teksturHP.Parent = wadah
end
for _, nama in { "TanganSetan", "AlatSkill", "Skin" } do -- tangan 3D untuk kartu skill PC, alat skill (keris, boneka, ...), dan tekstur skin
	local m = game:GetService("ServerStorage"):FindFirstChild(nama)
	if m then
		m.Parent = wadah
	end
end
wadah.Parent = ReplicatedStorage
remotes.Parent = ReplicatedStorage

local lagaPemain = {}
local daftarLaga = {} -- [laga] = true
local menonton = {} -- [pemain] = laga
local dipasangkan = {} -- [pemain] = true selama layar "Lawan ditemukan"
local catatanInput = {}
local batalkan -- tantangan (di bawah)

local function bebas(p)
	return not lagaPemain[p] and not dipasangkan[p] and not menonton[p]
end
local function karakterPemain(p)
	local k = p:GetAttribute("Karakter")
	return table.find(Config.Urutan, k) and Kemajuan.punya(p, k) and k or Config.Urutan[1]
end
local function rupaPemain(p) -- karakter beserta skin yang sedang dipakai
	return Config.rupa(karakterPemain(p), p:GetAttribute("Skin"))
end
local function peserta(p)
	return { pemain = p, karakter = rupaPemain(p), nama = p.DisplayName }
end
local function berhentiNonton(p, kabari)
	local l = menonton[p]
	if l then
		menonton[p] = nil
		l.penonton[p] = nil
		if kabari and p.Parent then
			Kabar:FireClient(p, "Tamat", { pulang = true })
		end
	end
end
local function keLobi(p) -- setelah duel: avatar muncul lagi di lobi
	if p.Parent and not lagaPemain[p] then
		p:SetAttribute("Duel", nil)
		Lobi.hidupkan(p)
	end
end

local mulai
function mulai(a, b, peta, latihan)
	for _, q in { a, b } do
		if q.pemain then
			Lobi.lepas(q.pemain)
			Lobi.singkirkan(q.pemain)
			dipasangkan[q.pemain] = nil
		end
	end
	local laga
	laga = Laga.baru({ a, b }, Kabar, function(l)
		Lobi.hapusDuel(l)
		daftarLaga[l] = nil
		for q in table.clone(l.penonton) do
			berhentiNonton(q, false)
		end
		local pulang = {}
		for _, q in l.peserta do
			if q.pemain and lagaPemain[q.pemain] == l then
				lagaPemain[q.pemain] = nil
				table.insert(pulang, q.pemain)
			end
		end
		if l:semuaMauUlang() then
			for _, p in pulang do
				dipasangkan[p] = true
			end
			task.delay(0.7, function() -- badan lama dibuang dulu
				for _, p in pulang do
					dipasangkan[p] = nil
				end
				for _, q in { a, b } do
					if q.pemain and (not q.pemain.Parent or lagaPemain[q.pemain]) then
						for _, r in { a, b } do
							if r.pemain and r.pemain.Parent and not lagaPemain[r.pemain] then
								Kabar:FireClient(r.pemain, "UlangBatal")
								keLobi(r.pemain)
							end
						end
						return
					end
				end
				mulai({ pemain = a.pemain, karakter = a.karakter, nama = a.nama, tingkat = a.tingkat }, { pemain = b.pemain, karakter = b.karakter, nama = b.nama, tingkat = b.tingkat }, l.peta)
			end)
		else
			for _, p in pulang do
				task.delay(0.75, keLobi, p)
			end
		end
	end, {
		peta = peta, hadiah = not latihan and Kemajuan.hadiah or nil, latihan = latihan, saatSkor = Lobi.skorDuel,
		saatPulang = function(p, l)
			if lagaPemain[p] == l then
				lagaPemain[p] = nil
				keLobi(p)
			end
		end,
	})
	for _, q in { a, b } do
		if q.pemain then
			lagaPemain[q.pemain] = laga
			q.pemain:SetAttribute("Duel", true)
		end
	end
	if not latihan then -- latihan tidak ditampilkan di daftar tonton
		Lobi.catatDuel(laga)
		daftarLaga[laga] = true
	end
end

-- dua pemain bertemu: keduanya melihat siapa lawannya sebentar, lalu duel dimulai
local function pasangkan(p, q, peta)
	for _, r in { p, q } do
		Lobi.lepas(r)
		batalkan(r)
		dipasangkan[r] = true
	end
	local lama = Config.Lobi.JedaMulai
	local function kirim(r, lawan)
		Kabar:FireClient(r, "Ketemu", { peta = peta, lama = lama, nama = lawan.DisplayName, id = lawan.UserId, karakter = rupaPemain(lawan), menang = lawan:GetAttribute("Menang") or 0 })
	end
	kirim(p, q)
	kirim(q, p)
	task.delay(lama, function()
		if p.Parent and q.Parent and not lagaPemain[p] and not lagaPemain[q] then
			mulai(peserta(p), peserta(q), peta)
			return
		end
		for _, r in { p, q } do
			dipasangkan[r] = nil
			if r.Parent then
				Kabar:FireClient(r, "KetemuBatal")
			end
		end
	end)
end

------------------------------------------------------------------ tantang pemain lain di server
local tantangan = {} -- [penantang] = { target, karakter, habis }
local jedaTantang = {}
function batalkan(p, alasan)
	local t = tantangan[p]
	if t then
		tantangan[p] = nil
		if t.target.Parent then
			Kabar:FireClient(t.target, "TantanganBatal", { dari = p.UserId })
		end
		if alasan and p.Parent then
			Kabar:FireClient(p, "TantanganInfo", { teks = alasan })
		end
	end
end
local function tantang(p, data)
	local target
	for _, q in Players:GetPlayers() do
		if q.UserId == data.target then
			target = q
		end
	end
	local now = os.clock()
	if not target or target == p then
		return
	elseif now < (jedaTantang[p] or 0) then
		Kabar:FireClient(p, "TantanganInfo", { teks = "Tunggu sebentar sebelum menantang lagi." })
		return
	elseif not bebas(target) then
		Kabar:FireClient(p, "TantanganInfo", { teks = target.DisplayName .. " sedang duel." })
		return
	end
	jedaTantang[p] = now + 3
	batalkan(p)
	Lobi.buangAntre(p)
	local t = { target = target }
	tantangan[p] = t
	local lama = Config.Umum.WaktuTantangan
	Kabar:FireClient(target, "Tantangan", { dari = p.UserId, nama = p.DisplayName, karakter = rupaPemain(p), lama = lama })
	Kabar:FireClient(p, "TantanganInfo", { teks = "Menunggu jawaban " .. target.DisplayName .. "…", tunggu = lama })
	task.delay(lama, function()
		if tantangan[p] == t then
			batalkan(p, target.DisplayName .. " tidak menjawab.")
		end
	end)
end
local function jawab(p, data)
	for penantang, t in tantangan do
		if t.target == p and penantang.UserId == data.dari then
			tantangan[penantang] = nil
			if not data.terima then
				Kabar:FireClient(penantang, "TantanganInfo", { teks = p.DisplayName .. " menolak." })
			elseif not bebas(penantang) or not bebas(p) or not penantang.Parent then
				Kabar:FireClient(p, "TantanganInfo", { teks = "Lawan sudah tidak tersedia." })
			else
				-- tantangan lain yang menuju kedua pemain ikut gugur
				for lain, u in tantangan do
					if u.target == p or u.target == penantang then
						batalkan(lain, u.target.DisplayName .. " sedang duel.")
					end
				end
				pasangkan(penantang, p, Config.UrutanPeta[math.random(#Config.UrutanPeta)])
			end
			return
		end
	end
	Kabar:FireClient(p, "TantanganInfo", { teks = "Tantangan sudah berakhir." })
end

local catatanMenu = {}
Menu.OnServerEvent:Connect(function(p, aksi, data)
	if type(aksi) ~= "string" then
		return
	end
	-- batasi banjir permintaan: paling banyak 12 per detik
	local now = os.clock()
	local c = catatanMenu[p] or { t = now, n = 0 }
	catatanMenu[p] = c
	if now - c.t > 1 then
		c.t, c.n = now, 0
	end
	c.n += 1
	if c.n > 12 then
		return
	end
	local laga = lagaPemain[p]
	if aksi == "Keluar" then
		Lobi.buangAntre(p)
		berhentiNonton(p, true)
		if laga then
			laga:keluar(p)
		end
		return
	elseif aksi == "Pulang" then
		if laga then
			laga:pulang(p)
		end
		return
	elseif aksi == "Ulang" then
		if laga then
			laga:mauUlang(p)
		end
		return
	elseif aksi == "Batal" then
		Lobi.buangAntre(p)
		batalkan(p)
		return
	end
	if not bebas(p) then
		return
	end
	data = type(data) == "table" and data or {}
	if type(data.karakter) == "string" and table.find(Config.Urutan, data.karakter) and Kemajuan.punya(p, data.karakter) then -- karakter terakhir yang dipilih; yang berbayar harus sudah dimiliki
		p:SetAttribute("Karakter", data.karakter)
		Kemajuan.ganti(p, "Karakter", data.karakter)
	end
	if aksi == "Tantang" then
		if type(data.target) == "number" then
			tantang(p, data)
		end
	elseif aksi == "Jawab" then
		if type(data.dari) == "number" then
			jawab(p, { dari = data.dari, terima = data.terima == true })
		end
	elseif aksi == "Cari" then
		batalkan(p)
		Lobi.antre(p)
	elseif aksi == "Toko" then
		if type(data.id) == "string" and type(data.mau) == "string" then
			local teks, ok = Kemajuan.toko(p, data.id, data.mau)
			if teks then
				Kabar:FireClient(p, "Toko", { teks = teks, ok = ok, id = data.id, mau = data.mau })
			end
		end
	elseif aksi == "Profil" then -- pasang / lepas gelar dan aura
		if type(data.id) == "string" then
			local teks, ok = Kemajuan.hias(p, data.id)
			if teks then
				Kabar:FireClient(p, "Profil", { teks = teks, ok = ok })
			end
		end
	elseif aksi == "Admin" then -- hak admin diperiksa di Kemajuan, bukan di client
		local sasaran
		for _, q in Players:GetPlayers() do
			if q.UserId == data.target then
				sasaran = q
			end
		end
		if type(data.aksi) == "string" and sasaran then
			local teks, ok = Kemajuan.admin(p, sasaran, data.aksi, data.n)
			if teks then
				Kabar:FireClient(p, "Profil", { teks = teks, ok = ok })
			end
		end
	elseif aksi == "Nonton" then
		for l in daftarLaga do
			if l.nomor == data.nomor then
				local alasan = l:tonton(p)
				if alasan then
					Kabar:FireClient(p, "TantanganInfo", { teks = alasan })
				else
					menonton[p] = l
					Lobi.lepas(p)
					batalkan(p)
				end
				break
			end
		end
	elseif aksi == "Tutorial" then -- mau dilatih, atau tidak. Dua-duanya dicatat supaya tidak ditawari lagi
		Kemajuan.tutorial(p)
		if data.mau == true then
			batalkan(p)
			mulai(peserta(p), { karakter = "Pocong", nama = "Boneka latihan", tingkat = "Boneka" }, "Candi", true)
		end
	elseif aksi == "Bot" then
		batalkan(p)
		local tingkat = Config.Bot.Tingkat[data.tingkat] and data.tingkat ~= "Boneka" and data.tingkat or "Sedang"
		local lawan = table.find(Config.Urutan, data.lawan) and data.lawan or Config.Urutan[math.random(#Config.Urutan)]
		local peta = Config.Peta[data.peta] and data.peta or Config.UrutanPeta[math.random(#Config.UrutanPeta)]
		mulai(peserta(p), { karakter = lawan, nama = "Bot " .. tingkat, tingkat = tingkat }, peta)
	end
end)

local SAH = { Ringan = true, Berat = true, Tangkis = true, Lepas = true, Elak = true, Jurus = true, Ultimate = true, Lewati = true }
Minta.OnServerEvent:Connect(function(p, aksi, arah)
	local laga = lagaPemain[p]
	if not laga or type(aksi) ~= "string" or not SAH[aksi] then
		return
	end
	-- batasi banjir input
	local now = os.clock()
	local c = catatanInput[p] or { t = now, n = 0 }
	catatanInput[p] = c
	if now - c.t > 1 then
		c.t, c.n = now, 0
	end
	c.n += 1
	if c.n > 40 then
		return
	end
	if aksi == "Elak" then
		if typeof(arah) ~= "Vector3" or arah ~= arah or arah.Magnitude < 0.01 or arah.Magnitude > 10 then
			return
		end
		arah = Vector3.new(arah.X, 0, arah.Z)
		arah = arah.Magnitude > 0.01 and arah.Unit or nil
	else
		arah = nil
	end
	laga:minta(p, aksi, { arah = arah, ping = p:GetNetworkPing() * 2 })
end)

local function sambut(p)
	Lencana.beri(p, "Welcome")
end
Players.PlayerAdded:Connect(sambut)
for _, p in Players:GetPlayers() do
	task.spawn(sambut, p)
end

Players.PlayerRemoving:Connect(function(p)
	Lobi.lepas(p)
	berhentiNonton(p, false)
	if lagaPemain[p] then
		lagaPemain[p]:keluar(p)
	end
	batalkan(p)
	for penantang, t in tantangan do
		if t.target == p then
			batalkan(penantang, p.DisplayName .. " keluar.")
		end
	end
	jedaTantang[p] = nil
	lagaPemain[p], dipasangkan[p] = nil, nil
	catatanInput[p], catatanMenu[p] = nil, nil
end)

Lobi.mulai({
	bebas = bebas, pasangkan = pasangkan,
	kabar = function(p, nama, data)
		Kabar:FireClient(p, nama, data)
	end,
})
