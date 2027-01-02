--!nonstrict
-- WUJUD — tubuh setan yang terlihat. Mengikuti badan fisik dan memutar gerakan dari modul Gerak.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Rakit = require(Shared.Rakit)
local Gerak = require(Shared.Gerak)
local RigSpec = require(Shared.RigSpec)
local Hemat = require(script.Parent.Hemat)
local Skill = require(script.Parent.Skill)
local Gerakan = require(script.Parent.Gerakan)
local Adegan = require(script.Parent.Adegan)
local Awan = require(script.Parent.Awan)

local Wujud = {}
Wujud.__index = Wujud
local templat = {}
local TINGGI = Config.Badan.UkuranRoot.Y / 2 + Config.Badan.TinggiPinggul

local function ambilTemplat(nama)
	if not templat[nama] then
		local w = ReplicatedStorage:WaitForChild("ModelKarakter", 10)
		local kulit = w and w:FindFirstChild("Skin") and w.Skin:FindFirstChild(nama)
		-- isi skin: Model (badan sendiri), SurfaceAppearance (kulit baru untuk badan aslinya), atau Folder berisi salah satunya + aksesori
		local wadah = kulit and kulit:IsA("Folder") and kulit or nil
		local badan = kulit and (wadah and wadah:FindFirstChildOfClass("Model") or kulit:IsA("Model") and kulit) or nil
		local warna = kulit and (wadah and wadah:FindFirstChildOfClass("SurfaceAppearance") or kulit:IsA("SurfaceAppearance") and kulit) or nil
		templat[nama] = Rakit.templat(nama, badan or w and w:FindFirstChild(Config.dasar(nama)))
		if warna and not badan then
			for _, d in templat[nama]:GetDescendants() do
				if d:IsA("SurfaceAppearance") then
					local baru = warna:Clone()
					baru.Name = "SurfaceAppearance"
					baru.Parent = d.Parent
					d:Destroy()
				end
			end
		end
		if Config.Karakter[nama].RokDalam then
			Rakit.rokDalam(templat[nama], Config.Karakter[nama].RokDalam)
		end
		if wadah then
			Rakit.tempel(templat[nama], nama, wadah)
		end
		Hemat.model(nama, templat[nama])
	end
	return templat[nama]
end
Wujud.muatAwal = ambilTemplat
Wujud.sudahTampil = {} -- karakter yang teksturnya sudah pernah digambar di sesi ini
-- salinan ringan untuk gambar kecil di layar: pose diam, tanpa peta tekstur berat. -> model, letak wajah
function Wujud.potret(nama)
	local m = ambilTemplat(nama):Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			local p = d.Parent
			local ringan = Hemat.ringan(nama, p)
			if ringan and p:IsA("MeshPart") then
				p.TextureID = ringan
			end
			d:Destroy()
		end
	end
	local s = RigSpec[nama]
	return m, m:FindFirstChild("HumanoidRootPart").CFrame * CFrame.new(0, (s.Sendi.Head.Y + s.Ujung.HeadTop.Y) / 2, s.Ujung.HeadTop.Z)
end

-- jauh = badan ini digerakkan komputer lain, jadi posisinya dihaluskan lebih kuat
function Wujud.baru(nama, root, jauh)
	local self = setmetatable({}, Wujud)
	self.nama = nama
	Wujud.sudahTampil[nama] = true
	self.root = root -- badan fisik (Part)
	self.jauh = jauh
	self.spec = RigSpec[nama]
	self.model = ambilTemplat(nama):Clone()
	self.model.Name = "Wujud" .. nama
	self.akar = self.model:WaitForChild("HumanoidRootPart")
	self.sendi = Rakit.sendi(self.model)
	self.skalaAsal = self.model:GetScale()
	self.K = Config.Karakter[nama]
	self.gerak = Gerak.baru(nama, Config.Karakter[nama].Gaya)
	self.gerak.awan = self.gerak.data.Awan == true -- Zeus dan skin-nya berdiri di atas awan petir
	self.lagu = {} -- track animasi buatan sendiri
	self.terakhir = {}
	self.posLama = root.Position
	self.pos = nil
	self.yawLama = nil
	self.v = Vector3.zero
	self.transparan, self.tuTransparan = 0, 0
	self.bagian = {}
	for _, d in self.model:GetDescendants() do
		if d:IsA("BasePart") and d ~= self.akar then
			table.insert(self.bagian, d)
			local j = d:GetAttribute("Tulang")
			if j then -- aksesori yang mengikuti tulang
				self.ikut = self.ikut or {}
				table.insert(self.ikut, { p = d, j = j, cf = (CFrame.new(self.spec.Sendi[j]) * self.gerak.A[j]):Inverse() * self.akar.CFrame:ToObjectSpace(d.CFrame) })
			end
		end
	end
	-- redam warna kulit yang terlalu terang (kain putih Pocong) supaya lipatannya tetap terlihat
	local redup = Config.Karakter[nama].Redup
	if redup then
		for _, d in self.model:GetDescendants() do
			if d:IsA("SurfaceAppearance") and not d.Parent:GetAttribute("Sendi") then
				pcall(function()
					d.Color = redup
				end)
			end
		end
	end
	self:_tempatkan()
	self.model.Parent = workspace
	self:_hiasan()
	self.skill = Skill.baru(self)
	self.efek = Gerakan.baru(self)
	self.awan = self.gerak.awan and Awan.baru(self) or nil
	for _, t in self.skill.jejak do
		table.insert(self.jejak, t)
	end
	return self
