--!nonstrict
--[[
	KOST — semua tampilan khas EMAK-EMAK (dan skin EMAK RACING) serta BUTO IJO: efek jurus, sapu lidi, sandal terbang,
	gelombang tanah, mata merah, adegan masuk, dan suasana ultimate. Hanya tampilan; kena atau tidak tetap diputuskan server.
	Dipasang sekali oleh Skill (Kost.skill), Adegan (Kost.adegan), dan Panggung (Kost.panggung).
	Waktu di daftar { p, fungsi(s) }: p = 1 tepat di pukulan ke-1, 2 di pukulan ke-2, dan seterusnya. Gerakannya ada di Shared > PoseKost.
]]
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local Efek = require(script.Parent.Efek)
local Gerakan = require(script.Parent.Gerakan)
local Kantor = require(script.Parent.Kantor)
local Slot = require(script.Parent.Slot)
local V3, CF, SUDUT, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local PUTIH, HITAM, MERAH = Color3.new(1, 1, 1), Color3.new(0, 0, 0), rgb(255, 34, 26)
local ASAP = "rbxasset://textures/particles/smoke_main.dds"
local TANAH, BATU = rgb(112, 92, 70), { rgb(96, 84, 70), rgb(78, 70, 62), rgb(118, 100, 78) }
local Kost = {}

local function halus(a, b, x)
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
local function kepul(pos, warna, n, besar, laju, arah)
	Efek.semburan(pos, { arah = arah, tekstur = ASAP, umur = 0.9, laju = laju or 9, sebar = arah and 32 or 180, besar = besar or 1, akhir = (besar or 1) * 3, tembus = 0.5, warna = warna, jumlah = n, jatuh = 2, terang = 0.05, pengaruh = 0.6 })
end
local function percik(pos, warna, n, laju, arah)
	Efek.semburan(pos, { arah = arah, umur = 0.5, laju = laju or 18, sebar = arah and 40 or 180, besar = 0.42, warna = warna, jumlah = n, jatuh = -12, hambat = 3 })
end
local function gelap(pos, aura, n, besar) -- aura gelap: asap pekat dan percikan ungu
	kepul(pos, aura:Lerp(rgb(24, 8, 30), 0.72), n, besar, 7)
	percik(pos, aura, n, 11)
end
local function hantam(pos, r, warna, retak) -- menghantam tanah
	if r >= 7 then
		Efek.tanah(pos, r, warna)
	else
		Efek.gelombang(pos + V3(0, 0.1, 0), r, warna, 0.5)
		Efek.debu(pos + V3(0, 0.4, 0), 0.7 + r * 0.2)
	end
	Gerakan.retak(pos, retak or r * 0.7, 3.4, warna:Lerp(rgb(255, 130, 50), 0.4))
	Efek.getar(math.min(0.35 + r * 0.09, 1.3))
end
local function lantaiLawan(s)
	local t = s:sasaran()
	return V3(t.X, s:lantai().Y, t.Z)
end
local function balok(induk, ukuran, warna, bahan, tembus)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.Color, p.Material, p.Transparency = ukuran, warna, bahan or Enum.Material.Slate, tembus or 0
	p.CFrame = CF(0, -500, 0)
	p.Parent = induk
	return p
end
-- bongkahan tanah yang menyembul lalu tenggelam lagi
local function bongkah(pos, arah, besar)
	local n = Efek.padat < 0.6 and 1 or 2
	for i = 1, n do
		local p = balok(Efek.wadah, V3(besar * (0.7 + math.random() * 0.5), besar * 1.5, besar * (0.6 + math.random() * 0.4)), BATU[math.random(#BATU)])
		local sisi = (i - (n + 1) / 2) * besar * 1.1
		local cf = CFrame.lookAlong(pos, arah) * CF(sisi, 0, 0) * SUDUT(rad(-24 + math.random(-10, 10)), rad(math.random(-35, 35)), rad(sisi * -14))
		p.CFrame = cf * CF(0, -besar * 1.3, 0)
		TweenService:Create(p, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = cf * CF(0, besar * 0.1, 0) }):Play()
		task.delay(0.55, function()
			if p.Parent then
				TweenService:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = cf * CF(0, -besar * 1.5, 0) }):Play()
			end
		end)
		Debris:AddItem(p, 0.95)
	end
