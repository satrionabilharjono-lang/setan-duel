--!nonstrict
--[[
	KEMAJUAN — semua data pemain: koin, kemenangan, karakter, skin, gelar, aura, dan pilihan Pengaturan.
	Disimpan dengan ProfileStore (buatan loleris): satu pemain = satu profil yang dikunci oleh server tempat ia bermain,
	jadi data tidak bisa dobel atau tertimpa server lain. Disimpan beberapa detik setelah duel, belanja, atau ganti gelar,
	lalu berkala, saat pemain keluar, dan saat server tutup. Di Studio datanya disimpan di gudang terpisah (Config.Data.DiStudio).
	JANGAN PERNAH diganti setelah rilis: nama "SetanDuelProfil1", kunci "p" .. UserId, dan nama isian di BAWAAN (data pemain hilang).
	Menambah isian baru di BAWAAN boleh.
]]
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")
local ServerScriptService = game:GetService("ServerScriptService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Rotasi = require(Shared.Rotasi)
local ProfileStore = require(ServerScriptService.Server.ProfileStore)
local Patung = require(ServerScriptService.Server.Patung)
local Kemajuan = {}

local BAWAAN = {
	Koin = 0, Menang = 0, Kalah = 0, Runtun = 0,
	Karakter = "", -- karakter terakhir yang dipilih
	Gelar = "", Aura = "",
	Punya = {}, -- [id barang / karakter / skin] = true
	Skin = {}, -- [karakter] = id skin yang sedang dipakai
	Pengaturan = {}, -- pilihan menu Pengaturan
	Hari = "", MenangHari = 0, BotHari = 0, -- hitungan harian (waktu Indonesia)
	Nota = {}, -- PurchaseId pembelian Robux yang sudah diberikan, supaya tidak dobel
	DataLama = false, -- true = data dari versi sebelum ProfileStore sudah dipindahkan
	Belanja = 0, -- jumlah Robux yang dibelanjakan di game ini, untuk papan Top Belanja
	PassDihitung = {}, -- [gamepass] = true: harganya sudah masuk hitungan Belanja
	Tutorial = false, -- true = tawaran tutorial sudah dijawab
	TanpaPapan = false, -- true = jumlah menangnya pernah ditambah admin, jadi tidak ikut papan juara
	-- update "Ibu Kost Ngamuk" (Januari 2027)
	Penunggu = { Hari = "", Menang = 0, Kuat = 0.2, Buku = {}, Ambil = {} }, -- menang berkoin hari ini, kesulitan, dan Penunggu yang pernah dikalahkan
	Login = { Terakhir = 0, Hari = 0 }, -- hadiah login: nomor hari terakhir diambil, dan hari ke berapa
	Misi = { Hari = 0, Maju = {}, Ambil = {}, Karakter = {} },
	Kode = {}, -- [kode] = true: sudah dipakai
	Teman = { Hari = 0, Jumlah = 0 }, -- bonus Tantang Teman yang sudah didapat hari ini
	DuelSelesai = 0, -- semua duel tuntas lawan pemain atau Penunggu (bukan catatan menang/kalah)
	Trial = "Belum", -- meminjam Zeus: "Belum", "Selesai", atau "Lewat" (pemain lama)
	VersiHadiah = 0,
}
local diStudio = RunService:IsStudio()
local mode = "Asli" -- "Asli", "Terpisah" (gudang khusus Studio), atau "Sementara" (hilang saat Play berhenti)
if diStudio then
	local m = Config.Data.DiStudio
	mode = m == true and "Asli" or (m == "Asli" or m == "Terpisah") and m or "Sementara"
end
local tiruan = mode == "Sementara"
local AKHIRAN = mode == "Terpisah" and "_Studio" or ""
local gudang = ProfileStore.New("SetanDuelProfil1" .. AKHIRAN, BAWAAN)
if tiruan then
	gudang = gudang.Mock
end
local peringkat, peringkatBelanja
if not tiruan then
	pcall(function()
		peringkat = DataStoreService:GetOrderedDataStore("SetanDuelMenang1" .. AKHIRAN)
		peringkatBelanja = DataStoreService:GetOrderedDataStore("SetanDuelBelanja1" .. AKHIRAN)
	end)
end
if diStudio then
	task.spawn(function() -- satu baris yang jelas di Output: data tes ini tersimpan atau tidak
		while ProfileStore.DataStoreState == "NotReady" do
			task.wait(0.1)
		end
		if tiruan then
			print("[SetanDuel] DATA: sementara saja, hilang saat Play berhenti (Config.Data.DiStudio).")
		elseif ProfileStore.DataStoreState ~= "Access" then
			tiruan = true
			warn("[SetanDuel] DATA: TIDAK TERSIMPAN. Nyalakan Game Settings > Security > Enable Studio Access to API Services, lalu Play lagi.")
		else
			print("[SetanDuel] DATA: tersimpan sungguhan" .. (mode == "Terpisah" and ", di tempat khusus Studio. Data pemain asli tidak tersentuh." or ", memakai DATA PEMAIN ASLI."))
		end
	end)
end

local HIASAN = Config.Hiasan -- gelar dan aura
local profil = {} -- [pemain] = profil ProfileStore (hanya selama sesinya hidup)
local gamepass = {} -- [pemain] = { DuaKali = true }
local menunggu = {} -- [pemain] = { fungsi yang dijalankan begitu data siap }
local rencana, simpanLalu, berhasil = {}, {}, {} -- jadwal simpan cepat, dan kapan terakhir berhasil

local function angka(v)
	return type(v) == "number" and v == v and math.floor(v) or 0
end
local function hariIni() -- berganti jam 00.00 WIB
	return os.date("!%Y-%m-%d", os.time() + 7 * 3600)
end
local function hidup(p)
	local o = profil[p]
	return o and o:IsActive() and o.Data or nil
end
Kemajuan.ambil = hidup
Kemajuan.hariIni = hariIni
-- simpan beberapa detik setelah data berubah, jadi koin tidak menunggu jadwal berkala. Paling sering 15 detik sekali tiap pemain
local simpanSegera
function simpanSegera(p)
	if rencana[p] or not hidup(p) then
		return
	end
	rencana[p] = true
	task.delay(math.max(2, 15 - (os.clock() - (simpanLalu[p] or -99))), function()
		rencana[p] = nil
		local o = profil[p]
		if not hidup(p) then
			return
		end
		local mulai = os.clock()
		simpanLalu[p] = mulai
		o:Save()
		task.wait(8)
		if profil[p] == o and (berhasil[p] or -1) < mulai then -- database Roblox sedang gagal: coba lagi
			simpanSegera(p)
		end
	end)
end

------------------------------------------------------------------ kepemilikan
function Kemajuan.punya(p, id)
	local K = Config.Karakter[id]
	if K and not Config.Skin[id] and not K.Harga and not K.Khusus then
		return true -- karakter gratis
	end
	local d = hidup(p)
	if d and d.Punya[id] then
		return true
	end
	for nama in gamepass[p] or {} do
		local G = Config.Gamepass[nama]
		if G.Karakter and table.find(G.Karakter, id) then
			return true
		end
	end
	return false
end
local function pasangAtribut(p)
	local d = hidup(p)
	if not d then
		return
	end
	for _, k in { "Koin", "Menang", "Kalah", "Runtun", "Gelar", "Aura" } do
		p:SetAttribute(k, d[k])
	end
	local punya, skin = {}, {}
	for id in d.Punya do
		table.insert(punya, id)
	end
	for nama in gamepass[p] or {} do
		for _, id in Config.Gamepass[nama].Karakter or {} do
			if not d.Punya[id] then
				table.insert(punya, id)
			end
		end
	end
	for _, id in d.Skin do
		table.insert(skin, id)
	end
	table.sort(punya)
	table.sort(skin)
	p:SetAttribute("Punya", table.concat(punya, ","))
	p:SetAttribute("Skin", table.concat(skin, ","))
	local s = p:FindFirstChild("leaderstats")
	if s then
		s.Menang.Value, s.Koin.Value = d.Menang, d.Koin
	end
end

function Kemajuan.segar(p) -- data diubah modul lain (Hadiah): tampilkan dan simpan
	pasangAtribut(p)
	simpanSegera(p)
end
function Kemajuan.duaKali(p)
	return gamepass[p] ~= nil and gamepass[p].DuaKali == true
end

------------------------------------------------------------------ gamepass
local MarketplaceService = game:GetService("MarketplaceService")
local function dapatGamepass(p, nama)
	gamepass[p] = gamepass[p] or {}
	gamepass[p][nama] = true
	p:SetAttribute("GP_" .. nama, true)
	pasangAtribut(p)
end
-- harga gamepass masuk hitungan Belanja satu kali, dan hanya kalau Roblox memastikan pemain itu memang memilikinya
local function hitungPass(p, nama, G)
	local d = hidup(p)
	if not d or d.PassDihitung[nama] or (diStudio and mode == "Asli") then
		return
	end
	if game.CreatorType == Enum.CreatorType.User and p.UserId == game.CreatorId then
		return -- pemilik game otomatis dianggap punya semua gamepass, padahal tidak membeli
	end
	local ok, isi = pcall(function()
		return MarketplaceService:GetProductInfoAsync(G.Id, Enum.InfoType.GamePass)
	end)
	local harga = ok and type(isi) == "table" and angka(isi.PriceInRobux) or 0
	d = hidup(p) -- menunggu harga butuh waktu: pastikan sesinya masih sama dan belum terhitung
	if d and not d.PassDihitung[nama] then
		d.PassDihitung[nama] = true
		d.Belanja += harga > 0 and harga or G.Saran
		simpanSegera(p)
	end
end
local function periksaGamepass(p) -- -> true kalau semua gamepass terjawab
	local lengkap = true
	for nama, G in Config.Gamepass do
		if G.Id > 0 then
			local terjawab = false
			for k = 1, 3 do
				local ok, ya = pcall(function()
					return MarketplaceService:UserOwnsGamePassAsync(p.UserId, G.Id)
				end)
				if ok then
					terjawab = true
					if ya and p.Parent then
						dapatGamepass(p, nama)
						task.spawn(hitungPass, p, nama, G)
					end
					break
				end
				task.wait(k * 2)
			end
			lengkap = lengkap and terjawab
		end
	end
	return lengkap
end

------------------------------------------------------------------ buka & tutup sesi data
-- data dari versi lama (sebelum ProfileStore) dipindahkan satu kali saja
local function pindahkanLama(p, d)
	if d.DataLama or tiruan or mode ~= "Asli" then
		return
	end
	local ok, lama, atur
	for k = 1, 3 do
		ok, lama, atur = pcall(function()
			return DataStoreService:GetDataStore("SetanDuelKemajuan1"):GetAsync("p" .. p.UserId), DataStoreService:GetDataStore("SetanDuelPengaturan1"):GetAsync("p" .. p.UserId)
		end)
		if ok then
			break
		end
		task.wait(k)
	end
	if not ok or hidup(p) ~= d then
		return -- dicoba lagi di kunjungan berikutnya
	end
	d.DataLama = true
	if type(lama) == "table" then
		for _, k in { "Koin", "Menang", "Kalah" } do
			d[k] += math.max(angka(lama[k]), 0)
		end
		d.Runtun = math.max(d.Runtun, angka(lama.Runtun))
		for _, id in type(lama.Punya) == "table" and lama.Punya or {} do
			if HIASAN[id] then
				d.Punya[id] = true
			end
		end
		for _, k in { "Gelar", "Aura" } do
			if d[k] == "" and d.Punya[lama[k] or ""] then
				d[k] = lama[k]
			end
		end
		if d.Karakter == "" and type(lama.Karakter) == "string" then
			d.Karakter = lama.Karakter
		end
	end
	if type(atur) == "table" then
		for k, v in atur do
			if d.Pengaturan[k] == nil then
				d.Pengaturan[k] = v
			end
		end
	end
end
local function terbuka(d, id) -- gelar / aura: menangnya cukup, atau dulu pernah dibeli
	local h = HIASAN[id]
	return h ~= nil and (d.Menang >= h.Menang or d.Punya[id] == true)
end
-- tingkat yang baru saja terbuka. Kalau belum memakai apa-apa, gelar dan auranya langsung dipasang
local function cekTingkat(d, menangLama)
	local baru
	for _, t in Config.Tingkat do
		if menangLama < t.Menang and d.Menang >= t.Menang then
			baru = t
		end
	end
	if baru then
		for _, k in { "Gelar", "Aura" } do
			if d[k] == "" and baru[k] then
				d[k] = baru[k].Id
			end
		end
	end
	return baru
end
local passDiperiksa = {} -- [pemain] = true setelah Roblox menjawab gamepass apa saja yang ia punya
local function dariPass(id) -- skin yang ikut di sebuah gamepass
	for _, G in Config.Gamepass do
		if G.Karakter and table.find(G.Karakter, id) then
			return true
		end
	end
	return false
end
local function rapikan(p, d) -- isian yang barangnya sudah tidak ada di Config tidak boleh merusak apa pun
	for _, k in { "Koin", "Menang", "Kalah", "Runtun", "MenangHari", "BotHari", "Belanja" } do
		d[k] = math.max(angka(d[k]), 0)
	end
	for _, k in { "Gelar", "Aura" } do
		if d[k] ~= "" and not (terbuka(d, d[k]) and HIASAN[d[k]].Jenis == k) then
			d[k] = ""
		end
	end
	for dasar, id in table.clone(d.Skin) do
		if not (Config.Skin[id] and Config.Skin[id].Untuk == dasar and (Kemajuan.punya(p, id) or not passDiperiksa[p] and dariPass(id))) then
			d.Skin[dasar] = nil
		end
	end
end
local function muat(p)
	if profil[p] or menunggu[p] then
		return
	end
	menunggu[p] = {}
	local s = Instance.new("Folder")
	s.Name = "leaderstats"
	for _, n in { "Menang", "Koin" } do
		local v = Instance.new("IntValue")
		v.Name = n
		v.Parent = s
	end
	s.Parent = p
	local o = gudang:StartSessionAsync("p" .. p.UserId, {
		Cancel = function()
			return p.Parent == nil
		end,
	})
	if not o then -- server sedang tutup, atau data masih dipegang server lain
		if p.Parent ~= nil then
			p:Kick("Datamu belum bisa dimuat. Tunggu sebentar lalu masuk lagi ya, koinmu aman.")
		end
		menunggu[p] = nil
		return
	end
	o:AddUserId(p.UserId)
	o:Reconcile()
	o.OnAfterSave:Connect(function(isi)
		berhasil[p] = os.clock()
		if p.Parent ~= nil and not tiruan then
			p:SetAttribute("Tersimpan", os.time()) -- ditampilkan di jendela Profil
		end
		if diStudio and not tiruan then
			print(`[SetanDuel] Data {p.Name} tersimpan: {isi.Koin} koin, {isi.Menang} menang.`)
		end
	end)
	o.OnSessionEnd:Connect(function()
		profil[p] = nil
		if p.Parent ~= nil then
			p:Kick("Datamu dibuka di server lain. Masuk lagi untuk melanjutkan.")
		end
	end)
	if p.Parent == nil then
		o:EndSession()
		menunggu[p] = nil
		return
	end
	profil[p] = o
	local d = o.Data
	pindahkanLama(p, d)
	rapikan(p, d)
	pasangAtribut(p)
	task.spawn(function()
		if not periksaGamepass(p) then
			return -- Roblox tidak menjawab: skin dari paket dibiarkan terpasang
		end
		passDiperiksa[p] = true
		local kini = hidup(p)
		if kini then
			rapikan(p, kini)
			pasangAtribut(p)
		end
	end)
	for _, fn in menunggu[p] or {} do
		fn(d)
	end
	menunggu[p] = nil
	if d.Karakter ~= "" and not p:GetAttribute("Karakter") and table.find(Config.Urutan, d.Karakter) and Kemajuan.punya(p, d.Karakter) then
		p:SetAttribute("Karakter", d.Karakter)
	end
	p:SetAttribute("ModeData", tiruan and "Sementara" or mode)
	p:SetAttribute("TawarTutorial", not d.Tutorial and d.Menang + d.Kalah + d.Koin == 0 and next(d.Punya) == nil) -- hanya pemain yang benar-benar baru
	p:SetAttribute("DataSiap", true)
	if diStudio then
		print(`[SetanDuel] Data {p.Name} dimuat: {d.Koin} koin, {d.Menang} menang.`)
	end
end
function Kemajuan.saatSiap(p, fn) -- jalankan fn(data) sekarang, atau begitu data selesai dimuat
	local d = hidup(p)
	if d then
		fn(d)
	elseif menunggu[p] then
		table.insert(menunggu[p], fn)
	end
end

------------------------------------------------------------------ mengubah data
function Kemajuan.tambah(p, isi) -- { Koin = 50, Menang = 1 }
	Kemajuan.saatSiap(p, function(d)
		for k, v in isi do
			d[k] = math.max(d[k] + v, 0)
		end
		pasangAtribut(p)
		simpanSegera(p)
	end)
end
function Kemajuan.ganti(p, k, v)
	Kemajuan.saatSiap(p, function(d)
		if d[k] ~= v then
			d[k] = v
			pasangAtribut(p)
		end
	end)
end

function Kemajuan.tutorial(p)
	p:SetAttribute("TawarTutorial", nil)
	Kemajuan.saatSiap(p, function(d)
		if not d.Tutorial then
			d.Tutorial = true
			simpanSegera(p)
		end
	end)
end

-- hadiah satu duel. info = { menang, bot = "Sulit" / nil, ronde = ronde yang dimenangkan, lama = detik, keluar = lawan kabur }
function Kemajuan.hadiah(p, info)
	local K, d = Config.Koin, hidup(p)
	if not d then
		return nil
	end
	if d.Hari ~= hariIni() then
		d.Hari, d.MenangHari, d.BotHari = hariIni(), 0, 0
	end
	if info.bot and Kemajuan.hadiahBot then -- Latihan dan Penunggu Arena: aturannya di server/Penunggu
		local h = Kemajuan.hadiahBot(p, info, d)
		if h then
			Kemajuan.sesudahDuel(p, d, info)
			pasangAtribut(p)
			simpanSegera(p)
			return h
		end
	end
	local baris, menangLama = {}, d.Menang
	local function isi(teks, koin)
		koin = math.floor(koin + 0.5)
		if koin > 0 then
			table.insert(baris, { teks, koin })
		end
	end
	local sah = info.lama >= K.MinimalDuel and not info.kabur
	if sah then
		local lelah = info.bot and d.BotHari >= K.LelahBot.Setelah and K.LelahBot.Kali or 1
		if info.keluar then
			isi("Lawan menyerah", info.bot and 0 or K.LawanKeluar)
		elseif info.bot then
			isi(info.menang and "Menang lawan bot" or "Latihan", (info.menang and K.MenangBot[info.bot] or K.KalahBot) * lelah)
		else
			isi(info.menang and "Menang duel" or "Ikut bertarung", info.menang and K.MenangPemain or K.KalahPemain)
		end
		isi("Ronde dimenangkan", (info.ronde or 0) * K.PerRonde * lelah * (info.bot and 0.5 or 1))
		if info.bot and info.menang then
			d.BotHari += 1
		end
	end
	if not info.bot and (info.lama >= K.MinimalDuel or not info.menang) then
		if info.menang then
			isi("Menang beruntun", math.min(d.Runtun, K.RuntunMaks) * K.PerRuntun)
			if sah and not info.keluar and d.MenangHari == 0 then
				isi("Menang pertama hari ini", K.MenangPertama)
			end
			d.MenangHari += 1
		end
		d.Runtun = info.menang and d.Runtun + 1 or 0
		if info.menang then
			d.Menang += 1
		else
			d.Kalah += 1
		end
	end
	if Kemajuan.sesudahDuel then -- misi harian dan bonus teman
		Kemajuan.sesudahDuel(p, d, info, isi)
	end
	local jumlah = 0
	for _, b in baris do
		jumlah += b[2]
	end
	if jumlah > 0 and gamepass[p] and gamepass[p].DuaKali then
		table.insert(baris, { "Bonus 2x Koin", jumlah })
		jumlah *= 2
	end
	local sebelum = d.Koin
	d.Koin += jumlah
	local t = cekTingkat(d, menangLama)
	pasangAtribut(p)
	simpanSegera(p)
	return { jumlah = jumlah, sebelum = sebelum, rincian = baris, gelar = t and t.Gelar and t.Gelar.Id, aura = t and t.Aura and t.Aura.Id }
end

-- Shop dan Wardrobe memakai satu pintu ini, jadi datanya tidak mungkin berbeda. -> pesan, berhasil
-- mau = "beli" (id = karakter berbayar atau skin), "pakai" (harus sudah dimiliki), "asli" (id = karakter atau skinnya: kembali ke tampilan bawaan)
function Kemajuan.toko(p, id, mau)
	local S = Config.Skin[id]
	local K = not S and table.find(Config.Urutan, id) and Config.Karakter[id] or nil
	local barang = S or K
	if not barang then
		return nil
	end
	local d = hidup(p)
	if not d then
		return "Datamu belum termuat. Coba lagi sebentar.", false
	end
	local pesan
	if mau == "asli" then
		local dasar = S and S.Untuk or id
		d.Skin[dasar] = nil
		pesan = Config.Karakter[dasar].Nama .. " kembali ke tampilan asli."
	elseif mau == "beli" then
		if Kemajuan.punya(p, id) then
			return barang.Nama .. " sudah kamu miliki.", false
		elseif barang.Khusus then
			return barang.Nama .. " hanya didapat dari " .. barang.Khusus .. ".", false
		elseif not barang.Harga then
			return nil
		elseif barang.JualSejak and os.time() < barang.JualSejak then
			return barang.Nama .. " belum dijual. " .. barang.SebelumJual, false
		elseif not Rotasi.dijual(id, os.time()) then
			return barang.Nama .. " sedang tidak ada di etalase.", false
		elseif d.Koin < barang.Harga then
			return "Koinmu kurang " .. (barang.Harga - d.Koin) .. ".", false
		end
		d.Koin -= barang.Harga
		d.Punya[id] = true
		pesan = barang.Nama .. " sekarang milikmu."
	elseif mau == "pakai" then
		if not Kemajuan.punya(p, id) then
			return barang.Nama .. " belum kamu miliki.", false
		elseif S then
			d.Skin[S.Untuk] = id
		else
			d.Karakter = id
			p:SetAttribute("Karakter", id)
		end
		pesan = barang.Nama .. " dipakai."
	else
		return nil
	end
	pasangAtribut(p)
	simpanSegera(p)
	return pesan, true
end

-- pasang / lepas gelar atau aura dari jendela Profil -> pesan, berhasil
function Kemajuan.hias(p, id)
	local h, d = HIASAN[id], hidup(p)
	if not h then
		return nil
	elseif not d then
		return "Datamu belum termuat. Coba lagi sebentar.", false
	elseif not terbuka(d, id) then
		return "Menang " .. (h.Menang - d.Menang) .. " kali lagi untuk membukanya.", false
	end
	local lepas = d[h.Jenis] == id
	d[h.Jenis] = lepas and "" or id
	pasangAtribut(p)
	simpanSegera(p)
	return h.Nama .. (lepas and " dilepas." or " dipakai."), true
end

------------------------------------------------------------------ admin: alat tes untuk pemilik game
local admin = {} -- [pemain] = true. Diputuskan di sini; client hanya menampilkan tombolnya
local function periksaAdmin(p)
	local ya = diStudio or table.find(Config.Admin.UserId, p.UserId) ~= nil
	if not ya and game.CreatorId > 0 then
		if game.CreatorType == Enum.CreatorType.User then
			ya = p.UserId == game.CreatorId
		else
			local ok, pangkat = pcall(function()
				return p:GetRankInGroupAsync(game.CreatorId)
			end)
			ya = ok and pangkat == 255 -- pemilik grup
		end
	end
	if ya and p.Parent then
		admin[p] = true
		p:SetAttribute("Admin", true)
	end
end
function Kemajuan.admin(p, sasaran, aksi, n)
	if not admin[p] then
		return nil
	end
	local d = hidup(sasaran)
	if not d then
		return "Data pemain itu belum termuat.", false
	end
	local pesan
	if aksi == "Koin" and table.find(Config.Admin.Koin, n) then
		d.Koin = math.min(d.Koin + n, 1e9)
		pesan = "+" .. n .. " koin"
	elseif aksi == "KoinNol" then
		d.Koin = 0
		pesan = "Koin jadi 0"
	elseif aksi == "Menang" and (n == 1 or n == 10) then
		local lama = d.Menang
		d.Menang += n
		d.TanpaPapan = true -- angka buatan tidak boleh masuk papan juara
		cekTingkat(d, lama)
		pesan = "+" .. n .. " menang"
	elseif aksi == "MenangNol" then
		d.Menang, d.Kalah, d.Runtun, d.TanpaPapan = 0, 0, 0, false
		for id in HIASAN do
			d.Punya[id] = nil
		end
		pesan = "Catatan menang dan gelar dikosongkan"
	elseif aksi == "Buka" or aksi == "Kunci" then
		local isi = aksi == "Buka" or nil
		for _, id in Config.Urutan do
			if Config.Karakter[id].Harga or Config.Karakter[id].Khusus then
				d.Punya[id] = isi
			end
		end
		for id in Config.Skin do
			d.Punya[id] = isi
		end
		pesan = isi and "Semua karakter dan skin terbuka" or "Karakter dan skin berbayar terkunci lagi"
	elseif aksi == "Belanja" and diStudio and mode ~= "Asli" then -- hanya untuk melihat papannya di Studio
		d.Belanja += 100
		pesan = "+100 belanja (tes Studio)"
	elseif aksi == "Simpan" then
		pesan = "Menyimpan sekarang"
	else
		return nil
	end
	rapikan(sasaran, d)
	if d.Karakter ~= "" and not Kemajuan.punya(sasaran, d.Karakter) then
		d.Karakter = Config.Urutan[1]
		sasaran:SetAttribute("Karakter", d.Karakter)
	end
	pasangAtribut(sasaran)
	if aksi == "Simpan" and os.clock() - (simpanLalu[sasaran] or -99) > 7 then
		simpanLalu[sasaran] = os.clock()
		profil[sasaran]:Save()
	else
		simpanSegera(sasaran)
	end
	print(`[SetanDuel] Admin {p.Name} -> {sasaran.Name}: {pesan}.`)
	return pesan .. (sasaran ~= p and " untuk " .. sasaran.DisplayName or "") .. ".", true
end

------------------------------------------------------------------ pembelian Robux
-- Cara resmi ProfileStore: koin dan nomor nota masuk ke data bersamaan, lalu Roblox baru diberi tahu "selesai"
-- setelah nota itu benar-benar tersimpan. Jadi tidak ada yang bayar tapi koinnya hilang, dan tidak ada koin dobel.
local function terimaNota(nota)
	local BELUM, SELESAI = Enum.ProductPurchaseDecision.NotProcessedYet, Enum.ProductPurchaseDecision.PurchaseGranted
	local produk
	for _, P in Config.Produk do
		if P.Id > 0 and P.Id == nota.ProductId then
			produk = P
		end
	end
	local p = Players:GetPlayerByUserId(nota.PlayerId)
	if not produk or not p then
		return BELUM
	end
	while not profil[p] and p.Parent ~= nil do
		task.wait()
	end
	local o = profil[p]
	if not o or not o:IsActive() then
		return BELUM
	end
	local id = tostring(nota.PurchaseId)
	if not table.find(o.Data.Nota, id) then
		o.Data.Koin += produk.Koin
		if not (diStudio and mode == "Asli") then
			local bayar = angka(nota.CurrencySpent)
			o.Data.Belanja += bayar > 0 and bayar or produk.Saran
		end
		while #o.Data.Nota >= 100 do
			table.remove(o.Data.Nota, 1)
		end
		table.insert(o.Data.Nota, id)
		pasangAtribut(p)
		if Kemajuan.kabarBeli then
			Kemajuan.kabarBeli(p, "+" .. produk.Koin .. " koin. Terima kasih!")
		end
	end
	local function tersimpan()
		local n = o.LastSavedData and o.LastSavedData.Nota
		return n ~= nil and table.find(n, id) ~= nil
	end
	while o:IsActive() and not tersimpan() do
		o:Save()
		local akhir = o.LastSavedData
		local batas = os.clock() + 10
		while o:IsActive() and o.LastSavedData == akhir and os.clock() < batas do
			task.wait()
		end
	end
	return tersimpan() and SELESAI or BELUM
end

------------------------------------------------------------------ papan juara: 10 kemenangan dan 10 belanja terbanyak di semua server
local namaPemain = {}
local PAPAN = {
	Juara = { gudang = peringkat, isi = "Menang", lama = {} },
	Belanja = { gudang = peringkatBelanja, isi = "Belanja", lama = {} },
}
local function masukPapan(q, d) -- kemenangan yang pernah ditambah admin tidak ikut
	return d[q.isi] > 0 and not (q.isi == "Menang" and d.TanpaPapan)
end
local function kirimPeringkat(p)
	local d = profil[p] and profil[p].Data
	if not d then
		return
	end
	for _, q in PAPAN do
		local jumlah = d[q.isi]
		if q.gudang and masukPapan(q, d) and q.lama[p] ~= jumlah then
			local ok = pcall(function()
				q.gudang:SetAsync(tostring(p.UserId), jumlah)
			end)
			if ok then
				q.lama[p] = jumlah
			end
		end
	end
end
local function segarkanPapan(wadah, nama, q)
	local daftar, semua = {}, false
	if q.gudang then
		semua = pcall(function()
			for _, r in q.gudang:GetSortedAsync(false, 10):GetCurrentPage() do
				local id = tonumber(r.key)
				if id and not namaPemain[id] then
					local ok, n = pcall(function()
						return Players:GetNameFromUserIdAsync(id)
					end)
					namaPemain[id] = ok and n or nil
				end
				table.insert(daftar, { namaPemain[id] or "Pemain", r.value, id })
			end
		end)
	end
	if not semua or #daftar == 0 then -- database belum bisa dipakai: tampilkan pemain di server ini
		daftar = {}
		for p, o in profil do
			if masukPapan(q, o.Data) then
				table.insert(daftar, { p.Name, o.Data[q.isi], p.UserId })
			end
		end
		table.sort(daftar, function(a, b)
			return a[2] > b[2]
		end)
		for i = #daftar, 11, -1 do
			daftar[i] = nil
		end
	end
	wadah:SetAttribute(nama, HttpService:JSONEncode(daftar))
	task.spawn(Patung.atur, nama, daftar)
end

function Kemajuan.mulai(wadah)
	Patung.mulai(wadah)
	local function datang(p)
		task.spawn(periksaAdmin, p)
		muat(p)
	end
	Players.PlayerAdded:Connect(datang)
	for _, p in Players:GetPlayers() do
		task.spawn(datang, p)
	end
	Players.PlayerRemoving:Connect(function(p)
		task.defer(function() -- hasil duel terakhir dicatat dulu
			local o = profil[p]
			if o then
				task.spawn(kirimPeringkat, p)
				o:EndSession() -- menyimpan lalu melepas kunci data
			end
			profil[p], gamepass[p], menunggu[p], passDiperiksa[p] = nil, nil, nil, nil
			admin[p], simpanLalu[p], berhasil[p] = nil, nil, nil
			task.delay(30, function()
				for _, q in PAPAN do
					q.lama[p] = nil
				end
			end)
		end)
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p, id, jadi)
		if jadi then
			for nama, G in Config.Gamepass do
				if G.Id > 0 and G.Id == id then
					dapatGamepass(p, nama)
					task.delay(6, function() -- dihitung kalau Roblox sudah mengakuinya; kalau belum, di kunjungan berikutnya
						local ok, ya = pcall(function()
							return MarketplaceService:UserOwnsGamePassAsync(p.UserId, id)
						end)
						if ok and ya and p.Parent then
							hitungPass(p, nama, G)
						end
					end)
					if Kemajuan.kabarBeli then
						Kemajuan.kabarBeli(p, G.Nama .. " aktif. Terima kasih!")
					end
				end
			end
		end
	end)
	MarketplaceService.ProcessReceipt = terimaNota
	task.spawn(function()
		task.wait(3)
		while true do
			for p in table.clone(profil) do
				kirimPeringkat(p)
			end
			for nama, q in PAPAN do
				pcall(segarkanPapan, wadah, nama, q)
			end
			task.wait(75)
		end
	end)
end

return Kemajuan
