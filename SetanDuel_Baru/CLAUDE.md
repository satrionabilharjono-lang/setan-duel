# SETAN DUEL: catatan proyek untuk Claude

Game Roblox PvP 1 lawan 1, setan lokal lawan setan lokal, PC dan HP. Bicara dengan pemiliknya dalam bahasa Indonesia: santai, jelas, singkat.

**Letak:** `Documents\SetanDuel_Baru` (pindah dari Downloads, 28 Des 2026). Game sudah dipublish 28 Des 2026. **Skrip yang berlaku ada di `Documents\SetanDuel_Sync`** (tersambung lewat Script Sync), `Sumber` dan `.rbxlx` hanya cadangan.

## Aturan tetap
- **Satu file game:** `SetanDuel_Rilis.rbxlx`. Jangan membuat file rilis dengan nama lain.
- File uji dibuat di luar folder ini. Kalau terpaksa di laptop, buang begitu selesai.
- Jangan publish dan jangan mengganti versi live. Itu dilakukan pemiliknya sendiri.
- **`Shared/Isian.luau` milik pemilik: jangan pernah ditimpa.** Isinya ID gamepass, paket koin, suara, dan gambar. Kalau perlu menambah kunci baru, ambil dulu versinya dari `SetanDuel_Sync` dan tambahkan barisnya saja. `Config` membacanya dengan aman: salah ketik tidak menghentikan game.
- Yang sudah benar jangan diubah. Kerjakan hanya yang diminta.
- Jangan mengarang ID suara atau aset. Yang belum ada ditandai dan dikatakan.
- Model atau aset dari luar harus bersih dari skrip.
- Bedakan mana yang sudah diuji, belum, dan harus dites pemiliknya.

## Mulai bekerja
1. Baca file ini, lalu ambil skrip terbaru dari `Documents\SetanDuel_Sync`. Jangan mulai dari `Sumber`: pemilik bisa saja sudah mengisi ID gamepass atau mengubah Config.
2. Edit, uji dengan simulasi, lalu tulis kembali hanya berkas yang berubah ke `SetanDuel_Sync`. Studio menerimanya langsung kalau gamenya sedang terbuka. Kalau tertutup, saat dibuka Studio bertanya: pilih **Versi Disk**.
3. Uji dengan Play di Studio, lalu tulis perubahannya di "Riwayat versi". Publish ditekan pemiliknya.

**Nama berkas di `SetanDuel_Sync` tidak sama dengan `Sumber`:** `Utama.local.luau` (LocalScript) dan `Main.legacy.luau` (Script). Jangan memakai `.client.luau` atau `.server.luau`, karena Studio mengubah jenis skripnya dan `Utama` bisa berjalan dua kali.

Di menu klik kanan Studio, "Nonaktifkan Skrip" berada tepat di atas "Sinkronisasi Skrip". Kalau `Main` nonaktif, game tidak jalan sama sekali.

## Isi kode
| Folder | Letak di Studio | Isi |
|---|---|---|
| `Sumber/shared` | ReplicatedStorage > Shared | `Config` (semua angka, daftar map, koin, toko), `Duel` (wasit), `Aturan`, `Bot`, `Penggerak`, `Pose` dan `Gerak` (animasi), `Rakit` (rangka), `Rotasi` (isi etalase Shop dari jam, dipakai server dan client) |
| `Sumber/server` | ServerScriptService > Server | `Main` (menu, input, tantangan), `Lobi` (antrean, pijakan, papan juara, daftar duel), `Laga` (satu pertandingan), `Badan`, `Kemajuan` (koin, toko, gelar, admin, gamepass, pembelian Robux, papan juara), `Patung` (badan avatar 3 besar untuk podium), `Simpan` (pengaturan), `ProfileStore` (buatan loleris, jangan diubah) |
| `Sumber/client` | StarterPlayerScripts > Client | `Utama` (pusat), `Lobi`, `Profil` (gelar, aura, tab admin), `Toko` (SHOP), `Lemari` (WARDROBE), `MenuPlay` (PLAY dan Spectate), `Panel` (kerangka jendela, ukuran layar, tombol), `Galeri` (kartu skin), `Milik` (satu-satunya pembaca kepemilikan dan yang dipakai), `Potret` (gambar kartu dan ikon dari atlas), `Perisai` (tanda ketahanan tangkisan: HUD, tombol HP, dunia), `Podium` (dua papan juara, dipasang di atas part `PapanJuara` dan `PapanDuel` di map), `Pajang` (karakter 3D di toko), `Gambar` (Config.Gambar), `Peta` (map mana yang tampil), `Medan` (rumput dan bukit), `Layar`, `Kartu`, `MenuUtama`, `Hasil`, `Sinema` (adegan penutup ultimate), `Sorot` (hitungan kamera adegannya), `Panggung` (alam sahur, awan Pak Aji, naga Zeus, pesawat Rasdi), `Penutup` (efek ultimate tiap karakter), `Awan` (awan petir Zeus dan Hades), `Bilah` (bar darah besi bernaga), `Skill`, `Rudal` (tinta, ranjau, roket, rudal, ledakan Mas Rasdi dan Mayor Dauf), `Gerakan`, `Suara`, `Kamera`, dan lainnya |

