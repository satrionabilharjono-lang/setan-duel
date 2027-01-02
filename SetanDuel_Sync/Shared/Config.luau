--!nonstrict
--[[
	CONFIG — semua angka penting ada di sini.
	Waktu = detik, jarak = stud, sudut = derajat.
	Kena  = daftar detik saat pukulan mengenai lawan (boleh lebih dari satu)
	Selesai = lama total gerakan
	Lanjut  = mulai detik ini boleh sambung ke aksi lain
]]
local Config = {}

-- ISIAN pemilik game (ID gamepass, paket koin, suara, gambar) ada di file sendiri supaya tidak pernah tertimpa update.
-- Salah ketik di sana tidak boleh mematikan game: isinya diabaikan dan ada peringatan di Output.
local adaIsian, Isian = pcall(function()
	return require(script.Parent:WaitForChild("Isian", 10))
end)
if not adaIsian or type(Isian) ~= "table" then
	warn("[SetanDuel] ISIAN: file Isian tidak terbaca, jadi suara dan ID Robux memakai bawaan. Cek tanda kutip dan koma di baris yang terakhir diubah. " .. tostring(Isian))
	Isian = {}
end
local function isian(nama)
	return type(Isian[nama]) == "table" and Isian[nama] or {}
end

Config.Umum = {
	NyawaMaks = 100,
	PosturMaks = 100,
	MeterMaks = 100,
	RondeMenang = 2, -- menang 2 ronde = menang duel
	WaktuRonde = 99,
	JedaAwal = 3.2, -- intro sebelum "MULAI"
	JedaAkhir = 4.0,
	JedaTamat = 24, -- layar hasil: kembali ke lobi otomatis setelah ini (pemain bisa menekan tombolnya lebih cepat)
	JarakMulai = 16,
	RadiusArena = 34,
	WaktuTantangan = 20, -- detik untuk menjawab tantangan duel
	JarakPagar = 1.5, -- petarung berhenti sejauh ini dari tepi arena
}

--[[ ARENA — pilihan tempat duel. Tiap arena adalah satu Model di Workspace (nama = Folder) dengan Part "Pusat" di tengahnya.
	Semua arena berukuran dan berlantai sama supaya adil; yang berbeda hanya suasananya.
	Cahaya = pengaturan Lighting khusus arena itu. Yang tidak ditulis mengikuti Lighting di place. ]]
Config.Peta = {
	Desa = { Nama = "DESA TERLARANG", Folder = "ArenaDesa", Aura = Color3.fromRGB(255, 176, 92), Daun = true, Mata = true, Kelelawar = true, Sinar = true,
		Cahaya = { Ambient = Color3.fromRGB(98, 104, 118), OutdoorAmbient = Color3.fromRGB(94, 102, 122), Tint = Color3.fromRGB(255, 246, 232), Kabut = Color3.fromRGB(104, 112, 126), Peluruhan = Color3.fromRGB(34, 32, 38), Tebal = 0.36 } },
	Pasar = { Nama = "PASAR MALAM ANGKER", Folder = "ArenaPasar", Aura = Color3.fromRGB(236, 92, 170), Kelelawar = true,
		Cahaya = { Ambient = Color3.fromRGB(110, 98, 124), OutdoorAmbient = Color3.fromRGB(100, 90, 126), Tint = Color3.fromRGB(255, 240, 250), Kabut = Color3.fromRGB(104, 78, 122), Peluruhan = Color3.fromRGB(46, 20, 46), Tebal = 0.32, Jenuh = 0.1 } },
	Candi = { Nama = "CANDI TERKUTUK", Folder = "Arena", Aura = Color3.fromRGB(168, 104, 255), Daun = true, Mata = true, Kelelawar = true, Sinar = true, Cahaya = {} },
	Hutan = { Nama = "HUTAN LARANGAN", Folder = "ArenaHutan", Aura = Color3.fromRGB(84, 222, 168), Daun = true, Mata = true, Sinar = true,
		Cahaya = { Ambient = Color3.fromRGB(88, 112, 110), OutdoorAmbient = Color3.fromRGB(82, 112, 112), Tint = Color3.fromRGB(232, 255, 246), Kabut = Color3.fromRGB(74, 116, 108), Peluruhan = Color3.fromRGB(14, 38, 34), Tebal = 0.42 } },
	Sakit = { Nama = "RUMAH SAKIT TUA", Folder = "ArenaSakit", Aura = Color3.fromRGB(150, 226, 236), Kelelawar = true,
		Cahaya = { Ambient = Color3.fromRGB(104, 118, 112), OutdoorAmbient = Color3.fromRGB(92, 110, 108), Tint = Color3.fromRGB(236, 255, 246), Kabut = Color3.fromRGB(84, 106, 102), Peluruhan = Color3.fromRGB(22, 32, 32), Tebal = 0.38, Jenuh = -0.12 } },
	Pantai = { Nama = "PANTAI LARUNG", Folder = "ArenaPantai", Aura = Color3.fromRGB(86, 214, 226), Kelelawar = true, Sinar = true,
		Cahaya = { Ambient = Color3.fromRGB(96, 110, 130), OutdoorAmbient = Color3.fromRGB(94, 112, 140), Tint = Color3.fromRGB(240, 250, 255), Kabut = Color3.fromRGB(92, 122, 142), Peluruhan = Color3.fromRGB(20, 34, 48), Tebal = 0.33 } },
	Kuburan = { Nama = "KUBURAN KERAMAT", Folder = "ArenaKuburan", Aura = Color3.fromRGB(132, 158, 255), Daun = true, Mata = true, Kelelawar = true, Sinar = true,
		Cahaya = { Ambient = Color3.fromRGB(94, 100, 124), OutdoorAmbient = Color3.fromRGB(88, 96, 128), Tint = Color3.fromRGB(238, 242, 255), Kabut = Color3.fromRGB(84, 94, 124), Peluruhan = Color3.fromRGB(20, 22, 40), Tebal = 0.42 } },
	Stasiun = { Nama = "STASIUN MATI", Folder = "ArenaStasiun", Aura = Color3.fromRGB(255, 122, 78), Kelelawar = true,
		Cahaya = { Ambient = Color3.fromRGB(112, 100, 100), OutdoorAmbient = Color3.fromRGB(104, 94, 104), Tint = Color3.fromRGB(255, 244, 232), Kabut = Color3.fromRGB(118, 100, 98), Peluruhan = Color3.fromRGB(42, 26, 26), Tebal = 0.37 } },
	-- TanpaGerbang = tidak punya gerbang di lobi; didapat lewat Main Cepat, lawan bot, dan tantang teman
	Kost = { Nama = "KOS-KOSAN", Folder = "ArenaKost", Aura = Color3.fromRGB(255, 176, 96), Kelelawar = true, TanpaGerbang = true, Lampu = 0.62,
		Cahaya = { Ambient = Color3.fromRGB(114, 102, 110), OutdoorAmbient = Color3.fromRGB(106, 94, 114), Tint = Color3.fromRGB(255, 244, 234), Kabut = Color3.fromRGB(112, 92, 112), Peluruhan = Color3.fromRGB(44, 26, 40), Tebal = 0.35 } },
}
Config.UrutanPeta = { "Desa", "Pasar", "Candi", "Hutan", "Sakit", "Pantai", "Kuburan", "Stasiun", "Kost" }

Config.Lobi = {
	Folder = "Lobi", Kelelawar = true, Sinar = true, Daun = true,
	Luas = 26, -- jarak tembok lobi dari pusatnya = 50 + angka ini. Dipakai supaya rumput dan bukit mulai di luar tembok; ubah hanya kalau temboknya kamu geser
	Jalan = 16, -- laju jalan avatar
	Lari = 25, -- laju saat menahan Shift (HP: otomatis kalau stik didorong penuh)
	JedaMulai = 3.2, -- detik layar "Lawan ditemukan" sebelum duel dimulai
	TawarBot = 20, -- detik mencari tanpa hasil sebelum ditawari lawan bot
	Cahaya = { Ambient = Color3.fromRGB(104, 100, 128), OutdoorAmbient = Color3.fromRGB(98, 96, 130), Tint = Color3.fromRGB(250, 244, 255), Kabut = Color3.fromRGB(92, 84, 122), Peluruhan = Color3.fromRGB(34, 22, 44), Tebal = 0.34 },
}

-- DATA — koin, karakter, dan skin disimpan otomatis dengan ProfileStore (ServerScriptService > Server > ProfileStore)
Config.Data = {
	-- Data saat dites di Studio:
	--   "Terpisah"  = tersimpan sungguhan, tapi di tempat lain, jadi data pemain asli tidak tersentuh (disarankan)
	--   "Asli"      = memakai data pemain asli. Hati-hati, yang kamu ubah di Studio ikut berubah di game
	--   "Sementara" = tidak disimpan, hilang saat Play berhenti
	-- "Terpisah" dan "Asli" perlu Game Settings > Security > Enable Studio Access to API Services
	DiStudio = "Terpisah",
}
-- ADMIN — tab "Admin" di jendela Profil untuk mengetes: tambah koin, atur menang, buka karakter.
-- Pemilik game selalu admin. Orang lain: isi UserId-nya, misalnya UserId = { 123456, 789012 }
Config.Admin = {
	UserId = {},
	Koin = { 100, 1000, 10000 }, -- pilihan tombol tambah koin
}

-- KOIN — hadiah tiap duel. Dipakai di Toko untuk karakter dan skin
Config.Koin = {
	MenangPemain = 100, KalahPemain = 25,
	MenangBot = { Mudah = 30, Sedang = 40, Sulit = 55 }, KalahBot = 6, -- sengaja berdekatan, dan selalu di bawah lawan pemain
	PerRonde = 10, -- tiap ronde yang dimenangkan
	PerRuntun = 8, RuntunMaks = 5, -- bonus menang beruntun lawan pemain, paling banyak 5 tingkat
	LawanKeluar = 40, -- lawan kabur di tengah duel
	MenangPertama = 60, -- kemenangan pertama lawan pemain tiap hari
	LelahBot = { Setelah = 10, Kali = 0.5 }, -- menang lawan bot lebih dari sekian kali sehari: koinnya tinggal segini (anti farming)
	MinimalDuel = 12, -- detik; duel yang lebih singkat dari ini tidak diberi koin (anti curang)
}
-- GELAR & AURA — tidak dijual. Terbuka sendiri dari jumlah kemenangan lawan pemain, dipasang lewat jendela Profil.
-- Satu tingkat = satu gelar (di atas kepala) + satu aura (di lobi). Boleh menambah tingkat baru; Id jangan diganti setelah rilis
Config.Tingkat = {
	{ Menang = 3, Gelar = { Id = "g_perantau", Nama = "Perantau Malam", Warna = Color3.fromRGB(196, 206, 226) }, Aura = { Id = "a_kabut", Nama = "Kabut Kubur", Warna = Color3.fromRGB(176, 190, 206) } },
	{ Menang = 10, Gelar = { Id = "g_penunggu", Nama = "Penunggu Candi", Warna = Color3.fromRGB(190, 140, 255) }, Aura = { Id = "a_kunang", Nama = "Kunang-Kunang", Warna = Color3.fromRGB(196, 240, 120) } },
	{ Menang = 30, Gelar = { Id = "g_pawang", Nama = "Pawang Arwah", Warna = Color3.fromRGB(110, 232, 180) }, Aura = { Id = "a_bara", Nama = "Bara Neraka", Warna = Color3.fromRGB(255, 120, 60) } },
	{ Menang = 75, Gelar = { Id = "g_raja", Nama = "Raja Demit", Warna = Color3.fromRGB(255, 196, 84) }, Aura = { Id = "a_gaib", Nama = "Api Gaib", Warna = Color3.fromRGB(170, 96, 255) } },
}
Config.Hiasan = {} -- [id] = { Id, Jenis, Nama, Warna, Menang }, disusun otomatis dari tabel di atas
for _, t in Config.Tingkat do
	for _, jenis in { "Gelar", "Aura" } do
		if t[jenis] then
			Config.Hiasan[t[jenis].Id] = { Id = t[jenis].Id, Jenis = jenis, Nama = t[jenis].Nama, Warna = t[jenis].Warna, Menang = t.Menang }
		end
	end
end

-- ROBUX — ID gamepass dan paket koin diatur di file Isian. Id di sini cadangan kalau file Isian salah ketik, supaya
-- pembeli tidak pernah kehilangan haknya. Id 0 = tombolnya tampil "Segera" dan tidak bisa dibeli.
-- Harga di layar diambil langsung dari Roblox. Saran cuma catatan. Kunci di kiri (DuaKali, Koin400, ...) jangan diganti.
Config.Gamepass = { -- Creator Dashboard > game-mu > Monetization > Passes
	DuaKali = { Id = 2133978154, Saran = 199, Nama = "2x Koin", Info = "Semua koin dari duel jadi dua kali lipat, selamanya." },
	Legenda = { Id = 2134570408, Saran = 349, Nama = "Paket Legenda", Info = "Akang Akang dan Zeus, lengkap dengan skin Akang Rungkad dan Hades.", Karakter = { "JawaraSlot", "Jawara", "Zeus", "ZeusHades" } }, -- karakter dan skin yang didapat; urutannya = letaknya di panggung lobi,
}
Config.UrutanGamepass = { "DuaKali", "Legenda" }
Config.Produk = { -- Creator Dashboard > game-mu > Monetization > Developer Products. Boleh dibeli berkali-kali
	Koin400 = { Id = 3754184758, Saran = 29, Koin = 400, Nama = "Segenggam Koin" },
	Koin1200 = { Id = 3754185005, Saran = 79, Koin = 1200, Nama = "Kantong Koin" },
	Koin3200 = { Id = 3754185167, Saran = 179, Koin = 3200, Nama = "Peti Koin", Label = "Paling laris" },
	Koin8000 = { Id = 3754185378, Saran = 399, Koin = 8000, Nama = "Harta Karun", Label = "Paling hemat" },
}
Config.UrutanProduk = { "Koin400", "Koin1200", "Koin3200", "Koin8000" }
for _, jenis in { "Gamepass", "Produk" } do
	local milik = isian(jenis)
	for kunci, d in Config[jenis] do
		d.Id = tonumber((string.gsub(tostring(milik[kunci] or ""), "%s", ""))) or d.Id
	end
end

-- BADGE — ID dari Creator Dashboard > game-mu > Badges. 0 = tidak dipakai
Config.Badge = { Welcome = 1267945848219037 } -- diberikan saat pertama kali masuk game

-- GAMBAR — diisi di file Isian. Yang kosong memakai Config.GambarBawaan
Config.Gambar = isian("Gambar")
-- Gambar bawaan (dipakai kalau baris di atas kosong). Tidak perlu diubah
Config.GambarBawaan = {
	PanelToko = "polos", PanelProfil = "polos", PanelPengaturan = "polos", PanelHasil = "polos", PanelTantangan = "polos", -- bawaan: hitam dengan foto arena usang
	Cat = "124757390160035", -- sapuan cat hitam (kartu dan tombol PLAY) dan tanda silang
	Halus = "93993472096969", Usang1 = "93184365121235", Usang2 = "74230825173430", -- latar yang memudar, dan foto arena usang
	Aura_a_kabut = "138979585752262", Aura_a_kunang = "133049933567248", Aura_a_bara = "73134180111613", Aura_a_gaib = "121021741974466",
	Pijakan = "100473228578897",
	Peta_Desa = "119068570234830", Peta_Pasar = "100123382088594", Peta_Candi = "77378059959137", Peta_Hutan = "111660434259710", Peta_Sakit = "83700876093230",
	Peta_Pantai = "107749037916366", Peta_Kuburan = "79689295291877", Peta_Stasiun = "112786003560772",
	Ikon_Koin400 = "79985480588891", Ikon_Koin1200 = "88990736454653", Ikon_Koin3200 = "83663730300431", Ikon_Koin8000 = "128686960384330", Ikon_DuaKali = "126310877347615", Ikon_Legenda = "81409340601775",
	IkonHadiah = "111884010957567", Kartu5 = "112058494371737", IkonKoin = "121859810956590", Peta_Kost = "125081782414557", -- gambar update Januari 2027
	IkonMenu = "122925064398628", IkonBesar1 = "93314470101935", IkonBesar2 = "75930441359996", Kartu1 = "139391363219048", Kartu2 = "133231045794733", Kartu3 = "90473474686574", Kartu4 = "126620805304390", -- lembar ikon menu dan gambar karakter/skin (susunannya ada di client/Potret)
	Maung = "135220499286929", Cakar = "130476103830763",
}

-- Ukuran badan fisik SAMA untuk semua karakter supaya adil
Config.Badan = {
	UkuranRoot = Vector3.new(2, 2, 1),
	TinggiPinggul = 2.15,
	UkuranHitbox = Vector3.new(2.6, 5, 2.6),
	JarakRapat = 4.1, -- jarak terdekat antar petarung, supaya badan tidak saling tembus
}

Config.Tangkis = {
	JendelaParry = 0.20, -- menekan F di dalam rentang ini sebelum pukulan kena = parry
	JedaSpam = 0.55, -- F ditekan lagi sebelum jeda ini -> jendela parry mengecil
	JendelaSpam = 0.08,
	SudutDepan = 100, -- hanya bisa menangkis serangan dari depan
	DamageTembus = 0.15, -- sisa damage saat block
	PosturBlok = 1.0, -- pengali postur saat block
	PosturKenaParry = 24, -- postur yang diterima penyerang kalau diparry
	StunParry = 0.80,
	MeterParry = 12,
	KompensasiPing = 0.10, -- batas atas kompensasi jaringan
	MinimalTahan = 0.22,
}

Config.Elak = {
	Lama = 0.52,
	KebalMulai = 0.03,
	KebalSelesai = 0.34,
	Lanjut = 0.36,
	Jarak = 9.5,
	Jeda = 0.75,
	SempurnaDetik = 0.20, -- mengelak setipis ini = elak sempurna
	MeterSempurna = 10,
}

