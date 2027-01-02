--!strict
--[[
	CONFIG PENUNGGU — lawan pengganti di Quick Play kalau belum ada pemain yang mencari lawan.
	Yang boleh kamu ubah: semua angka dan tulisan di sini. Jangan mengganti nama di kiri (Karso, Lantai3, ...): itu tersimpan di Buku Penunggu pemain.
]]
return {
	Tunggu = { Sendiri = 3, Ramai = 10 }, -- detik menunggu pemain asli: sendirian di server, atau ada pemain lain
	Menunggu = 60, -- detik menunggu kalau pemain memilih "Tunggu dia" di layar hasil
	Label = "Penunggu Arena",
	Koin = {
		Menang = 55, Kalah = 14, -- lawan pemain asli: 100 dan 25
		MenangSehari = 10, -- kemenangan yang berkoin tiap hari (ganti jam 00.00 WIB)
		Latihan = true, -- menu LATIHAN memberi koin menurut tingkatnya (Config.Koin.MenangBot). false = latihan tanpa koin
	},
	-- kesulitan: 0 = Mudah, 0.5 = Sedang, 1 = Sulit. Naik turun sendiri mengikuti hasil tiap pemain
	Kuat = { Awal = 0.2, Menang = 0.09, MenangTelak = 0.14, Kalah = -0.13, Min = 0, Maks = 1 },
	Trial = { Karakter = "Zeus", Teks = "COBA ZEUS GRATIS · SATU DUEL" }, -- dipinjamkan satu kali ke pemain baru, mulai duel kedua, hanya lawan Penunggu
	--[[ DAFTAR. Karakter = badan yang dipakai (boleh skin). Gaya mengubah sedikit cara mainnya, semuanya opsional:
		Agresif, Parry, Blok, Elak = ditambahkan ke peluang dasarnya. Reaksi = pengali (di bawah 1 lebih sigap). Jarak = stud, minus = suka menempel ]]
	Daftar = {
		Karso = { Nama = "Mbah Karso", Karakter = "Dukun", Kisah = "Dukun pensiun. Katanya cuma lihat-lihat, tapi santetnya masih jalan.", Gaya = { Jarak = 2.5, Agresif = -0.08, Elak = 0.06 } },
		Lantai3 = { Nama = "Kunti Lantai 3", Karakter = "Kuntilanak", Kisah = "Penghuni kamar kosong. Ketawanya kedengaran sampai parkiran.", Gaya = { Elak = 0.12, Agresif = 0.05 } },
		Cicilan = { Nama = "Tuyul Cicilan", Karakter = "Tuyul", Kisah = "Kerja lembur demi motor. Jangan taruh dompet sembarangan.", Gaya = { Agresif = 0.18, Jarak = -1.5, Blok = -0.1 } },
		Mamat = { Nama = "Cong Mamat", Karakter = "Pocong", Kisah = "Lompatnya pelan, tapi sabarnya luar biasa.", Gaya = { Blok = 0.16, Agresif = -0.12, Reaksi = 0.95 } },
		Bewok = { Nama = "Om Bewok", Karakter = "Genderuwo", Kisah = "Jaga pohon beringin dari zaman kakekmu.", Gaya = { Agresif = 0.1, Parry = -0.08, Jarak = -1 } },
		Ronda = { Nama = "Kentongan Ronda", Karakter = "TungTung", Kisah = "Membangunkan orang sahur di jam yang salah.", Gaya = { Agresif = 0.12, Reaksi = 1.05 } },
		Kampung = { Nama = "Pak Aji Kampung", Karakter = "Ustadz", Kisah = "Tenang, sopan, dan tangkisannya susah ditembus.", Gaya = { Parry = 0.14, Agresif = -0.1 } },
		Parkir = { Nama = "Kang Parkir Gaib", Karakter = "Jawara", Kisah = "Muncul cuma waktu kamu mau pulang.", Gaya = { Agresif = 0.1, Elak = 0.05, Jarak = -0.5 } },
		Gardu = { Nama = "Dewa Gardu Listrik", Karakter = "Zeus", Kisah = "Yang bikin lampu sekampung mati tiap malam Jumat.", Gaya = { Jarak = 2, Parry = 0.05 } },
		Lembur = { Nama = "Mas Lembur", Karakter = "Rasdi", Kisah = "Pulang kantor jam tiga pagi, langsung cari lawan.", Gaya = { Agresif = 0.08, Blok = 0.06 } },
		Kost = { Nama = "Ibu Kost Lantai 1", Karakter = "Emak", Kisah = "Sudah tanggal lima. Kamu tahu maksudnya.", Gaya = { Agresif = 0.2, Jarak = -1, Elak = -0.05 } },
		Kesasar = { Nama = "Buto Kesasar", Karakter = "Buto", Kisah = "Mau ke Gunung Kidul, nyasar ke arena.", Gaya = { Agresif = 0.05, Blok = 0.08, Reaksi = 1.05 } },
	} :: { [string]: any },
	Urutan = { "Karso", "Lantai3", "Cicilan", "Mamat", "Bewok", "Ronda", "Kampung", "Parkir", "Gardu", "Lembur", "Kost", "Kesasar" },
	Buku = { { Jumlah = 4, Koin = 100 }, { Jumlah = 8, Koin = 200 }, { Jumlah = 12, Koin = 500 } }, -- hadiah Buku Penunggu: mengalahkan sekian Penunggu yang berbeda
}
