--!nonstrict
--[[
	ISIAN — FILE INI PUNYAMU. Semua yang kamu isi sendiri ada di sini: ID gamepass, paket koin, suara, dan gambar.
	Update dari Claude tidak pernah menimpa file ini, jadi isianmu aman.

	Cara mengubah: ganti isi di antara tanda kutip, simpan, lalu di Studio File > Publikasikan.
	Pastikan tanda kutip dan koma di tiap baris tetap ada. Kalau ada yang salah ketik, game tetap jalan memakai bawaan
	dan menulis peringatan "[SetanDuel] ISIAN" di Output.

	Yang kosong ("") memakai suara atau gambar bawaan, jadi tidak wajib diisi semua.
	Mulai dari yang bertanda [1], lalu [2]. Cari cepat dengan Ctrl+F: [1]
]]
local Isian = {}

------------------------------------------------------------------ ROBUX
-- ID gamepass (Creator Dashboard > Monetization > Passes)
Isian.Gamepass = {
	DuaKali = "2133978154", -- 2x Koin
	Legenda = "2134570408", -- Paket Legenda
}
-- ID paket koin (Creator Dashboard > Monetization > Developer Products)
Isian.Produk = {
	Koin400 = "3754184758", -- 400 koin, 29 Robux
	Koin1200 = "3754185005", -- 1.200 koin, 79 Robux
	Koin3200 = "3754185167", -- 3.200 koin, 179 Robux
	Koin8000 = "3754185378", -- 8.000 koin, 399 Robux
}

------------------------------------------------------------------ SUARA
--[[ Cara mengisi:
	Klik = "1234567890",
	Klik = { "111", "222", "333" },                                   -- beberapa ID: dipilih acak tiap kali bunyi
	Klik = { Id = "1234567890", Vol = 0.8, Pitch = 1, Mulai = 0.2 },  -- keras, nada, dan mulai dari detik ke berapa
	Klik = "diam",                                                    -- matikan suara ini
	Suara yang kamu upload harus milik akun yang sama dengan game ini, atau diberi izin untuk game ini. ]]