Config.Postur = {
	JedaPulih = 1.6,
	PulihPerDetik = 11,
	PulihSaatBlok = 5,
	LamaPecah = 2.6,
	SetelahPecah = 25,
	PengaliSaatKena = 0.45, -- pukulan yang masuk juga menambah postur
}

Config.Eksekusi = {
	Jarak = 7,
	Lama = 2.5,
	Kena = { 0.55, 1.15, 1.75 },
	Damage = 38, -- total; langsung tamat kalau nyawa lawan di bawah ini
}

-- efek susulan
Config.Bakar = { Jeda = 0.5 } -- api mengurangi nyawa tiap sekian detik (tidak bisa menghabisi lawan)
Config.Santet = { Laju = 1, Jeda = 0.5 } -- luka santet mengurangi nyawa tiap Jeda detik; postur korban juga tidak pulih selama itu. Laju = pengali laju jalan korban (1 = tidak melambat)

Config.Meter = {
	PerDamage = 1.1, -- meter ultimate per 1 damage yang masuk
	PerDamageDiterima = 0.85, -- meter per 1 damage yang kamu terima
	BatasUlang = 6, -- jenis serangan yang sama kena berturut-turut lebih dari ini -> meternya tinggal setengah (anti spam)
	PengaliUlang = 0.5,
}

--[[ ULTIMATE — aturan yang sama untuk semua karakter:
	tekan R -> ancang-ancang -> serangan pembuka dengan jejak merah -> server memeriksa kena atau tidak.
	Meleset: gerakannya selesai begitu saja, meter tetap habis, dan kamu terbuka untuk dibalas.
	Kena: adegan penutup (Sinema) diputar bersamaan di layar kedua pemain. ]]
Config.Ultimate = {
	MaksPerRonde = 1, -- paling banyak berapa kali per ronde
	MeterAwalRonde = 0, -- isi meter saat ronde dimulai
	JedaBangun = 1.1, -- detik kebal untuk korban setelah adegan selesai
	-- hantaman terakhir benar-benar melempar korbannya, dan ia bangun di tempat jatuhnya (tidak pernah keluar arena).
	-- Jauh = stud, Dari = detik dihitung dari hantaman terakhir (minus = mulai sebelum kena), Lama = detik melayangnya. Tiap karakter boleh menulis Pental sendiri di Sinema
	Pental = { Jauh = 6, Dari = 0, Lama = 0.65 },
	Jejak = { Warna = Color3.fromRGB(255, 26, 30), Inti = Color3.fromRGB(255, 176, 150), Lama = 0.42, Lebar = 1 }, -- jejak merah bawaan; tiap karakter bisa punya sendiri
	--[[ urutan kamera adegan penutup. t = mulai di bagian ke berapa (0..1), sudut = 0 dari belakang penyerang, 90 dari samping, 180 dari belakang korban,
		jarak/tinggi dalam stud, fov, putar = derajat per detik, maju = stud per detik mendekat, angkat = titik bidik "Wajah" dinaikkan sekian stud, naik = stud per detik ke atas, gulir = miring (derajat),
		keFov = fov di akhir potongan, halus = detik peralihan dari potongan sebelumnya (kosong = langsung berganti),
		lihat = "Serang" / "Korban" / "Tengah" / "Wajah" (penyerang) / "Atas" / "Langit" / "Ledakan" / "Naga" / "Pesawat". Semuanya mengikuti badan yang sedang terbang ]]
	Kamera = {
		{ t = 0, sudut = 150, jarak = 6.4, tinggi = 0.3, fov = 48, lihat = "Serang", putar = -9, maju = 0.8 },
		{ t = 0.24, sudut = 82, jarak = 8.4, tinggi = 1.0, fov = 52, lihat = "Tengah", putar = 13, maju = 0.6 },
		{ t = 0.62, sudut = 34, jarak = 6.6, tinggi = 2.0, fov = 56, lihat = "Korban", putar = -10, maju = -0.4 },
	},
}

-- BALASAN — memukul lawan yang sedang ancang-ancang atau baru saja meleset
Config.Balasan = { Damage = 1.2, Stun = 1.2 }
-- MELESET — tambahan waktu terbuka kalau serangan tidak mengenai apa-apa (detik). Makin berat serangannya, makin berisiko
Config.Meleset = { Ringan1 = 0, Ringan2 = 0.02, Ringan3 = 0.1, Berat = 0.2, Jurus = 0.2, Ultimate = 0.3 }
Config.Penyangga = 0.28 -- input yang terlalu cepat disimpan selama ini

Config.Rasa = {
	HitStopRingan = 0.055,
	HitStopBerat = 0.11,
	HitStopParry = 0.13,
	HitStopUltimate = 0.09,
	GuncangRingan = 0.25,
	GuncangBerat = 0.75,
	GuncangParry = 0.45,
	GuncangUltimate = 1.1,
	BlendAksi = 0.13,
	BlendBebas = 0.24,
	JarakDorong = 0.18, -- Dorong x angka ini = stud terpental
	LamaDorong = 0.26,
}

Config.Kamera = {
	Belakang = 10.5,
	Atas = 4.2,
	Samping = 1.6,
	SerongDekat = 40, -- derajat kamera menyerong saat berdekatan, supaya lawan tidak tertutup badan sendiri
	SerongJauh = 12,
	FOV = 64,
	BatasBingkai = 23, -- derajat maksimal pemain dari tengah layar
	Halus = 9,
	JarakLock = 60,
	KepekaanMouse = 0.0042,
	KepekaanSentuh = 0.0075,
}

-- Adegan masuk sebelum ronde 1: lawan tampil, lalu pemain, layar VS, lalu kamera turun ke arena
Config.Masuk = {
	Aktif = true, -- false = langsung ronde 1 seperti ronde lainnya
	Lama = { Pocong = 3.1, Kuntilanak = 3.4, Genderuwo = 3.1, TungTung = 3.2, Ustadz = 3.3, Dukun = 3.3, Tuyul = 3.2, Jawara = 3.3, Zeus = 3.4, Rasdi = 3.4 },
	Gelap = 0.7, -- layar masih gelap sambil menyiapkan arena
	VS = 1.7,
	Turun = 1.7, -- kamera turun ke belakang pemain
	BolehLewati = true, -- Spasi / tombol Lewati. Lawan pemain lain: keduanya harus setuju
}

-- Efek layar
Config.Tampilan = {
	Pembuka = true, -- layar judul saat game dibuka
	Bara = 16, -- jumlah bara melayang di menu (HP otomatis sepertiganya)
	KilatLayar = 1, -- 0 = matikan kilatan putih/merah, 1 = penuh
	GuncangLayar = 1, -- 0 = matikan guncangan kamera
	GarisLaju = true, -- garis-garis cepat saat ultimate
}

-- Nilai awal menu Pengaturan (pemain bisa mengubahnya sendiri, dan pilihannya tersimpan)
Config.Pengaturan = {
	Grafik = "Otomatis", -- "Otomatis" / "Rendah" / "Sedang" / "Tinggi". Otomatis = pilih sendiri lalu turun kalau gamenya tersendat
	VolumeUtama = 80, -- 0 sampai 100
	VolumeMusik = 60,
	VolumeEfek = 100,
	VolumeSuasana = 70,
	Guncangan = 100, -- guncangan kamera
	Kilatan = 100, -- kilatan layar
	KepekaanMouse = 100, -- kamera saat tidak mengunci lawan
	Bisu = false, -- true = semua suara mati
	TampilFPS = false,
}
-- isi tiap tingkat grafik
Config.TingkatGrafik = {
	Rendah = { Bayangan = "Mati", Efek = "Sedikit", Detail = "Rendah", Suasana = false, EfekLayar = false },
	Sedang = { Bayangan = "Sedang", Efek = "Sedang", Detail = "Sedang", Suasana = true, EfekLayar = true },
	Tinggi = { Bayangan = "Penuh", Efek = "Penuh", Detail = "Tinggi", Suasana = true, EfekLayar = true },
}
Config.GrafikAwalHP = "Rendah" -- mode Otomatis di HP dimulai dari sini supaya lancar. Pemain bisa menaikkannya sendiri di Pengaturan
Config.FPSMinimal = 30 -- mode Otomatis menurunkan grafik kalau rata-rata FPS di bawah ini

Config.Bot = {
	Tingkat = {
		Mudah = { Reaksi = 0.42, PeluangParry = 0.10, PeluangBlok = 0.28, PeluangElak = 0.12, Agresif = 0.35 },
		Sedang = { Reaksi = 0.30, PeluangParry = 0.26, PeluangBlok = 0.36, PeluangElak = 0.18, Agresif = 0.55 },
		Boneka = { Reaksi = 9, PeluangParry = 0, PeluangBlok = 0, PeluangElak = 0, Agresif = 0 }, -- lawan di tutorial (geraknya diatur server/Latihan)
		Sulit = { Reaksi = 0.21, PeluangParry = 0.45, PeluangBlok = 0.28, PeluangElak = 0.20, Agresif = 0.75 },
	},
	TungguLawanPvP = 0, -- 0 = antre terus sampai ada pemain
}