end
-- arah batang sapu menurut data gerakan (PoseKost): { {p, {x, y, z}}, ... } terhadap badan
local function arahSapu(k, p)
	if p < k[1][1] or p > k[#k][1] then
		return nil
	end
	for i = 1, #k - 1 do
		if p <= k[i + 1][1] then
			local a, b = k[i][2], k[i + 1][2]
			local u = (p - k[i][1]) / (k[i + 1][1] - k[i][1])
			local v = V3(a[1], a[2], a[3]):Lerp(V3(b[1], b[2], b[3]), u)
			return v.Magnitude > 0.05 and v.Unit or Vector3.yAxis
		end
	end
	return nil
end
local function mataMerah(induk) -- dua bola mata menyala; -> fungsi(cfKepala, nyala, besar)
	local isi = {}
	for i, x in { -1, 1 } do
		local b = balok(induk, V3(0.2, 0.2, 0.2), MERAH, Enum.Material.Neon, 1)
		b.Shape = Enum.PartType.Ball
		b.Name = "AlatMata"
		local g = Instance.new("BillboardGui")
		g.Size, g.LightInfluence, g.Brightness = UDim2.fromScale(0, 0), 0, 4
		for k, u in { 1, 0.45 } do
			local f, cc = Instance.new("Frame"), Instance.new("UICorner")
			f.BorderSizePixel, f.BackgroundColor3, f.BackgroundTransparency, f.AnchorPoint, f.Position, f.Size = 0, k == 1 and MERAH or rgb(255, 196, 176), k == 1 and 0.55 or 0, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(u, k == 1 and u * 0.34 or u)
			cc.CornerRadius, cc.Parent = UDim.new(1, 0), f
			f.Parent = g
		end
		g.Parent = b
		isi[i] = { b = b, g = g, x = x }
	end
	return function(kepala, nyala, besar, M, t)
		for _, q in isi do
			if nyala < 0.02 then
				if q.b.Transparency < 1 then
					q.b.Transparency = 1
					q.g.Size = UDim2.fromScale(0, 0)
				end
			else
				q.b.CFrame = kepala * CF(M.X * q.x * besar, M.Y * besar, M.Z * besar)
				q.b.Transparency = 1 - nyala
				local s = nyala * (0.5 + 0.08 * sin(t * 23)) * besar
				q.g.Size = UDim2.fromScale(s, s)
			end
		end
	end
end

local function pitaSapu(part, warna) -- pita di ujung lidi saat diayun. -> fungsi(nyala)
	local x, y = Instance.new("Attachment"), Instance.new("Attachment")
	local u = part.Size.Y
	x.Position, y.Position = V3(0, u * 0.5, 0), V3(0, u * 0.08, 0)
	x.Parent, y.Parent = part, part
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1, t.FaceCamera, t.Lifetime, t.MinLength = x, y, false, 0.22, 0.08
	t.LightEmission, t.LightInfluence, t.Brightness = 0.8, 0, 1.6
	t.Color = ColorSequence.new(PUTIH:Lerp(warna, 0.5), warna)
	t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
	t.Enabled = false
	t.Parent = part
	return function(nyala)
		if t.Enabled ~= nyala then
			t.Enabled = nyala
		end
	end
end

------------------------------------------------------------------ JURUS DAN ULTIMATE (dipanggil dari Skill)
function Kost.skill(B) -- B = alat bantu dari Skill.luau
	local K = { Picu = {}, Sinema = {}, Langkah = {}, Lempar = {}, Habis = {} }

	K.Picu.Emak = {
		Ringan3 = { { 0.98, function(s) Efek.cincin(CFrame.lookAlong(s:sasaran() - V3(0, 1.2, 0), s:depan()), 2.4, s.K.Aura, 0.3, 0.35) end } },
		Berat = { -- berguling lalu menendang
			{ 0.22, function(s) Efek.debu(s:lantai(), 0.9) end }, { 0.46, function(s) Efek.debu(s:lantai(), 1); Efek.suara("Langkah", s:lantai(), 1.2, s.nama) end }, { 0.7, function(s) Efek.debu(s:lantai(), 0.9) end },
			{ 0.97, function(s) B.maju(s:sendi("RightFoot").Position, s:depan(), 3.4, s.K.Aura, 0.3, 3.4) end },
		},
		Jurus = {
			{ 0.38, function(s) Efek.suara("Copot", s:lantai(), 1, s.nama) end },
			{ 0.56, function(s) gelap(s:telapak("RightHand").Position, s.K.Aura, 8, 0.6) end },
			{ 0.78, function(s) gelap(s:telapak("RightHand").Position, s.K.Aura, 10, 0.8); B.lampu(s:telapak("RightHand").Position, s.K.Aura, 5, 14, 0.4) end },
			{ 0.98, function(s)
				Efek.suara("Sandal", s:telapak("RightHand").Position, 1, s.nama)
				B.maju(s:telapak("RightHand").Position, s:depan(), 5, s.K.Aura, 0.3, 3)
			end },
		},
		Ultimate = {
			{ 0.32, function(s) Slot.tulisan((s.w.dasar * CF(0, 4.6, 0)).Position, "BAYAR!", rgb(255, 226, 120)); Efek.getar(0.25) end },
			{ 0.5, function(s) B.cincin(s:lantai(), 6, s.K.Aura, 0.6); gelap(s:lantai() + V3(0, 1, 0), s.K.Aura, 10, 0.9) end },
			{ 0.97, function(s) B.maju(s:telapak("RightHand").Position, s:depan(), 5, s.K.Aura, 0.34, 5) end },
		},
		Menang = { { 0.5, function(s) Kantor.kertas(s.w.dasar.Position + V3(0, 5, 0), 14) end } },
	}
	K.Picu.Buto = {
		Ringan3 = { { 0.98, function(s) Efek.cincin(CFrame.lookAlong(s:sasaran(), s:depan()), 2.8, s.K.Aura, 0.3, 0.3) end } },
		Berat = {
			{ 0.36, function(s) Efek.debu(s:lantai(), 1.4); Efek.getar(0.25); Efek.suara("Langkah", s:lantai(), 1.3, s.nama) end },
			{ 0.56, function(s) Efek.debu(s:lantai(), 1) end }, { 0.72, function(s) Efek.debu(s:lantai(), 1.1); Efek.getar(0.2) end }, { 0.88, function(s) Efek.debu(s:lantai(), 1.2); Efek.getar(0.2) end },
			{ 0.97, function(s) B.maju(s:sendi("RightUpperArm").Position, s:depan(), 4, s.K.Aura, 0.34, 5) end },
		},
		Jurus = {
			{ 0.5, function(s) B.cincin(s:lantai(), 5, s.K.Aura, 0.6) end },
			{ 0.98, function(s)
				local a = s:lantai() + s:depan() * 2.6
				hantam(a, 5.5, s.K.Aura, 5)
				Efek.suara("Gempa", a, 1, s.nama)
				percik(a + V3(0, 0.4, 0), rgb(206, 190, 120), 14, 24, s:depan() + V3(0, 0.7, 0))
			end },
		},
		Ultimate = {
			{ 0.36, function(s)
				local k = s:mulut()
				Efek.cincin(CFrame.lookAlong(k.Position, s:depan()), 4, s.K.Aura, 0.5, 0.35, s:depan() * 4)
				Efek.getar(0.5)
				B.cincin(s:lantai(), 7, s.K.Aura, 0.7)
			end },
			{ 0.86, function(s) Efek.debu(s:lantai(), 1.6) end },
		},
		Menang = { { 0.32, function(s) Efek.suara("Auman", s:mulut().Position, 0.7, s.nama); Efek.getar(0.4) end } },
	}

	------------------------------ adegan penutup
	local function membesar(p, ke)
		return { p, function(s)
			local a = s:lantai()
			Efek.suara("Besar", s:badan(), 0.8 + ke * 0.2, s.nama)
			Efek.gelombang(a, 5 + ke * 3, s.K.Aura, 0.7, 0.3)
			kepul(a + V3(0, 1, 0), s.K.Aura:Lerp(rgb(24, 8, 30), 0.72), 12, 1.2 + ke * 0.5, 16 + ke * 5)
			Gerakan.retak(a, 3 + ke * 1.6, 3.6, s.K.Aura)
			B.lampu(a + V3(0, 3 + ke * 2, 0), s.K.Aura, 8, 30, 0.5)
			Efek.getar(0.5 + ke * 0.2)
			Efek.zoom(3 + ke)
		end }
	end
	local function injak(k, r)
		return { k, function(s)
			local a = lantaiLawan(s)
			a += s:depan() * 2.4 -- badan lawannya terbaring di sana
			hantam(a, r, s.K.Aura, r * 0.8)
			Efek.suara("Injak", a, 1, s.nama)
			kepul(a + V3(0, 0.6, 0), TANAH, 12, 1.6, 22)
			Efek.zoom(5)
		end }
	end
	K.Sinema.Emak = {
		{ 0.07, function(s) Efek.suara("Copot", s:badan(), 1.2, s.nama) end }, { 0.17, function(s) Efek.suara("Copot", s:badan(), 1.2, s.nama) end },
		{ 0.3, function(s) gelap(s:lantai() + V3(0, 1.4, 0), s.K.Aura, 16, 1.1); B.cincin(s:lantai(), 6, s.K.Aura, 0.5) end },
		membesar(0.37, 1), membesar(0.47, 2), membesar(0.57, 3),
		{ 0.7, function(s)
			Efek.suara("Mata", s:mulut().Position, 1, s.nama)
			Efek.cincin(CFrame.lookAlong(s:mulut().Position + V3(0, 1, 0), s:depan()), 5, MERAH, 0.5, 0.4)
			Slot.tulisan((s.w.dasar * CF(0, 9, -4)).Position, "TELAT SEBULAN!", MERAH)
		end },
		injak(1, 8), injak(2, 9), injak(3, 13),
		{ 2.5, function(s) Efek.debu(s:tanah(), 2.2); Efek.suara("Ayun", s:badan(), 0.5, s.nama) end },
		{ 3.02, function(s)
			local a = lantaiLawan(s) + s:depan() * 2.4
			Efek.gelombang(a + V3(0, 0.12, 0), 20, s.K.Aura, 0.9, 0.25)
			B.lampu(a + V3(0, 4, 0), s.K.Aura, 10, 36, 0.5)
		end },
		{ 3.36, function(s) gelap(s:telapak("RightHand").Position + V3(0, 3, 0), s.K.Aura, 16, 1.6); Efek.suara("Sandal", s:badan(), 1, s.nama) end },
		{ 3.9, function(s) Efek.suara("Ayun", s:badan(), 1.2, s.nama) end },
		{ 3.99, function(s)
			local t = s:sasaran()
			percik(t, rgb(214, 180, 110), 26, 34, s:depan() + V3(0, 0.5, 0)) -- lidi beterbangan
			B.maju(t, s:depan(), 9, s.K.Aura, 0.4, 8)
			kepul(t - V3(0, 1.5, 0), TANAH, 16, 1.8, 26, s:depan() + V3(0, 0.3, 0))
			Efek.getar(1.2)
			Efek.zoom(8)
			B.lampu(t, PUTIH, 9, 30, 0.35)
		end },
		{ 4.38, function(s) kepul(s:lantai() + V3(0, 3, 0), s.K.Aura:Lerp(rgb(24, 8, 30), 0.72), 20, 2, 14) end }, -- mengecil kembali
		{ 4.6, function(s) hantam(lantaiLawan(s), 5, s.K.Aura); Efek.debu(s:lantai(), 1.4) end },
	}
	K.Sinema.Buto = {
		{ 0.2, function(s) local t = s:sasaran(); Efek.suara("KenaBerat", t, 0.7, s.nama); percik(t + V3(0, 1, 0), s.K.Aura, 10, 14); Efek.getar(0.3) end },
		{ 0.44, function(s)
			local k = s:mulut()
			Efek.suara("Auman", k.Position, 0.8, s.nama)
			for i = 0, 1 do
				task.delay(i * 0.12, Efek.cincin, CFrame.lookAlong(k.Position, s:depan()), 3 + i, s.K.Aura, 0.45, 0.45, s:depan() * 3)
			end
			Efek.getar(0.35)
		end },
		{ 0.99, function(s)
			local t = s:sasaran() + V3(0, 0.8, 0)
			Efek.cincin(CFrame.lookAlong(t, s:depan()), 3.6, s.K.Aura, 0.35, 0.2)
			Efek.bintang(t, rgb(255, 236, 170), 9, 0.26)
			Efek.zoom(5)
		end },
		{ 1.26, function(s) Efek.debu(lantaiLawan(s), 1.3); Efek.getar(0.25) end },
		{ 1.54, function(s) Efek.suara("Auman", s:badan(), 0.5, s.nama); B.cincin(s:tanah(), 6, s.K.Aura, 0.6) end },
		{ 1.98, function(s)
			local t = s:sasaran()
			Efek.suara("Remuk", t, 1.2, s.nama)
			Efek.cincin(CFrame.lookAlong(t, Vector3.yAxis), 4.4, PUTIH:Lerp(s.K.Aura, 0.5), 0.4, 0.2)
			percik(t, PUTIH:Lerp(s.K.Aura, 0.4), 18, 22)
			hantam(s:tanah() + s:depan() * 1.5, 5, s.K.Aura)
			Efek.zoom(7)
		end },
		{ 2.68, function(s) hantam(s:tanah(), 4, s.K.Aura) end }, -- menjejak untuk melompat
		{ 3, function(s)
			local a = lantaiLawan(s)
			hantam(a, 13, s.K.Aura, 9)
			Efek.gelombang(a + V3(0, 0.12, 0), 20, s.K.Aura, 0.9, 0.25)
			Efek.suara("Gempa", a, 1.3, s.nama)
			kepul(a + V3(0, 1, 0), TANAH, 20, 1.9, 28)
			percik(a + V3(0, 0.5, 0), rgb(206, 226, 120), 24, 32)
			B.lampu(a + V3(0, 3, 0), s.K.Aura, 11, 36, 0.5)
			for i = 1, Efek.padat < 0.6 and 4 or 8 do -- lempengan tanah terangkat melingkar
				local q = i / (Efek.padat < 0.6 and 4 or 8) * 2 * pi
				bongkah(a + V3(cos(q) * 4.6, 0, sin(q) * 4.6), V3(cos(q), 0, sin(q)), 1.3)
			end
		end },
		{ 3.42, function(s) Efek.suara("Auman", s:badan(), 1.3, s.nama) end },
	}
	for i = 0, 3 do
		table.insert(K.Sinema.Buto, { 3.44 + i * 0.07, function(s)
			local k, h = s:mulut(), s:depan() + V3(0, 0.3, 0)
			Efek.cincin(CFrame.lookAlong(k.Position, h), 4 + i, s.K.Aura, 0.5, 0.4, h * 5)
			Efek.getar(0.4)
		end })
	end

	------------------------------ tiap frame
	function K.Langkah.Emak(s, id, p, dt)
		local w = s.w
		local b = w.besar or 1
		-- sapu lidi: dipegang tangan kanan, arahnya dari data gerakan
		local info = w.gerak.aksi and w.gerak.aksi.kurva.Info
		local arah = (id == "Sinema" or id == "Masuk") and info and info.Sapu and w.transparan < 0.5 and arahSapu(info.Sapu, p) or nil
		if arah then
			if not s.sapu then
				s.sapu, s.sapuPart = B.alat("SapuLidi", w.model, 1)
				s.sapuUkuran = s.sapuPart.Size
				s.sapuGeser = B.spec.SapuLidi.Pusat
				s.pitaSapu = pitaSapu(s.sapuPart, s.K.Aura)
			end
			local T = s:telapak("RightHand").Position
			local v = w.dasar:VectorToWorldSpace(arah)
			local samping = v:Cross(w.dasar.RightVector)
			samping = samping.Magnitude > 0.05 and samping.Unit or w.dasar.LookVector
			s.sapuPart.Size = s.sapuUkuran * b
			s.sapuPart.CFrame = CFrame.fromMatrix(T, v:Cross(samping).Unit, v) * CF(s.sapuGeser * b)
			s.sapuPart.Transparency = math.max(w.transparan, id == "Sinema" and 1 - halus(3.34, 3.46, p) * (1 - halus(4.5, 4.6, p)) or 0)
			s.pitaSapu(id == "Sinema" and p > 3.86 and p < 4.2)
			s.adaSapu = true
		elseif s.adaSapu then
			s.adaSapu = false
			s.pitaSapu(false)
			s.sapuPart.CFrame = CF(0, -500, 0)
		end
		-- sandal di tangan sebelum dilempar
		if id == "Jurus" and p > 0.4 and p < 0.995 and w.transparan < 0.5 then
			s.sandal = s.sandal or B.alat("SandalJepit", w.model, 1.25)
			s.sandal(s:telapak("RightHand") * SUDUT(rad(-90), 0, 0) * CF(0, 0.3, 0), 0)
			s.adaSandal = true
		elseif s.adaSandal then
			s.adaSandal = false
			s.sandal(nil)
		end
		-- mata merah dan asap gelap selama jadi raksasa
		if id == "Sinema" and p > 0.3 and p < 4.6 then
			s.mata = s.mata or mataMerah(w.model)
			s.mata(s:sendi("Head"), halus(0.66, 0.72, p) * (1 - halus(4.3, 4.5, p)), b, Kost.Mata, s.t)
			s.adaMata = true
			s.tungguAsap = (s.tungguAsap or 0) - dt
			if s.tungguAsap <= 0 and b > 1.2 then
				s.tungguAsap = Efek.padat < 0.6 and 0.3 or 0.14
				local a = math.random() * 2 * pi
				kepul(s:tanah() + V3(cos(a) * 2.2, 1 + math.random() * 5, sin(a) * 2.2), s.K.Aura:Lerp(rgb(24, 8, 30), 0.7), 3, 1.3, 5, Vector3.yAxis)
			end
		elseif s.adaMata then
			s.adaMata = false
			s.mata(CF(0, -500, 0), 0, 1, Kost.Mata, 0)
		end
	end

	------------------------------ yang terbang
	-- fungsi(o) -> gerak(pos, t). o = { p = wadah, inti, lampu, ekor, arah, d, lantai }
	function K.Lempar.Sandal(o)
		local aura = B.aura(o.d.rupa or "Emak")
		o.lampu.Color, o.lampu.Brightness, o.lampu.Range = aura, 4, 14
		o.ekor(aura:Lerp(PUTIH, 0.25), aura, 0.3, 0.26, 0.8)
		o.ekor(aura:Lerp(rgb(24, 8, 30), 0.6), rgb(24, 8, 30), 0.75, 0.42, 0)
		local atur = B.alat("SandalJepit", o.p, 1.9)
		local lalu = 0
		return function(pos, t)
			o.inti.CFrame = CF(pos)
			atur(CFrame.lookAlong(pos, o.arah) * SUDUT(0, 0, rad(70)) * SUDUT(0, 0, 0) * SUDUT(-t * 27, 0, 0), 0)
			if t - lalu > 0.035 then
				lalu = t
				Efek.semburan(pos, { tekstur = ASAP, umur = 0.6, laju = 2.5, sebar = 180, besar = 0.5, akhir = 1.7, tembus = 0.4, warna = aura:Lerp(rgb(24, 8, 30), 0.72), jumlah = 2, jatuh = 1, terang = 0.05, pengaruh = 0.5 })
			end
		end
	end
	function K.Habis.Sandal(b, pos, d)
		local aura = B.aura(b.rupa or "Emak")
		gelap(pos, aura, d.kena and 18 or 9, d.kena and 1.1 or 0.7)
		Efek.suara("Plak", pos, d.kena and 1.2 or 0.7, "Emak")
		if d.kena then
			B.lampu(pos, aura, 7, 18, 0.35)
			Efek.cincin(CFrame.lookAlong(pos, b.arah), 3.2, aura, 0.35, 0.3)
		end
	end
	function K.Lempar.Gelombang(o) -- tanah terbelah lurus ke depan
		local aura = B.aura(o.d.rupa or "Buto")
		o.lampu.Color, o.lampu.Brightness, o.lampu.Range = aura, 5, 16
		local jauh, n = 2, 0
		return function(pos, t)
			local dasar = V3(pos.X, o.lantai, pos.Z)
			o.inti.CFrame = CF(dasar + V3(0, 1.2, 0))
			local sudah = o.d.laju * math.min(t, o.d.umur)
			while jauh <= sudah do
				n += 1
				local q = V3(o.d.pos.X, o.lantai, o.d.pos.Z) + o.arah * jauh
				bongkah(q, o.arah, 1 + 0.5 * math.min(jauh / 14, 1))
				Efek.debu(q + V3(0, 0.5, 0), 0.9)
				if n % 2 == 1 then
					Gerakan.retak(q, 2.6, 2.4, aura)
					percik(q + V3(0, 0.5, 0), aura, 6, 16, V3(0, 1, 0) + o.arah * 0.4)
				end
				if n % 3 == 1 then
					Efek.suara("Retak", q, 0.8, "Buto")
					Efek.getar(0.22)
				end
				jauh += 1.9
			end
		end
	end
	function K.Habis.Gelombang(b, pos, d, lantai)
		local a = V3(pos.X, lantai, pos.Z)
		kepul(a + V3(0, 0.8, 0), TANAH, d.kena and 14 or 7, 1.3, 15)
		if d.kena then
			hantam(a, 5, B.aura(b.rupa or "Buto"), 4)
			bongkah(a, b.arah, 1.9)
		end
	end

	function K.pukul(d) -- efek khas walau meleset (menggantikan hentakan tanah bawaan)
		if d.gerak == "Berat" or (d.gerak == "Sinema" and not d.akhir) then
			Efek.getar(0.5)
		end
	end
	return K
end
Kost.Mata = V3(0.19, 0.5, -0.62) -- letak mata terhadap leher Emak (X = jarak dari tengah)

------------------------------------------------------------------ ADEGAN MASUK (dipanggil dari Adegan)
function Kost.adegan(P)
	P.Emak = { -- menyapu halaman kost, sadar ada yang menunggak, lalu menagih
		siap = function(s)
			local l = s:lampu(CF(0, 7, -4), rgb(255, 232, 206), 22, 0)
			local belakang = s:lampu(CF(0, 5, 5), s.K.Aura, 24, 0)
			local KAYU = rgb(120, 86, 56)
			for _, x in { -5.4, 5.4 } do -- jemuran
				s:benda(CF(x, 2.9, 4.4), V3(0.24, 5.8, 0.24), KAYU, Enum.Material.Wood)
			end
			s:benda(CF(0, 5.5, 4.4), V3(10.8, 0.06, 0.06), rgb(210, 206, 196), Enum.Material.SmoothPlastic)
			local kain = {}
			for i, c in { { -3.9, 1.5, 2.3, rgb(196, 62, 84) }, { -1.9, 1.7, 1.5, rgb(236, 232, 220) }, { 0.2, 1.5, 2.5, rgb(60, 118, 168) }, { 2.2, 1.6, 1.7, rgb(230, 170, 60) }, { 4, 1.2, 2.2, rgb(90, 150, 96) } } do
				kain[i] = { p = s:benda(CF(c[1], 5.5 - c[3] / 2, 4.4), V3(c[2], c[3], 0.06), c[4], Enum.Material.Fabric), x = c[1], t = c[3] }
			end
			s:benda(CF(-4.6, 0.95, 2.6) * SUDUT(0, 0, rad(90)), V3(1.9, 1.5, 1.5), rgb(96, 168, 220), Enum.Material.Glass, Enum.PartType.Cylinder, 0.25) -- galon
			s:benda(CF(-4.6, 2.05, 2.6) * SUDUT(0, 0, rad(90)), V3(0.4, 0.6, 0.6), rgb(60, 120, 190), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
			local daun = s:pancar(CF(0, 0.3, -1.6), { luas = V3(5, 0.2, 2.4), rate = 26, umur = 1.1, laju = 7, besar = 0.3, akhir = 0.24, warna = rgb(196, 140, 62), warna2 = rgb(140, 120, 52), naik = -9, sebar = 60, terang = 0, pengaruh = 1 })
			local gelapnya = s:pancar(CF(0, 0.2, 0), { luas = V3(6, 0.2, 5), tekstur = ASAP, rate = 20, umur = 1.5, laju = 3, besar = 1.4, akhir = 3.2, tembus = 0.66, warna = s.K.Aura:Lerp(rgb(24, 8, 30), 0.7), naik = 3, sebar = 30, terang = 0, pengaruh = 0.5 })
			gelapnya.Enabled = false
			return function(p)
				local habis = 1 - halus(0.9, 1, p)
				l.Brightness = 1.1 * halus(0, 0.06, p) * habis
				belakang.Brightness = (0.3 + 1.8 * halus(0.6, 0.66, p)) * habis
				daun.Enabled = p < 0.36
				gelapnya.Enabled = p > 0.5 and p < 0.9
				for i, k in kain do
					local a = rad(6 + 7 * sin(s.t * 2.2 + i * 1.3) + 16 * halus(0.6, 0.66, p) * sin(s.t * 9 + i))
					k.p.CFrame = s.L * CF(k.x, 5.5, 4.4) * SUDUT(a, 0, 0) * CF(0, -k.t / 2, 0)
				end
			end
		end,
		kejadian = {
			{ 0.01, function(s) s:gelapkan(0.02, rgb(255, 240, 214), 0.4) end },
			{ 0.04, function(s) s:suara("Sapu"); Efek.debu(s:titik(-1, 0.3, -1.8), 0.6) end }, { 0.13, function(s) s:suara("Sapu"); Efek.debu(s:titik(1, 0.3, -1.8), 0.6) end },
			{ 0.22, function(s) s:suara("Sapu"); Efek.debu(s:titik(-1, 0.3, -1.8), 0.6) end }, { 0.31, function(s) s:suara("Sapu"); Efek.debu(s:titik(1, 0.3, -1.8), 0.6) end },
			{ 0.45, function(s) s:suara("Mata", nil, 0.5) end },
			{ 0.615, function(s) -- pangkal sapu dihentakkan ke tanah
				local a = s:titik(0.9, 0.1, -0.4)
				s:suara("Tancap", a)
				s:getar(0.9)
				s:gelapkan(0.1, rgb(232, 200, 250), 0.15)
				Efek.gelombang(a, 9, s.K.Aura, 0.7, 0.3)
				Efek.debu(a, 1.4)
				Gerakan.retak(a, 3.4, 2.6, s.K.Aura)
				s:kilatLampu(CF(0, 4, 2), s.K.Aura, 28, 5, 0.6)
			end },
			{ 0.77, function(s)
				Slot.tulisan(s:titik(0, 7.6, 0), "BAYAR KOST!", rgb(255, 226, 120))
				Kantor.kertas(s:titik(0, 4, -1), 18)
				s:suara("Plak", s:titik(0, 4, 0), 0.8)
				s:getar(0.5)
			end },
			{ 0.9, function(s) s:gelapkan(0, PUTIH, 0.3) end },
		},
		kamera = {
			{ 0, V3(3.4, 1.5, -7.6), V3(0, 2.4, 0), 50 }, { 0.38, V3(2.2, 2.0, -6.8), V3(0, 2.9, 0), 46 },
			"potong",
			{ 0.42, V3(-1.8, 4.7, -5.4), V3(0, 4.9, 0), 42 }, { 0.56, V3(-1.3, 4.7, -4.7), V3(0, 5.0, 0), 38 },
			"potong",
			{ 0.58, V3(-3.4, 1.7, -8.4), V3(0, 3.2, 0), 54 }, { 0.72, V3(-2.2, 2.6, -8.6), V3(0.4, 3.8, 0), 50 }, { 1, V3(-0.4, 3.5, -8.6), V3(1.0, 4.1, 0), 48 },
		},
	}

	P.Buto = { -- tangannya menembus tanah, lalu badannya memanjat keluar
		siap = function(s)
			local lubang = s:benda(CF(0, 0.04, 0) * SUDUT(0, 0, rad(90)), V3(0.05, 1, 1), rgb(20, 16, 12), Enum.Material.Slate, Enum.PartType.Cylinder, 1)
			local batu = {}
			for i = 1, 14 do -- gundukan tanah mengelilingi lubang
				local a = i / 14 * 2 * pi
				local u = 0.9 + 0.5 * math.abs(sin(i * 2.7))
				batu[i] = { p = s:benda(CF(0, -3, 0), V3(u * 1.5, u, u * 1.1), BATU[i % 3 + 1], Enum.Material.Slate), cf = CF(cos(a) * 2.5, 0.15, sin(a) * 2.5) * SUDUT(rad(18 * sin(i)), -a, rad(-20)), u = u, i = i }
			end
			local retak = {}
			for i = 1, 9 do
				local a = i / 9 * 2 * pi + 0.3 * sin(i * 3)
				local r = 2.2
				for k = 1, 3 do
					local pj = 1.9 - k * 0.3
					local a2 = a + 0.4 * sin(i * 5 + k * 2.4)
					retak[#retak + 1] = { s:benda(CF(cos(a) * r, 0.05, sin(a) * r) * SUDUT(0, -a2, 0) * CF(pj / 2, 0, 0), V3(pj, 0.06, 0.2 - k * 0.045), s.K.Aura, Enum.Material.Neon, nil, 1), k, i }
					r += pj * 0.92
				end
			end
			local l = s:lampu(CF(0, 1.4, -2), s.K.Aura, 22, 0)
			local debu = s:pancar(CF(0, 0.3, 0), { luas = V3(5, 0.2, 5), tekstur = ASAP, rate = 24, umur = 1.5, laju = 4, besar = 1.4, akhir = 3.6, tembus = 0.6, warna = rgb(132, 112, 88), naik = 2, sebar = 50, terang = 0, pengaruh = 0.9 })
			return function(p)
				local habis = 1 - halus(0.82, 1, p)
				local buka = 0.35 * halus(0.13, 0.17, p) + 0.65 * halus(0.36, 0.46, p)
				lubang.Size = V3(0.05, 0.6 + 4.4 * buka, 0.6 + 4.4 * buka)
				lubang.Transparency = p < 0.13 and 1 or 1 - 0.96 * (1 - halus(0.64, 0.7, p))
				for _, b in batu do
					local naik = halus(0.13 + b.i % 5 * 0.008, 0.18 + b.i % 5 * 0.008, p) * 0.5 + halus(0.37, 0.45, p) * 0.5
					local lompat = sin(halus(0.66, 0.76, p) * pi) * (0.7 + 0.5 * (b.i % 3))
					b.p.CFrame = s.L * CF(0, (naik - 1) * (b.u + 0.5) + lompat, 0) * CFrame.new(b.cf.Position * (0.55 + 0.45 * naik)) * b.cf.Rotation
				end
				for _, r in retak do
					local u = (0.5 * halus(0.03 + r[2] * 0.03, 0.08 + r[2] * 0.03, p) + 0.5 * halus(0.66, 0.68, p)) * habis
					r[1].Transparency = 1 - u * (0.8 + 0.2 * sin(s.t * 9 + r[3]))
				end
				l.Brightness = (1 + 2.4 * halus(0.66, 0.68, p)) * habis * (0.85 + 0.15 * sin(s.t * 13))
				debu.Enabled = p > 0.1 and p < 0.72
			end
		end,
		kejadian = {
			{ 0.01, function(s) s:suara("Gemuruh", nil, 0.8); s:gelapkan(0.06, rgb(222, 244, 196), 0.4); s:getar(0.3) end },
			{ 0.08, function(s) s:getar(0.4) end },
			{ 0.14, function(s)
				local a = s:titik(0.6, 0.3, 0)
				s:suara("Tembus", a)
				s:getar(0.9)
				Efek.debu(a, 1.6)
				kepul(a, TANAH, 14, 1.3, 18, Vector3.yAxis)
			end },
			{ 0.38, function(s)
				local a = s:titik(0, 0.3, 0)
				s:suara("Tembus", a, 1.1)
				s:getar(0.9)
				kepul(a, TANAH, 20, 1.7, 22, Vector3.yAxis)
			end },
			{ 0.57, function(s) Efek.debu(s:titik(0, 0.4, 0), 1.6) end },
			{ 0.665, function(s) -- melompat keluar dan mendarat
				local a = s:titik(0, 0.3, 0)
				s:suara("Hantam", a, 1)
				s:getar(1.3)
				Efek.zoom(8)
				Efek.tanah(a, 7, s.K.Aura)
				Efek.gelombang(a, 13, s.K.Aura, 0.7)
				kepul(a, TANAH, 24, 1.7, 32)
				s:kilatLampu(CF(0, 2, 0), s.K.Aura, 30, 8, 0.7)
			end },
			{ 0.85, function(s)
				s:suara("Auman", s:titik(0, 5.5, 0))
				s:getar(1)
				s:gelapkan(0, PUTIH, 0.4)
				for i = 0, 3 do
					task.delay(i * 0.07, function()
						Efek.cincin(CFrame.lookAlong(s:titik(0, 6, -0.6), (s.L * SUDUT(rad(12), 0, 0)).LookVector), 4.5, s.K.Aura, 0.5, 0.35 + i * 0.12, s.L.LookVector * 5)
					end)
				end
			end },
		},
		kamera = {
			{ 0, V3(3.2, 1.1, -7.4), V3(0, 0.5, 0), 46 }, { 0.14, V3(2.9, 1.1, -7.0), V3(0.3, 0.9, 0), 48 }, { 0.34, V3(2.2, 1.2, -6.4), V3(0.3, 1.1, 0), 44 },
			"potong",
			{ 0.36, V3(-3.8, 1.3, -8.2), V3(0, 1.8, 0), 54 }, { 0.56, V3(-3.0, 1.6, -8.4), V3(0, 3.0, 0), 54 }, { 0.66, V3(-2.6, 1.4, -9.4), V3(0, 3.6, 0), 60 }, { 0.76, V3(-2.4, 1.6, -9.2), V3(0.3, 3.4, 0), 56 },
			"potong",
			{ 0.8, V3(2.4, 2.4, -8.6), V3(1.0, 4.7, 0), 50 }, { 1, V3(1.2, 3.5, -8.0), V3(1.4, 5.2, 0), 45 },
		},
	}
end

------------------------------------------------------------------ SUASANA ULTIMATE (dipanggil dari Panggung)
function Kost.panggung(P)
	function P.Emak(o, c) -- langit menggelap ungu, kerikil terangkat selama badannya membesar, lalu berjatuhan
		local w = o.wujud[o.oleh]
		local K = w.K
		local warna = Instance.new("ColorCorrectionEffect")
		warna.Name = "AlamUltimate"
		warna.Parent = Lighting
		TweenService:Create(warna, TweenInfo.new(0.9), { TintColor = rgb(236, 206, 255), Contrast = 0.14, Brightness = -0.03, Saturation = -0.1 }):Play()
		local bola = balok(c.m, V3(0.2, 0.2, 0.2), K.Aura, Enum.Material.SmoothPlastic, 1)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = K.Aura, 34, 0, false, bola
		local kerikil = {}
		for i = 1, Efek.padat < 0.6 and 6 or 14 do
			local a, r = i * 2.4, 3.4 + (i * 5 % 7) * 0.7
			local u = 0.35 + (i * 3 % 5) * 0.16
			kerikil[i] = { p = balok(c.m, V3(u, u * 0.8, u * 1.1), BATU[i % 3 + 1]), x = cos(a) * r, z = sin(a) * r, t = 2.4 + (i * 7 % 6) * 1.1, i = i }
		end
		local S = K.Serangan.Sinema.Kena
		local naikAwal, jatuh = S[1] * 0.34, S[1] * 0.97 -- terangkat saat membesar, jatuh di injakan pertama
		local selesai = S[#S] + 0.4
		return function(t)
			local b = w.besar or 1
			local naik = halus(naikAwal, naikAwal + 0.9, t)
			local turun = math.clamp((t - jatuh) / 0.28, 0, 1)
			for _, k in kerikil do
				local y = k.t * naik * (1 - turun * turun) + 0.25 * sin(t * 2.4 + k.i) * naik * (1 - turun)
				k.p.CFrame = CF(c.lantaiA + V3(k.x, y - 0.5 * (1 - naik), k.z)) * SUDUT(t * (0.6 + k.i * 0.07) * (1 - turun), k.i, t * 0.5 * (1 - turun))
				k.p.Transparency = halus(selesai, selesai + 0.4, t)
			end
			bola.CFrame = CF(c.lantaiA + V3(0, 2 + 3 * b, 0) + c.h * 2)
			l.Brightness = (0.6 + 1.6 * (b - 1)) * (0.88 + 0.12 * sin(t * 17)) * (1 - halus(selesai, selesai + 0.5, t))
		end, function()
			TweenService:Create(warna, TweenInfo.new(0.4), { TintColor = PUTIH, Contrast = 0, Brightness = 0, Saturation = 0 }):Play()
			Debris:AddItem(warna, 0.45)
		end
	end
end

return Kost
