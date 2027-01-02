--!nonstrict
--[[
	RAKIT — mengubah model hasil impor 3D Importer menjadi rig siap pakai.
	Tahan banting: arah hadap, skala, dan jenis sendi (Motor6D / AnimationConstraint / Bone) dideteksi sendiri.
	Kalau model belum diimpor, dibuatkan boneka balok dengan ukuran yang sama supaya game tetap bisa dites.
]]
local RigSpec = require(script.Parent.RigSpec)
local Config = require(script.Parent.Config)
local Gerak = require(script.Parent.Gerak)
local Rakit = {}

local NAMA_SENDI = {
	LowerTorso = "Root", UpperTorso = "Waist", Head = "Neck",
	LeftUpperArm = "LeftShoulder", LeftLowerArm = "LeftElbow", LeftHand = "LeftWrist",
	RightUpperArm = "RightShoulder", RightLowerArm = "RightElbow", RightHand = "RightWrist",
	LeftUpperLeg = "LeftHip", LeftLowerLeg = "LeftKnee", LeftFoot = "LeftAnkle",
	RightUpperLeg = "RightHip", RightLowerLeg = "RightKnee", RightFoot = "RightAnkle",
}

local function namaBersih(n)
	n = string.gsub(n, "_Geo$", "")
	n = string.gsub(n, "%.%d+$", "")
	return n
end

local function kumpulkan(model)
	local bagian, tulang, nb, nt = {}, {}, 0, 0
	for _, d in model:GetDescendants() do
		local n = namaBersih(d.Name)
		if RigSpec.Pocong.Sendi[n] then
			if d:IsA("BasePart") and not bagian[n] then
				bagian[n] = d
				nb += 1
			elseif d:IsA("Bone") and not tulang[n] then
				tulang[n] = d
				nt += 1
			end
		end
	end
	return bagian, tulang, nb, nt
end

-- letak tulang di dunia, dihitung sendiri: TransformedWorldCFrame belum diperbarui selama model di luar workspace
local function duniaTulang(b)
	local cf = b.CFrame
	local p = b.Parent
	while p and p:IsA("Bone") do
		cf = p.CFrame * cf
		p = p.Parent
	end
	return p and p:IsA("BasePart") and p.CFrame * cf or cf
end

function Rakit.cocok(model) -- apakah ini model hasil impor yang lengkap?
	if not model:IsA("Model") then
		return false
	end
	local _, _, nb, nt = kumpulkan(model)
	return nb >= 15 or nt >= 15
end

local function sumbuTerdekat(cf, arah)
	local terbaik, dot = nil, -math.huge
	for _, v in { cf.XVector, cf.YVector, cf.ZVector, -cf.XVector, -cf.YVector, -cf.ZVector } do
		local d = v:Dot(arah)
		if d > dot then
			terbaik, dot = v, d
		end
	end
	return terbaik
end

local function boneka(nama)
	local spec, K = RigSpec[nama], Config.Karakter[nama]
	local m = Instance.new("Model")
	m.Name = nama
	for _, j in Gerak.Sendi do
		local p = Instance.new("Part")
		p.Name = j
		p.Size = spec.Ukuran[j] * 0.96
		p.CFrame = CFrame.new(spec.Pusat[j])
		p.Color = j == "Head" and K.Warna:Lerp(Color3.new(0, 0, 0), 0.25) or K.Warna
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = m
	end
	return m
end