end

function Wujud:bagianSendi(n) -- part untuk menempelkan efek
	local p = self.model:FindFirstChild(n, true)
	return p and p:IsA("BasePart") and p or self.akar
end

function Wujud:_hiasan()
	local K = Config.Karakter[self.nama]
	-- jejak ayunan
	self.jejak = {}
	local daftar = K.Gaya == "Lompat" and { "Head" } or { "RightHand", "LeftHand" }
	local asli = Config.dasar(self.nama)
	if asli == "Dukun" or asli == "TungTung" then
		daftar = {} -- jejaknya ada di senjata
	end
	for _, n in daftar do
		local p = self.model:FindFirstChild(n, true)
		if p and p:IsA("BasePart") then
			local a, b = Instance.new("Attachment"), Instance.new("Attachment")
			local s = p.Size
			a.Position = Vector3.new(0, s.Y * 0.45, 0)
			b.Position = Vector3.new(0, -s.Y * 0.55, 0)
			a.Parent, b.Parent = p, p
			local t = Instance.new("Trail")
			t.Attachment0, t.Attachment1 = a, b
			t.Lifetime = 0.16
			t.MinLength = 0.05
			t.LightEmission = 0.6
			t.Color = ColorSequence.new(K.Warna:Lerp(Color3.new(1, 1, 1), 0.35), K.Aura)
			t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(1, 1) })
			t.WidthScale = NumberSequence.new(1, 0.4)
			t.Enabled = false
			t.Parent = p
			table.insert(self.jejak, t)
		end
	end
	-- kabut tipis di kaki
	local k = Instance.new("ParticleEmitter")
	k.Texture = "rbxasset://textures/particles/smoke_main.dds"
	k.Rate = 9
	k.Lifetime = NumberRange.new(1.2, 2.2)
	k.Speed = NumberRange.new(0.3, 1.2)
	k.SpreadAngle = Vector2.new(180, 20)
	k.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 3.4) })
	k.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(1, 1) })
	k.Color = ColorSequence.new(K.Aura:Lerp(Color3.fromRGB(190, 200, 210), 0.55))
	k.Rotation = NumberRange.new(0, 360)
	k.RotSpeed = NumberRange.new(-25, 25)
	k.LightInfluence = 0.6
	local at = Instance.new("Attachment")
	at.Position = Vector3.new(0, self.spec.Bawah + 0.4, 0)
	at.Parent = self.akar
	k.Parent = at
	local cahaya = Instance.new("PointLight")
	cahaya.Color = K.Aura
	cahaya.Brightness = 0.25
	cahaya.Range = 9
	cahaya.Shadows = false
	cahaya.Parent = self.akar
	self.sorot = Instance.new("Highlight")
	self.sorot.DepthMode = Enum.HighlightDepthMode.Occluded
	self.sorot.FillTransparency = 1
	self.sorot.OutlineTransparency = 1
	self.sorot.Adornee = self.model
	self.sorot.Parent = self.model
	self.kilatT = 0
end

function Wujud:kilat(warna, kuat, lama)
	self.sorot.FillColor = warna
	self.kilatKuat, self.kilatT, self.kilatLama = kuat, lama, lama
end

-- pegas teredam kritis: halus tanpa kebablasan
local function pegas(x, v, tuju, paruh, dt)
	local y = 1.38629436 / (paruh + 1e-5)
	local j0 = x - tuju
	local j1 = v + j0 * y
	local e = math.exp(-y * dt)
	return (j0 + j1 * dt) * e + tuju, (v - j1 * y * dt) * e
end

