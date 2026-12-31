--!nonstrict
--[[
	PENUTUP — efek khas adegan penutup ultimate tiap karakter, dan benda yang bergerak terus selama adegannya:
	keris Dukun yang menari, kilat di belakang Tuyul, cakar Kuntilanak, pita di belakang badan yang terbang.
	Sinema = daftar { p, fungsi(s) }: p = 1 tepat di hantaman ke-1, 2 di hantaman ke-2, dan seterusnya (geraknya di Pose, X.Penutup).
	Langkah = dipanggil tiap frame dari Skill:langkah. Panggung besar (alam sahur, awan, naga, pesawat) ada di Panggung.luau.
]]
local Efek = require(script.Parent.Efek)
local Gerakan = require(script.Parent.Gerakan)
local V3, CF, SUDUT, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local PUTIH, HITAM = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local ASAP = "rbxasset://textures/particles/smoke_main.dds"
local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end

return function(B) -- B = alat bantu dari Skill.luau
	-------------------------------------------------------------- bahan
	local function kepul(pos, warna, n, besar, laju, arah)
		Efek.semburan(pos, { arah = arah, tekstur = ASAP, umur = 0.9, laju = laju or 9, sebar = arah and 32 or 180, besar = besar or 1, akhir = (besar or 1) * 3, tembus = 0.5, warna = warna, jumlah = n, jatuh = 2, terang = 0.05, pengaruh = 0.7, hambat = 4 })
	end
	local function percik(pos, warna, n, laju, arah)
		Efek.semburan(pos, { arah = arah, umur = 0.5, laju = laju or 18, sebar = arah and 40 or 180, besar = 0.42, warna = warna, jumlah = n, jatuh = -12, hambat = 3 })
	end
	local function hantam(pos, r, warna, retak) -- badan atau pukulan menghantam tanah
		if r >= 7 then -- bongkahan tanah hanya untuk hantaman besar, supaya petarungnya tidak tertutup
			Efek.tanah(pos, r, warna)
		else
			Efek.gelombang(pos + V3(0, 0.1, 0), r, warna, 0.5)
			Efek.debu(pos + V3(0, 0.4, 0), 0.7 + r * 0.2)
		end
		Gerakan.retak(pos, retak or r * 0.7, 3.4, warna:Lerp(rgb(255, 130, 50), 0.4))
		Efek.getar(math.min(0.35 + r * 0.09, 1.3))
	end
	-- pita cahaya di belakang badan yang melesat. -> fungsi(nyala)
	local function pita(s, daftar)
		local p = Instance.new("Part")
		p.Name = "PitaBadan"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		p.Size = V3(0.2, 0.2, 0.2)
		p.Parent = s.w.model
		local isi = {}
		for i, d in daftar do -- { y bawah, y atas, warna, warna ekor, lama, tembus }
			local a, b, t = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Trail")
			a.Position, b.Position = V3(0, d[1], 0), V3(0, d[2], 0)
			a.Parent, b.Parent = p, p
			t.Attachment0, t.Attachment1, t.FaceCamera, t.Lifetime, t.MinLength = a, b, true, d[5], 0.08
			t.LightEmission, t.LightInfluence, t.Brightness = 1, 0, 1.8
			t.Color = ColorSequence.new(d[3], d[4])
			t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, d[6]), NumberSequenceKeypoint.new(0.4, d[6] + (1 - d[6]) * 0.35), NumberSequenceKeypoint.new(1, 1) })
			t.WidthScale = NumberSequence.new(1, 0.35)
			t.Enabled = false
			t.Parent = p
			isi[i] = { a = a, b = b, t = t, d = d }
		end
		return function(nyala, goyang)
			if nyala then
				p.CFrame = CF(s:badan())
				if goyang then -- bergerigi seperti kilat
					for i, q in isi do
						local g = goyang * (math.random() - 0.5) * 2
						q.a.Position, q.b.Position = V3(0, q.d[1] + g, 0), V3(0, q.d[2] + g, 0)
					end
				end
			end
			if p:GetAttribute("Nyala") ~= nyala then
				p:SetAttribute("Nyala", nyala)
				for _, q in isi do
					q.t.Enabled = nyala
				end
			end
		end
	end
	local function lantaiLawan(s)
		local t = s:sasaran()
		return V3(t.X, s:lantai().Y, t.Z)
	end

	-------------------------------------------------------------- adegan
	local Sinema = {}
	Sinema.Pocong = {
		{ 0.16, function(s) hantam(s:tanah(), 3, s.K.Aura); kepul(s:tanah() + V3(0, 0.5, 0), rgb(104, 90, 76), 8, 1.1) end },
	}
	for i = 1, 5 do -- tanahnya menggembung mengejar kaki lawan
		table.insert(Sinema.Pocong, { 0.4 + i * 0.085, function(s)
			local a = s:lantai():Lerp(lantaiLawan(s), i / 5)
			Efek.debu(a + V3(0, 0.3, 0), 0.9 + i * 0.12)
			Efek.getar(0.12 + i * 0.05)
			percik(a + V3(0, 0.3, 0), s.K.Aura, 4, 9)
		end })
	end
	for _, x in {
		{ 0.94, function(s) -- meledak dari dalam tanah
			local a = lantaiLawan(s)
			Efek.suara("KuburMeledak", a, 1, s.nama)
			hantam(a, 7, s.K.Aura)
			Efek.semburan(a, { arah = Vector3.yAxis, tekstur = ASAP, umur = 1.1, laju = 34, sebar = 22, besar = 1.4, akhir = 4.6, tembus = 0.42, warna = rgb(98, 84, 68), jumlah = 18, terang = 0, pengaruh = 1, jatuh = -16, hambat = 3 })
			percik(a, s.K.Aura, 26, 40, Vector3.yAxis)
			B.lampu(a + V3(0, 2, 0), s.K.Aura, 9, 26, 0.5)
		end },
		{ 1.68, function(s) Efek.suara("Elak", s:badan(), 0.8, s.nama) end },
		{ 1.98, function(s) Efek.cincin(CFrame.lookAlong(s:sasaran(), s:depan()), 4, s.K.Aura, 0.35, 0.25) end },
		{ 2.96, function(s) Efek.cincin(CFrame.lookAlong(s:sasaran(), s:depan()), 5, s.K.Aura, 0.4, 0.2) end },
		{ 3.5, function(s) Efek.suara("Elak", s:badan(), 0.9, s.nama) end },
		{ 3.97, function(s) Efek.cincin(CF(s:sasaran()) * SUDUT(rad(90), 0, 0), 5, s.K.Aura, 0.4, 0.2) end },
		{ 4.55, function(s) Efek.suara("Elak", s:badan(), 1.2, s.nama); Efek.cincin(CF(s:badan()) * SUDUT(rad(90), 0, 0), 6, PUTIH:Lerp(s.K.Aura, 0.5), 0.4, 0.2) end },
		{ 4.98, function(s)
			local a = lantaiLawan(s)
			hantam(a, 11, s.K.Aura, 7)
			Efek.gelombang(a + V3(0, 0.12, 0), 16, s.K.Aura, 0.7, 0.3)
			kepul(a + V3(0, 1, 0), rgb(110, 98, 84), 16, 1.6, 24)
			B.lampu(a + V3(0, 3, 0), s.K.Aura, 10, 34, 0.5)
		end },
	} do
		table.insert(Sinema.Pocong, x)
	end

	local function sambaran(k, putar, besar)
		return { k - 0.03, function(s)
			local t = s:sasaran()
			B.cakar(t, s.K.Aura:Lerp(PUTIH, 0.35), besar, putar)
			kepul(t, s.K.Aura:Lerp(rgb(70, 60, 100), 0.5), 5, 0.8, 11)
			Efek.suara("Berat", t, 0.7, s.nama)
		end }
	end
	Sinema.Kuntilanak = {
		{ 0.2, function(s) Efek.suara("Melayang", s:badan(), 1, s.nama); kepul(s:tanah() + V3(0, 0.6, 0), s.K.Aura:Lerp(rgb(60, 50, 90), 0.5), 10, 1.3) end },
		{ 0.5, function(s) Efek.suara("Tawa", s:badan(), 0.45, s.nama) end },
		sambaran(1, false, 5), { 1.5, function(s) Efek.suara("Melayang", s:badan(), 0.8, s.nama) end },
		sambaran(2, true, 5), { 2.55, function(s) Efek.suara("Melayang", s:badan(), 0.8, s.nama) end },
		sambaran(3, false, 6), sambaran(3.04, true, 6),
		{ 3.2, function(s) Efek.suara("Tawa", s:badan() + V3(0, 1, 0), 1.2, s.nama) end },
	}
	for i = 0, 4 do -- riak tawanya
		table.insert(Sinema.Kuntilanak, { 3.26 + i * 0.1, function(s)
			local k = s:mulut()
			Efek.cincin(CFrame.lookAlong(k.Position, s:depan()), 2.4 + i * 0.5, s.K.Aura, 0.5, 0.45, s:depan() * 3)
			Efek.getar(0.16)
		end })
	end
	for _, x in {
		{ 3.86, function(s) Efek.suara("Jeritan", s:badan(), 1, s.nama) end }, sambaran(4, false, 8), sambaran(4.03, true, 9),
		{ 4.0, function(s)
			hantam(lantaiLawan(s), 8, s.K.Aura)
			for i = 0, 2 do
				Efek.cincin(CFrame.lookAlong(s:sasaran(), s:depan()), 6 - i, s.K.Aura, 0.45 + i * 0.1, 0.25 + i * 0.2, s:depan() * (2 + i * 2))
			end
			B.lampu(s:sasaran(), s.K.Aura, 9, 28, 0.5)
		end },
	} do
		table.insert(Sinema.Kuntilanak, x)
	end

	local function injak(k, r)
		return { k - 0.01, function(s)
			local a = lantaiLawan(s) - s:depan() * 1.2
			hantam(a, r, s.K.Aura, r)
			Efek.suara("JurusKena", a, 1, s.nama)
			kepul(a + V3(0, 0.6, 0), rgb(108, 94, 80), 9, 1.4, 18)
			Efek.zoom(5)
		end }
	end
	Sinema.Genderuwo = {
		{ 0.2, function(s) Efek.debu(s:tanah(), 1.2); Efek.suara("Auman", s:badan(), 0.6, s.nama) end },
		{ 0.44, function(s) hantam(lantaiLawan(s), 5, s.K.Aura) end },
		injak(1, 6), injak(2, 7.5),
		{ 2.26, function(s) Efek.debu(lantaiLawan(s), 1.4); Efek.getar(0.3) end },
		{ 2.46, function(s) Efek.suara("Auman", s:badan(), 0.8, s.nama) end },
		{ 2.6, function(s) hantam(s:tanah(), 4, s.K.Aura) end }, -- menjejak untuk melompat
		{ 2.88, function(s) B.maju(s:badan() + V3(0, 3, 0), (s:sasaran() - s:badan()).Unit, 7, s.K.Aura, 0.28, 7); Efek.suara("Ultimate", s:badan(), 0.8, s.nama) end },
		{ 3, function(s)
			local a = lantaiLawan(s)
			hantam(a, 12, s.K.Aura, 8)
			Efek.gelombang(a + V3(0, 0.12, 0), 18, rgb(255, 150, 80), 0.8, 0.25)
			kepul(a + V3(0, 1, 0), rgb(110, 96, 80), 20, 1.8, 26)
			percik(a + V3(0, 0.5, 0), rgb(255, 170, 90), 26, 32)
			B.lampu(a + V3(0, 3, 0), rgb(255, 150, 70), 11, 36, 0.5)
		end },
		{ 3.02, function(s) Efek.debu(s:tanah(), 1.8) end },
		{ 3.32, function(s) Efek.suara("Auman", s:badan(), 1.4, s.nama) end },
	}
	for i = 0, 4 do -- raungan kemenangan
		table.insert(Sinema.Genderuwo, { 3.34 + i * 0.07, function(s)
			local k = s:mulut()
			Efek.cincin(CFrame.lookAlong(k.Position, s:depan() + V3(0, 0.35, 0)), 4 + i, s.K.Aura, 0.5, 0.4, (s:depan() + V3(0, 0.35, 0)) * 5)
			Efek.getar(0.4)
		end })
	end

	local function gebuk(k, besar)
		return { k - 0.01, function(s)
			local t = s:sasaran()
			percik(t, rgb(255, 196, 120), math.floor(12 * besar), 22 * besar)
			Efek.cincin(CFrame.lookAlong(t, s:depan()), 3 * besar, rgb(255, 60, 40), 0.35, 0.25)
			Efek.suara("Ketuk", t, 0.9 * besar, s.nama)
		end }
	end
	Sinema.TungTung = {
		gebuk(1, 1), gebuk(2, 1), gebuk(3, 1.1), gebuk(4, 1.4),
		{ 4.22, function(s) hantam(s:tanah(), 3.4, rgb(255, 60, 40)); Efek.suara("Elak", s:badan(), 1, s.nama) end },
		gebuk(5, 2), { 5, function(s)
			local a = lantaiLawan(s)
			hantam(a, 12, rgb(255, 60, 40), 8)
			Efek.gelombang(a + V3(0, 0.15, 0), 18, rgb(255, 50, 36), 0.8, 0.2)
			kepul(a + V3(0, 1, 0), rgb(120, 60, 50), 14, 1.6, 22)
			B.lampu(a + V3(0, 3, 0), rgb(255, 70, 50), 11, 36, 0.6)
		end },
	}

	Sinema.Ustadz = {
		{ 0.86, function(s) B.kumpul(s) end },
		{ 0.97, function(s) B.tiang(lantaiLawan(s), s.nama == s.asli and rgb(255, 196, 132) or s.K.Aura, 0.9) end },
		{ 1.4, function(s) B.kumpul(s) end }, { 1.7, function(s) B.kumpul(s) end },
		{ 1.95, function(s)
			local w = s.nama == s.asli and rgb(255, 196, 132) or s.K.Aura
			B.maju(s:telapak("RightHand").Position:Lerp(s:telapak("LeftHand").Position, 0.5), s:depan(), 12, w, 0.42, 9)
			B.tiang(lantaiLawan(s), w, 1.1)
			B.lampu(s:sasaran(), w, 10, 34, 0.6)
		end },
	}

	Sinema.Dukun = {
		{ 0.1, function(s) kepul(s:lantai() + V3(0, 1, 0), s.K.Aura:Lerp(rgb(30, 10, 34), 0.55), 14, 1.4); B.cincin(s:lantai(), 6, s.K.Aura, 0.8); Efek.suara("Tawa", s:badan(), 0.7, s.nama) end },
		{ 0.4, function(s) B.cincin(s:lantai(), 4, s.K.Aura:Lerp(HITAM, 0.4), 0.7) end },
		{ 0.98, function(s) percik(s:sasaran(), s.K.Aura, 12, 18) end }, { 1.98, function(s) percik(s:sasaran(), s.K.Aura, 14, 20) end }, { 2.98, function(s) percik(s:sasaran(), s.K.Aura, 18, 24) end },
		{ 3.3, function(s) kepul(s:lantai() + V3(0, 1, 0), s.K.Aura:Lerp(rgb(30, 10, 34), 0.5), 12, 1.4); Efek.suara("Tawa", s:badan(), 1, s.nama) end },
		{ 3.62, function(s) -- kelimanya menyatu jadi satu keris raksasa
			local a = s:badan() + V3(0, 7.5, 0)
			percik(a, s.K.Aura:Lerp(PUTIH, 0.3), 26, 24)
			Efek.cincin(CFrame.lookAlong(a, s:depan()), 7, s.K.Aura, 0.5, 0.2)
			B.lampu(a, s.K.Aura, 9, 30, 0.6)
			Efek.suara("UltimateLepas", a, 1, s.nama)
			Efek.getar(0.6)
		end },
		{ 3.99, function(s)
			local a = lantaiLawan(s)
			hantam(a, 11, s.K.Aura, 7)
			Efek.gelombang(a + V3(0, 0.12, 0), 16, s.K.Aura, 0.8, 0.25)
			kepul(a + V3(0, 1, 0), s.K.Aura:Lerp(rgb(30, 10, 34), 0.5), 18, 1.7, 22)
			percik(a + V3(0, 1, 0), rgb(236, 88, 142), 26, 26)
			B.lampu(a + V3(0, 3, 0), s.K.Aura, 11, 34, 0.6)
		end },
	}

	local EMASKILAT = rgb(255, 214, 90)
	local function kuras(k, n)
		return { k - 0.01, function(s)
			B.koin(s:sasaran(), n, 1, nil, s:lantai().Y + 0.2)
			B.kilau(s:sasaran(), 10)
			Efek.petir(s:sasaran() + V3(2, 2, 1), s:sasaran() - V3(2, 1.5, 1), EMASKILAT, 0.12, 0.2, 1)
		end }
	end
	Sinema.Tuyul = {
		{ 0.2, function(s) B.cincin(s:tanah(), 4, EMASKILAT, 0.4); Efek.suara("Tawa", s:badan(), 0.8, s.nama) end },
		{ 0.36, function(s) hantam(s:tanah(), 3, EMASKILAT); Efek.suara("Elak", s:badan(), 1.3, s.nama) end },
		kuras(1, 6), { 1.5, function(s) Efek.suara("Elak", s:badan(), 0.9, s.nama) end }, kuras(2, 6), { 2.5, function(s) Efek.suara("Elak", s:badan(), 1, s.nama) end }, kuras(3, 7), { 3.5, function(s) Efek.suara("Elak", s:badan(), 1.1, s.nama) end }, kuras(4, 8),
		{ 4.46, function(s) Efek.debu(s:tanah(), 1.6); Efek.getar(0.3) end },
		{ 4.56, function(s) -- mengumpulkan tenaga
			for _ = 1, 4 do
				Efek.petir(s:badan(), s:badan() + V3(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5) * 6, EMASKILAT, 0.09, 0.26, 0)
			end
			B.lampu(s:badan(), EMASKILAT, 7, 20, 0.5)
			Efek.suara("Koin", s:badan(), 0.8, s.nama)
		end },
		{ 4.7, function(s) hantam(s:tanah(), 4, EMASKILAT); Efek.suara("Elak", s:badan(), 1.5, s.nama) end },
		{ 5, function(s) -- menembus lawan: dentuman dan kantong koin pecah
			local t, a = s:sasaran(), lantaiLawan(s)
			Efek.cincin(CFrame.lookAlong(t, s:depan()), 8, PUTIH, 0.45, 0.15, s:depan() * 4)
			Efek.cincin(CFrame.lookAlong(t, s:depan()), 5, EMASKILAT, 0.6, 0.2, s:depan() * 9)
			for _ = 1, 4 do
				Efek.petir(t, t + V3(math.random() - 0.5, math.random() - 0.3, math.random() - 0.5) * 11, EMASKILAT, 0.13, 0.3, 1)
			end
			hantam(a, 9, EMASKILAT)
			B.koin(t, 30, 1.8, nil, a.Y + 0.2)
			B.kilau(t, 34, 30)
			B.lampu(t, EMASKILAT, 11, 34, 0.5)
		end },
		{ 5.3, function(s) Efek.debu(s:tanah(), 1.5) end },
	}

	Sinema.Zeus = {
		{ 0.1, function(s) Efek.suara("Setrum", s:badan(), 1, s.nama) end },
	}
	for _, p in { 0.26, 0.4, 0.55, 3.35 } do
		table.insert(Sinema.Zeus, { p, function(s)
			for _, j in { "RightHand", "LeftHand" } do
				local a = s:telapak(j).Position
				Efek.petir(a + V3(0, 15, 0), a, p > 3 and s.K.Emas or s.K.Aura, 0.15, 0.32, 2)
			end
			B.lampu(s:badan(), s.K.Aura, 8, 26, 0.5)
			Efek.suara("Guntur", s:badan(), 0.8, s.nama)
		end })
	end
	for _, p in { 0.7, 0.86, 1.5, 2.5, 3.6, 3.75 } do
		table.insert(Sinema.Zeus, { p, function(s) B.aliran(s, "RightHand", 2); B.aliran(s, "LeftHand", 2) end })
	end
	table.insert(Sinema.Zeus, { 3.99, function(s)
		local a = lantaiLawan(s)
		hantam(a, 13, s.K.Aura, 8)
		Efek.gelombang(a + V3(0, 0.12, 0), 20, s.K.Aura, 0.9, 0.2)
		for i = 1, Efek.padat < 0.6 and 3 or 6 do -- petir menyambar melingkar
			local q = a + V3(cos(i) * 7, 0.1, sin(i) * 7)
			task.delay(i * 0.05, Efek.petir, q + V3(0, 24, 0), q, s.K.Aura, 0.14, 0.3, 1)
		end
	end })

	Sinema.Rasdi = { -- pukulan ke-1, 2, 3 = digebuk. Pesawat dan rudalnya di Panggung.luau
		{ 2.98, function(s) B.maju(s:telapak("RightHand").Position, s:depan() + V3(0, 0.6, 0), 5, s.K.Aura, 0.35, 5) end },
		{ 3.3, function(s) B.cincin(s:lantai(), 6, s.K.Aura, 0.7) end },
	}

	-------------------------------------------------------------- yang bergerak terus
	local Langkah = {}
	local CEPAT = 16 -- pita badan hanya menyala kalau badannya memang melesat
	local function melesat(s, dt)
		local b = s:badan()
		local v = s.badanLalu and dt > 0 and (b - s.badanLalu).Magnitude / dt or 0
		s.badanLalu = b
		s.lajuBadan = (s.lajuBadan or 0) + (math.min(v, 90) - (s.lajuBadan or 0)) * 0.35
		return s.lajuBadan
	end
	function Langkah.Pocong(s, id, _, dt)
		if id == "Sinema" then
			s.pitaBadan = s.pitaBadan or pita(s, { { -2.2, 2.4, PUTIH:Lerp(s.K.Aura, 0.5), s.K.Aura, 0.3, 0.62 }, { -0.4, 0.5, PUTIH, s.K.Aura, 0.42, 0.3 } })
			s.pitaBadan(melesat(s, dt) > CEPAT)
		elseif s.pitaBadan then
			s.pitaBadan(false)
			s.badanLalu = nil
		end
	end

	-- KUNTILANAK: kuku panjang memanjang dari jarinya saat menyerang
	local function kuku(s)
		local isi = {}
		local n = Efek.padat < 0.6 and 3 or 4
		for _, j in { "RightHand", "LeftHand" } do
			for i = 1, n do
				for r = 1, 2 do -- dua ruas: pangkal dan ujung yang melengkung
					local p = Instance.new(r == 2 and "WedgePart" or "Part")
					p.Name = "AlatKuku"
					p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
					p.Material, p.Color = Enum.Material.SmoothPlastic, r == 1 and rgb(196, 186, 178) or rgb(236, 226, 216):Lerp(s.K.Aura, 0.35)
					p.Reflectance = 0.12
					p.CFrame = CF(0, -500, 0)
					p.Parent = s.w.model
					table.insert(isi, { p = p, j = j, x = (i - (n + 1) / 2) * 0.17, r = r, l = 1 - 0.16 * math.abs(i - (n + 1) / 2) })
				end
			end
		end
		return function(panjang)
			for _, k in isi do
				if panjang <= 0.02 then
					k.p.CFrame = CF(0, -500, 0)
				else
					local l = 0.62 * k.l * panjang
					local dasar = s:telapak(k.j) * CF(k.x, -s.genggam * 0.75, -0.06) * SUDUT(rad(14), 0, k.x * 0.9)
					if k.r == 1 then
						k.p.Size = V3(0.09, l, 0.11)
						k.p.CFrame = dasar * CF(0, -l / 2, 0)
					else -- ujung lancip, menekuk ke dalam
						k.p.Size = V3(0.08, l * 1.15, 0.11)
						k.p.CFrame = dasar * CF(0, -l, 0) * SUDUT(rad(20), 0, 0) * CF(0, -l * 0.55, 0) * SUDUT(pi, 0, 0)
					end
				end
			end
		end
	end
	local MENCAKAR = { Ringan1 = true, Ringan2 = true, Ringan3 = true, Berat = true, Ultimate = true, Sinema = true, Eksekusi = true }
	function Langkah.Kuntilanak(s, id, p, dt)
		local n = 0
		if id and MENCAKAR[id] and s.w.transparan < 0.5 then
			local akhir = #s.w.gerak.aksi.tonggak - 1
			n = halus(0.05, 0.4, p) * (1 - halus(akhir + 0.45, akhir + 0.9, p)) * (id == "Sinema" and 1.5 - 0.9 * halus(3.05, 3.2, p) * (1 - halus(3.7, 3.82, p)) or 1) -- memendek saat menutup mulut sambil tertawa
		end
		if n > 0 or s.kukuKini then
			s.kuku = s.kuku or kuku(s)
			s.kuku(n)
			s.kukuKini = n > 0
		end
		if id == "Sinema" then
			s.pitaBadan = s.pitaBadan or pita(s, { { -1.8, 2, s.K.Aura:Lerp(PUTIH, 0.3), s.K.Aura:Lerp(HITAM, 0.4), 0.42, 0.66 } })
			s.pitaBadan(melesat(s, dt) > CEPAT)
			s.asapT = (s.asapT or 0) - dt
			if s.asapT <= 0 and s.lajuBadan > CEPAT then
				s.asapT = 0.07
				kepul(s:badan() - V3(0, 1, 0), s.K.Aura:Lerp(rgb(64, 54, 96), 0.55), 2, 0.9, 2)
			end
		elseif s.pitaBadan then
			s.pitaBadan(false)
			s.badanLalu = nil
		end
	end

	-- TUYUL: kilat emas mengekor di belakangnya
	function Langkah.Tuyul(s, id, p, dt)
		if id == "Sinema" and p > 0.3 and p < 5.95 then
			s.pitaBadan = s.pitaBadan or pita(s, { { -1.3, 1.5, s.K.Aura, s.K.Aura, 0.34, 0.6 }, { 0.5, 0.78, rgb(255, 250, 214), EMASKILAT, 0.5, 0.05 }, { -0.3, -0.05, rgb(255, 250, 214), EMASKILAT, 0.44, 0.1 }, { -1.0, -0.8, rgb(255, 250, 214), s.K.Aura, 0.38, 0.15 } })
			local laju = melesat(s, dt)
			s.pitaBadan(laju > CEPAT, 0.34)
			s.kilatT = (s.kilatT or 0) - dt
			if s.kilatT <= 0 and laju > CEPAT then
				s.kilatT = Efek.padat < 0.6 and 0.12 or 0.055
				local b = s:badan()
				Efek.petir(b, b + V3(math.random() - 0.5, math.random() - 0.4, math.random() - 0.5) * 5, EMASKILAT, 0.06, 0.13, 0)
				Efek.debu(s:tanah() + V3(0, 0.2, 0), 0.42)
			end
		elseif s.pitaBadan then
			s.pitaBadan(false)
			s.badanLalu = nil
		end
	end

	-- DUKUN: lima keris yang menari di sekelilingnya, menyambar lewat lintasan melengkung, lalu menyatu jadi keris raksasa
	local JUMLAH = 5
	local REBAH = SUDUT(rad(-90), 0, 0) -- bilah keris (sumbu Y) menghadap arah terbang
	local SERANG = { { 1 }, { 2, 4 }, { 3, 5, 1 } } -- keris yang menyambar di hantaman ke-1, 2, 3
	local function siapkanKeris(s)
		s.tari = {}
		for i = 1, JUMLAH do
			local atur, part = B.alat("Keris", s.w.model, 1.3)
			local a, b, t = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Trail")
			a.Position, b.Position = V3(0, part.Size.Y * 0.42, 0), V3(0, -part.Size.Y * 0.1, 0)
			a.Parent, b.Parent = part, part
			t.Attachment0, t.Attachment1, t.FaceCamera, t.Lifetime, t.MinLength, t.LightEmission, t.LightInfluence, t.Brightness = a, b, true, 0.24, 0.05, 1, 0, 1.6
			t.Color = ColorSequence.new(s.K.Aura:Lerp(PUTIH, 0.55), s.K.Aura)
			t.Transparency, t.WidthScale, t.Enabled = NumberSequence.new(0.35, 1), NumberSequence.new(1, 0.1), false
			t.Parent = part
			s.tari[i] = { atur = atur, jejak = t, pos = nil, arah = nil }
		end
		s.raksasa = B.alat("Keris", s.w.model, 6)
	end
	local function simpanKeris(s)
		if s.tari and s.tariNyala then
			s.tariNyala = false
			for _, k in s.tari do
				k.atur(nil)
				k.jejak.Enabled, k.pos = false, nil
			end
			s.raksasa(nil)
		end
	end
	function Langkah.Dukun(s, id, p, dt)
		local sinema = id == "Sinema"
		if not (sinema and p < 4.95 or id == "Ultimate" and p < 1.7) then
			simpanKeris(s)
			return
		end
		if not s.tari then
			siapkanKeris(s)
		end
		s.tariNyala = true
		local aksi = s.w.gerak.aksi
		local t, T = aksi.t, aksi.tonggak
		local pusat, tuju, h = s:badan(), s:sasaran(), s:depan()
		local kanan = h:Cross(Vector3.yAxis)
		local kumpul = sinema and halus(3.15, 3.66, p) or 0 -- semuanya naik dan merapat di atas kepala
		for i, k in s.tari do
			local muncul = sinema and 1 - halus(3.6, 3.74, p) or halus(0.1 + i * 0.06, 0.4 + i * 0.06, p) * (1 - halus(1.25, 1.6, p))
			if muncul <= 0.01 or (id == "Ultimate" and i == 1 and p > 0.97) then -- keris ke-1 dilempar (digambar sebagai benda terbang)
				k.atur(nil)
				k.jejak.Enabled, k.pos = false, nil
			else
				-- mengitari badan di lingkaran yang miring dan bernapas
				local a = i / JUMLAH * 2 * pi + s.t * (1.5 + 7 * kumpul) + 0.3 * sin(s.t * 1.3 + i * 1.9)
				local r = (2.9 + 0.5 * sin(s.t * 1.9 + i * 1.7)) * (1 - 0.8 * kumpul) * (0.4 + 0.6 * muncul)
				local pos = pusat + V3(cos(a) * r, 1.7 + 0.9 * sin(a + s.t * 0.7) + 0.25 * sin(s.t * 3.1 + i * 2) + 5.6 * kumpul, sin(a) * r)
				local ke = V3(-sin(a), 0.5 * cos(a + s.t * 0.7) + 1.6 * kumpul, cos(a))
				local cepat = false
				if sinema then
					for n = 1, 3 do
						local urut = table.find(SERANG[n], i)
						local u = urut and t - T[n] - (urut - 1) * 0.045
						if u and u > -0.36 and u < 0.5 then -- menyambar: ditarik ke belakang, menembus lawan, lalu pulang memutar
							cepat = true
							local sisi = (urut % 2 == 1 and 1 or -1) * (n % 2 == 1 and 1 or -1)
							local function lintas(x)
								local dari = pusat + kanan * (3.4 * sisi) + V3(0, 3 + urut * 0.6, 0) - h * 1.5
								local tembus = tuju + h * 5 - kanan * (3.5 * sisi) + V3(0, 1.6, 0)
								if x < 0 then
									local v = 1 + x / 0.36
									local e = v * v * (1.4 - 0.4 * v)
									local mundur = dari - h * (1.6 * sin(pi * math.min(v * 1.6, 1)))
									return mundur:Lerp(tuju + kanan * (3 * sisi) * (1 - e) * e * 3, e)
								end
								local v = x / 0.5
								local w = 1 - v
								return tuju * (w * w * w) + tembus * (3 * w * w * v) + (tembus + V3(0, 5, 0) - h * 4 - kanan * (5 * sisi)) * (3 * w * v * v) + pos * (v * v * v)
							end
							local q = lintas(u)
							local d = lintas(math.min(u + 0.02, 0.499)) - q
							local campur = halus(-0.36, -0.22, u)
							pos = pos:Lerp(q, campur)
							ke = d.Magnitude > 0.01 and ke:Lerp(d.Unit, campur) or ke
						end
					end
				end
				-- arahnya menyusul halus, jadi bilahnya meliuk alih-alih berputar kaku
				ke = ke.Magnitude > 0.01 and ke.Unit or h
				k.arah = k.arah and k.pos and k.arah:Lerp(ke, 1 - math.exp(-(cepat and 30 or 9) * dt)) or ke
				if k.arah.Magnitude < 0.05 then
					k.arah = ke
				end
				k.pos = k.pos and k.pos:Lerp(pos, 1 - math.exp(-(cepat and 60 or 16) * dt)) or pos
				k.atur(CFrame.lookAlong(k.pos, k.arah.Unit) * REBAH * SUDUT(0, sin(s.t * 2.2 + i) * 0.5 + (cepat and t * 14 or 0), 0), 1 - muncul)
				k.jejak.Enabled = cepat or kumpul > 0.1
			end
		end
		-- keris raksasa: terbentuk di atas kepala, mengangkat, lalu menghunjam lawan
		if sinema and p > 3.58 then
			local bentuk = halus(3.58, 3.76, p)
			local u = math.clamp((p - 3.86) / 0.14, 0, 1)
			local tarik = halus(3.68, 3.86, p)
			local atas = pusat + V3(0, 9 + 6 * tarik, 0) - h * (2.5 * tarik)
			local dasar = V3(tuju.X, s:lantai().Y, tuju.Z)
			local tancap = dasar + V3(0, 10.6, 0) - h * 3.4
			local pos = atas:Lerp(tancap, u * u)
			local ke = (dasar - pos).Unit
			local tegak = CFrame.lookAlong(pos, V3(h.X * 0.5, 0.9, h.Z * 0.5).Unit):Lerp(CFrame.lookAlong(pos, ke), halus(3.62, 3.84, p))
			local getar = p > 4 and 0.05 * math.exp(-14 * (p - 4)) * sin(t * 90) or 0.02 * sin(t * 40) * bentuk
			s.raksasa(tegak * REBAH * SUDUT(getar, (1 - bentuk) * 5, getar), math.max(1 - bentuk, halus(4.45, 4.85, p)))
		else
			s.raksasa(nil)
		end
	end
	return { Sinema = Sinema, Langkah = Langkah }
end