--[[ KARAKTER
	Animasi: isi ID animasi buatanmu supaya menggantikan gerakan bawaan. Contoh:
		Animasi = { Ringan1 = { Id = "rbxassetid://123", Kena = 0.31 } }
	Kena = detik di ANIMASI saat pukulan mengenai lawan. Script menyesuaikan kecepatannya
	supaya pas dengan angka Kena di Serangan.
]]
Config.Karakter = {
	Pocong = {
		Nama = "POCONG",
		Julukan = "Arwah Terikat",
		Cerita = "Cepat dan sulit ditebak. Melompat, menyeruduk, muncul dari tanah.",
		Warna = Color3.fromRGB(226, 217, 196),
		Aura = Color3.fromRGB(150, 205, 150),
		Redup = Color3.fromRGB(172, 166, 154), -- pengali warna tekstur (kain putih supaya tidak silau)
		Gaya = "Lompat",
		Laju = { Maju = 13.5, Mundur = 10, Samping = 11, Blok = 5.5 },
		Nilai = { Tenaga = 3, Gesit = 5, Tahan = 2 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Sundul", Damage = 7, Postur = 10, Kena = { 0.24 }, Selesai = 0.60, Lanjut = 0.36, Jangkauan = 6.3, Sudut = 60, Dorong = 5, Stun = 0.36, Maju = 3.6 },
			Ringan2 = { Judul = "Hantam Bahu", Damage = 7, Postur = 11, Kena = { 0.23 }, Selesai = 0.60, Lanjut = 0.36, Jangkauan = 6.3, Sudut = 65, Dorong = 5, Stun = 0.36, Maju = 3.4 },
			Ringan3 = { Judul = "Putar Kafan", Damage = 10, Postur = 16, Kena = { 0.34 }, Selesai = 0.86, Lanjut = 0.62, Jangkauan = 6.6, Sudut = 180, Dorong = 15, Stun = 0.55, Maju = 3.2 },
			Berat = { Judul = "Tendang Dua Kaki", Info = "mementalkan lawan", Damage = 18, Postur = 28, Kena = { 0.56 }, Selesai = 1.12, Lanjut = 0.90, Jangkauan = 7, Sudut = 50, Dorong = 20, Stun = 0.70, Maju = 6.5 },
			Jurus = { Judul = "LONCAT KUBUR", Info = "hentak area sekitar", Damage = 18, Postur = 30, Kena = { 0.74 }, Selesai = 1.30, Lanjut = 1.10, Jangkauan = 7.5, Sudut = 180, Dorong = 16, Stun = 0.75, Maju = 15, Jeda = 9, BisaParry = false },
			Ultimate = { Judul = "LIANG LAHAT", Info = "muncul dari tanah, kombo di udara", Damage = 10, Postur = 20, Kena = { 1.35 }, Selesai = 2.15, Lanjut = 1.95, Jangkauan = 6.8, Sudut = 180, Dorong = 0, Stun = 0.7, Maju = 0, MunculDetik = 1.05, Jejak = { Bagian = { "Head", "LowerTorso" }, Busur = { { 20, 380, -6, 4, 0.9, 2 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 3.5, Dari = 0, Lama = 0.5 }, Lama = 4.2, Kena = { 0.7, 1.2, 1.65, 2.1, 3 }, Damage = { 4, 4, 5, 5, 10 }, Jarak = 4.3, Kamera = { -- kombo di udara: kamera ikut naik dan berputar
				{ t = 0, sudut = 118, jarak = 8.5, tinggi = -1.2, fov = 52, lihat = "Tengah", putar = 12, maju = 0.4 },
				{ t = 0.143, sudut = 74, jarak = 9.5, tinggi = -3.6, fov = 64, lihat = "Korban", putar = 26, gulir = 7, halus = 0.14 },
				{ t = 0.269, sudut = 88, jarak = 8.6, tinggi = 0.4, fov = 56, lihat = "Tengah", putar = 74, gulir = -8, halus = 0.3 },
				{ t = 0.56, sudut = 24, jarak = 7.5, tinggi = 6, fov = 58, lihat = "Tengah", putar = 30, gulir = 10 },
				{ t = 0.674, sudut = 64, jarak = 13, tinggi = -0.2, fov = 56, lihat = "Tengah", putar = -7, maju = 0.8 },
			} },
		},
	},
	Kuntilanak = {
		Nama = "KUNTILANAK",
		Julukan = "Tawa dari Pohon",
		Cerita = "Jangkauan cakar panjang dan jeritan yang menembus pertahanan.",
		Warna = Color3.fromRGB(178, 168, 214),
		Aura = Color3.fromRGB(158, 138, 222),
		Redup = Color3.fromRGB(172, 170, 178), -- gaun putih supaya tidak silau
		Gaya = "Melayang",
		Laju = { Maju = 13, Mundur = 10.5, Samping = 11.5, Blok = 5.5 },
		Nilai = { Tenaga = 3, Gesit = 4, Tahan = 3 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Cakar Kanan", Damage = 7, Postur = 10, Kena = { 0.25 }, Selesai = 0.60, Lanjut = 0.37, Jangkauan = 6.6, Sudut = 65, Dorong = 4, Stun = 0.36, Maju = 3.4 },
			Ringan2 = { Judul = "Cakar Kiri", Damage = 7, Postur = 10, Kena = { 0.24 }, Selesai = 0.60, Lanjut = 0.37, Jangkauan = 6.6, Sudut = 65, Dorong = 4, Stun = 0.36, Maju = 3.2 },
			Ringan3 = { Judul = "Silang Cakar", Damage = 11, Postur = 15, Kena = { 0.36 }, Selesai = 0.88, Lanjut = 0.64, Jangkauan = 7, Sudut = 75, Dorong = 13, Stun = 0.55, Maju = 4 },
			Berat = { Judul = "Tusukan Kuku", Info = "jangkauan jauh", Damage = 17, Postur = 28, Kena = { 0.58 }, Selesai = 1.14, Lanjut = 0.92, Jangkauan = 8, Sudut = 40, Dorong = 17, Stun = 0.70, Maju = 7 },
			Jurus = { Judul = "JERITAN", Info = "menembus tangkisan", Damage = 15, Postur = 34, Kena = { 0.70 }, Selesai = 1.45, Lanjut = 1.20, Jangkauan = 13, Sudut = 50, Dorong = 18, Stun = 0.85, Maju = 0, Jeda = 10, BisaParry = false },
			Ultimate = { Judul = "TAWA TENGAH MALAM", Info = "terbang menyambar sambil tertawa", Damage = 9, Postur = 20, Kena = { 1.25 }, Selesai = 2.05, Lanjut = 1.85, Jangkauan = 7.6, Sudut = 80, Dorong = 0, Stun = 0.7, Maju = 7, MunculDetik = 0.95, Jejak = { Bagian = { "RightHand", "LeftHand" }, Busur = { { 14, 166, -34, 4, 1.3, 1 }, { 166, 14, 34, 4, 1.3, 1 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 8, Dari = 0, Lama = 0.65 }, Lama = 4.3, Kena = { 0.85, 1.45, 2.15, 3.25 }, Damage = { 5, 5, 6, 13 }, Jarak = 4.2, Kamera = { -- miring dan melayang mengikuti sambarannya, lalu wajahnya saat tertawa
				{ t = 0, sudut = 140, jarak = 9.5, tinggi = -1.2, fov = 60, lihat = "Tengah", putar = -20, gulir = 12 },
				{ t = 0.151, sudut = 96, jarak = 10.5, tinggi = 0.4, fov = 60, lihat = "Tengah", putar = 34, gulir = -14, halus = 0.25 },
				{ t = 0.36, sudut = 40, jarak = 12.5, tinggi = -1.2, fov = 66, lihat = "Tengah", putar = -24, gulir = 9 },
				{ t = 0.544, sudut = 166, jarak = 5.4, tinggi = -0.3, fov = 42, lihat = "Wajah", putar = 5, maju = 0.7, gulir = -9 },
				{ t = 0.705, sudut = 46, jarak = 10, tinggi = 2.4, fov = 60, lihat = "Tengah", putar = -14, maju = -0.3, gulir = 5 },
			} },
		},
	},
	Genderuwo = {
		Nama = "GENDERUWO",
		Julukan = "Penunggu Rimba",
		Cerita = "Lambat, tapi sekali kena terasa. Serangan beratnya sulit dihentikan.",
		Warna = Color3.fromRGB(116, 134, 156),
		Lebar = 0.5, -- badan lebih lebar: jarak rapat ditambah segini
		Aura = Color3.fromRGB(226, 120, 50),
		Gaya = "Berjalan",
		Laju = { Maju = 11.8, Mundur = 8.6, Samping = 9.3, Blok = 4.5 },
		Nilai = { Tenaga = 5, Gesit = 2, Tahan = 4 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Hantam Kanan", Damage = 7, Postur = 13, Kena = { 0.29 }, Selesai = 0.70, Lanjut = 0.44, Jangkauan = 6.8, Sudut = 65, Dorong = 7, Stun = 0.42, Maju = 3 },
			Ringan2 = { Judul = "Hantam Kiri", Damage = 7, Postur = 13, Kena = { 0.28 }, Selesai = 0.70, Lanjut = 0.44, Jangkauan = 6.8, Sudut = 65, Dorong = 7, Stun = 0.42, Maju = 3 },
			Ringan3 = { Judul = "Angkat Tinju", Damage = 11, Postur = 19, Kena = { 0.42 }, Selesai = 1.0, Lanjut = 0.74, Jangkauan = 6.8, Sudut = 55, Dorong = 16, Stun = 0.62, Maju = 3.4 },
			Berat = { Judul = "Godam", Info = "paling sakit", Damage = 18, Postur = 36, Kena = { 0.70 }, Selesai = 1.35, Lanjut = 1.10, Jangkauan = 7.2, Sudut = 55, Dorong = 22, Stun = 0.80, Maju = 4.5, Kebal = true },
			Jurus = { Judul = "HENTAK BUMI", Info = "gempa melingkar", Damage = 13, Postur = 34, Kena = { 0.78 }, Selesai = 1.50, Lanjut = 1.25, Jangkauan = 10.5, Sudut = 180, Dorong = 20, Stun = 0.85, Maju = 0, Jeda = 10.5, BisaParry = false, Kebal = true },
			Ultimate = { Judul = "AMUK RIMBA", Info = "diinjak, diangkat, dilempar", Damage = 11, Postur = 24, Kena = { 1.10 }, Selesai = 2.0, Lanjut = 1.8, Jangkauan = 7.6, Sudut = 70, Dorong = 0, Stun = 0.7, Maju = 9, Jejak = { Bagian = { "RightHand" }, Busur = { { 10, 170, -12, 4.2, 1.3, 2.6 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 11, Dari = -0.36, Lama = 0.8 }, Lama = 4.6, Kena = { 0.95, 1.5, 3.15 }, Damage = { 7, 8, 14 }, Jarak = 4.8, Kamera = { -- dari bawah: badannya terasa raksasa
				{ t = 0, sudut = 132, jarak = 9, tinggi = -0.6, fov = 54, lihat = "Tengah", putar = -12, maju = 0.5 },
				{ t = 0.126, sudut = 140, jarak = 8.8, tinggi = -3.6, fov = 64, lihat = "Tengah", putar = 7, maju = 0.5, gulir = 5 },
				{ t = 0.374, sudut = 126, jarak = 12, tinggi = -3.4, fov = 60, lihat = "Serang", putar = -14, maju = 0.6, keFov = 70 },
				{ t = 0.622, sudut = 70, jarak = 15.5, tinggi = -0.6, fov = 62, lihat = "Tengah", putar = -8, halus = 0.2 },
				{ t = 0.787, sudut = 142, jarak = 8.5, tinggi = -3, fov = 54, lihat = "Wajah", putar = 5, maju = 0.7, gulir = -4 },
			} },
		},
	},
	TungTung = {
		Mata = Vector3.new(0.34, 1.2, -0.86), -- letak mata merahnya di ultimate, terhadap leher (X = jarak dari tengah). Geser kalau kurang pas
		Nama = "TUNG TUNG",
		Julukan = "Pentungan Sahur",
		Cerita = "Jangkauan pentungan panjang. Pukulannya beruntun dan berirama.",
		Warna = Color3.fromRGB(176, 112, 62),
		Aura = Color3.fromRGB(240, 178, 84),
		Redup = Color3.fromRGB(172, 154, 142), -- kayu lebih cokelat
		Gaya = "Berjalan",
		Laju = { Maju = 12, Mundur = 9.5, Samping = 10, Blok = 5 },
		Nilai = { Tenaga = 4, Gesit = 3, Tahan = 3 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Ayun Kanan", Damage = 7, Postur = 10, Kena = { 0.28 }, Selesai = 0.64, Lanjut = 0.42, Jangkauan = 6.7, Sudut = 70, Dorong = 6, Stun = 0.38, Maju = 3 },
			Ringan2 = { Judul = "Ayun Balik", Damage = 7, Postur = 10, Kena = { 0.27 }, Selesai = 0.64, Lanjut = 0.43, Jangkauan = 6.7, Sudut = 70, Dorong = 6, Stun = 0.38, Maju = 3 },
			Ringan3 = { Judul = "Putar Pentungan", Damage = 10, Postur = 17, Kena = { 0.38 }, Selesai = 0.92, Lanjut = 0.68, Jangkauan = 7.2, Sudut = 180, Dorong = 15, Stun = 0.56, Maju = 3 },
			Berat = { Judul = "Kentrung", Info = "hantaman dari atas", Damage = 17, Postur = 31, Kena = { 0.62 }, Selesai = 1.22, Lanjut = 0.98, Jangkauan = 7.4, Sudut = 50, Dorong = 18, Stun = 0.72, Maju = 5.5 },
			Jurus = { Judul = "TUNG TUNG TUNG", Info = "tiga pukulan berirama", Damage = 5, Postur = 9, Kena = { 0.46, 0.82, 1.24 }, Selesai = 1.72, Lanjut = 1.48, Jangkauan = 7.4, Sudut = 60, Dorong = 7, Stun = 0.52, Maju = 10, Jeda = 10.5, BisaParry = false },
			Ultimate = { Judul = "WAKTUNYA SAHUR", Info = "menyeret lawan ke jam sahur", Damage = 10, Postur = 22, Kena = { 1.20 }, Selesai = 2.05, Lanjut = 1.85, Jangkauan = 8.2, Sudut = 90, Dorong = 0, Stun = 0.7, Maju = 7, Jejak = { Bagian = { "Senjata" }, Busur = { { 4, 176, -14, 4.6, 1.2, 2.2 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 11, Dari = 0, Lama = 0.8 }, Lama = 6.1, Kena = { 3.2, 3.5, 3.8, 4.15, 5 }, Damage = { 4, 4, 5, 5, 10 }, Jarak = 4.4, Kamera = { -- alam sahur: ketukan demi ketukan, mata merah, baru kombonya
				{ t = 0, sudut = 134, jarak = 7, tinggi = -0.4, fov = 48, lihat = "Serang", putar = 9, maju = 0.5 },
				{ t = 0.128, sudut = 222, jarak = 8, tinggi = -2.2, fov = 58, lihat = "Serang", putar = -7, gulir = -8 },
				{ t = 0.262, sudut = 30, jarak = 15, tinggi = 7, fov = 70, lihat = "Tengah", putar = 16, maju = 1.5 },
				{ t = 0.418, sudut = 146, jarak = 5.2, tinggi = 0, fov = 44, lihat = "Wajah", angkat = 0.85, maju = 0.9, gulir = 5 },
				{ t = 0.503, sudut = 86, jarak = 9.5, tinggi = 0.4, fov = 58, lihat = "Tengah", putar = 30, gulir = 5 },
				{ t = 0.664, sudut = 58, jarak = 12.5, tinggi = -2.6, fov = 64, lihat = "Tengah", putar = 12, gulir = -6 },
				{ t = 0.807, sudut = 44, jarak = 11, tinggi = 2.6, fov = 58, lihat = "Tengah", putar = -8, maju = -0.5 },
			} },
		},
	},
	Ustadz = {
		Nama = "PAK AJI",
		Julukan = "Pengusir Setan",
		Cerita = "Menjaga jarak. Bacaannya membakar, telapaknya mendorong jauh.",
		Warna = Color3.fromRGB(214, 210, 198),
		Aura = Color3.fromRGB(255, 212, 126),
		Redup = Color3.fromRGB(184, 180, 174), -- baju putih supaya tidak silau
		Gaya = "Berjalan",
		Laju = { Maju = 12.8, Mundur = 10, Samping = 10.5, Blok = 5.5 },
		Nilai = { Tenaga = 3, Gesit = 3, Tahan = 4 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Telapak Kanan", Damage = 7, Postur = 11, Kena = { 0.235 }, Selesai = 0.61, Lanjut = 0.36, Jangkauan = 6.8, Sudut = 60, Dorong = 6, Stun = 0.36, Maju = 3.4 },
			Ringan2 = { Judul = "Telapak Kiri", Damage = 7, Postur = 11, Kena = { 0.22 }, Selesai = 0.61, Lanjut = 0.36, Jangkauan = 6.8, Sudut = 60, Dorong = 6, Stun = 0.36, Maju = 3.4 },
			Ringan3 = { Judul = "Sapuan Lengan", Damage = 11, Postur = 16, Kena = { 0.36 }, Selesai = 0.88, Lanjut = 0.64, Jangkauan = 6.8, Sudut = 90, Dorong = 16, Stun = 0.55, Maju = 3.4 },
			Berat = { Judul = "Dorong Telapak", Info = "mendorong sangat jauh", Damage = 18, Postur = 29, Kena = { 0.56 }, Selesai = 1.14, Lanjut = 0.92, Jangkauan = 9.5, Sudut = 40, Dorong = 42, Stun = 0.75, Maju = 1.5 },
			Jurus = { Judul = "BACAAN", Info = "membakar lawan", Damage = 13, Postur = 20, Kena = { 0.80 }, Selesai = 1.44, Lanjut = 1.18, Jangkauan = 13, Sudut = 45, Dorong = 6, Stun = 0.70, Maju = 0, Jeda = 10, BisaParry = false, Bakar = { Damage = 2, Lama = 3 } },
			Ultimate = { Judul = "CAHAYA FAJAR", Info = "awan terbelah, cahaya turun", Damage = 10, Postur = 20, Kena = { 1.30 }, Selesai = 2.1, Lanjut = 1.9, Jangkauan = 10.5, Sudut = 60, Dorong = 0, Stun = 0.7, Maju = 1.5, Jejak = { Bagian = { "RightHand", "LeftHand" }, Busur = { { 30, 150, -6, 4.4, 1.3, 2 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 6, Dari = 0, Lama = 0.7 }, Lama = 4.9, Kena = { 2.7, 3.7 }, Damage = { 10, 15 }, Jarak = 5.2, Bakar = { Damage = 2, Lama = 2 }, Kamera = { -- tenang dan megah: kamera bergerak pelan, langitnya yang jadi pemeran
				{ t = 0, sudut = 130, jarak = 8, tinggi = -0.8, fov = 50, lihat = "Serang", putar = 9, maju = 0.7 },
				{ t = 0.2, sudut = 36, jarak = 12, tinggi = -3.4, fov = 74, lihat = "Atas", putar = 7 },
				{ t = 0.433, sudut = 140, jarak = 5.8, tinggi = -0.2, fov = 44, lihat = "Wajah", maju = 0.5, putar = 5 },
				{ t = 0.514, sudut = 52, jarak = 14.5, tinggi = 4, fov = 62, lihat = "Tengah", putar = -7, maju = 0.8 },
				{ t = 0.653, sudut = 130, jarak = 10, tinggi = -3, fov = 60, lihat = "Serang", putar = 10 },
				{ t = 0.735, sudut = 72, jarak = 16, tinggi = 2.2, fov = 62, lihat = "Tengah", putar = -10, maju = -0.8 },
			} },
		},
	},
	Dukun = {
		Nama = "DUKUN",
		Julukan = "Juru Santet",
		Cerita = "Santetnya membuka luka yang terus menguras nyawa, lalu kerisnya menghabisi.",
		Warna = Color3.fromRGB(128, 78, 46),
		Aura = Color3.fromRGB(214, 74, 128),
		Redup = Color3.fromRGB(214, 210, 206),
		Gaya = "Berjalan",
		Laju = { Maju = 13, Mundur = 10.5, Samping = 11, Blok = 5.5 },
		Nilai = { Tenaga = 3, Gesit = 4, Tahan = 2 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Sabet Keris", Damage = 7, Postur = 9, Kena = { 0.24 }, Selesai = 0.60, Lanjut = 0.37, Jangkauan = 6.4, Sudut = 65, Dorong = 4, Stun = 0.36, Maju = 3.4 },
			Ringan2 = { Judul = "Balik Keris", Damage = 7, Postur = 9, Kena = { 0.235 }, Selesai = 0.60, Lanjut = 0.37, Jangkauan = 6.4, Sudut = 65, Dorong = 4, Stun = 0.36, Maju = 3.4 },
			Ringan3 = { Judul = "Tusuk Keris", Damage = 11, Postur = 14, Kena = { 0.36 }, Selesai = 0.88, Lanjut = 0.64, Jangkauan = 7, Sudut = 50, Dorong = 13, Stun = 0.55, Maju = 4.4 },
			Berat = { Judul = "Sembur", Info = "semburan air kembang", Damage = 17, Postur = 30, Kena = { 0.60 }, Selesai = 1.16, Lanjut = 0.94, Jangkauan = 9, Sudut = 45, Dorong = 14, Stun = 0.72, Maju = 1.5 },
			Jurus = { Judul = "SANTET", Info = "luka terus menguras nyawa", Damage = 10, Postur = 22, Kena = { 0.84 }, Selesai = 1.46, Lanjut = 1.22, Jangkauan = 15, Sudut = 45, Dorong = 4, Stun = 0.70, Maju = 0, Jeda = 9, BisaParry = false, Luka = { Damage = 1, Lama = 4 } },
			Ultimate = { Judul = "KERIS TERBANG", Info = "lima keris, lalu satu raksasa", Damage = 9, Postur = 18, Kena = { 1.05 }, Selesai = 1.95, Lanjut = 1.75, Jangkauan = 24, Sudut = 180, Dorong = 0, Stun = 0.7, Maju = 0, Proyektil = { Jenis = "KerisMerah", Laju = 52, Radius = 2.2, Umur = 0.5 }, Jejak = { Bagian = { "Senjata" }, Busur = { { 10, 168, -34, 3.6, 1.2, 1.4 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 5, Dari = 0, Lama = 0.6 }, Lama = 4.4, Kena = { 1.15, 1.55, 1.95, 3.15 }, Damage = { 5, 5, 6, 12 }, Jarak = 5.4, Kamera = { -- berputar seperti asap, lalu menengadah ke keris raksasa
				{ t = 0, sudut = 142, jarak = 8, tinggi = -1, fov = 54, lihat = "Serang", putar = -26, gulir = 7 },
				{ t = 0.234, sudut = 64, jarak = 9.5, tinggi = 1.4, fov = 60, lihat = "Tengah", putar = 62, gulir = -7, halus = 0.2 },
				{ t = 0.468, sudut = 138, jarak = 8.6, tinggi = -2.6, fov = 62, lihat = "Serang", putar = 9, maju = 0.5, keFov = 70 },
				{ t = 0.645, sudut = 42, jarak = 14, tinggi = 1.6, fov = 64, lihat = "Tengah", putar = -9, maju = 0.5, gulir = 4 },
			} },
		},
	},
	Tuyul = {
		Nama = "TUYUL",
		Julukan = "Pencuri Koin",
		Cerita = "Kecil, licik, dan paling lincah. Menipu dengan koin, bayangan, dan kembaran.",
		Warna = Color3.fromRGB(196, 208, 176),
		Aura = Color3.fromRGB(196, 216, 104),
		Emas = Color3.fromRGB(255, 200, 72),
		Redup = Color3.fromRGB(188, 202, 160), -- warna pengali kulit: hijau pucat, tidak silau di bawah lampu
		Gaya = "Berjalan",
		Laju = { Maju = 14.5, Mundur = 11.5, Samping = 12.5, Blok = 5.5 },
		Nilai = { Tenaga = 2, Gesit = 5, Tahan = 1 },
		Animasi = {},
		-- LOLOS BAYANGAN: elakan khusus Tuyul. Lebih jauh dan lebih cepat, tapi jedanya lebih lama
		Elak = { Judul = "Lolos", Jarak = 12.5, Lama = 0.46, KebalSelesai = 0.28, Lanjut = 0.30, Jeda = 1.5 },
		Serangan = {
			Ringan1 = { Judul = "Cakar Usil", Damage = 7, Postur = 8, Kena = { 0.26 }, Selesai = 0.56, Lanjut = 0.37, Jangkauan = 5.8, Sudut = 65, Dorong = 3, Stun = 0.34, Maju = 4 },
			Ringan2 = { Judul = "Cakar Balik", Damage = 7, Postur = 8, Kena = { 0.25 }, Selesai = 0.56, Lanjut = 0.37, Jangkauan = 5.8, Sudut = 65, Dorong = 3, Stun = 0.34, Maju = 4 },
			Ringan3 = { Judul = "Tendang Putar", Damage = 10, Postur = 13, Kena = { 0.33 }, Selesai = 0.82, Lanjut = 0.58, Jangkauan = 6.2, Sudut = 180, Dorong = 13, Stun = 0.52, Maju = 4 },
			Berat = { Judul = "Koin Tipuan", Info = "lempar koin gaib", Damage = 7.2, Postur = 20, Kena = { 0.42 }, Selesai = 0.92, Lanjut = 0.76, Jangkauan = 26, Sudut = 180, Dorong = 9, Stun = 0.62, Maju = 0, Proyektil = { Jenis = "Koin", Laju = 46, Radius = 1.9, Umur = 0.56 } },
			Jurus = { Judul = "KEMBARAN", Info = "menyerang dari sisi lain", Damage = 0, Postur = 0, Kena = { 0.34 }, Selesai = 0.66, Lanjut = 0.46, Jangkauan = 15, Sudut = 180, Dorong = 0, Stun = 0, Maju = 0, Jeda = 11, BisaParry = false,
				-- kembaran berlari memutar ke sisi lain lawan lalu mencakar. Hancur kalau dipukul, atau kalau Tuyul aslinya kena pukul
				Kembaran = { Serang = 1.05, Habis = 1.5, Jarak = 3.4, Damage = 9, Postur = 18, Jangkauan = 5, Dorong = 6, Stun = 0.62 } },
			Ultimate = { Judul = "PESTA KOIN GAIB", Info = "secepat kilat, dikuras habis", Damage = 9, Postur = 18, Kena = { 0.98 }, Selesai = 1.85, Lanjut = 1.65, Jangkauan = 6.4, Sudut = 80, Dorong = 0, Stun = 0.7, Maju = 13, Jejak = { Bagian = { "RightHand" }, Busur = { { 0, 185, -18, 4.2, 1.1, 2.2 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 5, Dari = 0, Lama = 0.6 }, Lama = 4.4, Kena = { 0.95, 1.3, 1.65, 2, 3.1 }, Damage = { 4, 4, 4, 5, 11 }, Jarak = 4, Kamera = { -- secepat kilat: kamera ikut berputar dan kewalahan mengejarnya
				{ t = 0, sudut = 122, jarak = 6.8, tinggi = -0.4, fov = 54, lihat = "Serang", putar = 16 },
				{ t = 0.1, sudut = 96, jarak = 9.6, tinggi = 2.8, fov = 68, lihat = "Korban", putar = 88, gulir = 10, halus = 0.3 },
				{ t = 0.486, sudut = 130, jarak = 6, tinggi = -0.7, fov = 50, lihat = "Serang", maju = 1.6, gulir = -5 },
				{ t = 0.632, sudut = 78, jarak = 11, tinggi = -0.4, fov = 76, lihat = "Korban", keFov = 62, gulir = 4 },
				{ t = 0.8, sudut = 212, jarak = 11.5, tinggi = 1.2, fov = 58, lihat = "Tengah", putar = -14 },
			} },
		},
	},
	Jawara = {
		Nama = "AKANG AKANG",
		Julukan = "Pendekar Maung Bodas",
		Cerita = "Silat tangan kosong yang lentur. Terkamannya cepat, roh macan putih menjaganya.",
		Harga = 3000, -- koin. Karakter yang punya Harga harus dibeli dulu di Toko
		Warna = Color3.fromRGB(226, 226, 220),
		Aura = Color3.fromRGB(96, 226, 190),
		Redup = Color3.fromRGB(176, 176, 172), -- baju putih supaya tidak silau
		Gaya = "Berjalan",
		Laju = { Maju = 13, Mundur = 10.6, Samping = 11, Blok = 5.5 },
		Nilai = { Tenaga = 3, Gesit = 4, Tahan = 3 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Tepak Kanan", Damage = 7, Postur = 10, Kena = { 0.255 }, Selesai = 0.61, Lanjut = 0.37, Jangkauan = 6.2, Sudut = 65, Dorong = 5, Stun = 0.36, Maju = 3.6 },
			Ringan2 = { Judul = "Sikut Kiri", Damage = 7, Postur = 11, Kena = { 0.25 }, Selesai = 0.61, Lanjut = 0.37, Jangkauan = 6.2, Sudut = 65, Dorong = 5, Stun = 0.36, Maju = 3.6 },
			Ringan3 = { Judul = "Tendang Sabit", Damage = 11, Postur = 16, Kena = { 0.36 }, Selesai = 0.88, Lanjut = 0.64, Jangkauan = 6.9, Sudut = 90, Dorong = 15, Stun = 0.55, Maju = 3.8 },
			Berat = { Judul = "Tepak Maung", Info = "telapak berat, maju cepat", Damage = 17, Postur = 30, Kena = { 0.58 }, Selesai = 1.14, Lanjut = 0.92, Jangkauan = 7.2, Sudut = 50, Dorong = 19, Stun = 0.72, Maju = 7.5 },
			Jurus = { Judul = "TERKAMAN MAUNG", Info = "melompat, dua cakaran", Damage = 7, Postur = 13, Kena = { 0.62, 0.92 }, Selesai = 1.42, Lanjut = 1.18, Jangkauan = 7, Sudut = 65, Dorong = 8, Stun = 0.52, Maju = 13, Jeda = 10, BisaParry = false },
			Ultimate = { Judul = "MAUNG BODAS", Info = "roh macan putih menerkam", Damage = 10, Postur = 20, Kena = { 1.12 }, Selesai = 1.98, Lanjut = 1.78, Jangkauan = 7.6, Sudut = 75, Dorong = 0, Stun = 0.7, Maju = 10, Jejak = { Bagian = { "RightHand", "LeftHand" }, Busur = { { 12, 168, -24, 4.1, 1.3, 1.5 }, { 168, 12, 24, 4.1, 1.1, 1.1 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 9, Dari = 0, Lama = 0.65 }, Lama = 3.1, Kena = { 0.55, 0.9, 1.25, 2.1 }, Damage = { 5, 5, 5, 12 }, Jarak = 4.4, Kamera = { -- roh macan bangkit di belakangnya
				{ t = 0, sudut = 122, jarak = 8, tinggi = -0.8, fov = 54, lihat = "Tengah", putar = 16, maju = 0.5, gulir = 5 },
				{ t = 0.252, sudut = 100, jarak = 8.6, tinggi = 0.6, fov = 56, lihat = "Tengah", putar = -26, gulir = -4, halus = 0.2 },
				{ t = 0.439, sudut = 140, jarak = 10.5, tinggi = -2.2, fov = 60, lihat = "Serang", putar = 7, maju = 1 },
				{ t = 0.655, sudut = 46, jarak = 10, tinggi = 1.8, fov = 60, lihat = "Tengah", putar = -12, maju = -0.4 },
			} },
		},
	},
	Zeus = {
		Nama = "ZEUS",
		Julukan = "Penguasa Langit",
		Cerita = "Menguasai jarak. Lembing petir dilempar dari jauh, sambarannya jatuh dari langit.",
		Harga = 3500,
		Warna = Color3.fromRGB(232, 226, 206),
		Aura = Color3.fromRGB(104, 178, 255),
		Emas = Color3.fromRGB(255, 214, 110),
		Redup = Color3.fromRGB(180, 177, 172),
		Gaya = "Berjalan",
		Laju = { Maju = 12.4, Mundur = 9.8, Samping = 10.4, Blok = 5.2 },
		Nilai = { Tenaga = 4, Gesit = 2, Tahan = 4 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Hantam Petir", Damage = 7, Postur = 11, Kena = { 0.255 }, Selesai = 0.61, Lanjut = 0.37, Jangkauan = 6.8, Sudut = 65, Dorong = 6, Stun = 0.37, Maju = 3.2 },
			Ringan2 = { Judul = "Balik Tangan", Damage = 7, Postur = 11, Kena = { 0.245 }, Selesai = 0.61, Lanjut = 0.37, Jangkauan = 6.8, Sudut = 65, Dorong = 6, Stun = 0.37, Maju = 3.2 },
			Ringan3 = { Judul = "Palu Langit", Damage = 11, Postur = 17, Kena = { 0.39 }, Selesai = 0.92, Lanjut = 0.67, Jangkauan = 6.9, Sudut = 65, Dorong = 15, Stun = 0.56, Maju = 3.2 },
			Berat = { Judul = "Lembing Petir", Info = "dilempar dari jauh", Damage = 14, Postur = 25, Kena = { 0.60 }, Selesai = 1.18, Lanjut = 0.96, Jangkauan = 24, Sudut = 180, Dorong = 15, Stun = 0.66, Maju = 0, Proyektil = { Jenis = "Petir", Laju = 50, Radius = 1.9, Umur = 0.48 } },
			Jurus = { Judul = "SAMBARAN LANGIT", Info = "petir jatuh di atas lawan", Damage = 8, Postur = 13, Kena = { 0.84, 1.14 }, Selesai = 1.62, Lanjut = 1.38, Jangkauan = 15, Sudut = 60, Dorong = 6, Stun = 0.60, Maju = 0, Jeda = 10.5, BisaParry = false },
			Ultimate = { Judul = "MURKA OLYMPUS", Info = "naga petir turun dari langit", Damage = 10, Postur = 22, Kena = { 1.24 }, Selesai = 2.1, Lanjut = 1.9, Jangkauan = 10, Sudut = 70, Dorong = 0, Stun = 0.7, Maju = 3, Jejak = { Bagian = { "RightHand" }, Busur = { { -10, 128, 84, 4.4, 1.4, 2.2 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 8, Dari = 0, Lama = 0.7 }, Lama = 5.6, Kena = { 2.6, 3.05, 3.5, 4.4 }, Damage = { 5, 5, 6, 13 }, Jarak = 5.6, Kamera = { -- naganya diperkenalkan dulu dari langit, baru menyambar
				{ t = 0, sudut = 134, jarak = 10, tinggi = -3, fov = 60, lihat = "Serang", putar = 9, naik = -0.4 },
				{ t = 0.139, sudut = 24, jarak = 13, tinggi = -1.6, fov = 66, lihat = "Naga", putar = 8 },
				{ t = 0.345, sudut = 150, jarak = 7, tinggi = -1.4, fov = 48, lihat = "Wajah", maju = 0.8, gulir = -4 },
				{ t = 0.43, sudut = 74, jarak = 15, tinggi = 1, fov = 66, lihat = "Tengah", putar = 24, gulir = 4 },
				{ t = 0.645, sudut = 136, jarak = 12, tinggi = -1.4, fov = 72, lihat = "Naga", putar = -6 },
				{ t = 0.75, sudut = 58, jarak = 17, tinggi = 4, fov = 66, lihat = "Tengah", putar = -7, maju = -0.8 },
			} },
		},
	},
	Rasdi = {
		Nama = "MAS RASDI",
		Julukan = "Bos Lembur Tengah Malam",
		Slogan = "BERSIAPLAH!", -- hanya tampil di Shop
		Cerita = "Kemejanya selalu licin, lemburnya tidak pernah selesai. Dasinya menarik siapa pun yang mau pulang cepat.",
		Harga = 3000,
		Warna = Color3.fromRGB(232, 234, 240),
		Aura = Color3.fromRGB(255, 92, 84),
		Redup = Color3.fromRGB(196, 194, 194),
		Gaya = "Berjalan",
		Laju = { Maju = 12.8, Mundur = 10.3, Samping = 10.9, Blok = 5.4 },
		Nilai = { Tenaga = 4, Gesit = 3, Tahan = 3 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Jab Kanan", Damage = 7, Postur = 10, Kena = { 0.25 }, Selesai = 0.61, Lanjut = 0.37, Jangkauan = 6.3, Sudut = 65, Dorong = 5, Stun = 0.36, Maju = 3.5 },
			Ringan2 = { Judul = "Hook Kiri", Damage = 7, Postur = 11, Kena = { 0.25 }, Selesai = 0.61, Lanjut = 0.37, Jangkauan = 6.3, Sudut = 65, Dorong = 5, Stun = 0.36, Maju = 3.5 },
			Ringan3 = { Judul = "Uppercut", Damage = 11, Postur = 16, Kena = { 0.37 }, Selesai = 0.9, Lanjut = 0.65, Jangkauan = 6.5, Sudut = 65, Dorong = 15, Stun = 0.56, Maju = 3.8 },
			Berat = { Judul = "Sleding Tekel", Info = "meluncur menyapu kaki lawan", Damage = 13, Postur = 27, Kena = { 0.50 }, Selesai = 1.20, Lanjut = 0.98, Jangkauan = 6.2, Sudut = 50, Dorong = 11, Stun = 0.72, Maju = 11 },
			-- Tinta = pandangan lawan yang kena ternoda tinta selama ini (detik). Hanya di layarnya, tidak mengurangi nyawa
			Jurus = { Judul = "PENGHITAMAN", Info = "siraman tinta hitam", Damage = 9, Postur = 18, Kena = { 0.58 }, Selesai = 1.22, Lanjut = 0.96, Jangkauan = 12, Sudut = 42, Dorong = 8, Stun = 0.6, Maju = 0, Jeda = 10, BisaParry = false, Tinta = 2.4 },
			Ultimate = { Judul = "RUDAL NGAWI", Info = "digebuk, lalu pesawatnya datang", Damage = 10, Postur = 20, Kena = { 1.14 }, Selesai = 2.0, Lanjut = 1.8, Jangkauan = 7.8, Sudut = 75, Dorong = 0, Stun = 0.7, Maju = 9, Jejak = { Bagian = { "RightHand" }, Busur = { { 6, 172, -10, 4.2, 1.2, 1.6 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 12, Dari = 0.04, Lama = 0.8 }, Lama = 5.6, Kena = { 0.5, 0.8, 1.1, 3.9 }, Damage = { 5, 5, 5, 13 }, Jarak = 4.6, Kamera = { -- menunjuk langit, pesawat pengebom melintas, rudalnya jatuh, lalu ledakan utuh dari jauh
				{ t = 0, sudut = 118, jarak = 9, tinggi = 0.2, fov = 54, lihat = "Tengah", putar = -12, maju = 0.6 },
				{ t = 0.225, sudut = 142, jarak = 6.2, tinggi = -0.6, fov = 48, lihat = "Serang", putar = 5, maju = 0.4 },
				{ t = 0.336, sudut = 30, jarak = 10, tinggi = -1.6, fov = 70, lihat = "Pesawat", putar = 5 },
				{ t = 0.5, sudut = 38, jarak = 11, tinggi = -1.4, fov = 68, lihat = "Langit", putar = 6, maju = 0.5 },
				{ t = 0.664, sudut = 62, jarak = 18, tinggi = 1, fov = 66, lihat = "Ledakan", putar = 6, maju = -1.4 },
			} },
		},
	},
}
Config.Urutan = { "Pocong", "Kuntilanak", "Genderuwo", "TungTung", "Ustadz", "Dukun", "Tuyul", "Jawara", "Zeus", "Rasdi" }

--[[ SKIN — baju lain untuk karakter yang sudah ada. Kekuatannya SAMA PERSIS dengan karakter aslinya; yang beda warna, efek, dan indikatornya.
	Satu pengecualian: MAYOR DAUF punya M2 dan E sendiri (Gerak), disetarakan lewat ribuan duel simulasi supaya tidak lebih kuat.
	Isi = dua keterangan singkat di Shop dan Wardrobe. Langka = tingkat kelangkaan (lihat Config.Langka), hanya hiasan.
	Permanen = false berarti skin itu hanya bisa dibeli selama ada di etalase Shop. Tidak ditulis = selalu ada di Permanent Collection.
	Id = nama di kiri. Untuk = karakter pemilik skin. Badan, kulit, dan aksesorinya ada di ServerStorage > Skin (nama = Id).
	Yang tidak ditulis di sini mengikuti karakter aslinya. Id jangan diganti setelah rilis, karena tersimpan di data pemain. ]]
Config.Skin = {
	KuntilanakMerah = {
		Untuk = "Kuntilanak", Nama = "KUNTI MERAH", Harga = 1200, Langka = "Epik",
		Julukan = "Dendam yang Belum Padam",
		Cerita = "Kain merahnya tidak pernah pudar. Jeritannya membawa kelopak dan bara.",
		Warna = Color3.fromRGB(196, 44, 52), Aura = Color3.fromRGB(255, 58, 74), Redup = Color3.fromRGB(212, 200, 200),
		Isi = { { "Efek baru", "Jejak, jeritan, dan elakan berwarna sendiri." }, { "Indikator baru", "Tangan, jurus, dan ultimate beda bentuk." } },
		JejakUlti = { Warna = Color3.fromRGB(255, 20, 70), Inti = Color3.fromRGB(255, 214, 160) }, -- warna jejak ultimate
	},
	UstadzSilat = {
		Untuk = "Ustadz", Nama = "PAK AJI SILAT", Harga = 900, Langka = "Epik",
		Julukan = "Sabuk Merah Padepokan",
		Cerita = "Habis isya buka padepokan. Jurusnya pelan, tapi yang kena langsung minta maaf.",
		Warna = Color3.fromRGB(196, 40, 44), Aura = Color3.fromRGB(255, 92, 64),
		Isi = { { "Baju silat hitam", "Celana silat, sabuk merah, dan peci." }, { "Efek padepokan", "Tapak dan angin pukulannya merah membara." } },
	},
	TuyulNinja = {
		Untuk = "Tuyul", Nama = "TUYUL NINJA", Harga = 900, Langka = "Epik",
		Julukan = "Maling Tanpa Suara",
		Cerita = "Sudah khatam ilmu menghilang. Dompetmu yang jadi korban latihannya.",
		Warna = Color3.fromRGB(150, 30, 40), Aura = Color3.fromRGB(236, 70, 78),
		Isi = { { "Kostum ninja", "Ikat kepala, syal, topeng, dan katana." }, { "Bom asap", "Muncul dan buyar di balik asap pekat." } },
	},
	TungTungPromax = {
		Untuk = "TungTung", Nama = "TUNG TUNG PROMAX", Harga = 800, Langka = "Langka",
		Julukan = "Sahur Versi Termahal",
		Cerita = "Pakai peci dan sarung baru. Bunyinya sama, gengsinya beda.",
		Warna = Color3.fromRGB(226, 176, 70), Aura = Color3.fromRGB(255, 206, 96),
		Isi = { { "Peci dan sarung", "Peci bergaris emas, sarung kotak hijau." }, { "Kentongan emas", "Tiap ketukan memercikkan cahaya emas." } },
	},
	GenderuwoNatal = {
		Untuk = "Genderuwo", Nama = "GENDERUWO NATAL", Harga = 700, Langka = "Langka",
		Julukan = "Datang Lewat Cerobong",
		Cerita = "Tidak bawa hadiah. Yang dibawa cuma lapar.",
		Warna = Color3.fromRGB(206, 42, 46), Aura = Color3.fromRGB(255, 120, 110),
		Isi = { { "Topi santa", "Merah, berbulu putih, ada bolanya." }, { "Badai salju", "Hentakan dan amukannya menyebar salju." } },
	},
	JawaraSlot = {
		PentalUlti = { Jauh = 0 }, -- lawannya tertimpa mesin, bukan terlempar
		KameraUlti = { -- dari belakang bahunya, supaya layar mesin slot raksasanya terlihat (artinya sama dengan Sinema.Kamera)
			{ t = 0, sudut = 62, jarak = 9.5, tinggi = -0.6, fov = 58, lihat = "Tengah", putar = 10, gulir = 4 },
			{ t = 0.27, sudut = 78, jarak = 10.5, tinggi = 0.4, fov = 58, lihat = "Tengah", putar = -26, gulir = -4, halus = 0.2 },
			{ t = 0.415, sudut = 34, jarak = 12, tinggi = -0.6, fov = 62, lihat = "Korban", putar = 8, maju = 1.4 },
			{ t = 0.655, sudut = 52, jarak = 11.5, tinggi = 1.8, fov = 62, lihat = "Tengah", putar = -12, maju = -0.4 },
		},
		Untuk = "Jawara", Nama = "AKANG RUNGKAD", Harga = 1500, Langka = "Legenda",
		Julukan = "Pecandu Mesin Slot",
		Cerita = "Tabungan ludes, motor melayang. Kini mesinnya dia lempar ke kamu.",
		Warna = Color3.fromRGB(190, 70, 220), Aura = Color3.fromRGB(255, 200, 74),
		Isi = { { "Skill mesin slot", "Tarik tuas, tiga gulungan, koin menyembur." }, { "Ultimate RUNGKAD", "7 7 7! Jackpot raksasa roboh menimpa lawan." } },
		Judul = { Berat = { "Tiga Ceri", "tiga gulungan, satu tepakan" }, Jurus = { "JACKPOT PALSU", "7 7 7, koin menghantam" }, Ultimate = { "RUNGKAD", "7 7 7, jackpot menimpa lawan" } }, -- hanya nama skillnya
	},
	MayorDauf = {
		Untuk = "Rasdi", Nama = "MAYOR DAUF", Harga = 1500, Langka = "Legenda",
		Julukan = "Komandan Apel Malam",
		Cerita = "Barisnya cuma satu orang, tapi bentaknya terdengar satu kompleks.",
		Warna = Color3.fromRGB(116, 132, 78), Aura = Color3.fromRGB(176, 220, 96), Redup = Color3.fromRGB(226, 226, 220),
		Isi = { { "Seragam loreng", "Baret merah, sepatu lapangan, tanpa pangkat asli." }, { "Jurus sendiri", "Ranjau dan RPG, bukan sleding dan tinta. Mainnya jarak jauh." } },
		Beda = true, -- cara mainnya beda dengan karakter aslinya (disebut di Shop)
		Judul = { Ultimate = { "RUDAL NUKLIR NGAWI", "digebuk, lalu pesawatnya datang" } },
		Gerak = { -- skill yang angkanya sendiri, bukan salinan karakter asli
			-- Tanam = benda diam di lantai: aktif setelah Siap detik, meledak kalau lawan masuk Radius, hilang setelah Umur. Hanya satu di arena
			Berat = { Judul = "Ranjau", Info = "tanam, meledak kalau diinjak", Damage = 9, Postur = 18, Kena = { 0.40 }, Selesai = 1.08, Lanjut = 0.90, Jangkauan = 7, Sudut = 180, Dorong = 13, Stun = 0.58, Maju = 0, BisaParry = false, Proyektil = { Jenis = "Ranjau", Tanam = true, Depan = 4.4, Siap = 0.35, Laju = 0, Radius = 2.5, Umur = 7 } },
			Jurus = { Judul = "TEMBAK RPG", Info = "roket yang mementalkan lawan", Damage = 9, Postur = 18, Kena = { 0.62 }, Selesai = 1.32, Lanjut = 1.05, Jangkauan = 26, Sudut = 180, Dorong = 42, Stun = 0.6, Maju = 0, Jeda = 10, BisaParry = false, Proyektil = { Jenis = "Roket", Laju = 48, Radius = 1.9, Umur = 0.55 } },
		},
	},
	PocongRacing = {
		Untuk = "Pocong", Nama = "POCONG RACING", Harga = 700, Langka = "Langka",
		Julukan = "Raja Tikungan Kuburan",
		Cerita = "Kakinya terikat, tapi tidak pernah kalah di lintasan.",
		Warna = Color3.fromRGB(226, 40, 40), Aura = Color3.fromRGB(255, 150, 50),
		Isi = { { "Helm balap", "Nomor 13, kacanya terangkat." }, { "Bekas ban", "Lompatannya meninggalkan asap dan api knalpot." } },
	},
	PocongGosong = {
		Untuk = "Pocong", Nama = "POCONG GOSONG", Harga = 1000, Langka = "Epik",
		Julukan = "Bara yang Tak Mau Padam",
		Cerita = "Kafannya terbakar, tapi tidak pernah habis jadi abu.",
		Warna = Color3.fromRGB(140, 60, 34), Aura = Color3.fromRGB(255, 104, 32), Redup = Color3.fromRGB(255, 255, 255),
		Isi = { { "Kafan hangus", "Hitam retak, baranya masih menyala." }, { "Bara kubur", "Tiap serangan menyemburkan api dan abu." } },
	},
	KuntilanakHitam = {
		Untuk = "Kuntilanak", Nama = "KUNTI HITAM", Harga = 1000, Langka = "Epik",
		Julukan = "Yang Tidak Boleh Dipanggil",
		Cerita = "Kalau tawanya terdengar jauh, dia sudah di belakangmu.",
		Warna = Color3.fromRGB(76, 46, 96), Aura = Color3.fromRGB(196, 40, 72), Redup = Color3.fromRGB(255, 255, 255),
		Isi = { { "Gaun hitam", "Mata merah menyala, tangan menghitam." }, { "Kabut gelap", "Jeritannya membawa asap hitam pekat." } },
	},
	DukunBanaspati = {
		Untuk = "Dukun", Nama = "DUKUN BANASPATI", Harga = 1200, Langka = "Legenda",
		Julukan = "Perjanjian Bola Api",
		Cerita = "Tengkorak di kepalanya bukan hiasan. Itu guru yang dulu mengajarinya.",
		Warna = Color3.fromRGB(190, 50, 30), Aura = Color3.fromRGB(255, 122, 40), Redup = Color3.fromRGB(255, 255, 255),
		Isi = { { "Tengkorak bertanduk", "Jubah merah, kalung tulang, cat perang." }, { "Bola api", "Santet dan kerisnya dikelilingi api banaspati." } },
	},
	ZeusHades = {
		Untuk = "Zeus", Nama = "HADES", Harga = 1800, Langka = "Legenda",
		Julukan = "Penguasa Alam Kematian",
		Cerita = "Saudara yang dibuang ke bawah. Petirnya merah, dan tidak pernah lupa.",
		Warna = Color3.fromRGB(150, 34, 40), Aura = Color3.fromRGB(255, 66, 44), Redup = Color3.fromRGB(255, 255, 255), Emas = Color3.fromRGB(255, 170, 60),
		Isi = { { "Mahkota besi", "Jubah merah tua, kulit retak membara." }, { "Petir neraka", "Semua petir berubah merah dan jingga." } },
		Judul = { Berat = { "Lembing Neraka", "dilempar dari jauh" }, Jurus = { "SAMBARAN NERAKA", "petir merah di atas lawan" }, Ultimate = { "MURKA HADES", "langit terbakar menghukum" } },
	},
}
-- tingkat kelangkaan: nama dan warna labelnya
Config.Langka = {
	Biasa = { Nama = "BIASA", Warna = Color3.fromRGB(168, 170, 176), Urut = 1 },
	Langka = { Nama = "LANGKA", Warna = Color3.fromRGB(86, 164, 255), Urut = 2 },
	Epik = { Nama = "EPIK", Warna = Color3.fromRGB(190, 104, 255), Urut = 3 },
	Legenda = { Nama = "LEGENDARIS", Warna = Color3.fromRGB(255, 186, 66), Urut = 4 },
}
-- SHOP — etalase berganti tiap 12 jam (00.00 dan 12.00 WIB), sama di semua server. Hitungannya ada di Shared/Rotasi
Config.Shop = {
	Unggulan = 4, -- banyaknya skin di etalase. Selama koleksinya minimal dua kali lipat angka ini, isi etalase tidak pernah berulang dua kali berturut-turut
	Benih = 28122026, -- angka kocokan. Mengubahnya mengacak ulang urutan etalase
}
-- urutan di Shop dan Wardrobe
Config.UrutanSkin = { "MayorDauf", "JawaraSlot", "UstadzSilat", "TuyulNinja", "TungTungPromax", "GenderuwoNatal", "PocongRacing", "ZeusHades", "DukunBanaspati", "PocongGosong", "KuntilanakHitam", "KuntilanakMerah" }

-- Tampilan & beban di HP
Config.HP = {
	Hemat = true, -- true = kurangi bayangan, partikel, dan peta tekstur di HP
	SkalaTombol = 1, -- 0.8 lebih kecil, 1.2 lebih besar
	TembusTombol = 0.42, -- 0 padat, 1 tidak terlihat
}

-- SUARA — diisi di file Isian (di sebelah file ini). Yang kosong memakai Config.SuaraBawaan di bawah
Config.Suara = isian("Suara")
Config.SuaraKarakter = isian("SuaraKarakter")

--[[ SUARA BAWAAN — dipakai kalau slot di atas kosong. Tidak perlu diubah.
	Satu suara boleh berlapis (dibunyikan bersamaan). Tunda = detik sebelum bunyi, Mulai/Akhir = potongan yang dipakai, Acak = variasi nada. ]]
Config.SuaraBawaan = {
	Umum = {
		MusikMenu = { { Id = "1840694476", Vol = 1.1, Pitch = 1 } },
		MusikDuel = { { Id = "1846365429", Vol = 0.55, Pitch = 1 } },
		MusikPenentu = { { Id = "1844405991", Vol = 0.8, Pitch = 1, Mulai = 36 } },
		MusikMenang = { { Id = "1836463993", Vol = 0.8, Pitch = 1, Mulai = 36 } },
		MusikKalah = { { Id = "1835952620", Vol = 0.5, Pitch = 1 } },
		SuasanaMalam = { { Id = "1835952448", Vol = 0.09, Pitch = 1 } },
		SuasanaAngin = { { Id = "9120697819", Vol = 0.3, Pitch = 0.8, Mulai = 0.4, Acak = 0.15 } },
		SuasanaSerangga = { { Id = "9119803845", Vol = 0.29, Pitch = 1.15, Mulai = 1.5, Acak = 0.1 } },
		SuasanaHewan = { { Id = { "9117181540", "9117181875" }, Vol = 0.38, Pitch = 1, Acak = 0.06 } },
		SuasanaBisik = { { Id = { "9114228524", "9126213993" }, Vol = 0.3, Pitch = 0.9, Acak = 0.08 } },
		SuasanaGuntur = { { Id = "9120018088", Vol = 0.96, Pitch = 0.8, Acak = 0.1 } },
		ApiObor = { { Id = "9114428859", Vol = 0.35, Pitch = 1 } },
		Pembuka = { { Id = "9114630316", Vol = 0.73, Pitch = 0.62 }, { Id = "9119661508", Vol = 0.53, Pitch = 0.7 } },
		Sorot = { { Id = "9119717529", Vol = 0.14, Pitch = 1.7 } },
		Klik = { { Id = "9119717523", Vol = 0.47, Pitch = 0.95 }, { Id = "9126267607", Vol = 0.5, Pitch = 1.5 } },
		Kembali = { { Id = "9119717523", Vol = 0.41, Pitch = 0.75 } },
		PilihKarakter = { { Id = "9120716440", Vol = 0.31, Pitch = 1.15, Mulai = 0.15 }, { Id = "9126267420", Vol = 0.43, Pitch = 1.1 } },
		Geser = { { Id = "9119717529", Vol = 0.16, Pitch = 1.9 } },
		BukaPengaturan = { { Id = "9113722524", Vol = 0.41, Pitch = 0.7 }, { Id = "9120709477", Vol = 0.32, Pitch = 0.8 } },
		TutupPengaturan = { { Id = "9113722524", Vol = 0.34, Pitch = 0.55 } },
		LawanDitemukan = { { Id = "9114630450", Vol = 1, Pitch = 0.9 }, { Id = "9126073001", Vol = 0.7, Pitch = 1 }, { Id = "9119661508", Vol = 0.5, Pitch = 0.8 } },
		KoinNaik = { { Id = { "9113849011", "9125444505" }, Vol = 0.34, Pitch = 1.35, Acak = 0.08 } },
		KoinSelesai = { { Id = "9125444505", Vol = 0.9, Pitch = 1 }, { Id = "9126073001", Vol = 0.6, Pitch = 1.25 } },
		Beli = { { Id = "9125444505", Vol = 0.8, Pitch = 1.1 }, { Id = "9119717523", Vol = 0.4, Pitch = 1.1 } },
		Pasang = { { Id = "9120716440", Vol = 0.5, Pitch = 1.25, Mulai = 0.15 }, { Id = "9113722524", Vol = 0.5, Pitch = 1.15, Tunda = 0.1 }, { Id = "9126073001", Vol = 0.42, Pitch = 1.6, Tunda = 0.16 } }, -- memakai karakter, skin, gelar: kain dikibas lalu terkunci
		BukaMenu = { { Id = "9113722524", Vol = 0.62, Pitch = 0.62 }, { Id = "9114630316", Vol = 0.42, Pitch = 1.25 }, { Id = "9126073001", Vol = 0.3, Pitch = 1.1, Tunda = 0.08 } }, -- ikon Shop/Wardrobe/Profile terbuka di tengah layar
		CariLawan = { { Id = "9120032750", Vol = 0.27, Pitch = 1.1, Mulai = 0.35 } },
		Tantangan = { { Id = "9114630450", Vol = 0.76, Pitch = 1.05 }, { Id = "9126073001", Vol = 0.56, Pitch = 0.8 } },
		Ditolak = { { Id = "9126267420", Vol = 0.49, Pitch = 0.6 } },
		LawanKetemu = { { Id = "9114630450", Vol = 0.83, Pitch = 0.72 }, { Id = "9120716440", Vol = 0.43, Pitch = 0.8, Mulai = 0.15 } },
		Sapu = { { Id = "9120716440", Vol = 0.36, Pitch = 0.85, Mulai = 0.15, Acak = 0.05 } },
		PapanNama = { { Id = "9120742716", Vol = 0.29, Pitch = 0.7 }, { Id = "9125514674", Vol = 0.29, Pitch = 0.7, Tunda = 0.08 } },
		Versus = { { Id = "9120769331", Vol = 0.54, Pitch = 0.85, Mulai = 0.25 }, { Id = "9114630316", Vol = 0.8, Pitch = 0.8 }, { Id = "9119747138", Vol = 0.3, Pitch = 0.8 } },
		Ronde = { { Id = "9125514674", Vol = 0.44, Pitch = 0.75 }, { Id = "9125514674", Vol = 0.5, Pitch = 0.6, Tunda = 0.16 }, { Id = "9120716440", Vol = 0.3, Pitch = 0.8, Mulai = 0.15 } },
		RondePenentu = { { Id = "9114352428", Vol = 0.85, Pitch = 0.8, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.53, Pitch = 0.55 } },
		Mulai = { { Id = "9114630316", Vol = 1.27, Pitch = 1 }, { Id = "9125513939", Vol = 0.51, Pitch = 0.7 }, { Id = "9119661508", Vol = 0.5, Pitch = 0.9 } },
		HitungMundur = { { Id = "9120794340", Vol = 0.37, Pitch = 1.25 } },
		WaktuHabis = { { Id = "9114630450", Vol = 1.31, Pitch = 0.85 } },
		PukulanTerakhir = { { Id = "9120769331", Vol = 0.6, Pitch = 0.7, Mulai = 0.25 }, { Id = "9119661508", Vol = 0.8, Pitch = 0.6 } },
		RondeMenang = { { Id = "9114630450", Vol = 1.03, Pitch = 1.2 }, { Id = "9126073001", Vol = 0.99, Pitch = 1 } },
		RondeKalah = { { Id = "9114352428", Vol = 0.8, Pitch = 0.7, Mulai = 0.6 } },
		RondeSeri = { { Id = "9125514674", Vol = 0.44, Pitch = 0.8 } },
		Menang = { { Id = "9114630316", Vol = 1.27, Pitch = 1.15 }, { Id = "9120769331", Vol = 0.33, Pitch = 0.9, Mulai = 0.25 } },
		Kalah = { { Id = "9114352428", Vol = 1, Pitch = 0.6, Mulai = 0.6 }, { Id = "9119661508", Vol = 0.66, Pitch = 0.6 } },
		Statistik = { { Id = "9120794340", Vol = 0.27, Pitch = 1.5 } },
		LawanKeluar = { { Id = "9126263691", Vol = 1.5, Pitch = 0.9 } },
		Lewati = { { Id = "9119717523", Vol = 0.47, Pitch = 1 }, { Id = "9120709477", Vol = 0.45, Pitch = 1 } },
		NyawaTipis = { { Id = "9119882039", Vol = 1.24, Pitch = 0.62, Acak = 0.02 } },
		JurusSiap = { { Id = "9126073001", Vol = 0.48, Pitch = 0.75 } },
		UltimateSiap = { { Id = "9114630450", Vol = 0.59, Pitch = 1.45 }, { Id = "9116395085", Vol = 1.79, Pitch = 1 } },
		BelumSiap = { { Id = "9126267607", Vol = 0.46, Pitch = 0.55 } },
		Kombo = { { Id = "9125514674", Vol = 0.36, Pitch = 1.25 } },
		KunciLawan = { { Id = "9119717523", Vol = 0.41, Pitch = 1.4 } },
		LepasKunci = { { Id = "9119717523", Vol = 0.35, Pitch = 1 } },
		MouseBebas = { { Id = "9119717529", Vol = 0.38, Pitch = 1.25 } },
		MouseTerkunci = { { Id = "9119717529", Vol = 0.38, Pitch = 0.9 } },
		SinemaMulai = { { Id = "9120769331", Vol = 0.59, Pitch = 0.62, Mulai = 0.25 }, { Id = "9114630316", Vol = 1, Pitch = 0.7 }, { Id = "9119661508", Vol = 0.88, Pitch = 0.5 } },
		SinemaSelesai = { { Id = "9120716440", Vol = 0.43, Pitch = 0.7, Mulai = 0.15 } },
		Balasan = { { Id = "9119072660", Vol = 0.24, Pitch = 1.15 }, { Id = "9125514674", Vol = 0.38, Pitch = 1.1 } },
		Gemuruh = { { Id = "9125881620", Vol = 0.53, Pitch = 0.7, Mulai = 0.8 }, { Id = "9119661508", Vol = 0.4, Pitch = 0.55 } },
		ElakSempurna = { { Id = "9119707271", Vol = 0.75, Pitch = 1.1 }, { Id = "9126073001", Vol = 0.59, Pitch = 1.3 } },
		PosturPecah = { { Id = "9119072660", Vol = 0.24, Pitch = 0.6 }, { Id = "9116973611", Vol = 0.63, Pitch = 1.1 }, { Id = "9125869504", Vol = 0.96, Pitch = 0.8 } },
		Bakar = { { Id = "9119165650", Vol = 0.25, Pitch = 1, Mulai = 0.15, Acak = 0.1 } },
		Santet = { { Id = "9126213993", Vol = 0.81, Pitch = 0.8 }, { Id = "9114157322", Vol = 0.72, Pitch = 0.7 } },
		Mendarat = { { Id = "9125404320", Vol = 0.68, Pitch = 0.8 }, { Id = "9113469691", Vol = 0.43, Pitch = 0.8, Mulai = 0.45 } },
	},
	Pocong = {
		Masuk = { { Id = "9126263691", Vol = 1.5, Pitch = 0.8 } },
		Ringan1 = { { Id = { "9120742716", "9120742903" }, Vol = 0.36, Pitch = 0.85, Acak = 0.07 }, { Id = "9113819190", Vol = 0.24, Pitch = 0.9 } },
		Ringan2 = { { Id = { "9120742729", "9120742710" }, Vol = 0.6, Pitch = 0.9, Acak = 0.07 }, { Id = "9113818686", Vol = 0.34, Pitch = 0.9 } },
		Ringan3 = { { Id = "9126229255", Vol = 0.35, Pitch = 0.75 }, { Id = "9113819689", Vol = 0.41, Pitch = 0.7 } },
		Berat = { { Id = "9120728883", Vol = 0.61, Pitch = 0.7 }, { Id = "9113819689", Vol = 0.36, Pitch = 0.8 } },
		Jurus = { { Id = "9120716440", Vol = 0.56, Pitch = 0.75, Mulai = 0.15 }, { Id = "9113819190", Vol = 0.32, Pitch = 0.6 } },
		JurusKena = { { Id = "9114086455", Vol = 0.84, Pitch = 0.85 }, { Id = "9125404320", Vol = 0.68, Pitch = 0.8 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9119661508", Vol = 0.8, Pitch = 0.55 }, { Id = "9114083746", Vol = 0.99, Pitch = 0.6, Mulai = 0.25 }, { Id = "9126263691", Vol = 1.5, Pitch = 0.6 } },
		UltimateLepas = { { Id = "9114086455", Vol = 0.89, Pitch = 1 }, { Id = "9126229255", Vol = 0.51, Pitch = 0.7 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.6, Pitch = 0.55 }, { Id = "9120697819", Vol = 0.3, Pitch = 0.7, Mulai = 0.4 } },
		UltimateKena = { { Id = { "9117970193", "9117969717" }, Vol = 0.52, Pitch = 0.85, Acak = 0.06 } },
		UltimateAkhir = { { Id = "9120769331", Vol = 0.55, Pitch = 0.8, Mulai = 0.25 }, { Id = "9114086455", Vol = 0.64, Pitch = 0.75 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.57, Pitch = 1, Acak = 0.08 }, { Id = "9113524237", Vol = 0.28, Pitch = 1.1, Acak = 0.08 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.68, Pitch = 0.8, Acak = 0.05 }, { Id = { "9113525391", "9113525643" }, Vol = 0.69, Pitch = 0.8 }, { Id = "9125404320", Vol = 0.46, Pitch = 1 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120718279", Vol = 0.49, Pitch = 0.95, Mulai = 0.35, Acak = 0.06 }, { Id = "9113819689", Vol = 0.31, Pitch = 1.1 } },
		Langkah = { { Id = { "9114088234", "9114523358" }, Vol = 1.03, Pitch = 0.85, Acak = 0.1 }, { Id = "9113818686", Vol = 0.16, Pitch = 0.9, Acak = 0.1 } },
		Lelah = { { Id = "9119882039", Vol = 0.88, Pitch = 0.5 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9114228524", Vol = 0.96, Pitch = 0.8, Tunda = 0.5 } },
		Jatuh = { { Id = "9113469691", Vol = 0.47, Pitch = 0.95, Mulai = 0.45 } },
		Menang = { { Id = "9114571307", Vol = 0.68, Pitch = 0.55, Mulai = 0.8 }, { Id = "9114630450", Vol = 0.55, Pitch = 0.8 } },
		Kalah = { { Id = "9114228524", Vol = 1.02, Pitch = 0.65 }, { Id = "9126263691", Vol = 1, Pitch = 0.7 } },
		Diam = { { Id = { "9114228524", "9126263691" }, Vol = 0.46, Pitch = 0.75, Acak = 0.08 } },
		Lompat = { { Id = { "9113819190", "9113818686" }, Vol = 0.22, Pitch = 1.1, Acak = 0.1 } },
		KuburMeledak = { { Id = "9114086455", Vol = 0.92, Pitch = 0.8 }, { Id = "9118586430", Vol = 1.17, Pitch = 0.9, Mulai = 1.2 } },
		LeherPatah = { { Id = { "9113542363", "9113540587" }, Vol = 1.04, Pitch = 0.8, Acak = 0.06 } },
		MunculTanah = { { Id = "9114086455", Vol = 0.84, Pitch = 1 }, { Id = "9114083746", Vol = 0.79, Pitch = 0.8, Mulai = 0.25 } },
	},
	Kuntilanak = {
		Masuk = { { Id = "9114571307", Vol = 0.82, Pitch = 1, Mulai = 0.8 } },
		Ringan1 = { { Id = { "9120742729", "9120742710" }, Vol = 0.65, Pitch = 1.25, Acak = 0.07 }, { Id = "9126014962", Vol = 0.6, Pitch = 1.2 } },
		Ringan2 = { { Id = { "9120742903", "9120742716" }, Vol = 0.34, Pitch = 1.3, Acak = 0.07 } },
		Ringan3 = { { Id = "9126229255", Vol = 0.31, Pitch = 1.15 }, { Id = "9125620110", Vol = 0.14, Pitch = 1.3, Mulai = 0.25 } },
		Berat = { { Id = "9125620282", Vol = 0.41, Pitch = 1, Mulai = 0.35 }, { Id = "9120728883", Vol = 0.35, Pitch = 1 } },
		Jurus = { { Id = "9119707271", Vol = 0.87, Pitch = 0.6 }, { Id = "9114571613", Vol = 0.85, Pitch = 0.9 } },
		JurusKena = { { Id = "9113985848", Vol = 2.61, Pitch = 1.05 }, { Id = "9114037509", Vol = 0.96, Pitch = 1.3, Mulai = 1.3, Akhir = 2.3 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9114396841", Vol = 0.75, Pitch = 1.05 }, { Id = "9119661508", Vol = 0.58, Pitch = 0.6 } },
		UltimateLepas = { { Id = "9125620110", Vol = 0.63, Pitch = 1.1, Mulai = 0.25 }, { Id = "9126229255", Vol = 0.53, Pitch = 1.1 } },
		UltimateLuput = { { Id = "9114571613", Vol = 1.28, Pitch = 0.8 }, { Id = "9126228631", Vol = 0.49, Pitch = 0.8 } },
		UltimateKena = { { Id = "9125619646", Vol = 1.22, Pitch = 1.1, Acak = 0.08 }, { Id = { "9117969687", "9117969584" }, Vol = 0.35, Pitch = 1.1 } },
		UltimateAkhir = { { Id = "9120769331", Vol = 0.55, Pitch = 0.8, Mulai = 0.25 }, { Id = "9114086455", Vol = 0.64, Pitch = 0.75 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.55, Pitch = 1.1, Acak = 0.08 }, { Id = "9114399356", Vol = 0.53, Pitch = 1, Acak = 0.06 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.65, Pitch = 0.9, Acak = 0.05 }, { Id = "9114399356", Vol = 0.94, Pitch = 0.9 }, { Id = "9125404320", Vol = 0.43, Pitch = 1.1 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120716440", Vol = 0.36, Pitch = 1.25, Mulai = 0.15, Acak = 0.06 } },
		Langkah = { { Id = { "9113819190", "9113818686" }, Vol = 0.07, Pitch = 0.8, Acak = 0.15 } },
		Lelah = { { Id = "9114399356", Vol = 0.75, Pitch = 0.8 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9113985848", Vol = 0.96, Pitch = 0.9, Tunda = 0.55 } },
		Jatuh = { { Id = "9113469691", Vol = 0.47, Pitch = 0.95, Mulai = 0.45 } },
		Menang = { { Id = "9114398155", Vol = 0.43, Pitch = 0.95 }, { Id = "9114396841", Vol = 0.52, Pitch = 0.9, Tunda = 0.7 } },
		Kalah = { { Id = "9114037509", Vol = 0.76, Pitch = 0.95, Mulai = 1.3, Akhir = 2.6 } },
		Diam = { { Id = { "9114571613", "9114572131" }, Vol = 0.21, Pitch = 1, Acak = 0.05 } },
		Jeritan = { { Id = "9114037509", Vol = 1.42, Pitch = 1.15, Mulai = 1.3, Akhir = 2.4 }, { Id = "9113985848", Vol = 1.48, Pitch = 1 } },
		LeherPatah = { { Id = { "9113542363", "9113540587" }, Vol = 0.96, Pitch = 1.05, Acak = 0.06 } },
		Melayang = { { Id = "9120697819", Vol = 0.46, Pitch = 1.1, Mulai = 0.4 } },
		Tawa = { { Id = "9114396841", Vol = 0.95, Pitch = 1.02 }, { Id = "9114398155", Vol = 0.6, Pitch = 0.95, Tunda = 0.25 } }, -- tertawa di tengah adegan penutup
	},
	Genderuwo = {
		Masuk = { { Id = "9120704346", Vol = 0.56, Pitch = 1.2, Mulai = 0.5 } },
		Ringan1 = { { Id = { "9120729007", "9120728815" }, Vol = 0.54, Pitch = 0.7, Acak = 0.06 } },
		Ringan2 = { { Id = { "9120729412", "9120728883" }, Vol = 0.51, Pitch = 0.72, Acak = 0.06 } },
		Ringan3 = { { Id = "9120729339", Vol = 0.51, Pitch = 0.62 }, { Id = "9116302309", Vol = 0.35, Pitch = 0.75 } },
		Berat = { { Id = "9120728883", Vol = 0.7, Pitch = 0.55 }, { Id = "9114628620", Vol = 0.47, Pitch = 0.85 } },
		Jurus = { { Id = "9114628620", Vol = 0.64, Pitch = 0.8 }, { Id = "9120716440", Vol = 0.43, Pitch = 0.6, Mulai = 0.15 } },
		JurusKena = { { Id = "9114224354", Vol = 0.92, Pitch = 0.95, Akhir = 3 }, { Id = "9114221862", Vol = 0.81, Pitch = 1 }, { Id = "9125404320", Vol = 0.86, Pitch = 0.7 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9113987603", Vol = 1.05, Pitch = 0.8, Mulai = 0.6, Akhir = 2.6 }, { Id = "9119661508", Vol = 0.69, Pitch = 0.55 } },
		UltimateLepas = { { Id = "9120728883", Vol = 1.02, Pitch = 0.5 }, { Id = "9114628620", Vol = 0.64, Pitch = 1 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.6, Pitch = 0.55 }, { Id = "9120697819", Vol = 0.3, Pitch = 0.7, Mulai = 0.4 } },
		UltimateKena = { { Id = { "9117970193", "9117969717" }, Vol = 0.6, Pitch = 0.7, Acak = 0.06 }, { Id = "9125404320", Vol = 0.46, Pitch = 0.9 } },
		UltimateAkhir = { { Id = "9120769331", Vol = 0.55, Pitch = 0.8, Mulai = 0.25 }, { Id = "9114086455", Vol = 0.64, Pitch = 0.75 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.55, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524237", Vol = 0.36, Pitch = 0.8, Acak = 0.08 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.68, Pitch = 0.7, Acak = 0.05 }, { Id = "9116302309", Vol = 0.47, Pitch = 0.7 }, { Id = "9125404320", Vol = 0.54, Pitch = 0.8 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120718279", Vol = 0.57, Pitch = 0.72, Mulai = 0.35, Acak = 0.06 } },
		Langkah = { { Id = "9114523358", Vol = 1.27, Pitch = 0.6, Acak = 0.08 }, { Id = "9125404320", Vol = 0.12, Pitch = 0.9, Acak = 0.08 } },
		Lelah = { { Id = "9113984056", Vol = 1.63, Pitch = 0.8, Mulai = 2.4 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9116302309", Vol = 0.76, Pitch = 0.65, Tunda = 0.55 } },
		Jatuh = { { Id = "9113469691", Vol = 0.52, Pitch = 0.7, Mulai = 0.45 }, { Id = "9125404320", Vol = 0.68, Pitch = 0.7, Tunda = 0.1 } },
		Menang = { { Id = "9113987603", Vol = 1.01, Pitch = 0.9, Mulai = 0.6, Akhir = 3 } },
		Kalah = { { Id = "9114628620", Vol = 0.64, Pitch = 0.6 } },
		Diam = { { Id = { "9113980319", "9113984056" }, Vol = 0.44, Pitch = 0.75, Acak = 0.06 } },
		Hantam = { { Id = "9114224354", Vol = 0.92, Pitch = 0.85, Akhir = 3.5 }, { Id = "9125404320", Vol = 0.89, Pitch = 0.7 }, { Id = "9114221862", Vol = 0.74, Pitch = 0.9 } },
		PukulDada = { { Id = { "9125514674", "9125513939" }, Vol = 0.59, Pitch = 0.62, Acak = 0.05 }, { Id = "9113524237", Vol = 0.38, Pitch = 0.7 } },
		Auman = { { Id = "9113987603", Vol = 1.16, Pitch = 0.85, Mulai = 0.6, Akhir = 3 }, { Id = "9114628620", Vol = 0.72, Pitch = 0.8 } },
	},
	TungTung = {
		Masuk = { { Id = "9126263691", Vol = 1.25, Pitch = 0.7 } },
		Ringan1 = { { Id = "9113319122", Vol = 0.59, Pitch = 0.95, Acak = 0.06 } },
		Ringan2 = { { Id = "9113319122", Vol = 0.57, Pitch = 1.05, Acak = 0.06 } },
		Ringan3 = { { Id = "9113319122", Vol = 0.63, Pitch = 0.8 }, { Id = "9126229255", Vol = 0.27, Pitch = 0.8 } },
		Berat = { { Id = "9113319122", Vol = 0.77, Pitch = 0.7 }, { Id = "9120728883", Vol = 0.38, Pitch = 0.7 } },
		Jurus = { { Id = "9120716440", Vol = 0.43, Pitch = 0.8, Mulai = 0.15 } },
		JurusKena = { { Id = "9120793912", Vol = 1.37, Pitch = 0.85, Mulai = 0.12, Acak = 0.03 }, { Id = "9125404320", Vol = 0.61, Pitch = 1 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9119661508", Vol = 0.66, Pitch = 0.65 }, { Id = "9120794340", Vol = 0.57, Pitch = 0.7 } },
		UltimateLepas = { { Id = "9113319122", Vol = 1.18, Pitch = 0.6 }, { Id = "9126229255", Vol = 0.51, Pitch = 0.65 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.6, Pitch = 0.55 }, { Id = "9120697819", Vol = 0.3, Pitch = 0.7, Mulai = 0.4 } },
		UltimateKena = { { Id = "9120793912", Vol = 1.41, Pitch = 0.75, Mulai = 0.12, Acak = 0.04 }, { Id = { "9117970193", "9117969717" }, Vol = 0.35, Pitch = 0.9 } },
		UltimateAkhir = { { Id = "9120794340", Vol = 1.06, Pitch = 0.5 }, { Id = "9120769331", Vol = 0.49, Pitch = 0.85, Mulai = 0.25 } },
		Kena = { { Id = "9126267420", Vol = 1.34, Pitch = 1, Acak = 0.08 }, { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.34, Pitch = 1, Acak = 0.08 } },
		KenaBerat = { { Id = "9125380872", Vol = 1.1, Pitch = 0.85, Mulai = 0.55 }, { Id = { "9117970193", "9117969717" }, Vol = 0.54, Pitch = 0.8 }, { Id = "9125404320", Vol = 0.46, Pitch = 1 } },
		Tangkis = { { Id = "9120888980", Vol = 0.78, Pitch = 0.9, Acak = 0.08 }, { Id = "9126267607", Vol = 1.09, Pitch = 0.9 } },
		Parry = { { Id = "9120794340", Vol = 0.86, Pitch = 1.3 }, { Id = "9119072660", Vol = 0.24, Pitch = 1.2 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.4 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120718279", Vol = 0.49, Pitch = 0.95, Mulai = 0.35, Acak = 0.06 }, { Id = "9126267607", Vol = 0.42, Pitch = 1.2 } },
		Langkah = { { Id = { "9126267607", "9120885223" }, Vol = 0.26, Pitch = 0.85, Acak = 0.12 }, { Id = { "9114088234", "9114523358" }, Vol = 0.36, Pitch = 1, Acak = 0.1 } },
		Lelah = { { Id = "9126263691", Vol = 1.62, Pitch = 0.8 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9125380872", Vol = 0.84, Pitch = 0.7, Mulai = 0.55, Tunda = 0.5 } },
		Jatuh = { { Id = "9126267420", Vol = 1.59, Pitch = 0.7 }, { Id = "9113469691", Vol = 0.33, Pitch = 1, Mulai = 0.45 } },
		Menang = { { Id = "9120793912", Vol = 0.96, Pitch = 1, Mulai = 0.12 } },
		Kalah = { { Id = "9126263691", Vol = 1.88, Pitch = 0.6 }, { Id = "9120794340", Vol = 0.34, Pitch = 0.5 } },
		Diam = { { Id = { "9126267420", "9120885223" }, Vol = 0.24, Pitch = 1.1, Acak = 0.06 } },
		Sahur = "diam", -- rekaman "tung tung sahur" (isi di Isian). Kosong = tiap ketukan memakai Ketuk
		Ketuk = { { Id = "9120793912", Vol = 1.33, Pitch = 0.78, Mulai = 0.12 }, { Id = "9120794340", Vol = 0.74, Pitch = 0.62 }, { Id = "9125514674", Vol = 0.23, Pitch = 0.9 } },
	},
	Ustadz = {
		Masuk = { { Id = "9125601729", Vol = 0.35, Pitch = 1, Akhir = 3.2 }, { Id = "9116395085", Vol = 1.79, Pitch = 0.8 } },
		Ringan1 = { { Id = { "9120742716", "9120742903" }, Vol = 0.36, Pitch = 0.95, Acak = 0.07 }, { Id = "9113819190", Vol = 0.2, Pitch = 1 } },
		Ringan2 = { { Id = { "9120742729", "9120742710" }, Vol = 0.62, Pitch = 1, Acak = 0.07 }, { Id = "9113818686", Vol = 0.28, Pitch = 1 } },
		Ringan3 = { { Id = "9126229255", Vol = 0.31, Pitch = 0.9 }, { Id = "9113819689", Vol = 0.36, Pitch = 0.9 } },
		Berat = { { Id = "9120716440", Vol = 0.82, Pitch = 0.68, Mulai = 0.15 }, { Id = "9116405618", Vol = 0.9, Pitch = 0.7 } },
		Jurus = { { Id = "9125601729", Vol = 0.4, Pitch = 1.1, Akhir = 1.8 }, { Id = "9116395085", Vol = 2.32, Pitch = 1.1 } },
		JurusKena = { { Id = "9116384485", Vol = 0.45, Pitch = 0.9 }, { Id = "9114446277", Vol = 0.66, Pitch = 0.9, Mulai = 0.15 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9125601729", Vol = 0.71, Pitch = 0.85, Akhir = 3.4 }, { Id = "9119661508", Vol = 0.61, Pitch = 0.65 } },
		UltimateLepas = { { Id = "9116384485", Vol = 0.49, Pitch = 0.8 }, { Id = "9120716440", Vol = 0.66, Pitch = 0.7, Mulai = 0.15 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.6, Pitch = 0.55 }, { Id = "9120697819", Vol = 0.3, Pitch = 0.7, Mulai = 0.4 } },
		UltimateKena = { { Id = "9116384485", Vol = 0.51, Pitch = 0.75 }, { Id = "9125404320", Vol = 0.61, Pitch = 0.9 } },
		UltimateAkhir = { { Id = "9120769331", Vol = 0.49, Pitch = 0.9, Mulai = 0.25 }, { Id = "9116384485", Vol = 0.53, Pitch = 0.6 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.57, Pitch = 1, Acak = 0.08 }, { Id = "9113524237", Vol = 0.28, Pitch = 1.1, Acak = 0.08 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.68, Pitch = 0.8, Acak = 0.05 }, { Id = { "9113525391", "9113525643" }, Vol = 0.69, Pitch = 0.8 }, { Id = "9125404320", Vol = 0.46, Pitch = 1 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120718279", Vol = 0.47, Pitch = 1.05, Mulai = 0.35, Acak = 0.06 }, { Id = "9113819689", Vol = 0.26, Pitch = 1 } },
		Langkah = { { Id = { "9114088234", "9114523358" }, Vol = 0.58, Pitch = 1.1, Acak = 0.12 } },
		Lelah = { { Id = "9119882039", Vol = 0.88, Pitch = 0.5 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9113523963", Vol = 0.38, Pitch = 0.8, Tunda = 0.55 } },
		Jatuh = { { Id = "9113469691", Vol = 0.47, Pitch = 0.95, Mulai = 0.45 } },
		Menang = { { Id = "9125601729", Vol = 0.57, Pitch = 1, Akhir = 3.5 }, { Id = "9114630450", Vol = 0.55, Pitch = 1.2 } },
		Kalah = { { Id = "9114352428", Vol = 0.6, Pitch = 0.7, Mulai = 0.6 } },
		Diam = { { Id = { "9113819190", "9113818686" }, Vol = 0.09, Pitch = 0.7, Acak = 0.1 } },
		Hembus = { { Id = "9120716440", Vol = 0.76, Pitch = 0.72, Mulai = 0.15 }, { Id = "9116405618", Vol = 0.81, Pitch = 0.75 } },
		Cahaya = { { Id = "9116395085", Vol = 2.11, Pitch = 1.05 }, { Id = "9126073001", Vol = 0.37, Pitch = 0.7 } },
		Api = { { Id = "9114446277", Vol = 0.75, Pitch = 0.9, Mulai = 0.15 } },
	},
	Dukun = {
		Masuk = { { Id = "9114446852", Vol = 0.81, Pitch = 0.7 }, { Id = "9126213993", Vol = 0.75, Pitch = 0.8 } },
		Ringan1 = { { Id = "9119749145", Vol = 0.43, Pitch = 1, Acak = 0.06 } },
		Ringan2 = { { Id = "9119749145", Vol = 0.4, Pitch = 1.12, Acak = 0.06 } },
		Ringan3 = { { Id = "9125620110", Vol = 0.46, Pitch = 1, Mulai = 0.25 } },
		Berat = { { Id = "9119472134", Vol = 0.56, Pitch = 1.05, Akhir = 1.3 } },
		Jurus = { { Id = "9126213993", Vol = 1.4, Pitch = 0.75 }, { Id = "9119707271", Vol = 0.63, Pitch = 0.7 } },
		JurusKena = { { Id = "9116197520", Vol = 0.91, Pitch = 1 }, { Id = "9114228524", Vol = 1.33, Pitch = 0.8 }, { Id = "9119661508", Vol = 0.4, Pitch = 0.8 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9116239130", Vol = 1.49, Pitch = 0.85 }, { Id = "9119747138", Vol = 0.3, Pitch = 0.8 }, { Id = "9119661508", Vol = 0.58, Pitch = 0.6 } },
		UltimateLepas = { { Id = "9125620282", Vol = 0.65, Pitch = 0.9, Mulai = 0.35 }, { Id = "9126229255", Vol = 0.42, Pitch = 1 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.6, Pitch = 0.55 }, { Id = "9120697819", Vol = 0.3, Pitch = 0.7, Mulai = 0.4 } },
		UltimateKena = { { Id = "9125620282", Vol = 0.48, Pitch = 1.1, Mulai = 0.35, Acak = 0.06 }, { Id = { "9117969687", "9117969584" }, Vol = 0.41, Pitch = 1 } },
		UltimateAkhir = { { Id = "9125620282", Vol = 0.5, Pitch = 0.8, Mulai = 0.35 }, { Id = "9120769331", Vol = 0.49, Pitch = 0.85, Mulai = 0.25 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.57, Pitch = 1, Acak = 0.08 }, { Id = "9113524237", Vol = 0.28, Pitch = 1.1, Acak = 0.08 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.68, Pitch = 0.8, Acak = 0.05 }, { Id = { "9113525391", "9113525643" }, Vol = 0.69, Pitch = 0.8 }, { Id = "9125404320", Vol = 0.46, Pitch = 1 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120718279", Vol = 0.47, Pitch = 1, Mulai = 0.35, Acak = 0.06 }, { Id = "9114157322", Vol = 0.52, Pitch = 1.1 } },
		Langkah = { { Id = { "9114088234", "9114523358" }, Vol = 0.55, Pitch = 0.95, Acak = 0.12 } },
		Lelah = { { Id = "9119882039", Vol = 0.88, Pitch = 0.5 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9113523963", Vol = 0.38, Pitch = 0.75, Tunda = 0.55 } },
		Jatuh = { { Id = "9113469691", Vol = 0.47, Pitch = 0.95, Mulai = 0.45 } },
		Menang = { { Id = "9116239118", Vol = 0.72, Pitch = 0.88 } },
		Kalah = { { Id = "9114228524", Vol = 1.08, Pitch = 0.6 }, { Id = "9116239130", Vol = 0.59, Pitch = 0.6 } },
		Diam = { { Id = { "9126213993", "9114228524" }, Vol = 0.34, Pitch = 0.95, Acak = 0.05 } },
		Asap = { { Id = "9114157322", Vol = 1.24, Pitch = 0.75 }, { Id = "9114444052", Vol = 0.72, Pitch = 0.7, Mulai = 0.2 } },
		KerisMuncul = { { Id = "9119747138", Vol = 0.3, Pitch = 1.2 }, { Id = "9119749145", Vol = 0.34, Pitch = 1.1 } },
		Tawa = { { Id = "9116239118", Vol = 0.66, Pitch = 0.92 } },
		Sembur = "diam", -- suara meludah tepat sebelum semburannya keluar (isi di Isian)
	},
	Tuyul = {
		Masuk = { { Id = "9113759325", Vol = 0.59, Pitch = 1.1 } },
		Ringan1 = { { Id = { "9120742729", "9120742710" }, Vol = 0.57, Pitch = 1.4, Acak = 0.08 } },
		Ringan2 = { { Id = { "9120742903", "9120742716" }, Vol = 0.3, Pitch = 1.45, Acak = 0.08 } },
		Ringan3 = { { Id = "9126229255", Vol = 0.29, Pitch = 1.35 } },
		Berat = { { Id = "9113849011", Vol = 0.86, Pitch = 1.35 }, { Id = "9120742716", Vol = 0.26, Pitch = 1.2, Tunda = 0.3 } },
		Jurus = { { Id = "9114625381", Vol = 0.73, Pitch = 1.5 }, { Id = "9119707271", Vol = 0.55, Pitch = 1.1 } },
		JurusKena = { { Id = "9125648149", Vol = 0.97, Pitch = 1 }, { Id = "9114157322", Vol = 0.82, Pitch = 1.1 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9119661508", Vol = 0.64, Pitch = 0.8 }, { Id = "9113759193", Vol = 0.84, Pitch = 1.2 } },
		UltimateLepas = { { Id = "9126229255", Vol = 0.62, Pitch = 1 }, { Id = "9125444505", Vol = 0.69, Pitch = 1 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.47, Pitch = 0.9 }, { Id = "9125508221", Vol = 0.67, Pitch = 1 } },
		UltimateKena = { { Id = { "9113849011", "9125444505" }, Vol = 1.1, Pitch = 1, Acak = 0.08 }, { Id = { "9117969687", "9117969584" }, Vol = 0.41, Pitch = 1.15 } },
		UltimateAkhir = { { Id = "9120769331", Vol = 0.46, Pitch = 0.95, Mulai = 0.25 }, { Id = "9125444505", Vol = 1.15, Pitch = 0.8 }, { Id = "9117246569", Vol = 1.18, Pitch = 0.9, Tunda = 0.12 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.51, Pitch = 1.2, Acak = 0.08 }, { Id = { "9114625189", "9114623727" }, Vol = 0.46, Pitch = 1.5, Acak = 0.08 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.6, Pitch = 1, Acak = 0.05 }, { Id = "9114624345", Vol = 0.71, Pitch = 1.5 }, { Id = "9125404320", Vol = 0.39, Pitch = 1.1 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9125648149", Vol = 0.62, Pitch = 1.25, Acak = 0.06 }, { Id = "9120718279", Vol = 0.37, Pitch = 1.3, Mulai = 0.35 } },
		Langkah = { { Id = { "9114088234", "9114523358" }, Vol = 0.36, Pitch = 1.5, Acak = 0.14 } },
		Lelah = { { Id = "9114624510", Vol = 0.48, Pitch = 1.3 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9114624345", Vol = 0.82, Pitch = 1.3, Tunda = 0.55 } },
		Jatuh = { { Id = "9113469691", Vol = 0.35, Pitch = 1.2, Mulai = 0.45 }, { Id = "9125444505", Vol = 0.42, Pitch = 1, Tunda = 0.1 } },
		Menang = { { Id = "9114625192", Vol = 1.08, Pitch = 1.45 }, { Id = "9114625189", Vol = 1.28, Pitch = 1.5, Tunda = 0.7 } },
		Kalah = { { Id = "9114624510", Vol = 0.66, Pitch = 1.15 }, { Id = "9125508221", Vol = 0.53, Pitch = 1.1, Tunda = 0.5 } },
		Diam = { { Id = { "9114625189", "9114623727" }, Vol = 0.39, Pitch = 1.5, Acak = 0.08 } },
		Koin = { { Id = { "9113849011", "9125444505" }, Vol = 0.95, Pitch = 1.1, Acak = 0.1 } },
		KoinJatuh = { { Id = "9125508221", Vol = 0.58, Pitch = 1.25 }, { Id = "9113848728", Vol = 0.64, Pitch = 1.1 } },
		Tawa = { { Id = { "9114625189", "9114625192" }, Vol = 1.26, Pitch = 1.5, Acak = 0.08 }, { Id = "9114572131", Vol = 0.44, Pitch = 1.55 } },
		KembaranBuyar = { { Id = "9114157322", Vol = 0.93, Pitch = 1.2 }, { Id = "9125648149", Vol = 0.51, Pitch = 1.3 } },
	},
	Jawara = {
		Masuk = { { Id = "9120697819", Vol = 0.5, Pitch = 0.95, Mulai = 0.4 }, { Id = "9120039388", Vol = 0.35, Pitch = 0.9, Tunda = 1.4 } },
		Ringan1 = { { Id = { "9120742716", "9120742903" }, Vol = 0.36, Pitch = 0.95, Acak = 0.07 }, { Id = "9113819190", Vol = 0.2, Pitch = 1 } },
		Ringan2 = { { Id = { "9120742729", "9120742710" }, Vol = 0.62, Pitch = 1, Acak = 0.07 }, { Id = "9113818686", Vol = 0.28, Pitch = 1 } },
		Ringan3 = { { Id = "9126229255", Vol = 0.31, Pitch = 0.9 }, { Id = "9113819689", Vol = 0.36, Pitch = 0.9 } },
		Berat = { { Id = "9120716440", Vol = 0.75, Pitch = 0.85, Mulai = 0.15 }, { Id = "9116405618", Vol = 0.95, Pitch = 0.8 } },
		Jurus = { { Id = "9120718279", Vol = 0.6, Pitch = 0.8, Mulai = 0.35 } },
		JurusKena = { { Id = "9126229255", Vol = 0.4, Pitch = 1.1 }, { Id = { "9117969687", "9117969584" }, Vol = 0.45, Pitch = 0.95 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9119661508", Vol = 0.6, Pitch = 0.7 }, { Id = "9120697819", Vol = 0.5, Pitch = 0.8, Mulai = 0.4 } },
		UltimateLepas = { { Id = "9126229255", Vol = 0.62, Pitch = 0.9 }, { Id = "9120716440", Vol = 0.66, Pitch = 0.8, Mulai = 0.15 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.6, Pitch = 0.55 }, { Id = "9120697819", Vol = 0.3, Pitch = 0.7, Mulai = 0.4 } },
		UltimateKena = { { Id = "9126229255", Vol = 0.45, Pitch = 1.05, Acak = 0.06 }, { Id = { "9117969687", "9117969584" }, Vol = 0.5, Pitch = 0.95 } },
		UltimateAkhir = { { Id = "9120769331", Vol = 0.5, Pitch = 0.9, Mulai = 0.25 }, { Id = "9125404320", Vol = 0.8, Pitch = 0.8 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.57, Pitch = 1, Acak = 0.08 }, { Id = "9113524237", Vol = 0.28, Pitch = 1.1, Acak = 0.08 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.68, Pitch = 0.8, Acak = 0.05 }, { Id = { "9113525391", "9113525643" }, Vol = 0.69, Pitch = 0.8 }, { Id = "9125404320", Vol = 0.46, Pitch = 1 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120718279", Vol = 0.47, Pitch = 1.05, Mulai = 0.35, Acak = 0.06 }, { Id = "9113819689", Vol = 0.26, Pitch = 1 } },
		Langkah = { { Id = { "9114088234", "9114523358" }, Vol = 0.58, Pitch = 1.1, Acak = 0.12 } },
		Lelah = { { Id = "9119882039", Vol = 0.88, Pitch = 0.5 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9113523963", Vol = 0.38, Pitch = 0.8, Tunda = 0.55 } },
		Jatuh = { { Id = "9113469691", Vol = 0.47, Pitch = 0.95, Mulai = 0.45 } },
		Menang = { { Id = "9116405618", Vol = 0.7, Pitch = 0.9 } },
		Kalah = { { Id = "9114352428", Vol = 0.6, Pitch = 0.7, Mulai = 0.6 } },
		Diam = { { Id = { "9113819190", "9113818686" }, Vol = 0.09, Pitch = 0.7, Acak = 0.1 } },
		Auman = { { Id = "9125629454", Vol = 1.5, Pitch = 0.95, Acak = 0.05 }, { Id = "9120040597", Vol = 0.4, Pitch = 0.7 } }, -- singa sungguhan: menerkam
		AumanPanjang = { { Id = "9116300504", Vol = 1.7, Pitch = 0.9 }, { Id = "9116303194", Vol = 1, Pitch = 0.8, Tunda = 0.25 } }, -- singa mengaum panjang saat ultimate dimulai
	},
	Rasdi = {
		Masuk = { { Id = "9120697819", Vol = 0.5, Pitch = 0.8, Mulai = 0.4 }, { Id = "9114086455", Vol = 0.5, Pitch = 0.9, Tunda = 1.5 } },
		Ringan1 = { { Id = { "9120742716", "9120742903" }, Vol = 0.36, Pitch = 0.95, Acak = 0.07 }, { Id = "9113819190", Vol = 0.2, Pitch = 1 } },
		Ringan2 = { { Id = { "9120742729", "9120742710" }, Vol = 0.62, Pitch = 1, Acak = 0.07 }, { Id = "9113818686", Vol = 0.28, Pitch = 1 } },
		Ringan3 = { { Id = "9126229255", Vol = 0.31, Pitch = 0.9 }, { Id = "9113819689", Vol = 0.36, Pitch = 0.9 } },
		Berat = { { Id = "9120716440", Vol = 0.8, Pitch = 0.75, Mulai = 0.15 } },
		Jurus = { { Id = "9120718279", Vol = 0.6, Pitch = 0.95, Mulai = 0.35 }, { Id = "9113818686", Vol = 0.4, Pitch = 0.8 } },
		JurusKena = { { Id = "9120585252", Vol = 0.5, Pitch = 1.5, Akhir = 1.2, Acak = 0.05 } },
		JurusLuput = { { Id = "9126228631", Vol = 0.31, Pitch = 0.7, Acak = 0.05 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9119661508", Vol = 0.6, Pitch = 0.6 }, { Id = "9126267607", Vol = 0.6, Pitch = 0.6 } },
		UltimateLepas = { { Id = "9126229255", Vol = 0.62, Pitch = 0.9 }, { Id = "9120716440", Vol = 0.66, Pitch = 0.8, Mulai = 0.15 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.6, Pitch = 0.55 }, { Id = "9120697819", Vol = 0.3, Pitch = 0.7, Mulai = 0.4 } },
		UltimateKena = { { Id = "9126229255", Vol = 0.45, Pitch = 1.05, Acak = 0.06 }, { Id = { "9117969687", "9117969584" }, Vol = 0.5, Pitch = 0.95 } },
		UltimateAkhir = { { Id = "9125404320", Vol = 0.8, Pitch = 0.7 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.57, Pitch = 1, Acak = 0.08 }, { Id = "9113524237", Vol = 0.28, Pitch = 1.1, Acak = 0.08 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.68, Pitch = 0.8, Acak = 0.05 }, { Id = { "9113525391", "9113525643" }, Vol = 0.69, Pitch = 0.8 }, { Id = "9125404320", Vol = 0.46, Pitch = 1 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120718279", Vol = 0.47, Pitch = 1.05, Mulai = 0.35, Acak = 0.06 }, { Id = "9113819689", Vol = 0.26, Pitch = 1 } },
		Langkah = { { Id = { "9114088234", "9114523358" }, Vol = 0.58, Pitch = 1.1, Acak = 0.12 } },
		Lelah = { { Id = "9119882039", Vol = 0.88, Pitch = 0.5 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9113523963", Vol = 0.38, Pitch = 0.8, Tunda = 0.55 } },
		Jatuh = { { Id = "9113469691", Vol = 0.47, Pitch = 0.95, Mulai = 0.45 } },
		Menang = { { Id = "9116405618", Vol = 0.7, Pitch = 0.9 } },
		Kalah = { { Id = "9114352428", Vol = 0.6, Pitch = 0.7, Mulai = 0.6 } },
		Diam = { { Id = { "9113819190", "9113818686" }, Vol = 0.09, Pitch = 0.7, Acak = 0.1 } },
		Ember = { { Id = "9125514674", Vol = 0.35, Pitch = 1.5 } },
		Siram = { { Id = "9120585530", Vol = 0.9, Pitch = 1.25, Akhir = 2.2, Acak = 0.05 }, { Id = "9120716440", Vol = 0.5, Pitch = 0.9, Mulai = 0.15 } },
		Sirene = { { Id = "9113073796", Vol = 0.55, Pitch = 1.1, Akhir = 2.4 } },
		Pesawat = { { Id = "9120021539", Vol = 0.45, Pitch = 0.5, Akhir = 2.4 }, { Id = "9120716440", Vol = 0.8, Pitch = 0.4, Mulai = 0.1 } }, -- pesawat pengebom melintas
		Rudal = { { Id = "9120021539", Vol = 0.55, Pitch = 0.6, Akhir = 1.6 }, { Id = "9120716440", Vol = 0.9, Pitch = 0.45, Mulai = 0.1, Tunda = 0.5 }, { Id = "9119661508", Vol = 0.5, Pitch = 0.5 } },
		Nuklir = { { Id = "9114224354", Vol = 1.3, Pitch = 0.62, Akhir = 5 }, { Id = "9114221862", Vol = 1, Pitch = 0.6 }, { Id = "9125404320", Vol = 1, Pitch = 0.5 }, { Id = "9120021539", Vol = 0.8, Pitch = 0.55, Tunda = 0.25, Akhir = 4 } },
		Detak = { { Id = "9119717523", Vol = 0.8, Pitch = 0.8, Acak = 0.02 } },
		Koper = { { Id = "9114086455", Vol = 1, Pitch = 0.7 }, { Id = "9120769331", Vol = 0.6, Pitch = 0.8, Mulai = 0.25 }, { Id = "9125404320", Vol = 0.8, Pitch = 0.7 } },
	},
	MayorDauf = { -- skin Mas Rasdi: ranjau dan RPG. Yang tidak ditulis memakai suara Mas Rasdi
		Berat = { { Id = "9113819689", Vol = 0.36, Pitch = 0.9 } },
		Jurus = { { Id = "9113818686", Vol = 0.4, Pitch = 0.8 } },
		JurusKena = { { Id = "9125514674", Vol = 0.4, Pitch = 0.8 } },
		Tanam = { { Id = "9125514674", Vol = 0.7, Pitch = 1.1 }, { Id = "9113722524", Vol = 0.35, Pitch = 1.5, Tunda = 0.12 } },
		Kedip = { { Id = "9119717523", Vol = 0.4, Pitch = 2 } },
		Kokang = { { Id = "9113722524", Vol = 0.6, Pitch = 1.1 }, { Id = "9125514674", Vol = 0.35, Pitch = 1.4, Tunda = 0.15 } },
		Roket = { { Id = "9114221862", Vol = 0.6, Pitch = 1.5 }, { Id = "9120716440", Vol = 0.9, Pitch = 0.7, Mulai = 0.15 } },
		Ledak = { { Id = "9114224354", Vol = 0.85, Pitch = 1.15, Akhir = 2.4, Acak = 0.06 }, { Id = "9125404320", Vol = 0.7, Pitch = 0.8 } },
	},
	JawaraSlot = { -- skin Akang Rungkad: bunyi mesin slot. Yang tidak ditulis memakai suara Akang
		Tuas = { { Id = "9113722524", Vol = 0.6, Pitch = 0.95 }, { Id = "9125514674", Vol = 0.4, Pitch = 1.3 } },
		Gulungan = { { Id = "9119717523", Vol = 0.75, Pitch = 1.25, Acak = 0.04 }, { Id = "9126267607", Vol = 0.6, Pitch = 1.1 } },
		MesinMuncul = { { Id = "9125404320", Vol = 0.75, Pitch = 0.7 }, { Id = "9125881620", Vol = 0.4, Pitch = 0.9, Mulai = 0.8 } },
		KoinTumpah = { { Id = { "9113849011", "9125444505" }, Vol = 0.95, Pitch = 1.1, Acak = 0.1 }, { Id = "9113848728", Vol = 0.6, Pitch = 1.25, Tunda = 0.09 } },
		Jackpot = { { Id = "9126073001", Vol = 0.8, Pitch = 1.35 }, { Id = "9114630450", Vol = 0.6, Pitch = 1.5 }, { Id = "9125444505", Vol = 0.9, Pitch = 1.05, Tunda = 0.08 } },
		JackpotUlti = { { Id = "9126073001", Vol = 0.8, Pitch = 1.35 }, { Id = "9114630450", Vol = 0.6, Pitch = 1.5 }, { Id = "9125444505", Vol = 0.9, Pitch = 1.05, Tunda = 0.08 } }, -- RUNGKAD kena: jackpot
		Zonk = { { Id = "9126267420", Vol = 0.8, Pitch = 0.5 }, { Id = "9114352428", Vol = 0.6, Pitch = 0.75, Mulai = 0.6 } },
		Rungkad = { { Id = "9114086455", Vol = 0.95, Pitch = 0.75 }, { Id = "9120769331", Vol = 0.6, Pitch = 0.75, Mulai = 0.25 }, { Id = "9113849011", Vol = 1, Pitch = 1, Tunda = 0.12 } },
	},
	Zeus = {
		Masuk = { { Id = "9120016037", Vol = 0.55, Pitch = 1, Tunda = 0.9 }, { Id = "9126213993", Vol = 0.8, Pitch = 0.8 } },
		Ringan1 = { { Id = { "9120742716", "9120742903" }, Vol = 0.36, Pitch = 0.88, Acak = 0.07 }, { Id = "9114277757", Vol = 0.3, Pitch = 1.1, Acak = 0.1 } },
		Ringan2 = { { Id = { "9120742729", "9120742710" }, Vol = 0.62, Pitch = 0.9, Acak = 0.07 }, { Id = "9114277757", Vol = 0.3, Pitch = 1, Acak = 0.1 } },
		Ringan3 = { { Id = "9126229255", Vol = 0.34, Pitch = 0.8 }, { Id = "9114277338", Vol = 0.35, Pitch = 0.95 } },
		Berat = { { Id = "9120716440", Vol = 0.8, Pitch = 0.75, Mulai = 0.15 }, { Id = "9114277402", Vol = 0.4, Pitch = 1, Tunda = 0.35 } },
		Jurus = { { Id = "9114277402", Vol = 0.45, Pitch = 0.85 }, { Id = "9119661508", Vol = 0.4, Pitch = 0.6 } },
		JurusKena = { { Id = "9114277338", Vol = 0.4, Pitch = 1, Acak = 0.08 } },
		JurusLuput = { { Id = "9114277757", Vol = 0.35, Pitch = 0.8 } },
		Luput = { { Id = { "9120742903", "9120742729" }, Vol = 0.29, Pitch = 0.7, Acak = 0.08 } },
		Ultimate = { { Id = "9119661508", Vol = 0.65, Pitch = 0.55 }, { Id = "9114277402", Vol = 0.45, Pitch = 0.7 } },
		UltimateLepas = { { Id = "9126082854", Vol = 0.6, Pitch = 1 }, { Id = "9126229255", Vol = 0.4, Pitch = 0.8 } },
		UltimateLuput = { { Id = "9126228631", Vol = 0.6, Pitch = 0.55 }, { Id = "9120697819", Vol = 0.3, Pitch = 0.7, Mulai = 0.4 } },
		UltimateKena = { { Id = "9114277338", Vol = 0.45, Pitch = 0.9, Acak = 0.08 }, { Id = "9125404320", Vol = 0.5, Pitch = 0.9 } },
		UltimateAkhir = { { Id = "9120016256", Vol = 0.7, Pitch = 1 }, { Id = "9120769331", Vol = 0.45, Pitch = 0.8, Mulai = 0.25 } },
		Kena = { { Id = { "9117969687", "9117969584", "9117969878", "9117969892" }, Vol = 0.57, Pitch = 1, Acak = 0.08 }, { Id = "9113524237", Vol = 0.28, Pitch = 1.1, Acak = 0.08 } },
		KenaBerat = { { Id = { "9117970193", "9117969717" }, Vol = 0.68, Pitch = 0.8, Acak = 0.05 }, { Id = { "9113525391", "9113525643" }, Vol = 0.69, Pitch = 0.8 }, { Id = "9125404320", Vol = 0.46, Pitch = 1 } },
		Tangkis = { { Id = { "9119073323", "9119072899" }, Vol = 0.58, Pitch = 0.85, Acak = 0.08 }, { Id = "9113524166", Vol = 0.39, Pitch = 0.9, Acak = 0.06 } },
		Parry = { { Id = "9119746592", Vol = 0.49, Pitch = 1.05, Acak = 0.04 }, { Id = "9119072660", Vol = 0.27, Pitch = 1.3 }, { Id = "9126073001", Vol = 0.63, Pitch = 1.5 } },
		Diparry = { { Id = "9119074309", Vol = 0.35, Pitch = 0.7 }, { Id = "9113523963", Vol = 0.3, Pitch = 0.8 } },
		Elak = { { Id = "9120718279", Vol = 0.47, Pitch = 1.05, Mulai = 0.35, Acak = 0.06 }, { Id = "9113819689", Vol = 0.26, Pitch = 1 } },
		Langkah = { { Id = { "9114088234", "9114523358" }, Vol = 0.58, Pitch = 1.1, Acak = 0.12 } },
		Lelah = { { Id = "9119882039", Vol = 0.88, Pitch = 0.5 } },
		Eksekusi = { { Id = "9120704346", Vol = 0.65, Pitch = 1.3, Mulai = 0.6 }, { Id = "9125514674", Vol = 0.48, Pitch = 0.6 } },
		Dieksekusi = { { Id = "9113523963", Vol = 0.38, Pitch = 0.8, Tunda = 0.55 } },
		Jatuh = { { Id = "9113469691", Vol = 0.47, Pitch = 0.95, Mulai = 0.45 } },
		Menang = { { Id = "9114277402", Vol = 0.4, Pitch = 0.9 } },
		Kalah = { { Id = "9114352428", Vol = 0.6, Pitch = 0.7, Mulai = 0.6 } },
		Diam = { { Id = { "9113819190", "9113818686" }, Vol = 0.09, Pitch = 0.7, Acak = 0.1 } },
		Guntur = { { Id = "9120021539", Vol = 0.5, Pitch = 1, Akhir = 4, Acak = 0.06 } },
		Sambar = { { Id = "9126082854", Vol = 0.6, Pitch = 1.1, Akhir = 2.4, Acak = 0.1 }, { Id = "9114277757", Vol = 0.4, Pitch = 1, Acak = 0.1 } },
		Setrum = { { Id = { "9114277402", "9114277757", "9114277338" }, Vol = 0.4, Pitch = 1.1, Acak = 0.12 } },
	},
}

------------------------------------------------------------------ karakter baru: semua isinya di file sendiri (KarakterEmak, KarakterButo)
for _, nama in { "KarakterEmak", "KarakterButo" } do
	require(script.Parent:WaitForChild(nama)).pasang(Config)
end

------------------------------------------------------------------ di bawah ini mesin skin, tidak perlu diubah
-- Skin dibaca seluruh game sebagai karakter turunan: yang tidak ditulis di Config.Skin diambil dari karakter aslinya.
for id, S in Config.Skin do
	S.Dasar = S.Untuk
	if S.Judul or S.Gerak then -- Judul: nama skill sendiri, angkanya disalin dari karakter asli. Gerak: skill dengan angka sendiri
		S.Serangan = table.clone(Config.Karakter[S.Untuk].Serangan)
		for gerak, g in S.Gerak or {} do
			S.Serangan[gerak] = g
		end
		for gerak, j in S.Judul or {} do
			S.Serangan[gerak] = table.clone(S.Serangan[gerak])
			S.Serangan[gerak].Judul, S.Serangan[gerak].Info = j[1], j[2]
		end
	end
	Config.Karakter[id] = setmetatable(S, { __index = Config.Karakter[S.Untuk] })
end
function Config.dasar(id) -- skin -> karakter aslinya
	local K = Config.Karakter[id]
	return K and rawget(K, "Dasar") or id
end
function Config.turun(daftar) -- tabel yang kuncinya nama karakter: skin tanpa isian sendiri memakai milik karakter aslinya
	return setmetatable(daftar, { __index = function(_, id)
		local K = Config.Karakter[id]
		local dasar = K and rawget(K, "Dasar")
		return dasar and rawget(daftar, dasar) or nil
	end })
end
function Config.langka(id) -- -> { Nama, Warna, Urut }
	local S = Config.Skin[id]
	return Config.Langka[S and S.Langka or not S and (Config.Karakter[id].Harga or Config.Karakter[id].Khusus) and "Legenda" or "Biasa"] or Config.Langka.Biasa
end
function Config.caraDapat(id, kini) -- karakter yang tidak (atau belum) dijual -> tulisan tombolnya, keterangan. nil = bisa dibeli
	local K = Config.Karakter[id]
	if K.Khusus then
		return K.TombolKhusus, K.Nama .. " hanya didapat dari " .. K.Khusus .. "."
	elseif K.JualSejak and kini < K.JualSejak then
		return K.TombolKhusus, K.SebelumJual
	end
	return nil
end
function Config.koleksi(karakter) -- karakter asli + semua skin yang benar-benar ada untuknya
	local hasil = { karakter }
	for _, id in Config.UrutanSkin do
		if Config.Skin[id].Untuk == karakter then
			table.insert(hasil, id)
		end
	end
	return hasil
end
function Config.rupa(karakter, dipakai) -- dipakai = daftar skin yang sedang dipakai, dipisah koma
	for id in string.gmatch(dipakai or "", "[^,]+") do
		if Config.Skin[id] and Config.Skin[id].Untuk == karakter then
			return id
		end
	end
	return karakter
end
-- nama yang salah eja di Isian diberi tahu lewat Output (sekali, di server)
if game:GetService("RunService"):IsServer() then
	for nama in Config.Suara do
		if not Config.SuaraBawaan.Umum[nama] then
			warn(`[SetanDuel] ISIAN: Suara.{nama} tidak dikenal, cek ejaannya.`)
		end
	end
	for k, daftar in Config.SuaraKarakter do
		for nama in type(daftar) == "table" and daftar or {} do
			if not Config.SuaraBawaan[k] or not Config.SuaraBawaan[k][nama] then
				warn(`[SetanDuel] ISIAN: SuaraKarakter.{k}.{nama} tidak dikenal, cek ejaannya.`)
			end
		end
	end
end
for _, d in { Config.Masuk.Lama, Config.SuaraKarakter, Config.SuaraBawaan, require(script.Parent.RigSpec), require(script.Parent.Pose).Karakter, require(script.Parent.Pose).Pamer } do
	Config.turun(d)
end
do -- suara meludah Dukun sudah diisi: suara sembur bawaannya dimatikan supaya tidak bertumpuk
	local D = rawget(Config.SuaraKarakter, "Dukun")
	if type(D) == "table" and (D.Sembur or "") ~= "" and (D.Berat or "") == "" then
		D.Berat = "diam"
	end
end
setmetatable(Config.SuaraBawaan.JawaraSlot, { __index = Config.SuaraBawaan.Jawara })
setmetatable(Config.SuaraBawaan.MayorDauf, { __index = Config.SuaraBawaan.Rasdi })

return Config
