--!nonstrict
--[[
	PODIUM — dua papan juara di lobi: TOP MENANG dan TOP BELANJA. Paruh atas papan berisi sepuluh besar,
	dan tiga teratas berdiri di podium di depannya memakai avatar Roblox mereka sendiri (badannya dibuat server, lihat Patung.luau).
	Semua dipasang saat game berjalan di atas papan yang sudah ada di map, jadi map-nya tidak perlu diubah.
]]
local HttpService = game:GetService("HttpService")
local A = require(script.Parent.Alat)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat, kotak, teks, garis, sudut = A.buat, A.kotak, A.teks, A.garis, A.sudut
local V2, V3, CF = Vector2.new, Vector3.new, CFrame.new
local KIRI, KANAN = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local MEDALI = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(206, 206, 208), Color3.fromRGB(176, 176, 178) }
local TINGGI = 4.3 -- tinggi avatar di podium, dari telapak sampai puncak kepala
local LETAK = { { 0, 2.3 }, { 4.35, 1.75 }, { -4.35, 1.4 } } -- { geser ke samping, tinggi podium }; juara 2 di kiri penonton
local DIAM, SORAK = "rbxassetid://507766388", "rbxassetid://507770677" -- gerakan bawaan Roblox (R15)
local DIAM_R6 = "rbxassetid://180435571"
local Podium = {}
local semua = {}

local function batu(induk, ukuran, cf, warna, bahan)
	local p = Instance.new("Part")
	p.Name = "Podium"
	p.Anchored, p.CanTouch, p.CanQuery = true, false, false
	p.CollisionGroup = "Lobi"
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame, p.Color, p.Material = ukuran, cf, warna, bahan
	p.Parent = induk
	return p
end

