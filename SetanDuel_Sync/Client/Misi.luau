--!nonstrict
--[[
	MISI — tiga misi harian. Tombolnya di lobi, tepat di bawah HADIAH. Isinya dari atribut "Hadiah" yang ditulis server; di sini hanya tampilan.
]]
local A = require(script.Parent.Alat)
local Efek = require(script.Parent.Efek)
local Kilau = require(script.Parent.Kilau)
local Milik = require(script.Parent.Milik)
local Panel = require(script.Parent.Panel)
local Potret = require(script.Parent.Potret)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, tween, sudut = A.buat, A.kotak, A.teks, A.tween, A.sudut
local V2, KIRI = Vector2.new, Enum.TextXAlignment.Left
local TERANG = Panel.TERANG
local kirim = function(_, _) end
local Misi = Panel.baru({ nama = "SetanMisi", judul = "MISI HARIAN", ikon = "misi", tutup = "Tutup misi", usang = "Stasiun" })
Misi.saatTanda = function(_) end -- ada misi yang hadiahnya siap diambil: titik di tombol lobi
local pesan = teks({ Name = "PesanMisi", Text = "", FontFace = ISIB, TextSize = 18, TextColor3 = C.kunyit, TextWrapped = true, AnchorPoint = V2(0.5, 1), ZIndex = 6, Parent = Misi.papan }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.2 }) })

local baris = {}
for i = 1, 3 do
	local f = kotak({ Name = "Misi" .. i, BackgroundTransparency = 1, Parent = Misi.badan }, { buat("UIScale", {}) })
	local alas = Panel.kuas(f, "kotak", nil, { z = 0 })
	local judul = teks({ Text = "", FontFace = ISIB, TextXAlignment = KIRI, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2, Parent = f })
	local rel = kotak({ BackgroundColor3 = C.arang, ZIndex = 2, Parent = f }, { sudut(5) })
	local isi = kotak({ BackgroundColor3 = C.tulang, Size = UDim2.fromScale(0, 1), ZIndex = 2, Parent = rel }, { sudut(5) })
	local maju = teks({ Text = "", FontFace = ISIB, TextColor3 = TERANG, TextXAlignment = KIRI, ZIndex = 2, Parent = f })
	local koin = buat("ImageLabel", { BackgroundTransparency = 1, ZIndex = 2, AnchorPoint = V2(0, 0.5), Parent = f })
	local nilai = teks({ Text = "", FontFace = JUDULB, TextXAlignment = KIRI, ZIndex = 2, Parent = f })
	local b = Panel.tombol(f, { nama = "AmbilMisi" .. i, teks = "AMBIL", z = 3, huruf = 18, fn = function()
		kirim("Hadiah", { isi = { aksi = "Misi", n = i } })
	end })
	baris[i] = { f = f, alas = alas, judul = judul, rel = rel, isi = isi, maju = maju, koin = koin, nilai = nilai, b = b }
end
local ket = teks({ Text = "", TextColor3 = TERANG, TextXAlignment = KIRI, TextWrapped = true, Parent = Misi.badan })

local function tulisWaktu()
	ket.Text = "Misi baru " .. Milik.sisaHari() .. " lagi. Dihitung dari duel lawan pemain dan Penunggu Arena, latihan tidak dihitung."
end
local function segar()
	local data = Milik.harian()
	local bisa = false
	for i, r in baris do
		local m = data.misi[i]
		r.f.Visible = m ~= nil
		if m then
			local tuntas = m.m >= m.b
			local siap = tuntas and not m.a
			bisa = bisa or siap
			r.judul.Text, r.nilai.Text, r.maju.Text = m.t, "+" .. m.k, m.a and "Hadiah sudah diambil" or m.m .. " / " .. m.b
			r.isi.Size = UDim2.fromScale(math.clamp(m.m / m.b, 0, 1), 1)
			r.b.atur(m.a and "SELESAI" or siap and "AMBIL" or "BELUM", m.a and "pakai" or siap and "utama" or "mati", not siap)
			r.alas.ImageColor3 = siap and Panel.KARTU_PILIH or Panel.KARTU
			Potret.ikon(r.koin, m.k >= 60 and "kantong1" or m.k >= 45 and "tumpuk2" or m.k >= 40 and "tumpuk1" or "koin3")
			r.koin.ImageColor3 = m.a and Color3.fromRGB(96, 96, 98) or C.putih
			r.nilai.TextColor3 = m.a and C.abu or C.putih
			r.judul.TextColor3 = m.a and C.abu or C.tulang
		end
	end
	Misi.tKoin.Text = Milik.ribuan(Milik.koin())
	tulisWaktu()
	Misi.saatTanda(bisa)
