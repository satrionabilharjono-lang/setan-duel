# DAFTAR SUARA (nama dan gunanya)

Semua diisi di `ReplicatedStorage > Shared > Config`. Yang kosong (`""`) memakai suara bawaan dari pustaka resmi Roblox.

## Suara umum (`Config.Suara`)


### Musik

| Nama | Bunyi saat |
|---|---|
| `MusikMenu` | musik di menu (berulang) |
| `MusikDuel` | musik selama bertarung (berulang) |
| `MusikPenentu` | musik saat ronde penentu (skor 1 - 1) |
| `MusikMenang` | musik di layar hasil kalau kamu menang |
| `MusikKalah` | musik di layar hasil kalau kamu kalah |

### Suasana

| Nama | Bunyi saat |
|---|---|
| `SuasanaMalam` | dengung malam di latar, menyala terus (berulang) |
| `SuasanaAngin` | angin lewat, sesekali |
| `SuasanaSerangga` | serangga malam, sesekali |
| `SuasanaHewan` | burung hantu, sesekali |
| `SuasanaBisik` | bisikan gaib, sesekali |
| `SuasanaGuntur` | guntur jauh, sesekali |
| `ApiObor` | api obor di sekeliling arena (berulang, terdengar kalau dekat) |

### Menu

| Nama | Bunyi saat |
|---|---|
| `Pembuka` | dentuman saat judul SETAN DUEL muncul di layar pembuka |
| `Sorot` | kursor lewat di atas tombol |
| `Klik` | tombol ditekan |
| `Kembali` | tombol Kembali / tutup |
| `PilihKarakter` | ganti karakter atau lawan |
| `Geser` | menggeser pengatur di Pengaturan |
| `BukaMenu` | ikon Shop, Wardrobe, atau Profile terbuka di tengah layar (PC) |
| `BukaPengaturan` | jendela Pengaturan dibuka |
| `LawanDitemukan` | lawan ketemu, layar "Lawan ditemukan" muncul |
| `KoinNaik` | hitungan koin bertambah di layar hasil (berulang cepat) |
| `KoinSelesai` | hitungan koin selesai, tombol kembali muncul |
| `Beli` | membeli barang di toko |
| `Pasang` | memakai karakter, skin, gelar, atau aura |
| `TutupPengaturan` | jendela Pengaturan ditutup |
| `CariLawan` | mulai mencari pemain |
| `Tantangan` | ada pemain yang menantangmu |
| `Ditolak` | tantangan ditolak / dibatalkan / tidak bisa |
| `LawanKetemu` | duel akan dimulai, layar menutup |

### Jalannya duel

| Nama | Bunyi saat |
|---|---|
| `Sapu` | layar atau tulisan menyapu masuk |
| `PapanNama` | papan nama petarung muncul di adegan masuk |
| `Versus` | hantaman layar VS |
| `Ronde` | tulisan RONDE 1, RONDE 2 |
| `RondePenentu` | tulisan RONDE PENENTU |
| `Mulai` | aba-aba MULAI |
| `HitungMundur` | 10 detik terakhir, tiap detik |
| `WaktuHabis` | waktu ronde habis |
| `PukulanTerakhir` | pukulan yang menjatuhkan lawan (waktu melambat) |
| `RondeMenang` | kamu memenangkan ronde |
| `RondeKalah` | kamu kehilangan ronde |
| `RondeSeri` | ronde seri |
| `Menang` | tulisan MENANG di layar hasil |
| `Kalah` | tulisan KALAH di layar hasil |
| `Statistik` | tiap baris angka di layar hasil |
| `LawanKeluar` | lawan meninggalkan duel |
| `Lewati` | adegan masuk dilewati |

### Tanda untuk pemain

| Nama | Bunyi saat |
|---|---|
| `NyawaTipis` | detak jantung saat nyawamu di bawah 30% (berulang tiap detak) |
| `JurusSiap` | jurusmu (E) siap lagi |
| `UltimateSiap` | ultimatemu (R) penuh |
| `BelumSiap` | menekan jurus/ultimate yang belum siap |
| `Kombo` | rangkaian pukulan ke-5, 10, 15, ... |
| `KunciLawan` | kamera mengunci lawan (T) |
| `LepasKunci` | kamera lepas dari lawan (T) |
| `MouseBebas` | Ctrl: kursor dibebaskan |
| `MouseTerkunci` | Ctrl: kursor dikunci lagi |