### Map
- Di file, tiap map diletakkan berjauhan supaya gampang diedit: `Arena` (Candi), `ArenaDesa`, `ArenaPasar`, `ArenaHutan`, `ArenaSakit`, `ArenaPantai`, `ArenaKuburan`, `ArenaStasiun`, `ArenaKost`, `Lobi`. Lobi punya 8 gerbang. Kos-Kosan sengaja tanpa gerbang (`TanpaGerbang` di `Config.Peta`), dimainkan lewat Quick Play, bot, dan tantangan. `Lampu` di `Config.Peta` = pengali terang lampu arena.
- Lobi adalah model biasa di `Workspace > Lobi` (tidak dibuat kode), jadi pemilik menghiasnya langsung di Studio. Jangan menimpanya dengan `Lobi.rbxm` tanpa memeriksa hiasan pemilik lebih dulu. Harus tepat satu model bernama `Lobi`. Nama yang dibaca skrip dan tidak boleh diganti: `Pusat`, `AltarAtas`, `TitikMasuk`, `LantaiLobi`, `Stasiun` dan isinya (`Pijakan1`, `Pijakan2`, `Selaput`, `SelaputDalam`, `PapanNama`), `Latihan`, `PapanJuara`, `PapanDuel`, `PanggungLegenda` dan isinya. Folder `Semak`, `BatuBesar`, `Lilin`, `Hiasan` disembunyikan otomatis di grafik rendah.
- Saat game mulai, server menyatukan semuanya di titik 0. Tiap client hanya menampilkan satu map. Jangan memindah map lewat skrip lain.
- Semua arena punya lantai rata dan radius yang sama. Dekorasi hanya di pinggir. Jangan menaruh benda di dalam lingkaran duel.
- Menambah map: folder baru di Workspace dengan part `Pusat` dan `LantaiArena` seperti map lain, lalu daftarkan di `Config.Peta` dan `Config.UrutanPeta`.

