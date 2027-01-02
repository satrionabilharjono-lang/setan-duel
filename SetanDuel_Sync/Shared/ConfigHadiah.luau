--!strict
--[[
	CONFIG HADIAH — login harian, misi harian, dan bonus Tantang Teman. Hari berganti jam 00.00 WIB.
	Semua angka boleh diubah. Jangan mengganti Id misi (tersimpan di data pemain).
]]
return {
	Login = { -- bolos satu hari = kembali ke hari 1. Setelah hari terakhir, putarannya mulai lagi
		-- Gambar (boleh dikosongkan): koin2, koin3, tumpuk1, tumpuk2, kantong1, kantong2, petikoin, petiisi, petiharta
		{ Koin = 50, Gambar = "koin2" }, { Koin = 50, Gambar = "koin3" }, { Koin = 75, Gambar = "tumpuk1" }, { Koin = 75, Gambar = "tumpuk2" }, { Koin = 100, Gambar = "kantong1" }, { Koin = 100, Gambar = "kantong2" }, { Koin = 300, Gambar = "petiharta" },
		{ Koin = 75, Gambar = "tumpuk1" }, { Koin = 75, Gambar = "tumpuk2" }, { Koin = 100, Gambar = "kantong1" }, { Koin = 100, Gambar = "kantong2" }, { Koin = 125, Gambar = "petikoin" }, { Koin = 150, Gambar = "petiisi" },
		{ Karakter = "Buto", Ganti = 1000 }, -- sudah punya: diganti koin
	} :: { any },
	-- tiap hari diambil satu dari masing-masing kelompok, sama untuk semua pemain. Latihan dan tutorial tidak dihitung
	Misi = {
		{ { Id = "Main2", Teks = "Selesaikan 2 duel", Hitung = "Duel", Butuh = 2, Koin = 30 }, { Id = "Main3", Teks = "Selesaikan 3 duel", Hitung = "Duel", Butuh = 3, Koin = 40 }, { Id = "Ganti2", Teks = "Bertarung memakai 2 karakter berbeda", Hitung = "Karakter", Butuh = 2, Koin = 40 } },
		{ { Id = "Kena30", Teks = "Daratkan 30 pukulan", Hitung = "Kena", Butuh = 30, Koin = 40 }, { Id = "Parry4", Teks = "Parry 4 serangan", Hitung = "Parry", Butuh = 4, Koin = 45 }, { Id = "Ulti2", Teks = "Kenai lawan dengan ultimate 2 kali", Hitung = "Ulti", Butuh = 2, Koin = 45 }, { Id = "Damage300", Teks = "Beri total 300 damage", Hitung = "Damage", Butuh = 300, Koin = 40 } },
		{ { Id = "Menang1", Teks = "Menang 1 duel", Hitung = "Menang", Butuh = 1, Koin = 45 }, { Id = "Ronde4", Teks = "Menangkan 4 ronde", Hitung = "Ronde", Butuh = 4, Koin = 45 }, { Id = "Menang2", Teks = "Menang 2 duel", Hitung = "Menang", Butuh = 2, Koin = 60 } },
	},
	Teman = { Bonus = 15, Sehari = 3 }, -- Tantang Teman: koin tambahan untuk keduanya, paling banyak sekian duel sehari
}