end
Milik.dengarHarian(segar)
Milik.dengar(function()
	Misi.tKoin.Text = Milik.ribuan(Milik.koin())
end)
task.spawn(function()
	while true do
		task.wait(1)
		if Misi.terbuka then
			tulisWaktu()
		end
	end
end)

function Misi.saatTata(W, H, kecil)
	pesan.Position, pesan.Size, pesan.TextSize = UDim2.new(0.5, 0, 1, kecil and -2 or -6), UDim2.fromOffset(math.min(W - 20, 700), kecil and 22 or 26), kecil and 15 or 18
	local jarak = kecil and 8 or 14
	local tm = math.min((H - (kecil and 52 or 74) - jarak * 3) / 3, kecil and 92 or 132)
	local lt, lk = kecil and 118 or 168, kecil and 118 or 178 -- tombol, koin
	local lj = W - 4 - lt - lk - (kecil and 34 or 52)
	for i, r in baris do
		r.f.AnchorPoint = V2(0.5, 0.5)
		r.f.Position, r.f.Size = UDim2.fromOffset(W / 2, (i - 1) * (tm + jarak) + tm / 2), UDim2.fromOffset(W - 4, tm)
		local x = kecil and 16 or 24
		r.judul.Position, r.judul.Size, r.judul.TextSize = UDim2.fromOffset(x, tm * 0.14), UDim2.fromOffset(lj, tm * 0.34), kecil and 17 or 25
		r.rel.Position, r.rel.Size = UDim2.fromOffset(x, tm * 0.54), UDim2.fromOffset(lj, kecil and 8 or 11)
		r.maju.Position, r.maju.Size, r.maju.TextSize = UDim2.fromOffset(x, tm * 0.66), UDim2.fromOffset(lj, tm * 0.26), kecil and 14 or 18
		local px = math.min(tm * 0.86, kecil and 64 or 100)
		r.koin.Position, r.koin.Size = UDim2.new(1, -lt - lk, 0.5, 0), UDim2.fromOffset(px, px)
		r.nilai.Position, r.nilai.Size, r.nilai.TextSize = UDim2.new(1, -lt - lk + px + 6, 0, 0), UDim2.new(0, lk - px - 8, 1, 0), kecil and 21 or 32
		r.b.taruh(W - 4 - lt + 2, tm / 2 - (kecil and 20 or 26), lt - 18, kecil and 40 or 52)
	end
	ket.Position, ket.Size, ket.TextSize = UDim2.fromOffset(6, 3 * (tm + jarak)), UDim2.fromOffset(W - 20, kecil and 22 or 28), kecil and 13 or 18
	segar()
end
function Misi.saatBuka()
	pesan.Text = ""
	segar()
	Panel.bertahap({ baris[1].f, baris[2].f, baris[3].f })
end
function Misi.jawaban(d)
	pesan.Text, pesan.TextColor3 = d.teks or "", d.ok and C.putih or Panel.MERAH
	Efek.suara(d.ok and "Beli" or "Ditolak")
	if d.ok and Misi.terbuka then
		Kilau.kilat(C.kunyit, 0.14, 0.4)
		tween(Misi.tKoin, 0.1, { TextSize = 26 })
		task.delay(0.12, tween, Misi.tKoin, 0.3, { TextSize = 20 })
	end
end
function Misi.pasang(fn)
	kirim = fn
	segar()
end

return Misi
