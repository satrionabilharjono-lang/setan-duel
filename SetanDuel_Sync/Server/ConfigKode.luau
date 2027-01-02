--!strict
--[[
	CONFIG KODE — redeem code. Ada di server supaya kode rahasia tidak bisa dibaca pemain.
	Menambah kode: salin satu baris. Tulis kodenya dengan huruf besar tanpa spasi (pemain boleh mengetik huruf kecil).
	Koin dan Karakter boleh diisi salah satu atau keduanya. Sampai = { tahun, bulan, tanggal }: hari terakhir kode berlaku (23.59 WIB).
]]
return {
	["2027"] = { Karakter = "Emak", Ganti = 500, Sampai = { 2027, 1, 31 } }, -- Ganti = koin kalau karakternya sudah dimiliki
	["NEWYEAR"] = { Koin = 500, Sampai = { 2027, 1, 31 } },
} :: { [string]: any }
