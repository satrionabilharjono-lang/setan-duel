--!nonstrict
--[[
	TUTORIAL — tawaran untuk pemain baru ("mau diajarin dulu?") dan kartu petunjuk selama latihan.
	Tidak pernah memaksa: boleh ditolak, boleh keluar kapan saja, dan bisa dimainkan lagi dari PLAY.
	Penilaiannya di server (server/Latihan); di sini hanya tulisan dan tampilannya.
]]
local UserInputService = game:GetService("UserInputService")
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Kilau = require(script.Parent.Kilau)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, tween = A.buat, A.kotak, A.teks, A.tween
local V2, KIRI = Vector2.new, Enum.TextXAlignment.Left
local HP = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local Tutorial = { terbuka = false }
local jawab = function(_) end
local sorotTombol = function(_) end

------------------------------------------------------------------ tawaran
local tawar = A.layar("SetanTawarTutorial", 12)
tawar.Enabled = false
buat("TextButton", { Name = "LepasMouse", Text = "", Modal = true, AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(1, 1), Parent = tawar })
local gelap = kotak({ Active = true, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Position = UDim2.fromOffset(-100, -100), Size = UDim2.new(1, 200, 1, 200), Parent = tawar })
local wadah = A.wadah(tawar, 0.5, 0.5, 0.5, 0.5, 620, 330)
local PENUH = HP and 1.42 or 1 -- HP: jendelanya diperbesar supaya tulisannya nyaman dibaca
local skala = buat("UIScale", { Scale = PENUH })
local papan = kotak({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Parent = wadah }, { skala })
Panel.kuas(papan, "jendela", Panel.DEBU, { z = -6, lebih = 50 })
local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(120, 140), Size = UDim2.fromOffset(190, 190), Parent = papan })
Potret.ikon(g, "bot")
local judul = teks({ Text = "BARU DI SINI?", FontFace = JUDULB, TextSize = 44, TextXAlignment = KIRI, Position = UDim2.fromOffset(232, 46), Size = UDim2.fromOffset(370, 50), Parent = papan })
Kilau.logam(judul, C.tulang)
teks({ Text = "Mau diajarin dulu? Satu menit saja, langsung praktik: memukul, menangkis, mengelak, sampai ultimate. Lawannya boneka, jadi kamu tidak bisa kalah.", TextSize = 20, TextColor3 = Panel.TERANG, TextWrapped = true, TextXAlignment = KIRI, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(232, 104), Size = UDim2.fromOffset(362, 110), Parent = papan })
teks({ Text = "Bisa diulang kapan saja dari PLAY.", TextSize = 16, TextColor3 = C.abu, TextXAlignment = KIRI, Position = UDim2.fromOffset(232, 208), Size = UDim2.fromOffset(362, 22), Parent = papan })
local function tutup(mau)
	if not Tutorial.terbuka then
		return
	end
	Tutorial.terbuka = false
	tween(gelap, 0.16, { BackgroundTransparency = 1 })
	tween(skala, 0.14, { Scale = 0.86 * PENUH }, Enum.EasingStyle.Quad)
	task.delay(0.15, function()
		tawar.Enabled = Tutorial.terbuka
	end)
	jawab(mau)
end
local bMau = Panel.tombol(papan, { nama = "TutorialMau", teks = "MAU, AJARIN", gaya = "utama", huruf = 24, fn = function()
	tutup(true)
end })
bMau.taruh(232, 244, 216, 60)
local bTidak = Panel.tombol(papan, { nama = "TutorialTidak", teks = "Gak usah", huruf = 19, bunyi = "Kembali", fn = function()
	tutup(false)
end })
bTidak.taruh(462, 250, 132, 48)
function Tutorial.tawarkan()
	if Tutorial.terbuka then
		return
	end
	Tutorial.terbuka = true
	tawar.Enabled = true
	Efek.suara("BukaPengaturan")
	gelap.BackgroundTransparency = 1
	tween(gelap, 0.3, { BackgroundTransparency = 0.3 })
	skala.Scale = 0.94 * PENUH
	tween(skala, 0.32, { Scale = PENUH })
	g.Rotation = -14
	tween(g, 0.7, { Rotation = 0 }, Enum.EasingStyle.Elastic)
end