-- sumber: model impor (boleh nil). Hasil: Model templat dengan HumanoidRootPart + 15 sendi
function Rakit.templat(nama, sumber)
	local spec = RigSpec[nama]
	local asli = sumber ~= nil
	local model = sumber and sumber:Clone() or boneka(nama)
	model.Name = nama
	local bagian, tulang, nb, nt = kumpulkan(model)
	local modeTulang = nt >= 12
	if not modeTulang and nb < 15 then
		warn(`[SetanDuel] Model {nama} hanya punya {nb}/15 bagian R15. Dipakai boneka pengganti.`)
		model:Destroy()
		model = boneka(nama)
		bagian = kumpulkan(model)
		asli = false
	end

	-- buang rangka bawaan impor
	local hapus = {}
	for _, d in model:GetDescendants() do
		if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("WeldConstraint") or d:IsA("NoCollisionConstraint") or d:IsA("LuaSourceContainer") then
			table.insert(hapus, d)
		elseif d:IsA("ValueBase") and string.find(d.Name, "Scale") then
			table.insert(hapus, d)
		end
	end
	for _, d in hapus do
		d:Destroy()
	end

	-- arah & posisi model
	local function letak(n)
		if modeTulang then
			return duniaTulang(tulang[n]).Position
		end
		return bagian[n].Position
	end
	-- tulang bisa miring dari sananya, jadi acuan arahnya badan yang memuat tulang itu
	local wadahTulang = modeTulang and tulang.LowerTorso:FindFirstAncestorWhichIsA("BasePart")
	local acuan = modeTulang and (wadahTulang and wadahTulang.CFrame or duniaTulang(tulang.LowerTorso)).Rotation or bagian.LowerTorso.CFrame.Rotation
	local atas = sumbuTerdekat(acuan, (letak("Head") - letak("LowerTorso")).Unit)
	local kananKasar = letak("RightUpperArm") - letak("LeftUpperArm")
	kananKasar -= atas * kananKasar:Dot(atas)
	local kanan = sumbuTerdekat(acuan, kananKasar.Unit)
	local belakang = kanan:Cross(atas)

	-- skala: samakan tinggi dengan spesifikasi, apa pun satuan saat impor
	local lo, hi = math.huge, -math.huge
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and (not asli or d:IsA("MeshPart")) then
			local s, c = d.Size / 2, d.CFrame
			local r = math.abs(c.XVector:Dot(atas)) * s.X + math.abs(c.YVector:Dot(atas)) * s.Y + math.abs(c.ZVector:Dot(atas)) * s.Z
			local p = d.Position:Dot(atas)
			lo, hi = math.min(lo, p - r), math.max(hi, p + r)
		end
	end
	local rasio = (spec.Atas - spec.Bawah) / math.max(hi - lo, 1e-4)
	if asli and math.abs(rasio - 1) > 0.015 then
		model:ScaleTo(model:GetScale() * rasio)
	end
	local rot = CFrame.fromMatrix(Vector3.zero, kanan, atas, belakang)
	local pusat
	if modeTulang then
		pusat = duniaTulang(tulang.LowerTorso).Position
	else
		pusat = bagian.LowerTorso.Position - rot * spec.Pusat.LowerTorso
	end
	local F = CFrame.new(pusat) * rot

	-- akar baru
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "HumanoidRootPart" or d.Name == "RootPart") then
			if d:FindFirstChildWhichIsA("Bone", true) then
				d.Name = "AkarImpor" -- wadah Bone, jangan dibuang
				d.Transparency = 1
			else
				d:Destroy()
			end
		end
	end
	local akar = Instance.new("Part")
	akar.Name = "HumanoidRootPart"
	akar.Size = Vector3.new(2, 2, 1)
	akar.Transparency = 1
	akar.Anchored = true
	akar.CFrame = F
	akar.Parent = model
	model.PrimaryPart = akar

	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanTouch, d.CanQuery = false, false, false
			d.CollisionGroup = "Wujud"
			d.Massless = true
			d.Anchored = d == akar
			d.CastShadow = d ~= akar
		end
	end
	if modeTulang then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d ~= akar then
				-- Weld biasa, bukan WeldConstraint: yang itu mengunci ulang jaraknya kalau dipindah di luar workspace
				local w = Instance.new("Weld")
				w.C0 = F:ToObjectSpace(d.CFrame)
				w.Part0, w.Part1 = akar, d
				w.Parent = akar
			end
		end
		for n, b in tulang do
			b:SetAttribute("Diam", F:ToObjectSpace(duniaTulang(b)).Rotation)
		end
		for _, d in model:GetDescendants() do -- tulang senjata: letak diamnya terhadap badan
			if d:IsA("Bone") and d.Name == "Bat" then
				d:SetAttribute("Letak", F:ToObjectSpace(duniaTulang(d)))
			end
		end
	else
		for _, j in Gerak.Sendi do
			local ind = Gerak.Induk[j]
			local p0, p1 = ind and bagian[ind] or akar, bagian[j]
			local titik = F * CFrame.new(spec.Sendi[j])
			local m = Instance.new("Motor6D")
			m.Name = NAMA_SENDI[j]
			m.Part0, m.Part1 = p0, p1
			m.C0 = p0.CFrame:ToObjectSpace(titik)
			m.C1 = p1.CFrame:ToObjectSpace(titik)
			m:SetAttribute("Sendi", j)
			m.Parent = p1
			p1.Name = j
		end
	end

	-- pengendali animasi (untuk animasi buatan sendiri)
	local h = model:FindFirstChildWhichIsA("Humanoid", true)
	if h then
		h.AutomaticScalingEnabled = false
		h.BreakJointsOnDeath = false
		h.RequiresNeck = false
		h.EvaluateStateMachine = false
		h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	else
		h = model:FindFirstChildWhichIsA("AnimationController", true)
		if not h then
			h = Instance.new("AnimationController")
			h.Parent = model
		end
	end
	if not h:FindFirstChildOfClass("Animator") then
		local a = Instance.new("Animator")
		a.Parent = h
	end
	model:SetAttribute("Asli", asli)
	return model
