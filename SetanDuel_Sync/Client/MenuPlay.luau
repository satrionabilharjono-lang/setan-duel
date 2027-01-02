--!nonstrict
--[[
	PLAY — semua cara mulai bertanding di satu tempat: Quick Play, latihan lawan bot, tantang teman, dan menonton duel.
	Memilih karakter dan skin ada di Wardrobe, bukan di sini.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Gambar = require(script.Parent.Gambar)
local Milik = require(script.Parent.Milik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, tween, sudut = A.buat, A.kotak, A.teks, A.garis, A.tween, A.sudut
local V2, KIRI, TENGAH = Vector2.new, Enum.TextXAlignment.Left, Enum.TextXAlignment.Center
local NS, NK = NumberSequence.new, NumberSequenceKeypoint.new
local aksi = {} -- { cepat, bot, teman, nonton }

local Play = Panel.baru({ nama = "SetanPlay", judul = "PLAY", ikon = "main", tutup = "Tutup play", usang = "Stasiun", tembus = 0.2, koin = false, tab = { { "Mode", "MODE" }, { "Nonton", "SPECTATE" } } })

------------------------------------------------------------------ empat kartu mode
local M = Play.halaman.Mode
local kartu = {}
local duel -- Folder berisi duel yang sedang berjalan
for i, u in {
	{ "Cepat", "QUICK PLAY", "Cari lawan otomatis di server ini.", "cepat" },
	{ "Bot", "LATIHAN", "Pilih lawan, tingkat, dan arena. Makin sulit, koinnya makin banyak.", "bot" },
	{ "Teman", "TANTANG TEMAN", "Pilih pemain di server ini atau undang teman. Ada bonus koin.", "teman" },
	{ "Nonton", "SPECTATE", "Tonton duel yang sedang berjalan.", "nonton" },
} do
	local skala = buat("UIScale", {})
	local f = buat("TextButton", { Name = "Mode" .. u[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = M }, { skala })
	-- sapuan cat hitam miring; pendar abu-abu di belakangnya membuat tepi catnya terbaca di latar gelap
	local pendar = Panel.kuas(f, "cahaya", Color3.fromRGB(186, 186, 190), { z = -1, tembus = 0.45 })
	pendar.Size = UDim2.fromScale(1.35, 1.2)
	local cat = Panel.cat(f, i % 2 == 1 and "kartu1" or "kartu2", { z = 0, balik = i > 2 })
	cat.Size = UDim2.fromScale(1.12, 1.06)
	local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Parent = f })
	Potret.ikon(g, u[4])
	local k = { f = f, g = g, judul = teks({ Text = u[2], FontFace = JUDULB, TextColor3 = C.emas, TextXAlignment = TENGAH, Parent = f }), ket = teks({ Text = u[3], TextColor3 = Panel.TERANG, TextXAlignment = TENGAH, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Parent = f }) }
	kartu[i] = k
	f.MouseEnter:Connect(function()
		tween(skala, 0.2, { Scale = 1.06 }, Enum.EasingStyle.Back)
		tween(g, 0.25, { Rotation = -8 }, Enum.EasingStyle.Back)
		tween(cat, 0.28, { Size = UDim2.fromScale(1.2, 1.12), Rotation = i % 2 == 1 and -3 or 3 }, Enum.EasingStyle.Back)
		tween(pendar, 0.2, { ImageColor3 = C.emas, ImageTransparency = 0.3 })
		tween(k.judul, 0.16, { TextColor3 = Color3.fromRGB(255, 232, 140) })
		Efek.suara("Sorot")
	end)
	f.MouseLeave:Connect(function()
		tween(skala, 0.16, { Scale = 1 })
		tween(g, 0.2, { Rotation = 0 })
		tween(cat, 0.2, { Size = UDim2.fromScale(1.12, 1.06), Rotation = 0 })
		tween(pendar, 0.2, { ImageColor3 = Color3.fromRGB(186, 186, 190), ImageTransparency = 0.45 })
		tween(k.judul, 0.2, { TextColor3 = C.emas })
	end)
	f.Activated:Connect(function()
		Efek.suara("Klik")
		skala.Scale = 0.95
		tween(skala, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		if u[1] == "Nonton" then
			Play.bukaTab("Nonton")
		else
			Play.tutup()
			aksi[string.lower(u[1])]()
		end
	end)
end
-- karakter yang akan dipakai: hanya keterangan. Menggantinya di Wardrobe
local pakai = kotak({ Name = "Dipakai", BackgroundTransparency = 1, Parent = M })
Panel.kuas(pakai, "kotak", nil, { z = 0 })
local gPakai = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Parent = pakai })
local tPakai = teks({ RichText = true, TextXAlignment = KIRI, TextColor3 = Panel.TERANG, Parent = pakai })
local bTutor = Panel.tombol(pakai, { nama = "Tutorial", teks = "TUTORIAL", huruf = 17, fn = function()
	Play.tutup()
	aksi.tutorial()
end })
local function segarPakai()
	local id = Milik.rupa(Milik.karakter())
	tPakai.Text = `Kamu bertarung sebagai <b><font color="#FFFFFF">{Config.Karakter[id].Nama}</font></b>. Ganti karakter dan skin di Wardrobe.`
	Potret.pasang(gPakai, id, 1, 1)
end

------------------------------------------------------------------ daftar duel yang bisa ditonton
local N = Play.halaman.Nonton
local daftar = buat("ScrollingFrame", { Name = "DaftarDuel", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), ScrollBarThickness = 6, ScrollBarImageColor3 = Color3.fromRGB(110, 110, 112), ScrollingDirection = Enum.ScrollingDirection.Y, Parent = N })
local kosong = teks({ Name = "Kosong", Text = "Belum ada duel yang berjalan di server ini.\nBegitu ada yang bertarung, duelnya muncul di sini.", TextColor3 = Panel.TERANG, TextWrapped = true, Size = UDim2.fromScale(1, 1), Parent = N })
local function isiDuel()
	if not Play.terbuka or Play.kini ~= "Nonton" then
		return
	end
	for _, d in daftar:GetChildren() do
		d:Destroy()
	end
	local W, kecil = Play.W, Play.kecil
	local t = kecil and 78 or 96
	local n = 0
	for _, c in duel and duel:GetChildren() or {} do
		local P = Config.Peta[c:GetAttribute("Peta") or ""]
		local id = c:GetAttribute("Id")
		if P and id then
			local f = kotak({ Name = "Duel" .. id, BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 2 + n * (t + 8)), Size = UDim2.fromOffset(W - 14, t), Parent = daftar })
			Panel.kuas(f, "kotak", nil, { z = 0 })
			buat("ImageLabel", { BackgroundTransparency = 1, Image = Gambar.id("Peta_" .. c:GetAttribute("Peta")), ScaleType = Enum.ScaleType.Crop, Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(t * 1.7 - 8, t - 12), Parent = f }, { buat("UIGradient", { Transparency = NS({ NK(0, 0.7), NK(0.12, 0), NK(0.8, 0), NK(1, 1) }) }) })
			for i = 1, 2 do
				local K = Config.Karakter[c:GetAttribute("Karakter" .. i) or ""]
				if K then
					local g = buat("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UDim2.fromOffset(t * (i == 1 and 0.45 or 1.25), t), Size = UDim2.fromOffset(t * 0.8, t * 0.92), ZIndex = 2, Parent = f })
					Potret.pasang(g, c:GetAttribute("Karakter" .. i), 0.8, 0.92)
				end
			end
			local x = t * 1.7 + 14
			teks({ Text = `{c:GetAttribute("Nama1") or "?"}  vs  {c:GetAttribute("Nama2") or "?"}`, FontFace = ISIB, TextSize = kecil and 18 or 22, TextXAlignment = KIRI, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(x, t * 0.16), Size = UDim2.fromOffset(W - x - 170, 26), Parent = f })
			local skor = teks({ Name = "Skor", TextSize = kecil and 15 or 18, TextColor3 = Panel.TERANG, TextXAlignment = KIRI, Position = UDim2.fromOffset(x, t * 0.52), Size = UDim2.fromOffset(W - x - 170, 24), Parent = f })
			local function tulis()
				skor.Text = `{P.Nama}  ·  Skor {c:GetAttribute("Skor") or "0 - 0"}`
			end
			tulis()
			local sambung = c:GetAttributeChangedSignal("Skor"):Connect(tulis)
			f.Destroying:Once(function()
				sambung:Disconnect()
			end)
			local b = Panel.tombol(f, { nama = "TontonDuel", teks = "TONTON", gaya = "utama", huruf = 18, fn = function()
				Play.tutup()
				aksi.nonton(id)
			end })
			b.taruh(W - 14 - 142, (t - 48) / 2, 130, 48)
			n += 1
		end
	end
	kosong.Visible = n == 0
	kosong.TextSize = kecil and 18 or 22
	daftar.CanvasSize = UDim2.fromOffset(0, n * (t + 8) + 4)
end
local function segarJumlah()
	local n = duel and #duel:GetChildren() or 0
	kartu[4].ket.Text = n > 0 and n .. " duel sedang berjalan." or "Belum ada duel yang berjalan."
	task.defer(isiDuel)
end
task.spawn(function()
	local s = ReplicatedStorage:WaitForChild("StatusLobi", 60)
	duel = s and s:WaitForChild("Duel", 10)
	if duel then
		duel.ChildAdded:Connect(segarJumlah)
		duel.ChildRemoved:Connect(segarJumlah)
		segarJumlah()
	end
end)

function Play.saatTata(W, H, kecil)
	local tp = kecil and 46 or 62
	local n = #kartu
	local l, t = (W - 2 - (n - 1) * 12) / n, math.min(H - tp - 14, 440)
	for i, k in kartu do
		k.f.AnchorPoint, k.f.Position, k.f.Size = V2(0.5, 0.5), UDim2.fromOffset(1 + (i - 1) * (l + 12) + l / 2, 2 + t / 2), UDim2.fromOffset(l, t)
		local g = math.min(l * 0.86, t - (kecil and 96 or 130))
		k.g.Position, k.g.Size = UDim2.fromOffset(l / 2, g / 2 + (kecil and 6 or 16)), UDim2.fromOffset(g, g)
		local y = g + (kecil and 8 or 22)
		k.judul.Position, k.judul.Size, k.judul.TextSize = UDim2.fromOffset(4, y), UDim2.fromOffset(l - 8, kecil and 28 or 36), math.min(kecil and 22 or 30, (l - 12) / #k.judul.Text / 0.6)
		k.ket.Position, k.ket.Size, k.ket.TextSize = UDim2.fromOffset(l * 0.11, y + (kecil and 30 or 42)), UDim2.fromOffset(l * 0.78, t - y - (kecil and 34 or 48)), kecil and 15 or 18
	end
	pakai.Position, pakai.Size = UDim2.fromOffset(1, t + 12), UDim2.fromOffset(W - 2, tp)
	gPakai.Position, gPakai.Size = UDim2.new(0, tp / 2 + 8, 1, 0), UDim2.fromOffset(tp - 4, tp - 4)
	local lt = kecil and 112 or 140
	bTutor.taruh(W - lt - 12, (tp - (kecil and 36 or 44)) / 2, lt, kecil and 36 or 44)
	tPakai.Position, tPakai.Size, tPakai.TextSize = UDim2.fromOffset(tp + 20, 0), UDim2.new(1, -tp - lt - 46, 1, 0), kecil and 14 or 19
	tPakai.TextWrapped = true
	isiDuel()
end
function Play.saatBuka()
	segarPakai()
	segarJumlah()
	local muncul = {}
	for _, k in kartu do
		table.insert(muncul, k.f)
	end
	Panel.bertahap(muncul)
end
function Play.saatTab(n)
	if n == "Nonton" then
		isiDuel()
	end
end
Milik.dengar(segarPakai)
function Play.pasang(a)
	aksi = a
end

return Play