-- o = { nama = atribut & folder di StatusLobi, judul, sub, angka = fn(n) -> teks, kosong }
function Podium.pasang(lokasi, status, panel, o)
	local g = panel:FindFirstChild("Papan")
	if not g then
		return
	end
	local judul = g:FindFirstChild("Judul")
	if judul then
		judul.Text = o.judul
		judul.ZIndex = 2
	end
	kotak({ Name = "Latar", BackgroundColor3 = C.putih, Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = g }, { buat("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(24, 24, 25), Color3.fromRGB(6, 6, 7)) }) })
	local baris = {}
	for i = 1, 10 do
		local kolom, b = i > 5 and 1 or 0, (i - 1) % 5
		local f = kotak({ BackgroundColor3 = C.tulang, BackgroundTransparency = b % 2 == 0 and 0.93 or 1, Position = UDim2.fromOffset(18 + kolom * 338, 102 + b * 46), Size = UDim2.fromOffset(326, 44), Visible = false, Parent = g }, { sudut(6) })
		local foto = buat("ImageLabel", { BackgroundColor3 = C.arang, BorderSizePixel = 0, AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 38, 0.5, 0), Size = UDim2.fromOffset(38, 38), Parent = f }, { sudut(19) })
		baris[i] = {
			f = f, foto = foto,
			n = teks({ Text = tostring(i), FontFace = JUDULB, TextSize = 28, TextColor3 = MEDALI[i] or C.abu, Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0, 34, 1, 0), Parent = f }),
			a = teks({ Text = "", FontFace = ISIB, TextSize = 24, TextXAlignment = KIRI, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(84, 0), Size = UDim2.new(1, -170, 1, 0), Parent = f }),
			b = teks({ Text = "", FontFace = ISIB, TextSize = 24, TextColor3 = MEDALI[1], TextXAlignment = KANAN, Position = UDim2.new(1, -88, 0, 0), Size = UDim2.new(0, 80, 1, 0), Parent = f }),
		}
	end
	local kosong = teks({ Text = o.kosong, FontFace = ISIB, TextSize = 30, TextWrapped = true, TextColor3 = C.tulang, Position = UDim2.fromOffset(60, 120), Size = UDim2.fromOffset(580, 120), Visible = false, Parent = g })

	-- podium
	local dasar = panel.CFrame * CF(0, -7.8, -3.5)
	local model = Instance.new("Model")
	model.Name = "Podium" .. o.nama
	model.Parent = lokasi
	local slot = {}
	for i, q in LETAK do
		local cf = dasar * CF(q[1], 0, 0)
		batu(model, V3(4.1, q[2] - 0.2, 3.1), cf * CF(0, (q[2] - 0.2) / 2, 0), Color3.fromRGB(58, 46, 52), Enum.Material.Slate)
		batu(model, V3(4.3, 0.2, 3.3), cf * CF(0, q[2] - 0.1, 0), MEDALI[i]:Lerp(C.malam, 0.25), Enum.Material.Metal)
		local plat = batu(model, V3(3.7, q[2] - 0.4, 0.06), cf * CF(0, (q[2] - 0.2) / 2, -1.57), Color3.fromRGB(24, 17, 22), Enum.Material.SmoothPlastic)
		plat.CanCollide, plat.CastShadow = false, false
		local pg = Instance.new("SurfaceGui")
		pg.Face, pg.SizingMode, pg.PixelsPerStud = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 90
		pg.LightInfluence, pg.Brightness, pg.MaxDistance = 0, 1.4, 90
		pg.Parent = plat
		teks({ Text = tostring(i), FontFace = JUDULB, TextScaled = true, TextColor3 = MEDALI[i], Position = UDim2.fromScale(0.02, 0.06), Size = UDim2.fromScale(0.24, 0.88), Parent = pg })
		slot[i] = {
			cf = cf * CF(0, q[2], 0),
			nama = teks({ Text = "", FontFace = ISIB, TextScaled = true, TextXAlignment = KIRI, Position = UDim2.fromScale(0.28, 0.1), Size = UDim2.fromScale(0.69, 0.42), Parent = pg }, { buat("UITextSizeConstraint", { MaxTextSize = 50, MinTextSize = 1 }) }),
			angka = teks({ Text = "", FontFace = ISIB, TextScaled = true, TextXAlignment = KIRI, TextColor3 = MEDALI[i], Position = UDim2.fromScale(0.28, 0.52), Size = UDim2.fromScale(0.69, 0.4), Parent = pg }, { buat("UITextSizeConstraint", { MaxTextSize = 46, MinTextSize = 1 }) }),
		}
	end
	local terang = batu(model, V3(0.2, 0.2, 0.2), dasar * CF(0, 7.2, -4.6), C.putih, Enum.Material.SmoothPlastic)
	terang.CanCollide, terang.Transparency, terang.CastShadow = false, 1, false
	buat("PointLight", { Color = Color3.fromRGB(255, 226, 190), Range = 13, Brightness = 1.5, Shadows = false, Parent = terang })

	local function segar()
		local ok, d = pcall(function()
			return HttpService:JSONDecode(status:GetAttribute(o.nama) or "[]")
		end)
		d = ok and type(d) == "table" and d or {}
		for i, r in baris do
			local q = d[i]
			r.f.Visible = q ~= nil
			if q then
				r.a.Text, r.b.Text = q[1], o.angka(q[2])
				local id = q[3]
				r.foto.Image = type(id) == "number" and id > 0 and `rbxthumb://type=AvatarHeadShot&id={id}&w=150&h=150` or ""
			end
			if slot[i] then
				slot[i].nama.Text = q and q[1] or "Kosong"
				slot[i].nama.TextTransparency = q and 0 or 0.6
				slot[i].angka.Text = q and o.angka(q[2]) .. " " .. o.satuan or ""
			end
		end
		kosong.Visible = #d == 0
	end
	status:GetAttributeChangedSignal(o.nama):Connect(segar)
	segar()

	-- avatar tiga teratas
	local P = { slot = slot, model = model }
	table.insert(semua, P)
	local function buang(s)
		if s.badan then
			s.badan:Destroy()
		end
		s.badan, s.id, s.diam, s.sorak = nil, nil, nil, nil
	end
	local function dirikan(s, asal)
		local batas = os.clock() + 12 -- bagian badannya datang bertahap dari server
		while asal.Parent and #asal:GetDescendants() < (asal:GetAttribute("Isi") or 1) and os.clock() < batas do
			task.wait(0.2)
		end
		if not asal.Parent then
			return
		end
		local m = asal:Clone()
		local akar, kepala, h = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChild("Head"), m:FindFirstChildOfClass("Humanoid")
		if not (akar and kepala and h) then
			m:Destroy()
			return
		end
		buang(s)
		s.badan, s.id = m, asal:GetAttribute("Id")
		local kaki = akar.Size.Y / 2 + (h.RigType == Enum.HumanoidRigType.R6 and akar.Size.Y or h.HipHeight) -- pinggang ke telapak
		local tinggi = kepala.Position.Y + kepala.Size.Y / 2 - akar.Position.Y + kaki
		local skala = tinggi > 0.5 and math.clamp(TINGGI / tinggi, 0.2, 5) or 1
		m:ScaleTo(m:GetScale() * skala)
		m.PrimaryPart = akar
		m:PivotTo(s.cf * CF(0, kaki * skala, 0) * akar.CFrame:ToObjectSpace(m:GetPivot()))
		m.Parent = model
	end
	local nomor = 0
	local function aturBadan(f)
		nomor += 1
		local n = nomor
		task.wait(0.3) -- beberapa perubahan sekaligus diurus satu kali
		if n ~= nomor then
			return
		end
		for i, s in slot do
			local asal
			for _, m in f:GetChildren() do
				if m:GetAttribute("Urut") == i then
					asal = m
				end
			end
			if not asal then
				buang(s)
			elseif s.id ~= asal:GetAttribute("Id") then
				dirikan(s, asal)
			end
		end
	end
	task.spawn(function()
		local w = status:WaitForChild("Patung", 60)
		local f = w and w:WaitForChild(o.nama, 300)
		if not f then
			return
		end
		local function dengar(m)
			m:GetAttributeChangedSignal("Urut"):Connect(function()
				aturBadan(f)
			end)
		end
		f.ChildAdded:Connect(function(m)
			dengar(m)
			aturBadan(f)
		end)
		f.ChildRemoved:Connect(function()
			aturBadan(f)
		end)
		for _, m in f:GetChildren() do
			dengar(m)
		end
		aturBadan(f)
	end)
end

-- gerakan berhenti kalau lobinya sempat dilepas dari dunia (selama duel), jadi dinyalakan lagi saat kembali
local function putar(s, i)
	local h = s.badan and s.badan:FindFirstChildOfClass("Humanoid")
	if not h then
		return
	end
	if not s.diam then
		local an = h:FindFirstChildOfClass("Animator") or buat("Animator", { Parent = h })
		local r6 = h.RigType == Enum.HumanoidRigType.R6
		s.diam = an:LoadAnimation(buat("Animation", { AnimationId = r6 and DIAM_R6 or DIAM }))
		s.diam.Looped, s.diam.Priority = true, Enum.AnimationPriority.Idle
		if i == 1 and not r6 then
			s.sorak = an:LoadAnimation(buat("Animation", { AnimationId = SORAK }))
			s.sorak.Looped, s.sorak.Priority = false, Enum.AnimationPriority.Action
		end
		s.lagi = os.clock() + 4
	end
	if not s.diam.IsPlaying then
		s.diam:Play(0.2)
		s.diam.TimePosition = i * 0.7
	end
	if s.sorak and os.clock() > s.lagi then
		s.lagi = os.clock() + 11 + math.random() * 5
		s.sorak:Play(0.25)
	end
end
function Podium.mulai(aktif) -- aktif() = sedang di lobi
	task.spawn(function()
		while true do
			task.wait(1)
			if aktif() then
				for _, P in semua do
					for i, s in P.slot do
						if s.badan and s.badan:IsDescendantOf(workspace) then
							pcall(putar, s, i)
						end
					end
				end
			end
		end
	end)
end

return Podium
