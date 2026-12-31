--!nonstrict
--[[
	SUARA — memutar semua suara game: pukulan, menu, musik, dan suasana malam.
	Urutan pencarian: ID buatanmu di Config -> suara bawaan -> suara cadangan yang ada di dalam aplikasi Roblox.
	Pengeras suara dipakai ulang, jadi tidak ada objek baru tiap pukulan.
]]
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Hemat = require(script.Parent.Hemat)
local Suara = { suasana = true }

local wadah = Instance.new("Folder")
wadah.Name = "PengerasSuara"
wadah.Parent = workspace

------------------------------------------------------------------ kelompok volume (diatur dari menu Pengaturan)
local grup = {}
for _, n in { "Musik", "Efek", "Suasana" } do
	local g = Instance.new("SoundGroup")
	g.Name = "Setan" .. n
	g.Volume = 1
	g.Parent = SoundService
	grup[n] = g
end
function Suara.volume(utama, musik, efek, suasana) -- 0 sampai 1
	grup.Musik.Volume = utama * musik
	grup.Efek.Volume = utama * efek
	grup.Suasana.Volume = utama * suasana
end

------------------------------------------------------------------ mencari suara untuk satu kejadian
local gagal = {} -- ID yang tidak bisa dimuat
local simpan = {} -- hasil pencarian, supaya tidak dihitung ulang tiap pukulan
local CADANGAN = { -- ada di dalam aplikasi Roblox, selalu bisa diputar
	Ringan = "swordslash.wav", Berat = "swordlunge.wav", Jurus = "swordlunge.wav", Ultimate = "bass.wav", Kena = "hit.wav", KenaBerat = "collide.wav", Tangkis = "snap.mp3",
	Parry = "unsheath.wav", Elak = "swoosh.wav", Langkah = "action_jump_land.mp3", Klik = "clickfast.wav", Sorot = "clickfast.wav", Mulai = "bass.wav", Versus = "impact_explosion_03.mp3",
}

local function rapikan(id)
	id = tostring(id or "")
	return string.match(id, "^%d+$") and "rbxassetid://" .. id or id
end
-- isi slot di Config bisa berupa teks, angka, daftar ID, atau { Id = ... } -> { lapis, ... } / nil kalau kosong
local function baca(isi, khusus)
	if isi == nil or isi == "" or isi == 0 then
		return nil
	elseif isi == "diam" then
		return {}
	end
	local function lapis(t)
		local daftar = {}
		for _, id in type(t.Id) == "table" and t.Id or { t.Id } do
			id = rapikan(id)
			if id ~= "" and not gagal[id] then
				table.insert(daftar, id)
			end
		end
		return #daftar > 0 and { id = daftar, vol = t.Vol or 0.7, nada = t.Pitch or 1, mulai = t.Mulai or 0, akhir = t.Akhir, tunda = t.Tunda, acak = t.Acak or (khusus and 0 or 0.04) } or nil
	end
	if type(isi) ~= "table" then
		isi = { Id = isi }
	end
	local hasil = {}
	if isi.Id then
		hasil[1] = lapis(isi)
	elseif type(isi[1]) == "table" then
		for _, t in isi do
			table.insert(hasil, lapis(t))
		end
	else
		hasil[1] = lapis({ Id = isi })
	end
	return #hasil > 0 and hasil or nil
end
local function cari(nama, karakter)
	local kunci = (karakter or "") .. "." .. nama
	local ada = simpan[kunci]
	if ada then
		return ada
	end
	local B = Config.SuaraBawaan
	local hasil
	if karakter then
		local k, b = Config.SuaraKarakter[karakter], B[karakter]
		hasil = baca(k and k[nama], true) or baca(b and b[nama])
	end
	hasil = hasil or baca(Config.Suara[nama], true) or baca(B.Umum[nama])
	if not hasil then
		local c = CADANGAN[nama] or CADANGAN[(string.gsub(nama, "%d$", ""))]
		hasil = c and { { id = { "rbxasset://sounds/" .. c }, vol = 0.4, nada = 0.8, mulai = 0, acak = 0.05 } } or {}
	end
	simpan[kunci] = hasil
	return hasil
end
Suara.cari = cari