Isian.Suara = {
	-- musik
	MusikMenu = "", -- [1] musik di menu (berulang)
	MusikDuel = "", -- [1] musik selama bertarung (berulang)
	MusikPenentu = "", -- [1] musik saat ronde penentu (skor 1 - 1)
	MusikMenang = "", -- [1] musik di layar hasil kalau kamu menang
	MusikKalah = "", -- musik di layar hasil kalau kamu kalah
	-- suasana
	SuasanaMalam = "", -- dengung malam di latar, menyala terus (berulang)
	SuasanaAngin = "", -- angin lewat, sesekali
	SuasanaSerangga = "", -- serangga malam, sesekali
	SuasanaHewan = "", -- burung hantu, sesekali
	SuasanaBisik = "", -- bisikan gaib, sesekali
	SuasanaGuntur = "", -- guntur jauh, sesekali
	ApiObor = "", -- api obor di sekeliling arena (berulang, terdengar kalau dekat)
	-- menu
	Pembuka = "", -- [1] dentuman saat judul SETAN DUEL muncul di layar pembuka
	Sorot = "", -- kursor lewat di atas tombol
	Klik = "", -- tombol ditekan
	Kembali = "", -- tombol Kembali / tutup
	PilihKarakter = "", -- ganti karakter atau lawan
	Geser = "", -- menggeser pengatur di Pengaturan
	BukaPengaturan = "", -- jendela Pengaturan dibuka
	TutupPengaturan = "", -- jendela Pengaturan ditutup
	CariLawan = "", -- mulai mencari pemain
	LawanDitemukan = "", -- [1] pemain lain ketemu, layar "Lawan ditemukan" muncul
	KoinNaik = "", -- hitungan koin bertambah di layar hasil (berulang cepat)
	KoinSelesai = "", -- hitungan koin selesai, tombol kembali muncul
	Beli = "", -- membeli atau memakai barang di toko
	Tantangan = "", -- ada pemain yang menantangmu
	Ditolak = "", -- tantangan ditolak / dibatalkan / tidak bisa
	LawanKetemu = "", -- duel akan dimulai, layar menutup
	-- jalannya duel
	Sapu = "", -- layar atau tulisan menyapu masuk
	PapanNama = "", -- papan nama petarung muncul di adegan masuk
	Versus = "", -- [1] hantaman layar VS
	Ronde = "", -- tulisan RONDE 1, RONDE 2
	RondePenentu = "", -- tulisan RONDE PENENTU
	Mulai = "", -- [1] aba-aba MULAI
	HitungMundur = "", -- 10 detik terakhir, tiap detik
	WaktuHabis = "", -- waktu ronde habis
	PukulanTerakhir = "", -- [1] pukulan yang menjatuhkan lawan (waktu melambat)
	RondeMenang = "", -- kamu memenangkan ronde
	RondeKalah = "", -- kamu kehilangan ronde
	RondeSeri = "", -- ronde seri
	Menang = "", -- tulisan MENANG di layar hasil
	Kalah = "", -- tulisan KALAH di layar hasil
	Statistik = "", -- tiap baris angka di layar hasil
	LawanKeluar = "", -- lawan meninggalkan duel
	Lewati = "", -- adegan masuk dilewati
	-- tanda untuk pemain
	NyawaTipis = "", -- detak jantung saat nyawamu di bawah 30% (berulang tiap detak)
	JurusSiap = "", -- jurusmu (E) siap lagi
	UltimateSiap = "", -- ultimatemu (R) penuh
	BelumSiap = "", -- menekan jurus/ultimate yang belum siap
	Kombo = "", -- rangkaian pukulan ke-5, 10, 15, ...
	KunciLawan = "", -- kamera mengunci lawan (T)
	LepasKunci = "", -- kamera lepas dari lawan (T)
	MouseBebas = "", -- Ctrl: kursor dibebaskan
	MouseTerkunci = "", -- Ctrl: kursor dikunci lagi
	-- ultimate & balasan
	SinemaMulai = "", -- [1] hentakan musik saat ultimate KENA dan adegan penutup dimulai
	SinemaSelesai = "", -- adegan penutup selesai, kembali bertarung
	Balasan = "", -- memukul lawan yang sedang ancang-ancang atau baru meleset (serangan balasan)
	-- pertarungan (dipakai semua karakter)
	Gemuruh = "", -- tanah bergemuruh sebelum adegan masuk
	ElakSempurna = "", -- mengelak tepat sebelum kena
	PosturPecah = "", -- postur petarung pecah, siap dieksekusi
	Bakar = "", -- api membakar tiap setengah detik
	Santet = "", -- lawan terkena santet jadi lambat
	Mendarat = "", -- badan menghantam tanah di adegan masuk
}

