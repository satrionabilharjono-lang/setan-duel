--!nonstrict
--[[
	LEGENDA — isi panggung Paket Legenda di lobi: karakter dan skin yang didapat berdiri hidup di sana, dengan harga dan tombol belinya.
	Panggungnya ada di Workspace > Lobi > PanggungLegenda; karakter berdiri di tiap part TempatLegenda (atribut Karakter = namanya). Isi paketnya dibaca dari Config.Gamepass.Legenda.Karakter.
]]
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Wujud = require(script.Parent.Wujud)
local Milik = require(script.Parent.Milik)
local C, JUDULB, ISIB = A.C, A.JUDULB, A.ISIB
local buat = A.buat
local saya = Players.LocalPlayer
local Legenda = {}
local JAUH = 95 -- lebih jauh dari ini karakternya diam, tidak dihitung
local PASS = Config.Gamepass.Legenda
local EMAS = Color3.fromRGB(255, 206, 112)

function Legenda.pasang(lokasi, hemat, bukaLemari, sibuk) -- -> { tampil(ya), langkah(dt) }
	local m = lokasi and lokasi:FindFirstChild("PanggungLegenda", true)
	local papan = m and m:FindFirstChild("PapanLegenda")
	if not papan then
		return { tampil = function() end, langkah = function() end }
	end
	------------------------------------------------ papan nama dan harga
	local g = buat("SurfaceGui", { Name = "Papan", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(900, 204), LightInfluence = 0, Brightness = 1.4, MaxDistance = 220, Parent = papan })
	local function tulis(nama, isi, huruf, warna, y, t)
		return buat("TextLabel", { Name = nama, BackgroundTransparency = 1, FontFace = huruf, TextScaled = true, TextColor3 = warna, Text = isi, Position = UDim2.fromOffset(40, y), Size = UDim2.fromOffset(820, t), Parent = g })
	end
	tulis("Judul", string.upper(PASS.Nama), JUDULB, EMAS, 14, 92)
	local ket = tulis("Harga", "", ISIB, C.tulang, 122, 50)
	local pusat = m.DepanLegenda.Position
	local tanda = buat("ProximityPrompt", { Name = "BeliLegenda", ActionText = "Beli paket", ObjectText = PASS.Nama, HoldDuration = 0, MaxActivationDistance = 13, RequiresLineOfSight = false, Parent = m.DepanLegenda })
	local skin, harga = 0, nil
	for _, id in PASS.Karakter do
		skin += Config.Skin[id] and 1 or 0
	end
	local function punya()
		return saya:GetAttribute("GP_Legenda") == true
	end
	local function segar()
		local isi = `{#PASS.Karakter - skin} karakter + {skin} skin`
		if punya() then
			ket.Text = isi .. "  ·  SUDAH KAMU MILIKI"
		else
			ket.Text = isi .. (harga and `  ·  {utf8.char(0xE002)} {Milik.ribuan(harga)}` or "")
		end
		tanda.ActionText = punya() and "Buka Wardrobe" or "Beli paket"
	end
	segar()
	saya:GetAttributeChangedSignal("GP_Legenda"):Connect(segar)
	if PASS.Id > 0 then
		task.spawn(function()
			for k = 1, 3 do
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfoAsync(PASS.Id, Enum.InfoType.GamePass)
				end)
				if ok and type(info) == "table" then
					harga = info.PriceInRobux
					segar()
					return
				end
				task.wait(k * 3)
			end
		end)
	end
	tanda.Triggered:Connect(function()
		if sibuk() then
			return
		elseif punya() then
			bukaLemari()
		elseif PASS.Id > 0 then
			pcall(function()
				MarketplaceService:PromptGamePassPurchase(saya, PASS.Id)
			end)
		end
	end)

	------------------------------------------------ karakternya
	local tempat = {}
	for _, d in m:GetChildren() do
		local id = d.Name == "TempatLegenda" and d:GetAttribute("Karakter")
		local K = id and Config.Karakter[id]
		if K then
			local akar = d:Clone() -- badan tak terlihat yang diikuti gambarnya, sama seperti di altar
			akar.Name = "TiangLegenda"
			akar.CFrame = d.CFrame + Vector3.new(0, Config.Badan.UkuranRoot.Y / 2 + Config.Badan.TinggiPinggul, 0)
			akar.Parent = lokasi
			local b = buat("BillboardGui", { Name = "NamaLegenda", Size = UDim2.fromScale(5, 1.25), StudsOffsetWorldSpace = Vector3.new(0, 4.9, 0), MaxDistance = 42, LightInfluence = 0, Parent = akar })
			buat("TextLabel", { BackgroundTransparency = 1, FontFace = JUDULB, TextScaled = true, TextColor3 = C.tulang, Size = UDim2.fromScale(1, 0.62), Text = K.Nama, Parent = b }, { buat("UIStroke", { Color = C.malam, Thickness = 2, Transparency = 0.3 }) })
			buat("TextLabel", { BackgroundTransparency = 1, FontFace = ISIB, TextScaled = true, TextColor3 = EMAS, Position = UDim2.fromScale(0, 0.62), Size = UDim2.fromScale(1, 0.38), Text = Config.Skin[id] and "SKIN" or "KARAKTER", Parent = b }, { buat("UIStroke", { Color = C.malam, Thickness = 1.5, Transparency = 0.3 }) })
			table.insert(tempat, { id = id, urut = d:GetAttribute("Urut") or 0, akar = akar, utang = 0 })
		end
	end
	table.sort(tempat, function(a, b)
		return a.urut < b.urut
	end)
	local nomor, giliran = 0, 0
	local aku = {}
	function aku.tampil(ya)
		nomor += 1
		local n = nomor
		if not ya then
			for _, t in tempat do
				if t.wujud then
					t.wujud:hancur()
					t.wujud = nil
				end
			end
			return
		end
		task.spawn(function() -- dimunculkan satu per satu supaya masuk lobi tidak tersendat
			for _, i in { 2, 3, 1, 4 } do
				task.wait(0.35)
				if n ~= nomor then
					return
				end
				local t = tempat[i]
				if t and not t.wujud then
					t.wujud = Wujud.baru(t.id, t.akar)
				end
			end
		end)
	end
	function aku.langkah(dt)
		local cam = workspace.CurrentCamera
		local ke = cam and pusat - cam.CFrame.Position
		local terlihat = ke and ke.Magnitude < JAUH and (ke.Magnitude < 16 or cam.CFrame.LookVector:Dot(ke.Unit) > 0.2)
		giliran += 1
		for i, t in tempat do
			if t.wujud then
				t.utang = math.min(t.utang + dt, 0.1)
				if not t.mulai or terlihat and (not hemat or (giliran + i) % 2 == 0) then -- HP: tiap karakter dihitung selang satu frame
					t.wujud:langkah(t.utang)
					t.utang, t.mulai = 0, true
				end
			else
				t.mulai = nil
			end
		end
	end
	return aku
end

return Legenda