------------------------------------------------------------------ memutar sekali
local kolam, giliran = {}, 0
local JUMLAH = Hemat.aktif and 20 or 34
local function pengeras()
	-- pakai yang sedang diam dulu; kalau semua bunyi, ambil yang paling lama
	for q = 1, JUMLAH do
		local k = kolam[(giliran + q - 1) % JUMLAH + 1]
		if not k or not k.suara.IsPlaying then
			giliran += q - 1
			break
		end
	end
	giliran = giliran % JUMLAH + 1
	local k = kolam[giliran]
	if not k then
		local p = Instance.new("Part")
		p.Name = "Pengeras"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.Parent = wadah
		local s = Instance.new("Sound")
		s.RollOffMaxDistance = 150
		s.RollOffMinDistance = 15
		s.Parent = p
		k = { part = p, suara = s, nomor = 0 }
		kolam[giliran] = k
	end
	return k
end
local function bunyikan(S, pos, keras, kelompok)
	local k = pengeras()
	local s = k.suara
	k.nomor += 1
	local nomor = k.nomor
	s:Stop()
	s.SoundId = S.id[#S.id > 1 and math.random(#S.id) or 1]
	s.SoundGroup = grup[kelompok or "Efek"]
	s.Volume = S.vol * (keras or 1)
	s.PlaybackSpeed = math.max(0.05, S.nada * (1 + (math.random() * 2 - 1) * S.acak))
	s.Parent = pos and k.part or SoundService
	if pos then
		k.part.CFrame = CFrame.new(pos)
	end
	s.TimePosition = S.mulai
	s:Play()
	s.TimePosition = S.mulai
	if S.akhir then -- potong halus
		local lama = (S.akhir - S.mulai) / s.PlaybackSpeed
		task.delay(math.max(lama - 0.3, 0.05), function()
			if k.nomor == nomor then
				TweenService:Create(s, TweenInfo.new(0.3), { Volume = 0 }):Play()
				task.wait(0.32)
				if k.nomor == nomor then
					s:Stop()
				end
			end
		end)
	end
end
-- pos kosong = terdengar sama di mana pun (suara layar). karakter kosong = suara umum
function Suara.main(nama, pos, keras, karakter, kelompok)
	for _, S in cari(nama, karakter) do
		if S.tunda then
			task.delay(S.tunda, bunyikan, S, pos, keras, kelompok)
		else
			bunyikan(S, pos, keras, kelompok)
		end
	end
end

------------------------------------------------------------------ musik: berpindah lagu dengan halus
local pemutar = {}
for i = 1, 2 do
	local s = Instance.new("Sound")
	s.Name = "Musik" .. i
	s.Looped = true
	s.Volume = 0
	s.SoundGroup = grup.Musik
	s.Parent = SoundService
	pemutar[i] = s
end
local kini, laguKini = 1, nil
local redup = 1
function Suara.musik(nama, lama) -- nama kosong = berhenti
	if laguKini == nama then
		return
	end
	laguKini = nama
	lama = lama or 1.6
	local S = nama and cari(nama)[1]
	local lepas = pemutar[kini]
	TweenService:Create(lepas, TweenInfo.new(lama), { Volume = 0 }):Play()
	task.delay(lama + 0.05, function()
		if pemutar[kini] ~= lepas then
			lepas:Stop()
		end
	end)
	kini = 3 - kini
	local baru = pemutar[kini]
	baru:Stop()
	baru.Volume = 0
	if S then
		baru.SoundId = S.id[math.random(#S.id)]
		baru.PlaybackSpeed = S.nada
		baru:Play()
		baru.TimePosition = S.mulai
		baru:SetAttribute("Penuh", S.vol)
		TweenService:Create(baru, TweenInfo.new(lama), { Volume = S.vol * redup }):Play()
	end
end
function Suara.redupkan(k, lama) -- musik mengecil sesaat supaya hantaman besar terdengar
	redup = k
	local s = pemutar[kini]
	if laguKini and s.IsPlaying then
		TweenService:Create(s, TweenInfo.new(lama or 0.4), { Volume = (s:GetAttribute("Penuh") or 0.5) * k }):Play()
	end
end

------------------------------------------------------------------ suara berulang di satu tempat (api obor, dengung malam)
function Suara.ulang(nama, induk, jarak)
	local S = cari(nama)[1]
	if not S then
		return nil
	end
	local s = Instance.new("Sound")
	s.Name = nama
	s.Looped = true
	s.SoundId = S.id[1]
	s.Volume = S.vol
	s.PlaybackSpeed = S.nada * (0.94 + 0.12 * math.random())
	s.SoundGroup = grup.Suasana
	if jarak then
		s.RollOffMode = Enum.RollOffMode.Linear
		s.RollOffMinDistance, s.RollOffMaxDistance = 3, jarak
	end
	s.Parent = induk or SoundService
	s:Play()
	s.TimePosition = math.random() * 4
	return s
end
-- suara alam yang muncul sesekali dari arah acak
function Suara.alam(pusat) -- pusat: fungsi, karena tempatnya berganti
	Suara.ulang("SuasanaMalam")
	local JEDA = { SuasanaSerangga = { 5, 12 }, SuasanaAngin = { 14, 30 }, SuasanaHewan = { 18, 42 }, SuasanaBisik = { 26, 60 }, SuasanaGuntur = { 40, 95 } }
	for nama, j in JEDA do
		task.spawn(function()
			task.wait(2 + math.random() * j[1])
			while true do
				local a = math.random() * 2 * math.pi
				Suara.main(nama, pusat() + Vector3.new(math.cos(a) * 34, 8, math.sin(a) * 34), 1, nil, "Suasana")
				task.wait(j[1] + math.random() * (j[2] - j[1]))
			end
		end)
	end
end

------------------------------------------------------------------ periksa & muat di awal
function Suara.siapkan()
	local milik, bawaan = {}, {}
	local function catat(isi, tempat, nama)
		for _, S in baca(isi) or {} do
			for _, id in S.id do
				tempat[id] = tempat[id] and nama and tempat[id] .. ", " .. nama or nama or true
			end
		end
	end
	local B = Config.SuaraBawaan
	for nama, isi in Config.Suara do
		if not B.Umum[nama] then
			warn(`[SetanDuel] Config.Suara.{nama} tidak dikenal, cek ejaannya.`)
		end
		catat(isi, milik, nama)
	end
	for karakter, t in Config.SuaraKarakter do
		for nama, isi in t do
			if not (B[karakter] and B[karakter][nama]) then
				warn(`[SetanDuel] SuaraKarakter.{karakter}.{nama} tidak dikenal, cek ejaannya.`)
			end
			catat(isi, milik, karakter .. "." .. nama)
		end
	end
	for _, t in B do
		for _, isi in t do
			catat(isi, bawaan)
		end
	end
	local daftar = {}
	for _, kumpulan in { milik, bawaan } do
		for id in kumpulan do
			local s = Instance.new("Sound")
			s.Name = "Cek"
			s.SoundId = id
			s.Volume = 0
			s.Parent = SoundService
			table.insert(daftar, s)
		end
	end
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(daftar)
	end)
	-- status dari PreloadAsync tidak bisa dipercaya (ID rusak pun dianggap berhasil), jadi periksa suaranya langsung
	local batas = os.clock() + 12
	local siap
	repeat
		siap = 0
		for _, s in daftar do
			siap += s.IsLoaded and 1 or 0
		end
		if siap < #daftar then
			task.wait(0.4)
		end
	until siap == #daftar or os.clock() > batas
	for _, s in daftar do
		local id = s.SoundId
		if s.IsLoaded then
			s:Destroy()
		else
			gagal[id] = true
			warn(milik[id] and `[SetanDuel] Suara {milik[id]} ({id}) gagal dimuat. Dipakai suara bawaan.` or `[SetanDuel] Suara bawaan {id} gagal dimuat.`)
			s.Loaded:Once(function() -- ternyata cuma lambat: pakai lagi
				gagal[id] = nil
				table.clear(simpan)
				s:Destroy()
			end)
		end
	end
	table.clear(simpan)
	if RunService:IsStudio() then
		print(`[SetanDuel] Suara: {siap} siap, {#daftar - siap} gagal.`)
	end
end

return Suara