### Ultimate & balasan

| Nama | Bunyi saat |
|---|---|
| `SinemaMulai` | hentakan musik saat ultimate KENA dan adegan penutup dimulai |
| `SinemaSelesai` | adegan penutup selesai, kembali bertarung |
| `Balasan` | memukul lawan yang sedang ancang-ancang atau baru meleset (serangan balasan) |

### Pertarungan (dipakai semua karakter)

| Nama | Bunyi saat |
|---|---|
| `Gemuruh` | tanah bergemuruh sebelum adegan masuk |
| `ElakSempurna` | mengelak tepat sebelum kena |
| `PosturPecah` | postur petarung pecah, siap dieksekusi |
| `Bakar` | api membakar tiap setengah detik |
| `Santet` | lawan terkena santet jadi lambat |
| `Mendarat` | badan menghantam tanah di adegan masuk |

## Suara tiap karakter (`Config.SuaraKarakter`)

### Pocong

| Nama | Bunyi saat |
|---|---|
| `Masuk` | kubur bergemuruh lalu meledak |
| `Ringan1` | Sundul (pukulan ringan ke-1) |
| `Ringan2` | Hantam Bahu (pukulan ringan ke-2) |
| `Ringan3` | Putar Kafan (pukulan ringan ke-3 (penutup rangkaian)) |
| `Berat` | Tendang Dua Kaki (klik kanan) |
| `Jurus` | LONCAT KUBUR, melompat |
| `JurusKena` | LONCAT KUBUR, menghentak tanah |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | LIANG LAHAT, masuk ke tanah |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | adegan penutup, tiap hantaman |
| `UltimateAkhir` | adegan penutup, hantaman terakhir |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | dia mengelak |
| `Langkah` | mendarat dari lompatan |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | kain kafan bergesek, napas arwah |
| `Lompat` | khas Pocong: kakinya lepas dari tanah saat melompat |
| `KuburMeledak` | khas Pocong: keluar dari kubur (adegan masuk) |
| `LeherPatah` | khas Pocong: kepala menoleh patah-patah (adegan masuk) |
| `MunculTanah` | khas Pocong: muncul lagi di belakang lawan saat ultimate |

### Kuntilanak

| Nama | Bunyi saat |
|---|---|
| `Masuk` | turun dari langit bersama cahaya |
| `Ringan1` | Cakar Kanan (pukulan ringan ke-1) |
| `Ringan2` | Cakar Kiri (pukulan ringan ke-2) |
| `Ringan3` | Silang Cakar (pukulan ringan ke-3 (penutup rangkaian)) |
| `Berat` | Tusukan Kuku (klik kanan) |
| `Jurus` | JERITAN, menarik napas |
| `JurusKena` | JERITAN, menjerit |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | TAWA TENGAH MALAM, menghilang sambil tertawa |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | adegan penutup, tiap hantaman |
| `UltimateAkhir` | adegan penutup, hantaman terakhir |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | dia mengelak |
| `Langkah` | kain menyapu saat melayang |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | cekikikan |
| `Jeritan` | khas Kuntilanak: menerkam ke arah kamera (adegan masuk) |
| `LeherPatah` | khas Kuntilanak: kepala menoleh patah (adegan masuk) |
| `Melayang` | khas Kuntilanak: kabut dan kain saat turun (adegan masuk) |

### Genderuwo

| Nama | Bunyi saat |
|---|---|
| `Masuk` | jatuh dari langit |
| `Ringan1` | Hantam Kanan (pukulan ringan ke-1) |
| `Ringan2` | Hantam Kiri (pukulan ringan ke-2) |
| `Ringan3` | Angkat Tinju (pukulan ringan ke-3 (penutup rangkaian)) |
| `Berat` | Godam (klik kanan) |
| `Jurus` | HENTAK BUMI, mengangkat kaki |
| `JurusKena` | HENTAK BUMI, gempa |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | AMUK RIMBA, mengaum |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | adegan penutup, tiap hantaman |
| `UltimateAkhir` | adegan penutup, hantaman terakhir |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | dia mengelak |
| `Langkah` | langkah berat |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | geraman |
| `Hantam` | khas Genderuwo: badan menghantam tanah (adegan masuk) |
| `PukulDada` | khas Genderuwo: memukul dada (adegan masuk) |
| `Auman` | khas Genderuwo: mengaum (adegan masuk) |

### TungTung