- Server yang memutuskan kena atau tidak. Client hanya menampilkan lebih dulu.
- Semua karakter R15 dan ukuran hitbox sama.
- ID karakter `Ustadz` tampil sebagai PAK AJI, `Jawara` tampil sebagai AKANG AKANG. ID jangan diganti.
- AKANG AKANG adalah pendekar Sunda orisinal, sengaja tidak dibuat mirip tokoh sungguhan.
- **Skin = karakter turunan.** `Config.Skin.<id>` otomatis menjadi `Config.Karakter[<id>]` yang mewarisi karakter aslinya. Tabel per karakter di client memakai `Config.turun`, jadi yang tidak diisi mengikuti aslinya. Di `ServerStorage` folder `Skin`: SurfaceAppearance (ganti tekstur saja) atau Model (badan sendiri, dengan entri sendiri di `RigSpec`). Atau Folder: SurfaceAppearance ditambah aksesori (MeshPart dengan atribut `Sendi` dan `Letak`, ditempel oleh `Rakit.tempel`). Angka tarung selalu dari karakter asli. `Judul` mengganti nama skill di layar, `Isi` teks kartu di Toko. Efek khas skin ada di `client/SkillSkin`, mesin slot di `client/Slot`.
- **Menambah skin atau karakter:** selain model dan Config, isi `Langka`, lalu buat gambar kartunya. Tambahkan namanya di **belakang** daftar `ISI` di `client/Potret` dan gambarnya di petak kosong berikutnya (Kartu4 masih punya 4 petak kosong, setelah itu lembar baru `Kartu5` di `Config.GambarBawaan`). Bahan dan alatnya: `_Arsip/Bahan_Model/Alat_Gambar_Menu_29Des.zip`. Jangan mengubah urutan `ISI` yang sudah ada.
- **Wardrobe tidak boleh punya tombol bertanding.** Mulai duel hanya dari PLAY, gerbang, atau tantangan.
- **Membeli tidak otomatis memakai.** `Kemajuan.toko(p, id, mau)`: `beli`, `pakai`, `asli`. Skin dengan `Permanen = false` ditolak server kalau tidak sedang di etalase.
- Ukuran jendela pakai `Panel.piksel()`, bukan `Camera.ViewportSize`: di HP berponi angkanya hanya area aman.
- **Mesin slot (JawaraSlot) hanya hiasan.** Jangan pernah dihubungkan ke koin, taruhan, atau hasil acak: itu melanggar aturan judi Roblox.
- Animasi buatan pemilik (`Animasi` di Config) tidak boleh ditimpa gerakan dari skrip.
- Model, map, dan tekstur hanya ada di dalam file place.

## Setelah game dipublish
- Sumber utama pindah ke game di Roblox, bukan file `.rbxlx`. Pemilik membuka game dari Roblox lalu menekan Publish.
- Perubahan skrip lewat Script Sync di `Documents\SetanDuel_Sync` (lihat PANDUAN bagian 13). Model dan map dimasukkan ke game yang sama lewat Studio. Jangan mengirim file place baru.

## Aturan database
- Data menempel di game yang dipublish (Universe ID), bukan di file. Update selalu menimpa game yang sama.
- Nama dan kunci ini **jangan pernah diganti** setelah rilis. Kalau diganti, data pemain terlihat hilang:
  - `SetanDuelProfil1` (ProfileStore), kunci `"p" .. UserId`: koin, menang, barang, skin, karakter, nota pembelian, pengaturan.
  - `SetanDuelMenang1` (OrderedDataStore): papan Top Menang. `SetanDuelBelanja1`: papan Top Belanja. Angka belanjanya di profil: `Belanja` dan `PassDihitung`.
  - Kunci di `Config.Gamepass`, `Config.Produk`, `Config.Skin`, dan `Id` di `Config.Tingkat`.
- `SetanDuelKemajuan1` dan `SetanDuelPengaturan1` adalah penyimpanan lama. Dibaca sekali untuk memindahkan data, tidak ditulis lagi.
- Pembelian Robux dicatat di `Nota` dan baru dinyatakan selesai setelah profil benar-benar tersimpan, jadi tidak dobel dan tidak hilang.
- Di Studio memakai gudang terpisah: nama yang sama ditambah `_Studio` (`Config.Data.DiStudio = "Terpisah"`). Dulu sementara, dan pemilik mengira datanya rusak karena ProfileStore tetap menulis "data will be saved".
- `Profile:Save()` hanya mencoba sekali. `simpanSegera` memeriksa hasilnya dan mengulang kalau gagal.
- Menambah data baru: pakai nilai awal kalau belum ada, jangan menghapus atau mengganti arti data lama.
- Universe ID: (isi setelah publish pertama)

## Hasil audit 28 Des 2026
- Empat masalah database dan dua catatan keamanan dari audit 27 Des sudah diperbaiki: server memeriksa posisi yang tidak wajar, dan remote `Menu` dibatasi 12 permintaan per detik.
- Tidak ada `loadstring`, `getfenv`, `require` lewat ID, atau skrip di dalam model dan map. `HttpService` hanya dipakai untuk JSON papan juara, tidak ada koneksi keluar.
- Penyimpanan diuji di database Roblox sungguhan lewat Studio (28 Des 2026, 3 kali Play) dan di database tiruan yang sengaja dibuat gagal 20%.

