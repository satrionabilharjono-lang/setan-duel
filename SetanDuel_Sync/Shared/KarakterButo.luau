--!nonstrict
--[[
	KARAKTER: BUTO IJO. Semua angkanya di file ini; gerakannya di PoseKost, efeknya di Client > Kost.
	Cara dapat: hanya dari login harian hari ke-14 (Shared > ConfigHadiah). Tidak pernah dijual.
]]
local M = {}
local rgb = Color3.fromRGB

function M.pasang(Config)
	Config.Karakter.Buto = {
		Nama = "BUTO IJO",
		Julukan = "Penagih Janji Timun Mas",
		Cerita = "Janjinya dua minggu. Dia menunggu, kamu yang datang sendiri.",
		Khusus = "login hari ke-14", -- tidak dijual; tulisan ini muncul di Toko
		TombolKhusus = "LOGIN 14 HARI",
		Warna = rgb(92, 140, 62),
		Lebar = 0.55,
		Aura = rgb(146, 226, 74),
		TeksturHP = "rbxassetid://108444443335896", -- gambar badan versi ringan untuk HP
		Gaya = "Berjalan",
		Laju = { Maju = 11.6, Mundur = 8.6, Samping = 9.2, Blok = 4.6 },
		Nilai = { Tenaga = 5, Gesit = 2, Tahan = 5 },
		Animasi = {},
		Serangan = {
			Ringan1 = { Judul = "Tapak Kanan", Damage = 7, Postur = 13, Kena = { 0.29 }, Selesai = 0.70, Lanjut = 0.44, Jangkauan = 6.8, Sudut = 62, Dorong = 8, Stun = 0.42, Maju = 3 },
			Ringan2 = { Judul = "Tapak Kiri", Damage = 7, Postur = 13, Kena = { 0.28 }, Selesai = 0.70, Lanjut = 0.44, Jangkauan = 6.8, Sudut = 62, Dorong = 8, Stun = 0.42, Maju = 3 },
			Ringan3 = { Judul = "Sundul", Damage = 11, Postur = 20, Kena = { 0.43 }, Selesai = 1.0, Lanjut = 0.75, Jangkauan = 6.7, Sudut = 55, Dorong = 16, Stun = 0.62, Maju = 3.6 },
			Berat = { Judul = "Seruduk Bahu", Info = "menabrak dari jauh", Damage = 15, Postur = 29, Kena = { 0.68 }, Selesai = 1.36, Lanjut = 1.12, Jangkauan = 6.8, Sudut = 50, Dorong = 24, Stun = 0.78, Maju = 11, Kebal = true },
			Jurus = { Judul = "BELAH TANAH", Info = "gelombang lurus, hindari ke samping", Damage = 12.5, Postur = 29, Kena = { 0.74 }, Selesai = 1.46, Lanjut = 1.2, Jangkauan = 20, Sudut = 180, Dorong = 20, Stun = 0.8, Maju = 0, Jeda = 10.5, BisaParry = false, Kebal = true, Proyektil = { Jenis = "Gelombang", Laju = 32, Radius = 2.1, Umur = 0.6 } },
			Ultimate = { Judul = "REMUK TULANG", Info = "ditangkap, diangkat, dibanting", Damage = 11, Postur = 24, Kena = { 1.10 }, Selesai = 2.0, Lanjut = 1.8, Jangkauan = 7.6, Sudut = 70, Dorong = 0, Stun = 0.7, Maju = 9, Jejak = { Bagian = { "RightHand", "LeftHand" }, Busur = { { 20, 120, -10, 4.2, 1.3, 2.2 } } }, BisaParry = false, BisaBlok = false, Kebal = true },
			Sinema = { Pental = { Jauh = 0 }, Lama = 5.3, Kena = { 1.35, 2.65, 3.95 }, Damage = { 7, 9, 13 }, Jarak = 4.8, Kamera = { -- dicekik di udara, disundul, dijunjung, dipatahkan di lutut, lalu dibanting dari ketinggian
				{ t = 0, sudut = 118, jarak = 9.5, tinggi = -1.6, fov = 56, lihat = "Tengah", putar = 14, maju = 0.8 },
				{ t = 0.1, sudut = 62, jarak = 7.4, tinggi = -1.4, fov = 52, lihat = "Tengah", putar = 12, maju = 0.6, gulir = 5, halus = 0.15 },
				{ t = 0.215, sudut = 100, jarak = 7.6, tinggi = 0.2, fov = 50, lihat = "Tengah", putar = -6, maju = 0.6 },
				{ t = 0.315, sudut = 138, jarak = 11.5, tinggi = -3.4, fov = 66, lihat = "Serang", putar = -14 },
				{ t = 0.462, sudut = 74, jarak = 8.8, tinggi = -0.8, fov = 56, lihat = "Tengah", putar = 10, maju = 0.4 },
				{ t = 0.575, sudut = 112, jarak = 15, tinggi = -3.2, fov = 62, lihat = "Tengah", putar = -8, keFov = 68 },
				{ t = 0.738, sudut = 60, jarak = 14, tinggi = 1.6, fov = 60, lihat = "Korban", putar = 10, maju = 0.5 },
				{ t = 0.845, sudut = 146, jarak = 8.6, tinggi = -2.4, fov = 54, lihat = "Wajah", putar = 5, maju = 0.7, gulir = -4 },
			} },
		},
	}
	table.insert(Config.Urutan, "Buto")
	Config.Masuk.Lama.Buto = 3.5

	local S = table.clone(Config.SuaraBawaan.Genderuwo) -- rekaman yang sudah ada, dibuat lebih berat
	S.Masuk = { { Id = "9125881620", Vol = 0.7, Pitch = 0.6, Mulai = 0.8 } }
	S.Ringan1 = { { Id = { "9120729007", "9120728815" }, Vol = 0.54, Pitch = 0.62, Acak = 0.06 } }
	S.Ringan2 = { { Id = { "9120729412", "9120728883" }, Vol = 0.51, Pitch = 0.64, Acak = 0.06 } }
	S.Ringan3 = { { Id = "9120729339", Vol = 0.51, Pitch = 0.55 }, { Id = "9116302309", Vol = 0.4, Pitch = 0.62 } }
	S.Berat = { { Id = "9116302309", Vol = 0.55, Pitch = 0.6 }, { Id = "9120716440", Vol = 0.6, Pitch = 0.6, Mulai = 0.15 } }
	S.Jurus = { { Id = "9116302309", Vol = 0.55, Pitch = 0.55 }, { Id = "9120728883", Vol = 0.5, Pitch = 0.5 } }
	S.Ultimate = { { Id = "9116302309", Vol = 0.9, Pitch = 0.5 }, { Id = "9119661508", Vol = 0.69, Pitch = 0.5 } }
	S.Menang = { { Id = "9116302309", Vol = 0.9, Pitch = 0.55 } }
	S.Auman = { { Id = "9116302309", Vol = 1, Pitch = 0.52 }, { Id = "9114628620", Vol = 0.72, Pitch = 0.65 } }
	S.Gempa = { { Id = "9114224354", Vol = 0.8, Pitch = 0.85, Akhir = 2.6 }, { Id = "9125404320", Vol = 0.8, Pitch = 0.6 } } -- tinju membelah tanah
	S.Retak = { { Id = "9114221862", Vol = 0.5, Pitch = 1.1, Acak = 0.12 } } -- tanah terbelah di sepanjang gelombang
	S.Remuk = { { Id = { "9113542363", "9113540587" }, Vol = 1.1, Pitch = 0.65, Acak = 0.05 }, { Id = "9125404320", Vol = 0.9, Pitch = 0.6 } } -- dipatahkan di lutut
	S.Tembus = { { Id = "9114086455", Vol = 0.9, Pitch = 0.75 }, { Id = "9114083746", Vol = 0.8, Pitch = 0.7, Mulai = 0.25 } } -- tangan menembus tanah
	Config.SuaraBawaan.Buto = S
end
return M