| Nama | Bunyi saat |
|---|---|
| `Masuk` | tiga ketukan di dalam gelap |
| `Ringan1` | Ayun Kanan (pukulan ringan ke-1) |
| `Ringan2` | Ayun Balik (pukulan ringan ke-2) |
| `Ringan3` | Putar Pentungan (pukulan ringan ke-3 (penutup rangkaian)) |
| `Berat` | Kentrung (klik kanan) |
| `Jurus` | TUNG TUNG TUNG, mengangkat pentungan |
| `JurusKena` | TUNG TUNG TUNG, tiap pukulan |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | WAKTUNYA SAHUR, mulai |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | WAKTUNYA SAHUR, tiap pukulan |
| `UltimateAkhir` | adegan penutup, hantaman terakhir |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | dia mengelak |
| `Langkah` | langkah kaki kayu |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | badannya diketuk pelan |
| `Ketuk` | khas TungTung: bunyi "TUNG" kentongan dari badannya |
| `Sahur` | khas TungTung: rekaman "tung tung sahur" di ultimatenya. Kosong = tiap ketukan memakai `Ketuk` |

### Ustadz (Pak Aji)

| Nama | Bunyi saat |
|---|---|
| `Masuk` | cahaya fajar terbuka |
| `Ringan1` | Telapak Kanan (pukulan ringan ke-1) |
| `Ringan2` | Telapak Kiri (pukulan ringan ke-2) |
| `Ringan3` | Sapuan Lengan (pukulan ringan ke-3 (penutup rangkaian)) |
| `Berat` | Dorong Telapak (klik kanan) |
| `Jurus` | BACAAN, cahaya berkumpul |
| `JurusKena` | BACAAN, cahaya melesat |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | CAHAYA FAJAR, mulai |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | CAHAYA FAJAR, tiap ledakan cahaya |
| `UltimateAkhir` | adegan penutup, hantaman terakhir |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | dia mengelak |
| `Langkah` | langkah kaki |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | angin lembut di jubahnya |
| `Hembus` | khas Pak Aji: telapaknya menghembus angin |
| `Cahaya` | khas Pak Aji: cahaya berkumpul di telapak |
| `Api` | khas Pak Aji: lawan tersulut api |

### Dukun

| Nama | Bunyi saat |
|---|---|
| `Masuk` | lingkaran ritual menyala |
| `Ringan1` | Sabet Keris (pukulan ringan ke-1) |
| `Ringan2` | Balik Keris (pukulan ringan ke-2) |
| `Ringan3` | Tusuk Keris (pukulan ringan ke-3 (penutup rangkaian)) |
| `Berat` | Sembur air kembang (klik kanan) |
| `Jurus` | SANTET, mengeluarkan boneka |
| `JurusKena` | SANTET, jarum menusuk boneka |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | KERIS TERBANG, memanggil keris |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | KERIS TERBANG, tiap keris melesat |
| `UltimateAkhir` | adegan penutup, hantaman terakhir |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | dia mengelak |
| `Langkah` | langkah kaki |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | komat-kamit mantra |
| `Asap` | khas Dukun: asap kemenyan mengepul (adegan masuk) |
| `KerisMuncul` | khas Dukun: keris-keris muncul (adegan masuk) |
| `Tawa` | khas Dukun: tertawa jahat (adegan masuk) |
| `Sembur` | khas Dukun: "hoek cuih" tepat sebelum semburan klik kanan. Kalau diisi, suara sembur bawaan mati sendiri |

### Tuyul

| Nama | Bunyi saat |
|---|---|
| `Masuk` | jongkok menghitung koin |
| `Ringan1` | Cakar Usil (pukulan ringan ke-1) |
| `Ringan2` | Cakar Balik (pukulan ringan ke-2) |
| `Ringan3` | Tendang Putar (pukulan ringan ke-3 (penutup rangkaian)) |
| `Berat` | KOIN TIPUAN, melempar koin (klik kanan) |
| `Jurus` | KEMBARAN, menyilangkan tangan |
| `JurusKena` | KEMBARAN, pecah jadi dua |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | PESTA KOIN GAIB, terkekeh dan mengincar |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | PESTA KOIN GAIB, tiap sambaran |
| `UltimateAkhir` | PESTA KOIN GAIB, kantong koin pecah |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | LOLOS BAYANGAN, melesat |
| `Langkah` | langkah kaki kecil |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | celoteh usil |
| `Koin` | khas Tuyul: koin bergemerincing (lemparan kena, kantong, joget) |
| `KoinJatuh` | khas Tuyul: koin meleset dan jatuh ke batu |
| `Tawa` | khas Tuyul: terkekeh licik |
| `KembaranBuyar` | khas Tuyul: kembarannya buyar jadi asap |