### Update "Ibu Kost Ngamuk" (2 Jan 2027)
- **Quick Play dan Penunggu Arena:** `Lobi` mencari pemain asli dulu. Setelah 3 detik (sendirian di server) atau 10 detik (ada orang lain), lawannya bot "Penunggu Arena" (`server/Penunggu`, angka dan namanya di `Shared/ConfigPenunggu`). Koin 55/14, paling banyak 10 kemenangan berkoin sehari. Setelah duelnya, layar hasil menawarkan pemain asli yang sedang mencari atau masih melawan Penunggu-nya (`periksaTawaran` di `Main`). PLAY > LATIHAN (dulu "Lawan Bot") memberi koin sesuai tingkat (30/40/55 + ronde); matikan lewat `Koin.Latihan` di `ConfigPenunggu`. Latihan tidak dihitung untuk misi dan jumlah menang.
- **Hadiah dipecah jadi empat tempat:** login 14 hari di HADIAH (`client/Hadiah`), misi di tombol MISI (`client/Misi`), kode di SHOP tab CODE (`client/Toko`), Buku Penunggu di PROFILE tab PENUNGGU (`client/Profil`). Servernya tetap satu, `server/Hadiah`; jawabannya dibedakan `Utama` lewat `d.aksi`. Gambar koin: satu lembar `Config.Gambar.IkonKoin` (4 kolom), daftar potongannya di `client/Potret`. Angkanya di `Shared/ConfigHadiah`. Kode ada di `Server/ConfigKode` supaya tidak terbaca pemain. Kolom data baru di `Kemajuan`: `Penunggu`, `Login`, `Misi`, `Kode`, `Teman`, `DuelSelesai`, `Trial`.
- **Catatan analitik:** `server/Catatan` (AnalyticsService, mati di Studio).
- **Karakter baru** di modul sendiri: `Shared/KarakterEmak` (Emak-Emak dan skin EMAK RACING, ID datanya tetap `EmakMatic`), `Shared/KarakterButo`. Gerakannya di `Shared/PoseKost`, efek dan adegannya di `client/Kost`. Emak: gratis lewat kode 2027 sampai 31 Jan 2027, sesudahnya dijual 2.000 koin (`JUAL_SEJAK`). Buto: hadiah login hari ke-14.
- **Badan raksasa** (ultimate Emak): `Penutup.Besar` di PoseKost, dibaca `Wujud:_ukur` (`Model:ScaleTo`).
- **Rok lentur:** badan 15 potong kaku, jadi rok panjang pasti sobek di paha. Daster Emak dan Emak Racing memakai satu mesh bertulang `RokLentur` (6 tulang `Rok_<sendi>`) yang dilas ke LowerTorso. `Rakit.sendi` mencatat tulangnya di `out[j].rok`, lalu `Wujud`, `Pajang`, dan `Gerakan` menyalin `Transform` sendinya. Bahannya dari `orang/rok_kost.py`. Buto memakai celana pendek, jadi tidak perlu rok lentur.
- **TeksturHP** boleh ditulis langsung di Config karakter (Emak, Emak Racing, Buto); kalau kosong, dibaca dari `ServerStorage/TeksturHP`.
- **Tepi kain di sambungan sendi** dibuat polos di tekstur (`orang/tutup_uv.py`): kubah penutup sendi mengambil warna dari tepi itu, jadi motif yang menyentuhnya akan tampak belang saat lengan berputar.