function Wujud:_tempatkan(dt)
	local cf = self.paksa or self.root.CFrame -- paksa: letak pasti selama adegan penutup, sama di kedua layar
	local p = cf.Position
	local l = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
	l = l.Magnitude > 0.01 and l.Unit or Vector3.new(0, 0, -1)
	local yaw = math.atan2(-l.X, -l.Z)
	-- perbaikan kecil dari jaringan/fisika diredam di sini, jadi badan tidak bergetar
	if not dt or not self.pos or (self.pos - p).Magnitude > 7 then
		self.pos, self.vpos, self.yaw, self.vyaw = p, Vector3.zero, yaw, 0
	else
		local xz = self.jauh and 0.028 or 0.012
		local vr = self.paksa and Vector3.zero or self.root.AssemblyLinearVelocity
		vr = Vector3.new(vr.X, 0, vr.Z)
		if vr.Magnitude > 60 then
			vr = vr.Unit * 60
		end
		-- dorong target sejauh keterlambatan pegas, jadi halus tapi tidak tertinggal
		self.pos, self.vpos = pegas(self.pos, self.vpos, p + vr * (2 * xz / 1.38629436), xz, dt)
		local y
		self.y, y = pegas(self.y or p.Y, self.vy or 0, p.Y, 0.045, dt)
		self.vy = y
		local beda = (yaw - self.yaw + math.pi) % (2 * math.pi) - math.pi
		self.yaw, self.vyaw = pegas(self.yaw, self.vyaw, self.yaw + beda, self.jauh and 0.045 or 0.028, dt)
	end
	if not dt or math.abs((self.y or p.Y) - p.Y) > 4 then
		self.y, self.vy = p.Y, 0
	end
	l = Vector3.new(-math.sin(self.yaw), 0, -math.cos(self.yaw))
	self.dasar = CFrame.lookAlong(Vector3.new(self.pos.X, self.y - TINGGI - self.spec.Bawah * (self.besar or 1), self.pos.Z), l)
	self.akar.CFrame = self.dasar
	return l
end

function Wujud:main(id, info)
	info = info or {}
	self.id = id
	self:_tutupAdegan()
	self:_hentikanLagu()
	local A = Config.Karakter[self.nama].Animasi[id]
	if A and A.Id and A.Id ~= "" then
		local t = self.lagu[id]
		if t == nil then
			local an = Instance.new("Animation")
			an.AnimationId = A.Id
			local ok, hasil = pcall(function()
				return self.model:FindFirstChildWhichIsA("Animator", true):LoadAnimation(an)
			end)
			t = ok and hasil or false
			if not ok then
				warn(`[SetanDuel] Animasi {self.nama}.{id} gagal dimuat: {hasil}`)
			end
			self.lagu[id] = t
		end
		if t then
			local kenaKu = info.Kena and info.Kena[1] or info.Selesai or 0.5
			local laju = (A.Kena or kenaKu) / kenaKu
			t.Priority = Enum.AnimationPriority.Action
			t:Play(0, 1, laju)
			if (info.Lewat or 0) > 0 then
				t.TimePosition = info.Lewat * laju
			end
			self.laguAktif = t
			self.lajuLagu = laju
		end
	end
	if info.Adegan then -- panggung khas: hanya di adegan masuk
		self:_tempatkan()
		self.adegan = Adegan.baru(self, info.Adegan == "Menu")
	end
	return self.gerak:main(id, info)
end

function Wujud:letakkan(cf) -- cf = kunci di letak ini (tanpa bergeser pelan); kosong = ikut badan fisik lagi
	self.paksa = cf
	if cf then
		self:_tempatkan()
		if self.akarGeser then -- _tempatkan menaruh akar mesh kembali tegak di lantai; pasang lagi pose terbangnya
			self.akar.CFrame = self.dasar * self.akarGeser
		end
		self.posLama = self.pos
	end
end

function Wujud:_tutupAdegan(langsung)
	if self.adegan then
		self.adegan:selesai(langsung)
		self.adegan = nil
	end
end

function Wujud:pudar(v) -- langsung, tanpa peralihan
	self.transparan, self.tuTransparan = v, v
	for _, p in self.bagian do
		p.LocalTransparencyModifier = v
	end
end
function Wujud:sembunyi(ya) -- belum gilirannya tampil
	self.model.Parent = not ya and workspace or nil
end

function Wujud:_hentikanLagu()
	if self.laguAktif then
		self.laguAktif:Stop(0)
		self.laguAktif = nil
	end
end

function Wujud:berhenti(blend)
	self.id = nil
	self:_tutupAdegan()
	self:_hentikanLagu()
	self.gerak:stop(blend)
end

function Wujud:beku(detik)
	self.gerak:beku(detik)
	local t = self.laguAktif
	if t then
		t:AdjustSpeed(0)
		task.delay(detik, function()
			if self.laguAktif == t then
				t:AdjustSpeed(self.lajuLagu)
			end
		end)
	end
end

function Wujud:_ukur() -- ukuran badan mengikuti gerakannya (Besar di data pose). Hanya tampilan; jangkauan pukulan tetap hitungan server
	local a = self.gerak.aksi
	local f = a and a.kurva.Info.Besar
	local b = f and f(a.p) or 1
	if math.abs(b - (self.besar or 1)) < 0.004 then
		return
	end
	self.besar = b ~= 1 and b or nil
	self.gerak.besar = self.besar
	self.model:ScaleTo(b * self.skalaAsal)
	self.dasar = CFrame.new(self.dasar.X, self.y - TINGGI - self.spec.Bawah * b, self.dasar.Z) * self.dasar.Rotation
	self.akar.CFrame = self.dasar
