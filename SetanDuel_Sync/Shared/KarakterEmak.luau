--!nonstrict
--[[
	KARAKTER: EMAK-EMAK (Ibu Kost) dan skin EMAK RACING (ID-nya tetap EmakMatic, jangan diganti). Semua angkanya di file ini; gerakannya di PoseKost, efeknya di Client > Kost.
	Cara dapat: kode "2027" (Server > ConfigKode). Setelah kode itu habis masa berlakunya, dijual di Toko seharga Harga.
	Arti tiap angka serangan sama dengan karakter lain, penjelasannya ada di Config.
]]
local M = {}
local rgb = Color3.fromRGB

M.JUAL_SEJAK = 1801414800 -- 1 Februari 2027 pukul 00.00 WIB: mulai saat ini dijual di Toko (sama dengan akhir kode di Server > ConfigKode)

function M.pasang(Config)
	Config.Karakter.Emak = {
		Nama = "EMAK-EMAK",
		Julukan = "Ibu Kost Ngamuk",
		Cerita = "Telat bayar sehari, sandalnya melayang. Telat seminggu, kamu yang melayang.",
		Harga = 2000,
		JualSejak = M.JUAL_SEJAK,
		TombolKhusus = "KODE 2027",
		SebelumJual = "GRATIS pakai kode 2027 di SHOP, tab CODE",
		Warna = rgb(206, 84, 126),
		Aura = rgb(198, 70, 236),
		Redup = rgb(190, 182, 180), -- bunga putih dasternya supaya tidak silau
		TeksturHP = "rbxassetid://73383935370275", -- gambar badan versi ringan untuk HP
		Lebar = 0.3,
		Gaya = "Berjalan",
		Laju = { Maju = 12.7, Mundur = 10.1, Samping = 10.8, Blok = 5.3 },
		Nilai = { Tenaga = 4, Gesit = 3, Tahan = 4 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Tampar", Damage = 7, Postur = 11, Kena = { 0.25 }, Selesai = 0.61, Lanjut = 0.37, Jangkauan = 6.4, Sudut = 68, Dorong = 5, Stun = 0.37, Maju = 3.4 },
			Ringan2 = { Judul = "Tampar Balik", Damage = 7, Postur = 11, Kena = { 0.25 }, Selesai = 0.61, Lanjut = 0.37, Jangkauan = 6.4, Sudut = 68, Dorong = 5, Stun = 0.37, Maju = 3.4 },
			Ringan3 = { Judul = "Seruduk Pinggul", Damage = 11, Postur = 18, Kena = { 0.38 }, Selesai = 0.94, Lanjut = 0.68, Jangkauan = 6.5, Sudut = 62, Dorong = 17, Stun = 0.57, Maju = 3.8 },
			Berat = { Judul = "Guling Tendang", Info = "berguling maju, lalu menendang", Damage = 13, Postur = 26, Kena = { 0.57 }, Selesai = 1.2, Lanjut = 0.97, Jangkauan = 6.3, Sudut = 52, Dorong = 15, Stun = 0.7, Maju = 11.5 },
			Jurus = { Judul = "SANDAL MELAYANG", Info = "sandal jepit beraura gelap", Damage = 11, Postur = 23, Kena = { 0.57 }, Selesai = 1.2, Lanjut = 0.92, Jangkauan = 25, Sudut = 180, Dorong = 13, Stun = 0.66, Maju = 0, Jeda = 10, Proyektil = { Jenis = "Sandal", Laju = 46, Radius = 1.9, Umur = 0.54 } },
			Ultimate = { Judul = "IBU KOST NGAMUK", Info = "jadi raksasa, diinjak, disapu", Damage = 10, Postur = 20, Kena = { 1.14 }, Selesai = 2.0, Lanjut = 1.8, Jangkauan = 7.8, Sudut = 74, Dorong = 0, Stun = 0.7, Maju = 9, Jejak = { Bagian = { "RightHand" }, Busur = { { 8, 172, -8, 4.1, 1.3, 1.9 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 14, Dari = 0.0, Lama = 0.75 }, Lama = 6.1, Kena = { 2.3, 2.95, 3.65, 4.9 }, Damage = { 6, 6, 7, 10 }, Jarak = 5, Kamera = { -- mukanya, badannya membesar dari sudut pandang lawan, tatapan merah, injakan, lalu sapu raksasa
				{ t = 0, sudut = 152, jarak = 5.6, tinggi = 0.3, fov = 46, lihat = "Wajah", putar = -8, maju = 0.5 },
				{ t = 0.115, sudut = 142, jarak = 13, tinggi = -3.4, fov = 58, lihat = "Serang", putar = -8, maju = -3.4, keFov = 68 },
				{ t = 0.262, sudut = 172, jarak = 8.5, tinggi = -2.6, fov = 50, lihat = "Wajah", putar = 4, maju = 1.4, gulir = 5 },
				{ t = 0.338, sudut = 96, jarak = 20, tinggi = -1.5, fov = 62, lihat = "Tengah", putar = 8, maju = 1 },
				{ t = 0.452, sudut = 128, jarak = 11, tinggi = 1.2, fov = 62, lihat = "Korban", putar = -10 },
				{ t = 0.54, sudut = 66, jarak = 22, tinggi = -2, fov = 62, lihat = "Tengah", putar = 8 },
				{ t = 0.635, sudut = 150, jarak = 17, tinggi = -5, fov = 60, lihat = "Serang", putar = -12, gulir = -5 },
				{ t = 0.765, sudut = 82, jarak = 25, tinggi = -1, fov = 62, lihat = "Tengah", putar = -6 },
				{ t = 0.895, sudut = 150, jarak = 9.5, tinggi = -0.6, fov = 50, lihat = "Serang", putar = 6, maju = 0.8, halus = 0.2 },
			} },
		},
	}
	table.insert(Config.Urutan, "Emak")
	Config.Masuk.Lama.Emak = 3.5

	Config.Skin.EmakMatic = {
		Untuk = "Emak", Nama = "EMAK RACING", Harga = 1200, Langka = "Legenda",
		TeksturHP = "rbxassetid://87907506305249", -- gambar badan versi ringan untuk HP
		JualSejak = 0, -- skin ini dijual sejak awal
		Julukan = "Sein Kiri, Belok Kanan",
		Cerita = "Penguasa jalan kampung. Lampu seinnya cuma hiasan, dan kamu yang harus minggir.",
		Warna = rgb(40, 168, 172), Aura = rgb(255, 176, 46), Redup = rgb(196, 192, 188),
		Isi = { { "Helm balap dan kacamata", "Helm bergaris merah, kacamata hitam, daster toska." }, { "Jejak motor balap", "Gulingan dan langkahnya meninggalkan asap knalpot dan lampu sein." } },
	}
	if Config.UrutanSkin then
		table.insert(Config.UrutanSkin, "EmakMatic")
	end

	-- suara: rekaman yang sudah dipakai game ini, disusun ulang untuk Emak
	local S = table.clone(Config.SuaraBawaan.Jawara)
	S.Auman, S.AumanPanjang = nil, nil
	S.Masuk = { { Id = "9120716440", Vol = 0.5, Pitch = 1.2, Mulai = 0.15 } }
	S.Ringan1 = { { Id = { "9120742729", "9120742710" }, Vol = 0.62, Pitch = 1.12, Acak = 0.07 } }
	S.Ringan2 = { { Id = { "9120742903", "9120742716" }, Vol = 0.38, Pitch = 1.18, Acak = 0.07 } }
	S.Ringan3 = { { Id = "9126229255", Vol = 0.33, Pitch = 0.82 }, { Id = "9113819689", Vol = 0.4, Pitch = 0.8 } }
	S.Berat = { { Id = "9120718279", Vol = 0.6, Pitch = 0.9, Mulai = 0.35 }, { Id = "9113819689", Vol = 0.4, Pitch = 0.8 } }
	S.Jurus = { { Id = "9113818686", Vol = 0.4, Pitch = 1.1 }, { Id = "9119707271", Vol = 0.5, Pitch = 0.8 } }
	S.JurusKena = { { Id = "9114446277", Vol = 0.4, Pitch = 1.3, Mulai = 0.15 }, { Id = { "9117970193", "9117969717" }, Vol = 0.6, Pitch = 1.1 } }
	S.Ultimate = { { Id = "9119661508", Vol = 0.66, Pitch = 0.65 }, { Id = "9119707271", Vol = 0.5, Pitch = 0.6 } }
	S.UltimateKena = { { Id = "9114224354", Vol = 0.7, Pitch = 1.05, Akhir = 2 }, { Id = "9125404320", Vol = 0.7, Pitch = 0.75 } }
	S.UltimateAkhir = { { Id = "9120728883", Vol = 1, Pitch = 0.5 }, { Id = "9125869504", Vol = 0.9, Pitch = 0.8 }, { Id = "9120769331", Vol = 0.5, Pitch = 0.8, Mulai = 0.25 } }
	S.Menang = { { Id = { "9114625189", "9114625192" }, Vol = 1, Pitch = 1.05, Acak = 0.04 } }
	S.Copot = { { Id = { "9113819190", "9113818686" }, Vol = 0.34, Pitch = 1.3, Acak = 0.05 } } -- sandal dilepas dari kaki
	S.Sandal = { { Id = "9120728883", Vol = 0.42, Pitch = 1.15 }, { Id = "9126213993", Vol = 0.5, Pitch = 1 } } -- sandal melesat
	S.Plak = { { Id = { "9117969687", "9117969584" }, Vol = 0.55, Pitch = 1.35, Acak = 0.06 } } -- sandal mengenai sesuatu
	S.Sapu = { { Id = { "9113819190", "9113818686" }, Vol = 0.3, Pitch = 1.15, Acak = 0.1 } } -- menyapu halaman
	S.Tancap = { { Id = "9125380872", Vol = 0.8, Pitch = 1, Mulai = 0.55 }, { Id = "9125404320", Vol = 0.5, Pitch = 1 } }
	S.Besar = { { Id = "9120704346", Vol = 0.6, Pitch = 0.7, Mulai = 0.5 }, { Id = "9119661508", Vol = 0.9, Pitch = 0.5 }, { Id = "9125881620", Vol = 0.6, Pitch = 0.8, Mulai = 0.8 } } -- membesar
	S.Mata = { { Id = "9120794340", Vol = 0.6, Pitch = 0.6 }, { Id = "9126213993", Vol = 0.8, Pitch = 0.7 } }
	S.Injak = { { Id = "9114221862", Vol = 1, Pitch = 0.9 }, { Id = "9125404320", Vol = 0.9, Pitch = 0.6 } }
	S.Ayun = { { Id = "9120728883", Vol = 1, Pitch = 0.45 }, { Id = "9120716440", Vol = 0.7, Pitch = 0.6, Mulai = 0.15 } }
	Config.SuaraBawaan.Emak = S
end
return M