## Jebakan yang pernah kena
- **Studio lewat kendali jarak jauh:** setelah menu File atau dialog impor dipakai, panel Explorer berhenti menerima klik. Pilih objeknya dulu, baru buka menu. Sesudah impor: simpan, keluar dari Studio, buka lagi. Model yang diimpor masuk ke objek yang sedang dipilih.
- **Kontrol bawaan Roblox ikut menggerakkan badan saat duel.** `Humanoid:Move` dari Penggerak kalah oleh `ControlModule.moveFunction`, jadi badan meluncur searah tombol di sepanjang dinding. `aturGerakBawaan(false)` di `Utama` mematikannya selama duel dan menyalakannya lagi di lobi.
- **Muka tertimpa belakang kepala:** `LocalTransparencyModifier` harus tepat 0. Sisa 0,01 saja membuat badan digambar sebagai benda tembus pandang.
- `UIStroke` tidak ikut memudar bersama `TextTransparency`, jadi harus dipudarkan sendiri.
- Saat map berganti di client, badan petarung bisa jatuh. `LantaiDasar` tak terlihat menahannya, jangan dihapus.
- Setelah mouse dikunci lalu dilepas, kursor yang digerakkan alat kendali jarak jauh tetap macet di Studio. Di place kosong juga begitu, jadi bukan bug game.
- Tekstur karakter baru dimuat saat pertama kali digambar, jadi badan sempat putih. `Utama` memanaskannya di bawah lantai lobi, jangan dihapus.
- Peringatan "No asset content representation found" muncul saat tekstur gagal dimuat (koneksi putus, atau aset baru masih diproses). Badannya bisa putih sesaat, terutama di versi HP dan potret kecil yang memakai `TextureID`. `Utama` memeriksa `GetAssetFetchStatus` dan memintanya ulang sampai 8 kali. Sudah terlihat bekerja di Studio.
- Salinan SurfaceAppearance di file .rbxlx tidak boleh punya `UniqueId` yang sama, Studio menolak membukanya.

- Di dalam TextButton/ImageLabel, anak ber-ZIndex negatif tetap digambar DI ATAS isi induknya. Tulisan tombol harus jadi TextLabel anak, kuasnya ZIndex lebih kecil.
- Layar berisi tombol penutup sebesar layar (`SetanTerbang`) wajib `Enabled = false` selama tidak dipakai, kalau tidak semua klik termakan.
- Mas Rasdi dan Mayor Dauf karakter orisinal. Jangan diberi nama, wajah, atau lambang orang dan instansi sungguhan.

- UI 2D hitam putih: warna hanya dari `Alat.C` (abu-abu) dan `A.netral`, tepi memudar lewat `Panel.kuas`, tanpa UIStroke tebal. Yang boleh berwarna: layar duel (`C.emas`, `C.merah`, aura karakter), gaya tombol `harga`, tulisan PLAY, dan `Panel.silang`. Sapuan cat lewat `Panel.cat` dan `Panel.tombolCat`. Jangan menambah bingkai.
- **Animasi:** semuanya dihitung `Gerak` dari data `Pose`, tanpa AnimationTrack. Tiap karakter punya `Diam` (gestur diam) dan `Jalan` (gaya jalan). Ultimate: `Penutup` (gerak penyerang) dan `Pose.Korban.<karakter>` (gerak lawan). p = 1, 2, ... tepat di hantaman `Sinema.Kena` di Config. `J`/`JR` memindahkan dan memutar seluruh badan dan wajib kembali ke 0 atau kelipatan 360 di akhir.
- Kamera ultimate: `Sinema.Kamera` di Config tiap karakter, artinya dijelaskan di `Config.Ultimate`. Skin boleh punya `KameraUlti` sendiri. Jumlah `Damage` di `Sinema` jangan diubah tanpa simulasi imbang.
- Ada batas waktu: sisa `Lama` sesudah hantaman terakhir minimal 1 detik, karena gaya menang mulai 1,2 detik setelah lawan tumbang.
- Skin boleh punya angka serangan sendiri (`Beda = true` dan `Gerak` di `Config.Skin`). Kekuatannya wajib setara karakter aslinya: jalankan simulasi imbang, sasaran 47-53%. Skin berbayar tidak boleh lebih kuat.

## Belum dibuat
- Cari lawan lintas server (sekarang hanya satu server), 2 lawan 2, map Pantai, Pemakaman, dan Benteng.