end

function Wujud:langkah(dt)
	if not self.root.Parent then
		return
	end
	local hadap = self:_tempatkan(dt)
	local pos = self.pos
	local geser = pos - self.posLama
	self.posLama = pos
	local v = dt > 0 and Vector3.new(geser.X, 0, geser.Z) / dt or Vector3.zero
	if v.Magnitude > 75 then -- teleport, bukan gerakan
		v = Vector3.zero
	end
	self.v = self.v:Lerp(v, 1 - math.exp(-dt * 40))
	local lokal = CFrame.lookAlong(Vector3.zero, hadap):VectorToObjectSpace(self.v)
	local yaw = math.atan2(-hadap.X, -hadap.Z)
	local dy = self.yawLama and (yaw - self.yawLama + math.pi) % (2 * math.pi) - math.pi or 0
	self.yawLama = yaw

	local luar
	if self.laguAktif then
		if self.laguAktif.IsPlaying then
			luar = {}
			for j, s in self.sendi do
				local T = s.obj.Transform
				if T ~= self.terakhir[j] then -- sendi ini digerakkan Animator
					if s.rot then
						T = CFrame.new(s.rot * T.Position) * (s.rot * T.Rotation * s.inv)
					end
					luar[j] = T
				end
			end
		else
			self.laguAktif = nil
		end
	end
	local hasil = self.gerak:langkah(dt, lokal, dt > 0 and dy / dt or 0, luar)
	self:_ukur()
	-- Badan satu mesh bertulang (Tung Tung): sebagian kulit lengan dan kakinya terikat ke akar mesh, bukan ke tulang. Kalau hanya tulang
	-- pinggangnya yang terbang, kulit itu tertinggal di lantai dan memanjang. Jadi akar mesh-nya yang dipindah, pinggangnya diam terhadap akar.
	local pinggang = self.sendi.LowerTorso
	self.akarGeser = pinggang and pinggang.rot and not luar and hasil.LowerTorso or nil
	if self.akarGeser then
		self.akar.CFrame = self.dasar * self.akarGeser
	end
	for j, s in self.sendi do
		local T = self.akarGeser and j == "LowerTorso" and CFrame.identity or hasil[j]
		if self.besar and j == "LowerTorso" then
			T = CFrame.new(T.Position * self.besar) * T.Rotation
		end
		if s.rot then
			T = CFrame.new(s.inv * T.Position) * (s.inv * T.Rotation * s.rot)
		end
		s.obj.Transform = T
		self.terakhir[j] = s.obj.Transform
	end
	if self.ikut then
		for _, t in self.ikut do
			t.p.CFrame = self.dasar * self.gerak:letak(t.j) * t.cf
		end
	end

	self.skill:langkah(dt)
	self.efek:langkah(dt)
	if self.awan then
		self.awan:langkah(dt)
	end
	if self.adegan then
		local a = self.gerak.aksi
		if a and self.id == "Masuk" then
			self.adegan:langkah(a.p, dt)
		else
			self:_tutupAdegan()
		end
	end

	-- jejak hanya menyala di sekitar pukulan
	local a = self.gerak.aksi
	local nyala = false
	if a and #a.tonggak > 1 then
		local p = a.p
		local k = math.max(1, math.min(math.floor(p + 0.6), #a.tonggak - 1))
		nyala = p > k - 0.42 and p < k + 0.22
	end
	for _, t in self.jejak do
		t.Enabled = nyala
	end
	if self.kilatT > 0 then
		self.kilatT -= dt
		local u = math.clamp(self.kilatT / self.kilatLama, 0, 1)
		self.sorot.FillTransparency = 1 - self.kilatKuat * u * u
	elseif self.sorot.FillTransparency < 1 then
		self.sorot.FillTransparency = 1
	end
	if self.transparan ~= self.tuTransparan then
		self.transparan += (self.tuTransparan - self.transparan) * (1 - math.exp(-dt * 18))
		-- harus genap: sisa 0,01 saja membuat badan digambar sebagai benda tembus, dan belakang kepala menimpa muka
		if math.abs(self.transparan - self.tuTransparan) < 0.02 then
			self.transparan = self.tuTransparan
		end
		for _, p in self.bagian do
			p.LocalTransparencyModifier = self.transparan
		end
	end
end

function Wujud:hancur()
	self:_tutupAdegan(true)
	self:_hentikanLagu()
	self.efek:hancur()
	self.model:Destroy()
end

return Wujud
