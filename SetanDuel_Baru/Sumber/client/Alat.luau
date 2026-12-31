--!nonstrict
-- ALAT — pembuat elemen layar yang dipakai Layar, Kartu, dan MenuUtama.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
-- menu 2D hitam, putih, dan abu-abu. Warna hanya untuk layar duel (nyawa, ronde, aura), harga, tombol PLAY, dan tanda silang
local C = {
	malam = Color3.fromRGB(7, 7, 8), arang = Color3.fromRGB(26, 26, 27), tulang = Color3.fromRGB(238, 238, 238),
	abu = Color3.fromRGB(148, 148, 150), darah = Color3.fromRGB(150, 24, 26), kunyit = Color3.fromRGB(226, 226, 226), putih = Color3.new(1, 1, 1),
	emas = Color3.fromRGB(255, 196, 64), merah = Color3.fromRGB(214, 34, 40),
}
local JUDUL = Font.fromEnum(Enum.Font.RobotoCondensed)
local JUDULB = Font.new(JUDUL.Family, Enum.FontWeight.Bold)
local ISI = Font.fromEnum(Enum.Font.BuilderSans)
local ISIB = Font.new(ISI.Family, Enum.FontWeight.Bold)

local function netral(w) -- warna karakter, arena, atau gelar -> abu-abu terang yang setara, supaya tampilan tetap hitam putih
	local l = 0.299 * w.R + 0.587 * w.G + 0.114 * w.B
	l = 0.5 + 0.45 * l
	return Color3.new(l, l, l)
end
local function buat(kelas, sifat, anak)
	local o = Instance.new(kelas)
	for k, v in sifat do
		if k ~= "Parent" then
			o[k] = v
		end
	end
	for _, a in anak or {} do
		a.Parent = o
	end
	o.Parent = sifat.Parent
	return o
end
local function kotak(s, anak)
	s.BorderSizePixel = 0
	s.BackgroundColor3 = s.BackgroundColor3 or C.malam
	return buat("Frame", s, anak)
end
local function teks(s, anak)
	s.BackgroundTransparency = 1
	s.TextColor3 = s.TextColor3 or C.tulang
	s.FontFace = s.FontFace or ISI
	return buat("TextLabel", s, anak)
end
-- Roblox membatasi TextSize sampai 100; lebih dari itu labelnya dibesarkan dengan UIScale
local function teksBesar(s, anak)
	local k = math.max(s.TextSize / 100, 1)
	s.TextSize = math.min(s.TextSize, 100)
	local z = s.Size
	s.Size = UDim2.new(z.X.Scale / k, z.X.Offset / k, z.Y.Scale / k, z.Y.Offset / k)
	local t = teks(s, anak)
	buat("UIScale", { Scale = k, Parent = t })
	return t
end
local function sudut(px)
	return buat("UICorner", { CornerRadius = UDim.new(0, px) })
end
local function garis(warna, tebal, tembus)
	return buat("UIStroke", { Color = warna, Thickness = tebal or 1, Transparency = tembus or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function tween(o, lama, tuju, gaya)
	local t = TweenService:Create(o, TweenInfo.new(lama, gaya or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), tuju)
	t:Play()
	return t
end

local gui = Players.LocalPlayer:WaitForChild("PlayerGui")
local function layar(nama, urut)
	return buat("ScreenGui", { Name = nama, ResetOnSpawn = false, IgnoreGuiInset = true, ClipToDeviceSafeArea = false, DisplayOrder = urut, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = gui })
end
-- wadah berukuran tetap yang diskalakan mengikuti layar (rancangan 1280 x 720)
local semuaSkala = {}
local function aturSkala()
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	for _, s in semuaSkala do
		s.Scale = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.5, 1.6)
	end
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(aturSkala)
end
local function wadah(induk, ax, ay, px, py, l, t)
	local skala = buat("UIScale", {})
	table.insert(semuaSkala, skala)
	local w = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(ax, ay), Position = UDim2.fromScale(px, py), Size = UDim2.fromOffset(l, t), Parent = induk }, { skala })
	aturSkala()
	return w
end


-- panel besar di tengah: digeser secukupnya bila judulnya bakal tertimpa tombol Roblox di kiri atas (layar HP atau jendela kecil)
local function hindariTombol(p, l, t, skala)
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local kiri, atas = (v.X - l * skala) / 2, (v.Y - t * skala) / 2
	local batas = game:GetService("UserInputService").TouchEnabled and 226 or 178 -- di HP tombolnya bergeser karena tepi layar melengkung
	local geser = 0
	if atas + 18 * skala < 60 and kiri + 30 * skala < batas then
		geser = math.clamp(batas - (kiri + 30 * skala), 0, math.max(0, kiri - 8))
	end
	p.Position = UDim2.new(0.5, geser, 0.5, 0)
end

-- gembok dari kotak biasa (tanpa gambar): tanda karakter, skin, atau gelar yang masih terkunci
local function gembok(induk, px, warna)
	local g = kotak({ Name = "Gembok", BackgroundTransparency = 1, Size = UDim2.fromOffset(px, px), Parent = induk })
	kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, px * 0.07), Size = UDim2.fromOffset(px * 0.46, px * 0.66), Parent = g }, { buat("UICorner", { CornerRadius = UDim.new(0.5, 0) }), garis(warna, math.max(px * 0.12, 1.5), 0) }) -- lengkungan
	local badan = kotak({ BackgroundColor3 = warna, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromOffset(px * 0.84, px * 0.6), ZIndex = 2, Parent = g }, { sudut(math.max(px * 0.12, 2)) })
	kotak({ BackgroundColor3 = C.malam, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(px * 0.14, px * 0.28), ZIndex = 3, Parent = badan }, { buat("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	return g
end

-- tombol gerak bawaan Roblox di HP: disembunyikan selama adegan dan layar hasil
local function stik(ya)
	local t = gui:FindFirstChild("TouchGui")
	if t and t:IsA("ScreenGui") then
		t.Enabled = ya
	end
end

return {
	stik = stik, gembok = gembok, netral = netral,
	hindariTombol = hindariTombol,
	C = C, JUDULB = JUDULB, ISI = ISI, ISIB = ISIB, buat = buat, kotak = kotak, teks = teks, teksBesar = teksBesar, sudut = sudut, garis = garis,
	tween = tween, layar = layar, wadah = wadah, gui = gui, semuaSkala = semuaSkala, aturSkala = aturSkala,
}