------------------------------------------------------------------ kartu petunjuk selama latihan
local PETUNJUK = { -- { judul, PC, HP, tombol HP yang disorot }
	Gerak = { "JALAN DULU", "Tekan W A S D untuk bergerak. Kamera otomatis menghadap lawan.", "Geser stik di kiri bawah untuk bergerak. Kamera otomatis menghadap lawan." },
	Ringan = { "PUKULAN RINGAN", "Dekati lawan, lalu KLIK KIRI beruntun. Cepat dan bisa disambung.", "Dekati lawan, lalu tekan PUKUL beruntun. Cepat dan bisa disambung.", "Ringan" },
	Berat = { "PUKULAN BERAT", "KLIK KANAN. Lebih lambat, tapi sakit dan cepat memecahkan jaga lawan.", "Tekan BERAT. Lebih lambat, tapi sakit dan cepat memecahkan jaga lawan.", "Berat" },
	Tangkis = { "TANGKIS", "Lawan akan memukul. Tahan F untuk bertahan. Kalau F ditekan tepat sebelum kena, lawan terpental.", "Lawan akan memukul. Tahan TANGKIS untuk bertahan. Kalau ditekan tepat sebelum kena, lawan terpental.", "Tangkis" },
	Elak = { "ELAK", "Tekan Q atau SHIFT sambil bergerak untuk menghindar.", "Tekan ELAK sambil menggeser stik untuk menghindar.", "Elak" },
	Jurus = { "JURUS", "Tekan E. Jurus tiap karakter berbeda, dan butuh waktu untuk siap lagi.", "Tekan JURUS. Jurus tiap karakter berbeda, dan butuh waktu untuk siap lagi.", "Jurus" },
	Ultimate = { "ULTIMATE", "Meter penuh! Dekati lawan dan tekan R. Hanya sekali tiap ronde.", "Meter penuh! Dekati lawan dan tekan ULTI. Hanya sekali tiap ronde.", "Ultimate" },
}
local layar = A.layar("SetanLatihan", 8)
layar.Enabled = false
local wk = A.wadah(layar, 0.5, 0, 0.5, 0, 640, 250)
local kartu = kotak({ Name = "Petunjuk", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 122), Size = UDim2.fromOffset(HP and 480 or 620, 116), Parent = wk }, { buat("UIScale", { Scale = HP and 1.4 or 1 }) })
Panel.kuas(kartu, "jendela", nil, { z = -2, lebih = 10, tembus = 0.12 })
local tKe = teks({ Text = "", FontFace = ISIB, TextSize = 16, TextColor3 = C.abu, TextXAlignment = KIRI, Position = UDim2.fromOffset(34, 9), Size = UDim2.fromOffset(200, 20), Parent = kartu })
local tJudul = teks({ Text = "", FontFace = JUDULB, TextSize = 30, TextXAlignment = KIRI, Position = UDim2.fromOffset(34, 26), Size = UDim2.new(1, -150, 0, 34), Parent = kartu })
local tIsi = teks({ Text = "", TextSize = HP and 19 or 18, TextColor3 = Panel.TERANG, TextWrapped = true, TextXAlignment = KIRI, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(34, 60), Size = UDim2.new(1, -68, 0, 46), Parent = kartu })
local tMaju = teks({ Text = "", FontFace = JUDULB, TextSize = 30, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -154, 0, 14), Size = UDim2.fromOffset(120, 36), Parent = kartu })
local keLama
function Tutorial.kabar(d) -- dari server/Latihan
	layar.Enabled = true
	if d.selesai then
		tKe.Text, tMaju.Text = "TUTORIAL SELESAI", ""
		tJudul.Text = "KAMU SIAP BERTARUNG"
		tIsi.Text = "Sekarang tekan PLAY dan cari lawan sungguhan. Ganti karakter dan skin di WARDROBE."
		sorotTombol(nil)
		Efek.suara("KoinSelesai")
		Kilau.kilat(Panel.EMAS, 0.2, 0.5)
		return
	end
	local P = PETUNJUK[d.id]
	tKe.Text = `LANGKAH {d.ke} DARI {d.dari}`
	tJudul.Text, tIsi.Text = P[1], HP and P[3] or P[2]
	local beres = d.maju >= d.butuh
	tMaju.Text = beres and "BERES" or d.butuh > 1 and `{d.maju} / {d.butuh}` or ""
	tMaju.TextColor3 = beres and Panel.HIJAU or C.tulang
	if keLama ~= d.ke then
		keLama = d.ke
		kartu.Position = UDim2.new(0.5, 60, 0, 122)
		tween(kartu, 0.35, { Position = UDim2.new(0.5, 0, 0, 122) }, Enum.EasingStyle.Back)
		Efek.suara("Sapu")
	elseif d.maju > 0 then
		Efek.suara(beres and "KoinSelesai" or "Statistik")
	end
	sorotTombol(HP and not beres and P[4] or nil)
end
function Tutorial.batalTawar() -- pemain ditarik ke duel saat tawarannya terbuka: ditutup tanpa dianggap menjawab
	Tutorial.terbuka, tawar.Enabled = false, false
end
function Tutorial.selesai()
	layar.Enabled = false
	keLama = nil
	sorotTombol(nil)
end
function Tutorial.pasang(fnJawab, fnSorot)
	jawab, sorotTombol = fnJawab, fnSorot
end

return Tutorial