-- Suara tiap karakter
Isian.SuaraKarakter = {
	Pocong = {
		Masuk = "", -- kubur bergemuruh lalu meledak
		Ringan1 = "", -- Sundul (pukulan ringan ke-1)
		Ringan2 = "", -- Hantam Bahu (pukulan ringan ke-2)
		Ringan3 = "", -- Putar Kafan (pukulan ringan ke-3 (penutup rangkaian))
		Berat = "", -- Tendang Dua Kaki (klik kanan)
		Jurus = "", -- LONCAT KUBUR, melompat
		JurusKena = "", -- LONCAT KUBUR, menghentak tanah
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "", -- LIANG LAHAT, masuk ke tanah
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- adegan penutup, tiap hantaman
		UltimateAkhir = "", -- adegan penutup, hantaman terakhir
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- dia mengelak
		Langkah = "", -- mendarat dari lompatan
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- kain kafan bergesek, napas arwah
		Lompat = "", -- khas Pocong: kakinya lepas dari tanah saat melompat
		KuburMeledak = "", -- [2] khas Pocong: keluar dari kubur (adegan masuk)
		LeherPatah = "", -- khas Pocong: kepala menoleh patah-patah (adegan masuk)
		MunculTanah = "", -- khas Pocong: muncul lagi di belakang lawan saat ultimate
	},
	Kuntilanak = {
		Masuk = "", -- turun dari langit bersama cahaya
		Ringan1 = "", -- Cakar Kanan (pukulan ringan ke-1)
		Ringan2 = "", -- Cakar Kiri (pukulan ringan ke-2)
		Ringan3 = "", -- Silang Cakar (pukulan ringan ke-3 (penutup rangkaian))
		Berat = "", -- Tusukan Kuku (klik kanan)
		Jurus = "", -- JERITAN, menarik napas
		JurusKena = "", -- JERITAN, menjerit
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "", -- [2] TAWA TENGAH MALAM, menghilang sambil tertawa
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- adegan penutup, tiap hantaman
		UltimateAkhir = "", -- adegan penutup, hantaman terakhir
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- dia mengelak
		Langkah = "", -- kain menyapu saat melayang
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- cekikikan
		Jeritan = "", -- [2] khas Kuntilanak: menerkam ke arah kamera (adegan masuk)
		LeherPatah = "", -- khas Kuntilanak: kepala menoleh patah (adegan masuk)
		Melayang = "", -- khas Kuntilanak: kabut dan kain saat turun (adegan masuk)
		Tawa = "", -- khas Kuntilanak: tertawa di tengah ultimatenya
	},
	Genderuwo = {
		Masuk = "", -- jatuh dari langit
		Ringan1 = "", -- Hantam Kanan (pukulan ringan ke-1)
		Ringan2 = "", -- Hantam Kiri (pukulan ringan ke-2)
		Ringan3 = "", -- Angkat Tinju (pukulan ringan ke-3 (penutup rangkaian))
		Berat = "", -- Godam (klik kanan)
		Jurus = "", -- HENTAK BUMI, mengangkat kaki
		JurusKena = "", -- HENTAK BUMI, gempa
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "", -- AMUK RIMBA, mengaum
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- adegan penutup, tiap hantaman
		UltimateAkhir = "", -- adegan penutup, hantaman terakhir
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- dia mengelak
		Langkah = "", -- langkah berat
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- geraman
		Hantam = "", -- khas Genderuwo: badan menghantam tanah (adegan masuk)
		PukulDada = "", -- khas Genderuwo: memukul dada (adegan masuk)
		Auman = "", -- [2] khas Genderuwo: mengaum (adegan masuk)
	},
	TungTung = {
		Masuk = "", -- tiga ketukan di dalam gelap
		Ringan1 = "", -- Ayun Kanan (pukulan ringan ke-1)
		Ringan2 = "", -- Ayun Balik (pukulan ringan ke-2)
		Ringan3 = "", -- Putar Pentungan (pukulan ringan ke-3 (penutup rangkaian))
		Berat = "", -- Kentrung (klik kanan)
		Jurus = "", -- TUNG TUNG TUNG, mengangkat pentungan
		JurusKena = "", -- TUNG TUNG TUNG, tiap pukulan
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "", -- WAKTUNYA SAHUR, mulai
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- WAKTUNYA SAHUR, tiap pukulan
		UltimateAkhir = "", -- adegan penutup, hantaman terakhir
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- dia mengelak
		Langkah = "", -- langkah kaki kayu
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- badannya diketuk pelan
		Ketuk = "", -- [2] khas TungTung: bunyi "TUNG" kentongan dari badannya
		Sahur = "1388570899803", -- [1] khas Tung Tung: rekaman "tung tung sahur" di ultimatenya (alam sahur)
	},
	Ustadz = {
		Masuk = "", -- cahaya fajar terbuka
		Ringan1 = "", -- Telapak Kanan (pukulan ringan ke-1)
		Ringan2 = "", -- Telapak Kiri (pukulan ringan ke-2)
		Ringan3 = "", -- Sapuan Lengan (pukulan ringan ke-3 (penutup rangkaian))
		Berat = "", -- Dorong Telapak (klik kanan)
		Jurus = "", -- BACAAN, cahaya berkumpul
		JurusKena = "", -- BACAAN, cahaya melesat
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "", -- CAHAYA FAJAR, mulai
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- CAHAYA FAJAR, tiap ledakan cahaya
		UltimateAkhir = "", -- adegan penutup, hantaman terakhir
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- dia mengelak
		Langkah = "", -- langkah kaki
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- angin lembut di jubahnya
		Hembus = "", -- khas Pak Aji: telapaknya menghembus angin
		Cahaya = "", -- [2] khas Pak Aji: cahaya berkumpul di telapak
		Api = "", -- khas Pak Aji: lawan tersulut api
	},
	Dukun = {
		Masuk = "", -- lingkaran ritual menyala
		Ringan1 = "", -- Sabet Keris (pukulan ringan ke-1)
		Ringan2 = "", -- Balik Keris (pukulan ringan ke-2)
		Ringan3 = "", -- Tusuk Keris (pukulan ringan ke-3 (penutup rangkaian))
		Berat = "", -- Sembur air kembang (klik kanan)
		Jurus = "", -- SANTET, mengeluarkan boneka
		JurusKena = "", -- SANTET, jarum menusuk boneka
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "102629923062296", -- KERIS TERBANG, memanggil keris
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- KERIS TERBANG, tiap keris melesat
		UltimateAkhir = "", -- adegan penutup, hantaman terakhir
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- dia mengelak
		Langkah = "", -- langkah kaki
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- komat-kamit mantra
		Asap = "", -- khas Dukun: asap kemenyan mengepul (adegan masuk)
		KerisMuncul = "", -- khas Dukun: keris-keris muncul (adegan masuk)
		Tawa = "", -- [2] khas Dukun: tertawa jahat (adegan masuk)
		Sembur = "81846881293078", -- [1] khas Dukun: "hoek cuih", meludah tepat sebelum semburan air kembang (klik kanan)
	},
	Tuyul = {
		Masuk = "", -- jongkok menghitung koin
		Ringan1 = "", -- Cakar Usil (pukulan ringan ke-1)
		Ringan2 = "", -- Cakar Balik (pukulan ringan ke-2)
		Ringan3 = "", -- Tendang Putar (pukulan ringan ke-3 (penutup rangkaian))
		Berat = "", -- KOIN TIPUAN, melempar koin (klik kanan)
		Jurus = "", -- KEMBARAN, menyilangkan tangan
		JurusKena = "", -- KEMBARAN, pecah jadi dua
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "", -- PESTA KOIN GAIB, terkekeh dan mengincar
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- PESTA KOIN GAIB, tiap sambaran
		UltimateAkhir = "", -- PESTA KOIN GAIB, kantong koin pecah
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- LOLOS BAYANGAN, melesat
		Langkah = "", -- langkah kaki kecil
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- celoteh usil
		Koin = "", -- khas Tuyul: koin bergemerincing (lemparan kena, kantong, joget)
		KoinJatuh = "", -- khas Tuyul: koin meleset dan jatuh ke batu
		Tawa = "", -- [2] khas Tuyul: terkekeh licik
		KembaranBuyar = "", -- khas Tuyul: kembarannya buyar jadi asap
	},
	Jawara = {
		Masuk = "", -- adegan masuk Akang
		Ringan1 = "", -- Tepak Kanan (pukulan ringan ke-1)
		Ringan2 = "", -- Sikut Kiri (pukulan ringan ke-2)
		Ringan3 = "", -- Tendang Sabit (pukulan ringan ke-3)
		Berat = "", -- Tepak Maung (klik kanan)
		Jurus = "", -- TERKAMAN MAUNG, merunduk lalu melompat
		JurusKena = "", -- TERKAMAN MAUNG, tiap cakaran
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "", -- MAUNG BODAS, mulai
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- MAUNG BODAS, tiap cakaran
		UltimateAkhir = "", -- adegan penutup, hantaman terakhir
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- dia mengelak
		Langkah = "", -- langkah kaki
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- napas pelan saat bersiap
		Auman = "", -- [2] khas Akang: roh macan putih mengaum
	},
	JawaraSlot = { -- skin Akang Rungkad
		JackpotUlti = "135444841142297", -- [1] bunyi jackpot yang mengiringi ultimatenya
	},
	Zeus = {
		Masuk = "", -- adegan masuk Zeus
		Ringan1 = "", -- Hantam Petir (pukulan ringan ke-1)
		Ringan2 = "", -- Balik Tangan (pukulan ringan ke-2)
		Ringan3 = "", -- Palu Langit (pukulan ringan ke-3)
		Berat = "", -- Lembing Petir (klik kanan)
		Jurus = "", -- SAMBARAN LANGIT, tangan terangkat
		JurusKena = "", -- SAMBARAN LANGIT, tiap petir jatuh
		JurusLuput = "", -- E, meleset
		Luput = "", -- pukulan ringan atau berat yang meleset
		Ultimate = "", -- MURKA OLYMPUS, mulai
		UltimateLepas = "", -- R, ayunan merah dilepas
		UltimateLuput = "", -- R, meleset
		UltimateKena = "", -- MURKA OLYMPUS, tiap sambaran
		UltimateAkhir = "", -- adegan penutup, hantaman terakhir
		Kena = "", -- dia terkena pukulan ringan
		KenaBerat = "", -- dia terkena pukulan keras
		Tangkis = "", -- dia menahan pukulan
		Parry = "", -- dia berhasil parry
		Diparry = "", -- serangannya diparry, dia terpental
		Elak = "", -- dia mengelak
		Langkah = "", -- langkah kaki
		Lelah = "", -- posturnya pecah, dia oleng
		Eksekusi = "", -- dia melakukan eksekusi
		Dieksekusi = "", -- dia dieksekusi
		Jatuh = "", -- badannya roboh
		Menang = "", -- gaya menang
		Kalah = "", -- dia kalah (suara terakhir)
		Diam = "", -- angin lembut di jubahnya
		Guntur = "", -- [2] khas Zeus: guntur menggelegar sebelum petir turun
		Sambar = "", -- khas Zeus: petir menyambar tanah
		Setrum = "", -- khas Zeus: percikan listrik di tangan
	},
}