## Riwayat versi
| Tanggal | Isi | Status |
|---|---|---|
| 2 Jan 2027, 19.40 | Daster Emak dan Emak Racing jadi satu kain lentur, lis lengan yang bocor ke pinggang dihapus, Buto bercelana pendek. Kode pindah ke SHOP > CODE, misi punya tombol sendiri, Penunggu pindah ke PROFILE, Lawan Bot jadi LATIHAN (berkoin lagi), Emak Matic jadi EMAK RACING, gambar koin harian 9 macam, jendela tanpa tab di HP berponi tidak tertutup tombol Roblox | 25 karakter dan skin lolos simulasi ultimate PC dan HP, tes data dan antrean 2 pemain lolos. Dilihat di Studio (PC dan emulator iPhone 17 Pro): semua jendela baru, main sebagai Buto dan Emak Racing sampai duel selesai, ultimate keduanya. Output tanpa galat skrip. **Belum dites: HP asli, 2 pemain, publish.** Versi sebelumnya: `_Arsip/Pasang/Ibu_Kost_Ngamuk_2Jan.rbxl` |
| 2 Jan 2027, 18.00 | **Ibu Kost Ngamuk:** Quick Play dengan Penunggu Arena, jendela HADIAH (login, misi, kode, Buku Penunggu), pinjam Zeus, Emak-Emak, skin Emak Matic, Buto Ijo, arena Kos-Kosan. Tab CHARACTERS di Shop jadi tiga kartu sebaris dan bisa digeser, tab jendela di HP berponi tidak lagi tertutup tombol Roblox, daftar lawan bot merapat | 25 karakter dan skin lolos simulasi PC dan HP, tes data dan antrean 2 pemain lolos, imbang 48,6-53,8%. Dilihat di Studio: PC dan emulator iPhone 17 Pro (jendela baru, kode 2027, beli skin, Quick Play, duel sampai selesai, ultimate Emak dan Buto). **Belum: HP asli, 2 pemain sungguhan, memainkan Buto sendiri di Studio. Disimpan ke Roblox, belum dipublish.** Sebelumnya: `_Arsip/Versi_Lama/Sebelum_Ibu_Kost_2Jan.rbxl` |
| 31 Des 2026, 15.57 | Lobi jadi model asli di Workspace (`server/Pelataran` dihapus): gerbang paduraksa dan gapura candi bentar baru, altar lebih besar, kolam dihapus, 1.942 bagian dan 42 lampu. Badan Tung Tung tidak melar saat diangkat (akar mesh ikut bergerak di `client/Wujud`). Korban ultimate benar-benar terpental dan bangun di tempat jatuhnya, dibatasi tepi arena (`Sinema.Pental`, `Laga:_letakJatuh`). ID suara Sahur 1388570899803 tidak ditemukan Roblox, jadi ketukan bawaan yang bunyi | 22 karakter dan skin lolos simulasi. Dilihat di Studio: lobi PC dan simulasi iPhone 17 Pro, Genderuwo lawan Tung Tung. Terpental karakter lain baru disimulasikan. Belum: HP asli, 2 pemain. **Disimpan ke Roblox, belum dipublish.** Sebelumnya: `_Arsip/Versi_Lama/Sebelum_Lobi_Model_31Des.rbxl` |
| 31 Des 2026, 15.15 | Lobi diperluas 26 stud (`server/Pelataran`, `Config.Lobi.Luas`; model aslinya tidak diubah): lantai baru, taman, lentera, umbul-umbul, 2 kolam, panggung Paket Legenda dengan 4 karakter hidup (`client/Legenda`), Latihan pindah ke dekat gapura. Paket Legenda kini termasuk skin Akang Rungkad dan Hades. Hiasan bar darah kanan diperbaiki (Path2D tidak ikut UIScale, jadi titiknya memakai Scale) | Simulasi lolos. Dilihat di Studio PC dan emulator iPhone, Output tanpa error. **Pembelian paket sungguhan, HP asli, dan 2 pemain belum dites. Disimpan, belum dipublish** |
| 31 Des 2026 | Animasi diam, jalan, dan lari berbeda tiap karakter. Ultimate baru dengan koreografi, reaksi lawan, dan kamera sendiri (Tuyul kilat, Pocong kombo salto, Kunti cakar terbang, Genderuwo injak-lempar, Tung Tung alam sahur, Pak Aji awan terbelah, Dukun keris menari, naga Zeus, pesawat Rasdi). Zeus dan Hades naik awan petir, Zeus 3.500. Bar darah besi bernaga. Grafik awal HP: Rendah | Simulasi: 22 karakter dan skin, duel penuh PC dan HP, tumbang dan keluar di tengah ultimate lolos. Dites Play di Studio (layar PC dan emulator iPhone 17 Pro): ultimate 10 karakter + 4 skin berjalan, Output tanpa error. Tersimpan ke Roblox. **Belum diuji di HP asli dan 2 pemain sungguhan, belum dipublish.** Suara `Sembur` dan `JackpotUlti` sudah diunggah dan dipasang. Rekaman `Sahur` DITOLAK moderasi Roblox (Pelanggaran), jangan dipakai atau diunggah ulang; penggantinya ketukan `Ketuk` |
| 29 Des 2026, 22.30 | Layar duel berwarna lagi (nyawa merah, menang kuning, aura), harga Shop kuning, tanda silang cat merah, kartu dan tombol PLAY sapuan cat hitam dengan efek sorot | 39 simulasi lolos. Dilihat di Studio: PC dan iPhone 13 simulasi. **Disimpan ke Roblox, belum dipublish.** Versi sebelumnya: `_Arsip/Versi_Lama/setan_duel_live_sebelum_poles_29Des.rbxl` |
| 29 Des 2026, 21.00 | UI 2D hitam putih tanpa bingkai, baret Mayor Dauf dibuat ulang, Mas Rasdi: Sleding Tekel, Penghitaman, Rudal Ngawi. Mayor Dauf: Ranjau, Tembak RPG, Rudal Nuklir Ngawi | 39 simulasi dan tes data lolos. Dilihat di Studio: PC dan iPhone 13 simulasi. **Suara dan HP sungguhan belum diuji. Disimpan ke Roblox, belum dipublish.** Versi sebelumnya: `_Arsip/Versi_Lama/setan_duel_live_sebelum_ui_hitam_29Des.rbxl` |
| 29 Des 2026, 16.20 | Mas Rasdi (3.000) dan skin Mayor Dauf (1.500), naga petir Zeus/Hades, auman singa Akang, Tuyul berat 7,2, santet Dukun jadi luka berkala, UI sapuan kuas (`Panel.kuas`), pembukaan menu di PC (`Panel.terbang`), tutorial (`server/Latihan`, `client/Tutorial`), badge Welcome (`server/Lencana`), Spectate ganti sudut pandang | 39 simulasi dan tes data lolos. Dilihat di Studio: PC dan iPhone 13 simulasi. **Badge, suara, dan HP sungguhan belum diuji. Menunggu dipublikasikan pemiliknya** |
| 29 Des 2026, 13.25 | WARDROBE menggantikan "Ganti arwah", SHOP dengan etalase 12 jam dan spotlight mingguan, PLAY (Quick Play, bot, teman, Spectate), PROFILE dan SETTINGS seragam, ikon 3D, gambar kartu 20 karakter dan skin, galat pose saat mulai menonton diperbaiki | 23 simulasi dasar, 13 simulasi skin, 3 tes data, tes rotasi 2 tahun lolos. Studio: PC, iPhone 13, Galaxy S22 Ultra, iPad, dan 2 klien untuk Spectate. **Disimpan ke Roblox, belum dipublish. Belum diuji di HP fisik.** Versi sebelumnya: `_Arsip/Versi_Lama/setan_duel_live_sebelum_wardrobe_29Des.rbxl` |
| 28 Des 2026, 23.15 | 10 skin baru, efek khas skin (termasuk mesin slot), 3 arena (Pantai, Kuburan, Stasiun), lobi 8 gerbang, koin bot 30/40/55, Toko skin berhalaman, klik di dalam jendela tidak lagi menutup jendela | 23 simulasi dasar dan 13 simulasi skin lolos. Dilihat di Studio (PC dan tampilan tablet), lalu di game aslinya: lobi, semua halaman Toko, satu duel bot. **Disimpan, belum dipublish. Belum diuji dengan 2 pemain sungguhan dan HP fisik.** Versi sebelumnya: `_Arsip/Versi_Lama/setan_duel_live_sebelum_skin_28Des.rbxl` |
| 28 Des 2026, 21.00 | Perisai retak untuk tangkisan, penanda parry, tombol HP bergambar dan tata letak lobi HP, tangan di Toko (arah diam tulang ikut dihitung di `Pajang`), papan Top Menang dan Top Belanja dengan avatar, nonton duel pindah ke gerbang | 23 simulasi dan 3 tes data lolos. Dilihat di Studio: PC, 2 ukuran HP, tablet. **Pembelian sungguhan dan papan dari data asli belum dites. Menunggu dipublikasikan pemiliknya** |
| 28 Des 2026, 16.20 | ID gamepass dan paket koin diisi, isian pemilik dipisah ke `Isian.luau`, bidang merah kosong saat ultimate Pocong dan Kuntilanak dihapus, video iklan dibuat dari salinan rekaman | 23 simulasi lolos. Harga keempat paket muncul di Toko (Studio). **Pembelian sungguhan belum dites. Menunggu dipublikasikan pemiliknya** |
| 28 Des 2026, 14.20 | Data di Studio tersimpan (gudang terpisah), simpan cepat setelah duel, gelar dan aura dari jumlah menang (tidak dijual), jendela Profil, tab Admin, gembok karakter terkunci, foto arena di gerbang, Pengaturan di pojok, bug mundur cepat di tepi arena, Script Sync dipasang | 23 simulasi lolos. Dilihat di Studio (PC), koin tetap ada setelah 3 kali Play. **Menunggu dipublish pemiliknya. Profil belum dilihat di tampilan HP** |
| 28 Des 2026, 12.45 | Rapi-rapi sebelum publish: daftar pemain Roblox tidak lagi menutupi tombol X Toko dan Pengaturan, judul Toko tidak tertimpa di HP, rincian koin tidak terpotong, folder pindah ke Documents | Lolos simulasi dan dilihat di Studio (PC dan tampilan HP). **Belum diuji setelah publish** |
| 28 Des 2026, 12.10 | Kuntilanak baru: gaun putih polos, rambut lurus, wajah zombie tanpa darah (buatan sendiri dari badan dasar CC0). Badan lama dipakai skin Kunti Merah. Tekstur gagal dimuat diminta ulang otomatis. Panduan rilis dan Script Sync | Lolos simulasi dan tes Studio (PC dan tampilan HP). **Belum diuji setelah publish** |
| 28 Des 2026, 11.00 | Akang Akang dan Zeus (3.000 koin), skin Kunti Merah (1.200), Kunti putih baru, ProfileStore, gamepass dan produk koin, foto arena, Config.Gambar, aura pijakan, ekonomi dan balancing ulang | Lolos simulasi dan tes Studio (1 pemain, 2 pemain, tampilan HP). **ID gamepass belum diisi, belum diuji setelah publish** |
| 28 Des 2026 | Lobi 3D dengan avatar, 5 arena, cari lawan, tantangan, nonton duel, koin, toko, papan juara, muka Dukun, balancing ulang | Lolos simulasi dan tes Studio (1 pemain, 2 pemain, tampilan HP). Di `_Arsip/Versi_Lama/SetanDuel_SebelumUpdate_28Des.zip` |
| 27 Des 2026, 21.37 | 7 karakter (Tuyul), ultimate sekali per ronde dengan adegan penutup, balasan, tanding ulang, Pak Aji | Di `_Arsip/Versi_Lama/SetanDuel_7Karakter.rbxlx` |
| 27 Des 2026, 19.00 | 6 karakter, pengaturan grafik, suara, map | Di `_Arsip/Versi_Lama` |
