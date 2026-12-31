--!nonstrict
-- PEMBUKA — layar judul saat game dibuka. Menutupi pemuatan model dan suara, lalu terbuka ke menu.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local A = require(script.Parent.Alat)
local Kilau = require(script.Parent.Kilau)
local Efek = require(script.Parent.Efek)
local Panel = require(script.Parent.Panel)
local C = A.C
local kotak, teks, tween, buat = A.kotak, A.teks, A.tween, A.buat
local Pembuka = { selesai = false }
local MINIMAL, MAKSIMAL = 4.6, 10

function Pembuka.mulai(saatTerbuka)
	if not Config.Tampilan.Pembuka then
		Pembuka.selesai = true
		return
	end
	local layar = A.layar("SetanPembuka", 30)
	local gelap = buat("CanvasGroup", { BackgroundColor3 = Color3.fromRGB(7, 7, 7), BorderSizePixel = 0, Active = true, Position = UDim2.fromOffset(-60, -60), Size = UDim2.new(1, 120, 1, 120), Parent = layar })
	Panel.usang(gelap, "Kuburan", 0.78)
	local bara = Kilau.bara(gelap, Config.Tampilan.Bara * 1.6, Color3.fromRGB(161, 161, 161))
	local w = A.wadah(gelap, 0.5, 0.5, 0.5, 0.48, 1100, 300)
	local skala = buat("UIScale", { Scale = 1.08 })
	local isi = kotak({ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Parent = w }, { skala })
	local grup, buka = Kilau.tabir(isi, { Position = UDim2.fromOffset(0, 30), Size = UDim2.fromOffset(1100, 180) })
	local judul = A.teksBesar({ Text = "SETAN DUEL", FontFace = A.JUDULB, TextSize = 150, Size = UDim2.fromScale(1, 1), Parent = grup })
	Kilau.logam(judul, C.tulang)
	local lintas = Kilau.lintasTeks(judul)
	local alas = kotak({ BackgroundColor3 = C.tulang, BackgroundTransparency = 0.85, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 226), Size = UDim2.fromOffset(420, 2), Parent = isi })
	local maju = kotak({ BackgroundColor3 = C.kunyit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1.5), Parent = alas })
	tween(skala, 3.4, { Scale = 1 }, Enum.EasingStyle.Sine)
	task.delay(0.25, function()
		buka(true, 1.3)
		Efek.suara("Pembuka")
	end)
	task.delay(1.7, lintas, 1.1)
	task.delay(3.4, lintas, 1.1)
	local t0 = os.clock()
	local kemajuan = 0
	function Pembuka.maju(u)
		kemajuan = math.max(kemajuan, u)
	end
	task.spawn(function()
		local u = 0
		while true do
			local lewat = os.clock() - t0
			local tuju = math.min(kemajuan, lewat / MINIMAL)
			u += (tuju - u) * 0.25
			maju.Size = UDim2.fromScale(math.clamp(u, 0, 1), 1.5)
			if (kemajuan >= 1 and lewat >= MINIMAL) or lewat > MAKSIMAL then
				break
			end
			task.wait(0.03)
		end
		tween(maju, 0.2, { Size = UDim2.fromScale(1, 1.5) })
		task.wait(0.25)
		Efek.suara("Sapu")
		tween(skala, 0.6, { Scale = 1.25 }, Enum.EasingStyle.Quad)
		tween(gelap, 0.6, { GroupTransparency = 1 }, Enum.EasingStyle.Quad)
		Pembuka.selesai = true
		saatTerbuka()
		task.wait(0.65)
		bara.nyala = false
		layar:Destroy()
	end)
end
function Pembuka.maju() end

return Pembuka
