--!nonstrict
--[[
	SKILL SKIN — efek khas tiap skin. Waktu dan kekuatannya sama dengan karakter aslinya; yang berbeda hanya yang terlihat.
	Baku  = menggantikan efek karakter asli sepenuhnya.
	Tambah = ditumpuk di atas efek karakter asli (yang warnanya sudah ikut Aura skin).
	Kena  = percikan tambahan di titik kena.
	Isi satu baris: { p, fungsi(s) }  — p = 1 tepat saat pukulan pertama, 2 pukulan kedua, dan seterusnya.
]]
local Efek = require(script.Parent.Efek)
local Slot = require(script.Parent.Slot)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local PUTIH = Color3.new(1, 1, 1)
local ASAP, NYALA = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/fire_main.dds"

return function(B) -- B = alat bantu dari Skill.luau
	local EMAS = rgb(255, 200, 74)
	-------------------------------------------------------------- bahan
	local function asap(pos, warna, n, besar, laju)
		Efek.semburan(pos, { tekstur = ASAP, umur = 1, laju = laju or 9, sebar = 180, besar = (besar or 1), akhir = (besar or 1) * 3.2, tembus = 0.42, warna = warna, jumlah = n, jatuh = 2, terang = 0, pengaruh = 0.7 })
	end
	local function kobar(pos, n, arah, laju)
		Efek.semburan(pos, { arah = arah, tekstur = NYALA, umur = 0.6, laju = laju or 11, sebar = arah and 26 or 180, besar = 1.5, akhir = 0.3, tembus = 0.1, warna = rgb(255, 128, 44), jumlah = n, jatuh = 8, hambat = 3 })
		Efek.semburan(pos, { arah = arah, umur = 0.9, laju = (laju or 11) * 1.5, sebar = arah and 34 or 180, besar = 0.26, warna = rgb(255, 206, 110), jumlah = n, jatuh = 3, hambat = 3 })
	end
	local function salju(pos, n, laju)
		Efek.semburan(pos, { umur = 1.5, laju = laju or 15, sebar = 180, besar = 0.3, akhir = 0.22, warna = rgb(240, 248, 255), jumlah = n, jatuh = -7, hambat = 3, terang = 0.55, pengaruh = 0.3 })
		Efek.semburan(pos, { tekstur = ASAP, umur = 0.8, laju = 8, sebar = 180, besar = 0.8, akhir = 2.8, tembus = 0.66, warna = rgb(224, 236, 248), jumlah = math.ceil(n / 5), jatuh = 1, terang = 0.3, pengaruh = 0.5 })
	end
	local function kaki(s)
		return s:lantai() + V3(0, 0.6, 0)
	end
	local function tangan(s)
		return s:telapak("RightHand").Position
	end

	-------------------------------------------------------------- AKANG RUNGKAD
	local function lantaiDepan(s, jauh, samping) -- titik di lantai, terhadap badan
		local h = s:depan()
		local k = h:Cross(V3(0, 1, 0))
		return s:lantai() + h * jauh + k * (samping or 0)
	end
	local function menghadap(pos, ke)
		local d = (ke - pos) * V3(1, 0, 1)
		return CFrame.lookAlong(pos, d.Magnitude > 0.1 and d.Unit or V3(0, 0, -1))
	end
	local function pasang(s, m) -- satu mesin per petarung; yang lama dibereskan
		if s.slot then
			s.slot:tutup()
		end
		s.slot = m
	end
	local function henti(i)
		return function(s)
			if s.slot then
				s.slot:henti(i)
			end
		end
	end
	local function koin(pos, n, kuat, arah, s)
		B.koin(pos, n, kuat, arah, s:lantai().Y + 0.2)
		B.kilau(pos, math.ceil(n * 1.2), 16)
	end
	local JawaraSlot = {
		Ringan3 = { { 0.98, function(s) koin(s:sasaran(), 4, 0.7, nil, s) end } },
		Berat = {
			{ 0.06, function(s) -- tiga gulungan muncul di atas kepala
				pasang(s, Slot.melayang(function()
					return s.w.dasar.Position + V3(0, 4.7, 0)
				end, { "🍒", "🍒", "🍒" }))
				s.slot:tarik()
			end },
			{ 0.4, henti(1) }, { 0.62, henti(2) }, { 0.84, henti(3) },
			{ 0.97, function(s)
				local a = tangan(s)
				B.maju(a, s:depan(), 6, s.K.Aura, 0.34, 5.4)
				B.koin(a, 14, 0.7, s:depan() * 20 + V3(0, 3, 0), s:lantai().Y + 0.2)
				Efek.semburan(a, { arah = s:depan(), umur = 0.45, laju = 44, sebar = 24, besar = 0.45, warna = EMAS, jumlah = 22 })
				Efek.suara("KoinTumpah", a, 0.8, s.nama)
				B.lampu(a, EMAS, 6, 16, 0.3)
			end },
		},
		Jurus = {
			{ 0.04, function(s) -- mesin naik dari tanah di sebelahnya, serong supaya layarnya terlihat pemain
				local p = lantaiDepan(s, 3.4, 4.2)
				pasang(s, Slot.mesin({ cf = menghadap(p, lantaiDepan(s, -5, 0)), skala = 0.94, hasil = { "7", "7", "7" }, lama = 4 }))
				Efek.debu(p, 1.1)
				Efek.suara("MesinMuncul", p, 0.8, s.nama)
			end },
			{ 0.3, function(s) if s.slot then s.slot:tarik() end end },
			{ 0.56, henti(1) }, { 0.72, henti(2) }, { 0.88, henti(3) },
			{ 0.95, function(s) -- 7 7 7: koin menyembur ke lawan
				if s.slot then
					local a = s.slot:mulut()
					local d = s:sasaran() - a
					koin(a, 26, 0.8, d.Unit * math.clamp(d.Magnitude * 2.4, 12, 30) + V3(0, 9, 0), s)
					Slot.tulisan(s.slot:titik() + V3(0, 3.4, 0), "7 7 7", rgb(255, 70, 70))
					B.lampu(a, EMAS, 8, 22, 0.5)
					Efek.suara("Jackpot", a, 0.9, s.nama)
				end
				Efek.debu(s:lantai(), 1)
			end },
			{ 1.94, function(s)
				if s.slot then
					koin(s.slot:mulut(), 22, 0.9, (s:sasaran() - s.slot:mulut()).Unit * 20 + V3(0, 10, 0), s)
				end
				koin(s:sasaran(), 16, 1.2, nil, s)
				Efek.gelombang(s:lantai() + s:depan() * 3, 7, EMAS, 0.5, 0.4)
				Efek.suara("KoinTumpah", s:sasaran(), 1, s.nama)
			end },
			{ 2.4, function(s) pasang(s, nil) end },
		},
		Ultimate = {
			{ 0.04, function(s) -- mesin besar di sampingnya, semua gulungan berputar liar
				local p = lantaiDepan(s, 1.6, 5)
				pasang(s, Slot.mesin({ cf = menghadap(p, lantaiDepan(s, -6.5, 0)), skala = 1.3, hasil = { "7", "7", "7" }, lama = 5 }))
				Efek.debu(p, 1.6)
				Efek.suara("MesinMuncul", p, 1, s.nama)
				B.cincin(s:lantai(), 6, s.K.Aura, 0.7)
			end },
			{ 0.26, function(s) if s.slot then s.slot:tarik() end; Efek.getar(0.35) end },
			{ 0.5, function(s) henti(1)(s); B.tiang(s:lantai(), EMAS, 0.6) end },
			{ 0.66, henti(2) },
			{ 0.86, function(s) -- gulungan terakhir masih berputar: jawabannya ditentukan pukulannya
				if s.slot then
					Slot.tulisan(s.slot:titik() + V3(0, 4.6, 0), "7  7  ?", rgb(255, 90, 70))
				end
				Efek.suara("Tuas", s.w.dasar.Position, 1, s.nama)
			end },
			{ 0.95, function(s)
				koin(tangan(s), 16, 0.8, s:depan() * 22 + V3(0, 4, 0), s)
				B.maju(tangan(s), s:depan(), 9, EMAS, 0.36, 7)
			end },
		},
		Sinema = {
			{ 0.02, function(s) -- rekaman jackpot milik pemilik game mengiringi seluruh adegan
				if s.rekamanJackpot == nil then
					local milik = rawget(Config.SuaraKarakter, s.nama)
					s.rekamanJackpot = milik ~= nil and (milik.JackpotUlti or "") ~= ""
				end
				if s.rekamanJackpot then
					Efek.suara("JackpotUlti", s:sasaran(), nil, s.nama)
				end
			end },
			{ 0.12, function(s) -- mesin raksasa jatuh dari langit, tepat di belakang lawan
				local l, t = s:lantai(), s:sasaran()
				local p = V3(t.X, l.Y, t.Z) + s:depan() * 3.4
				pasang(s, Slot.mesin({ cf = menghadap(p, l), skala = 1.38, hasil = { "7", "7", "7" }, langit = true, lama = 7 }))
				Efek.suara("MesinMuncul", p, 1.2, s.nama)
			end },
			{ 0.62, function(s) if s.slot then s.slot:tarik() end end },
			{ 1, function(s) henti(1)(s); koin(s:sasaran(), 8, 0.9, nil, s) end },
			{ 2, function(s) henti(2)(s); koin(s:sasaran(), 8, 0.9, nil, s) end },
			{ 3, function(s) -- 7 7 7: JACKPOT. Koin tumpah dari mesin dan dari langit
				henti(3)(s)
				local t = s:sasaran()
				if s.slot then
					Slot.tulisan(s.slot:titik() + V3(0, 4.8, 0), "JACKPOT!", EMAS)
					koin(s.slot:mulut(), 26, 1, -s:depan() * 12 + V3(0, 12, 0), s)
				end
				for i = 0, 2 do
					task.delay(i * 0.12, function()
						B.koin(t + V3(math.random() * 6 - 3, 11, math.random() * 6 - 3), 8, 0.5, nil, s:lantai().Y + 0.2)
					end)
				end
				Efek.gelombang(s:lantai() + s:depan() * 3, 9, EMAS, 0.6, 0.3)
				B.tiang(V3(t.X, s:lantai().Y, t.Z), EMAS, 0.9)
				B.lampu(t, EMAS, 9, 30, 0.7)
				if not s.rekamanJackpot then
					Efek.suara("JackpotUlti", t, 1, s.nama)
				end
			end },
			{ 3.665, function(s)
				if s.slot then
					s.slot:roboh(function() -- meledak jadi hujan koin
						local a = s:sasaran()
						local l = s:lantai()
						koin(V3(a.X, l.Y + 1, a.Z), 46, 2, nil, s)
						kobar(V3(a.X, l.Y + 0.8, a.Z), 18)
						asap(V3(a.X, l.Y + 1, a.Z), rgb(70, 50, 76), 12, 1.6, 14)
						Efek.gelombang(V3(a.X, l.Y + 0.1, a.Z), 13, EMAS, 0.7, 0.3)
						Efek.tanah(V3(a.X, l.Y, a.Z), 9, s.K.Aura)
						Slot.tulisan(V3(a.X, l.Y + 5.4, a.Z), "7 7 7", rgb(255, 70, 60))
						B.lampu(a, EMAS, 11, 34, 0.6)
						Efek.suara("Rungkad", a, 1.2, s.nama)
						Efek.getar(1)
					end)
				end
			end },
		},
		Menang = {
			{ 0.2, function(s) pasang(s, Slot.melayang(function() return s.w.dasar.Position + V3(0, 4.9, 0) end, { "7", "7", "7" })); s.slot:tarik() end },
			{ 0.4, henti(1) }, { 0.52, henti(2) }, { 0.66, function(s) henti(3)(s); koin(s.w.dasar.Position + V3(0, 4.6, 0), 22, 1, nil, s); Efek.suara("Jackpot", s.w.dasar.Position, 0.8, s.nama) end },
		},
	}

	-------------------------------------------------------------- tambahan untuk skin lain
	local Tambah = {
		UstadzSilat = {
			Ringan3 = { { 0.98, function(s) Efek.gelombang(s:lantai() + s:depan() * 2.6, 3.4, s.K.Aura, 0.4, 0.5); Efek.debu(s:lantai() + s:depan() * 2, 0.8) end } },
			Berat = { { 0.5, function(s) B.cincin(s:lantai(), 4, s.K.Aura, 0.5); Efek.debu(s:lantai(), 0.8) end }, { 0.98, function(s) kobar(tangan(s), 8, s:depan(), 26) end } },
			Jurus = { { 0.5, function(s) Efek.debu(s:lantai(), 1); B.cincin(s:lantai(), 5.5, s.K.Aura, 0.5) end } },
			Ultimate = { { 0.4, function(s) Efek.debu(s:lantai(), 1.4); Efek.getar(0.3) end }, { 0.96, function(s) kobar(tangan(s), 14, s:depan(), 34) end } },
			Sinema = { { 0.98, function(s) kobar(s:sasaran(), 8) end }, { 1.98, function(s) kobar(s:sasaran(), 18); Efek.tanah(s:lantai() + s:depan() * 3.4, 8, s.K.Aura) end } },
		},
		TuyulNinja = {
			Berat = { { 0.7, function(s) asap(kaki(s), rgb(60, 58, 70), 5, 0.7) end } },
			Jurus = { { 0.42, function(s) asap(kaki(s), rgb(48, 46, 58), 14, 1.4, 12) end }, { 0.99, function(s) asap(s.w.dasar.Position, rgb(48, 46, 58), 16, 1.5, 15); Efek.semburan(s.w.dasar.Position, { umur = 0.5, laju = 20, sebar = 180, besar = 0.3, warna = s.K.Aura, jumlah = 16, jatuh = -4 }) end } },
			Ultimate = { { 0.6, function(s) asap(kaki(s), rgb(40, 38, 50), 18, 1.6, 13) end }, { 0.95, function(s) B.cakar(s:sasaran(), s.K.Aura:Lerp(PUTIH, 0.5), 5.4) end } },
			Sinema = { { 1, function(s) B.cakar(s:sasaran(), PUTIH, 4.8) end }, { 2, function(s) B.cakar(s:sasaran(), PUTIH, 4.8, true) end }, { 3, function(s) B.cakar(s:sasaran(), s.K.Aura:Lerp(PUTIH, 0.4), 5.6) end }, { 4, function(s) B.cakar(s:sasaran(), PUTIH, 5, true) end }, { 4.5, function(s) asap(s:badan(), rgb(40, 38, 50), 12, 1.3, 10) end }, { 4.99, function(s) B.cakar(s:sasaran(), s.K.Aura:Lerp(PUTIH, 0.4), 8) end } },
			Menang = { { 0.3, function(s) asap(kaki(s), rgb(60, 58, 70), 12, 1.2, 8) end } },
		},
		EmakMatic = { -- motor matic: asap knalpot, lampu sein berkedip, lampu depan
			Berat = { { 0.24, function(s) asap(kaki(s), rgb(176, 176, 182), 10, 1.1, 10) end }, { 0.5, function(s) asap(kaki(s), rgb(176, 176, 182), 8, 1, 9); B.lampu(s:sendi("LeftHand").Position, rgb(255, 168, 40), 6, 12, 0.22) end }, { 0.98, function(s) asap(kaki(s), rgb(176, 176, 182), 10, 1.2, 12) end } },
			Jurus = { { 0.5, function(s) B.lampu(s:sendi("LeftHand").Position, rgb(255, 168, 40), 6, 12, 0.18) end }, { 0.7, function(s) B.lampu(s:sendi("LeftHand").Position, rgb(255, 168, 40), 6, 12, 0.18) end } },
			Ultimate = { { 0.5, function(s) asap(kaki(s), rgb(176, 176, 182), 14, 1.3, 12) end }, { 0.96, function(s) B.lampu(s:sasaran(), rgb(255, 244, 206), 8, 22, 0.3) end } },
			Sinema = { { 1, function(s) asap(s:tanah() + V3(0, 1, 0), rgb(176, 176, 182), 12, 1.8, 16) end }, { 3.98, function(s) B.lampu(s:sasaran(), rgb(255, 244, 206), 12, 40, 0.4); asap(s:tanah() + V3(0, 1, 0), rgb(176, 176, 182), 16, 2, 20) end } },
			Menang = { { 0.5, function(s) asap(kaki(s), rgb(176, 176, 182), 12, 1.2, 8) end } },
		},
		TungTungPromax = {
			Berat = { { 0.98, function(s) B.kilau(s:lantai() + s:depan() * 3 + V3(0, 0.6, 0), 18, 18) end } },
			Jurus = { { 0.98, function(s) B.kilau(s:lantai() + s:depan() * 3 + V3(0, 0.6, 0), 12, 15) end }, { 1.98, function(s) B.kilau(s:lantai() + s:depan() * 3 + V3(0, 0.6, 0), 12, 15) end }, { 2.98, function(s) B.kilau(s:lantai() + s:depan() * 3 + V3(0, 0.6, 0), 26, 22); B.tiang(s:lantai() + s:depan() * 3, EMAS, 0.5) end } },
			Ultimate = { { 0.46, function(s) B.tiang(s:lantai(), EMAS, 0.7); B.kilau(kaki(s), 16, 12) end } },
			Sinema = { { 0.98, function(s) B.kilau(s:sasaran(), 16, 18) end }, { 1.98, function(s) B.kilau(s:sasaran(), 16, 18) end }, { 2.98, function(s) B.kilau(s:sasaran(), 16, 18) end }, { 3.98, function(s) B.kilau(s:sasaran(), 20, 20) end }, { 4.98, function(s) B.kilau(s:sasaran(), 34, 26); B.tiang(s:lantai() + s:depan() * 4, EMAS, 0.7) end } },
			Menang = { { 0.54, function(s) B.tiang(s:lantai(), EMAS, 1.2); B.kilau(s.w.dasar.Position, 24, 14) end } },
		},
		GenderuwoNatal = {
			Ringan3 = { { 0.98, function(s) salju(s:sasaran(), 10) end } },
			Berat = { { 0.98, function(s) salju(s:lantai() + s:depan() * 3 + V3(0, 0.8, 0), 24, 20) end } },
			Jurus = { { 0.5, function(s) salju(s.w.dasar.Position + V3(0, 2, 0), 12, 8) end }, { 0.98, function(s) salju(s:lantai() + V3(0, 1, 0), 40, 28); Efek.gelombang(s:lantai() + V3(0, 0.1, 0), 10, rgb(220, 240, 255), 0.6, 0.45) end } },
			Ultimate = { { 0.3, function(s) salju(s.w.dasar.Position + V3(0, 3, 0), 24, 10) end }, { 0.96, function(s) salju(s:sasaran(), 24, 20) end } },
			Sinema = { { 0.98, function(s) salju(s:sasaran(), 16) end }, { 1.98, function(s) salju(s:sasaran(), 20, 20) end }, { 2.98, function(s) salju(s:sasaran(), 40, 28) end } },
			Menang = { { 0.3, function(s) salju(s.w.dasar.Position + V3(0, 6, 0), 40, 9) end } },
		},
		PocongRacing = {
			Ringan3 = { { 0.9, function(s) kobar(kaki(s), 6, -s:depan(), 14) end } },
			Berat = { { 0.7, function(s) kobar(kaki(s) - s:depan(), 14, -s:depan(), 26); asap(kaki(s) - s:depan(), rgb(170, 170, 176), 8, 1.1, 10) end }, { 0.98, function(s) B.maju(s.w.dasar.Position, s:depan(), 7, s.K.Aura, 0.3, 5) end } },
			Jurus = { { 0.4, function(s) asap(kaki(s), rgb(180, 180, 186), 14, 1.4, 12); Efek.debu(s:lantai(), 1) end }, { 0.92, function(s) kobar(kaki(s), 14) end } },
			Ultimate = { { 0.2, function(s) asap(kaki(s), rgb(170, 170, 178), 16, 1.5, 12) end }, { 0.92, function(s) kobar(kaki(s), 20) end } },
			Sinema = { { 0.98, function(s) kobar(s:sasaran(), 10) end }, { 2.98, function(s) kobar(s:sasaran(), 10) end }, { 3.98, function(s) kobar(s:sasaran(), 10) end }, { 4.6, function(s) kobar(s:badan(), 12, V3(0, 1, 0), 22) end }, { 4.98, function(s) kobar(s:sasaran(), 24) end } },
			Menang = { { 0.3, function(s) for _, x in { -1.4, 1.4 } do kobar(kaki(s) + s:depan():Cross(V3(0, 1, 0)) * x, 14, V3(0, 1, 0), 18) end end } },
		},
		PocongGosong = {
			Ringan3 = { { 0.98, function(s) kobar(s:sasaran(), 6) end } },
			Berat = { { 0.98, function(s) kobar(s:lantai() + s:depan() * 3 + V3(0, 0.6, 0), 18); asap(s:sasaran(), rgb(34, 28, 28), 6, 1) end } },
			Jurus = { { 0.4, function(s) kobar(kaki(s), 10) end }, { 0.96, function(s) kobar(s:lantai() + s:depan() * 2 + V3(0, 0.6, 0), 24, V3(0, 1, 0), 24) end } },
			Ultimate = { { 0.3, function(s) kobar(kaki(s), 16); asap(kaki(s), rgb(30, 24, 24), 10, 1.3) end }, { 0.95, function(s) B.tiang(s:lantai(), rgb(255, 110, 36), 0.6); kobar(kaki(s), 24, V3(0, 1, 0), 26) end } },
			Sinema = { { 0.98, function(s) kobar(s:sasaran(), 12) end }, { 2.98, function(s) kobar(s:sasaran(), 12) end }, { 3.98, function(s) kobar(s:sasaran(), 12) end }, { 4.98, function(s) kobar(s:sasaran(), 26); asap(s:sasaran(), rgb(30, 24, 24), 10, 1.4, 12) end } },
			Menang = { { 0.4, function(s) kobar(kaki(s), 26, V3(0, 1, 0), 20) end } },
		},
		KuntilanakHitam = {
			Ringan3 = { { 0.98, function(s) asap(s:sasaran(), rgb(24, 14, 26), 5, 0.8) end } },
			Berat = { { 0.97, function(s) B.cakar(tangan(s) + s:depan() * 2, s.K.Aura, 4.8); asap(tangan(s), rgb(24, 14, 26), 8, 0.9, 12) end } },
			Jurus = { { 0.4, function(s) B.cincin(s:lantai(), 5, s.K.Aura, 0.6); asap(kaki(s), rgb(20, 12, 22), 12, 1.4) end }, { 0.96, function(s)
				local a = s:mulut().Position
				B.maju(a, s:depan(), 10, s.K.Aura, 0.45, 6)
				Efek.semburan(a, { arah = s:depan(), tekstur = ASAP, umur = 0.8, laju = 42, sebar = 24, besar = 1, akhir = 4, tembus = 0.35, warna = rgb(22, 12, 24), jumlah = 18, hambat = 3, jatuh = 1, terang = 0, pengaruh = 0.5 })
				B.lampu(a, s.K.Aura, 7, 22, 0.45)
			end } },
			Ultimate = { { 0.2, function(s) asap(kaki(s), rgb(16, 10, 18), 18, 1.8, 12); B.tiang(s:lantai(), s.K.Aura, 0.8) end }, { 0.95, function(s) B.cakar(s:sasaran(), s.K.Aura, 6.4) end } },
			Sinema = { { 0.98, function(s) B.cakar(s:sasaran(), s.K.Aura, 5) end }, { 1.98, function(s) B.cakar(s:sasaran(), s.K.Aura, 5, true) end }, { 2.98, function(s) B.cakar(s:sasaran(), PUTIH, 5.8) end }, { 3.97, function(s) asap(s:sasaran(), rgb(16, 10, 18), 22, 2, 18); Efek.gelombang(s:lantai() + s:depan() * 3, 11, s.K.Aura, 0.7, 0.4) end } },
			Menang = { { 0.35, function(s) asap(kaki(s), rgb(20, 12, 22), 20, 1.8, 10) end } },
		},
		DukunBanaspati = {
			Berat = { { 0.98, function(s) kobar(s:mulut().Position, 20, s:depan(), 38) end } },
			Jurus = { { 0.4, function(s) kobar(s:telapak("LeftHand").Position, 5, nil, 6) end }, { 1, function(s) kobar(s:telapak("LeftHand").Position, 10, nil, 12) end } },
			Ultimate = { { 0.14, function(s) B.tiang(s:lantai(), s.K.Aura, 0.8); kobar(kaki(s), 16, V3(0, 1, 0), 16) end }, { 0.96, function(s) kobar(tangan(s), 16, s:depan(), 34) end } },
			Sinema = { { 0.98, function(s) kobar(s:sasaran(), 9) end }, { 1.98, function(s) kobar(s:sasaran(), 9) end }, { 2.98, function(s) kobar(s:sasaran(), 9) end }, { 3.98, function(s) kobar(s:sasaran(), 20) end } },
			Menang = { { 0.4, function(s) kobar(kaki(s), 24, V3(0, 1, 0), 18) end } },
		},
		ZeusHades = {
			Ringan3 = { { 0.99, function(s) kobar(s:lantai() + s:depan() * 3.2 + V3(0, 0.5, 0), 8) end } },
			Jurus = { { 0.98, function(s) kobar(s:sasaran() - V3(0, 2, 0), 12) end }, { 1.98, function(s) kobar(s:sasaran() - V3(0, 2, 0), 12) end } },
			Ultimate = { { 0.5, function(s) kobar(kaki(s), 20, V3(0, 1, 0), 18) end }, { 0.98, function(s) for i = 1, 3 do kobar(s:lantai() + s:depan() * (i * 3) + V3(0, 0.6, 0), 9) end end } },
			Sinema = { { 3.98, function(s) kobar(s:sasaran() - V3(0, 2, 0), 34, nil, 22) end } },
			Menang = { { 0.4, function(s) kobar(kaki(s), 24, V3(0, 1, 0), 18) end } },
		},
	}

	local Kena = {
		JawaraSlot = function(t) B.koin(t, 4, 0.7); B.kilau(t, 6, 12) end,
		TungTungPromax = function(t) B.kilau(t, 6, 12) end,
		GenderuwoNatal = function(t) salju(t, 7, 10) end,
		PocongRacing = function(t) kobar(t, 3) end,
		PocongGosong = function(t) kobar(t, 5) end,
		KuntilanakHitam = function(t) asap(t, rgb(24, 14, 26), 3, 0.7) end,
		DukunBanaspati = function(t) kobar(t, 3) end,
		ZeusHades = function(t) kobar(t, 3) end,
		UstadzSilat = function(t) Efek.semburan(t, { umur = 0.4, laju = 16, sebar = 180, besar = 0.28, warna = rgb(255, 110, 70), jumlah = 8, jatuh = -4 }) end,
	}
	return { Baku = { JawaraSlot = JawaraSlot }, Tambah = Tambah, Kena = Kena }
end