end

--[[ TEMPELAN — aksesori skin (topi, helm, sarung) yang ikut bergerak bersama badan.
	Tiap MeshPart punya atribut Sendi (bagian badan yang diikuti) dan Letak (posisi terhadap badan saat berdiri diam). ]]
function Rakit.tempel(model, nama, wadah)
	local akar = model:FindFirstChild("HumanoidRootPart")
	local spec = RigSpec[nama]
	for _, a in wadah:GetChildren() do
		local sendi, letak = a:GetAttribute("Sendi"), a:GetAttribute("Letak")
		if a:IsA("BasePart") and sendi and letak then
			local p = a:Clone()
			p.Name = "Tempelan" .. a.Name
			p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
			p.CollisionGroup = "Wujud"
			p.CFrame = akar.CFrame * letak
			local badan = model:FindFirstChild(sendi, true)
			if badan and badan:IsA("BasePart") then
				p.Anchored = false
				local w = Instance.new("Weld")
				w.Part0, w.Part1 = badan, p
				w.C0 = badan.CFrame:ToObjectSpace(p.CFrame)
				w.Parent = p
			elseif spec and spec.Sendi[sendi] then -- badan bertulang (Tung Tung): letaknya diatur tiap frame oleh Wujud
				p.Anchored = true
				p:SetAttribute("Tulang", sendi)
			end
			p.Parent = model
		end
	end
end

-- ROK DALAM — badan 15 potong: rok yang terbelah di paha digandakan dan ditempel ke pinggul, jadi roknya tetap utuh saat kaki melebar
function Rakit.rokDalam(model, kecil)
	local pinggul = model:FindFirstChild("LowerTorso", true)
	if not (pinggul and pinggul:IsA("BasePart")) then
		return
	end
	for _, n in { "LeftUpperLeg", "RightUpperLeg" } do
		local paha = model:FindFirstChild(n, true)
		if paha and paha:IsA("MeshPart") then
			local p = paha:Clone()
			for _, d in p:GetDescendants() do
				if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Attachment") then
					d:Destroy()
				end
			end
			p.Name = "RokDalam" .. n
			p.Size = paha.Size * kecil
			p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
			p.CFrame = paha.CFrame
			p.Anchored = false
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = pinggul, p
			w.C0 = pinggul.CFrame:ToObjectSpace(p.CFrame)
			w.Parent = p
			p.Parent = model
		end
	end
end

-- ambil penggerak sendi dari klon templat
function Rakit.sendi(model)
	local out = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Motor6D") then
			local j = d:GetAttribute("Sendi")
			if j then
				out[j] = { obj = d }
			end
		elseif d:IsA("Bone") then
			local r = d:GetAttribute("Diam")
			local n = namaBersih(d.Name)
			if r and RigSpec.Pocong.Sendi[n] then
				out[n] = { obj = d, rot = r, inv = r:Inverse() }
			end
		end
	end
	return out
end

return Rakit