------------------------------------------------------------------ GAMBAR
--[[ Cara mengisi:
	PanelToko = "1234567890",
	PanelToko = { Id = "1234567890", Tembus = 0.2, Warna = Color3.fromRGB(255, 220, 220) }, -- Tembus 0 = jelas, 1 = tidak terlihat
	PanelToko = "polos",                                                                    -- tanpa gambar
	Ukuran saran: panel 1024x640, aura dan lingkaran 512x512 (PNG transparan), foto arena 1024x576. ]]
Isian.Gambar = {
	-- Latar panel (background)
	PanelToko = "", -- latar jendela Toko
	PanelProfil = "", -- latar jendela Profil
	PanelPengaturan = "", -- latar jendela Pengaturan
	PanelHasil = "", -- latar layar hasil setelah duel
	PanelTantangan = "", -- latar surat tantangan dari pemain lain
	-- Gambar aura di Profil (satu gambar untuk tiap aura)
	Aura_a_kabut = "", -- aura "Kabut Kubur"
	Aura_a_kunang = "", -- aura "Kunang-Kunang"
	Aura_a_bara = "", -- aura "Bara Neraka"
	Aura_a_gaib = "", -- aura "Api Gaib"
	-- Lingkaran cahaya yang muncul dari bawah saat pijakan di lobi diinjak (gambar putih, warnanya diatur game)
	Pijakan = "",
	-- Foto arena: di dalam gerbang lobi, dan saat memilih tempat duel lawan bot
	Peta_Desa = "", -- Desa Terlarang
	Peta_Pasar = "", -- Pasar Malam Angker
	Peta_Candi = "", -- Candi Terkutuk
	Peta_Hutan = "", -- Hutan Larangan
	Peta_Sakit = "", -- Rumah Sakit Tua
	-- Ikon di Toko
	Ikon_Koin400 = "", -- paket "Segenggam Koin"
	Ikon_Koin1200 = "", -- paket "Kantong Koin"
	Ikon_Koin3200 = "", -- paket "Peti Koin"
	Ikon_Koin8000 = "", -- paket "Harta Karun"
	Ikon_DuaKali = "", -- gamepass "2x Koin"
	Ikon_Legenda = "", -- gamepass "Paket Legenda"
	-- Gambar efek jurus (gambar putih, warnanya diatur game)
	Maung = "", -- wajah macan putih di jurus Akang
	Cakar = "", -- bekas cakaran (Akang dan Kunti Merah)
}

return Isian