### Jawara (Akang Akang)

| Nama | Bunyi saat |
|---|---|
| `Masuk` | adegan masuk Akang |
| `Ringan1` | Tepak Kanan (pukulan ringan ke-1) |
| `Ringan2` | Sikut Kiri (pukulan ringan ke-2) |
| `Ringan3` | Tendang Sabit (pukulan ringan ke-3) |
| `Berat` | Tepak Maung (klik kanan) |
| `Jurus` | TERKAMAN MAUNG, merunduk lalu melompat |
| `JurusKena` | TERKAMAN MAUNG, tiap cakaran |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | MAUNG BODAS, mulai |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | MAUNG BODAS, tiap cakaran |
| `UltimateAkhir` | adegan penutup, hantaman terakhir |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | dia mengelak |
| `Langkah` | langkah kaki |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | napas pelan saat bersiap |
| `Auman` | khas Akang: singa menerkam (jurus dan ultimate) |
| `AumanPanjang` | khas Akang: singa mengaum panjang (ultimate dimulai dan adegan penutup) |

### Zeus

| Nama | Bunyi saat |
|---|---|
| `Masuk` | adegan masuk Zeus |
| `Ringan1` | Hantam Petir (pukulan ringan ke-1) |
| `Ringan2` | Balik Tangan (pukulan ringan ke-2) |
| `Ringan3` | Palu Langit (pukulan ringan ke-3) |
| `Berat` | Lembing Petir (klik kanan) |
| `Jurus` | SAMBARAN LANGIT, tangan terangkat |
| `JurusKena` | SAMBARAN LANGIT, tiap petir jatuh |
| `JurusLuput` | E, meleset |
| `Luput` | pukulan ringan atau berat yang meleset |
| `Ultimate` | MURKA OLYMPUS, mulai |
| `UltimateLepas` | R, ayunan merah dilepas |
| `UltimateLuput` | R, meleset |
| `UltimateKena` | MURKA OLYMPUS, tiap sambaran |
| `UltimateAkhir` | adegan penutup, hantaman terakhir |
| `Kena` | dia terkena pukulan ringan |
| `KenaBerat` | dia terkena pukulan keras |
| `Tangkis` | dia menahan pukulan |
| `Parry` | dia berhasil parry |
| `Diparry` | serangannya diparry, dia terpental |
| `Elak` | dia mengelak |
| `Langkah` | langkah kaki |
| `Lelah` | posturnya pecah, dia oleng |
| `Eksekusi` | dia melakukan eksekusi |
| `Dieksekusi` | dia dieksekusi |
| `Jatuh` | badannya roboh |
| `Menang` | gaya menang |
| `Kalah` | dia kalah (suara terakhir) |
| `Diam` | angin lembut di jubahnya |
| `Guntur` | khas Zeus: guntur menggelegar sebelum petir turun |
| `Sambar` | khas Zeus: petir menyambar tanah |
| `Setrum` | khas Zeus: percikan listrik di tangan |

Skin **Kunti Merah** memakai suara Kuntilanak.

### Rasdi (Mas Rasdi)

Namanya sama dengan karakter lain, ditambah:

| Nama | Bunyi saat |
|---|---|
| `Detak` | detak jam di pembukaan |
| `Stempel` | menggebrak meja di pembukaan |
| `Koper` | hentakan berat di pembukaan |
| `Ember` | ember tinta diangkat |
| `Siram` | tinta disiramkan |
| `Sirene` | sirene sebelum rudal datang |
| `Rudal` | rudal melesat turun |
| `Nuklir` | rudal meledak |

### MayorDauf (skin Mayor Dauf)

Suara yang tidak diisi memakai suara Mas Rasdi. Khusus dia:

| Nama | Bunyi saat |
|---|---|
| `Tanam` | ranjau ditanam |
| `Kedip` | ranjau aktif |
| `Kokang` | RPG disiapkan |
| `Roket` | roket ditembakkan |
| `Ledak` | ranjau atau roket meledak |

### JawaraSlot (skin Akang Rungkad)
| Slot | Kapan bunyi |
|---|---|
| `JackpotUlti` | bunyi jackpot yang mengiringi seluruh adegan ultimatenya |
