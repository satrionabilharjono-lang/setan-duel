--!nonstrict
-- PAJANG — karakter 3D hidup di dalam kartu Toko: berdiri dengan sikap khasnya dan berputar pelan.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Gerak = require(Shared.Gerak)
local Pose = require(Shared.Pose)
local RigSpec = require(Shared.RigSpec)
local Rakit = require(Shared.Rakit)
local Wujud = require(script.Parent.Wujud)
local Pajang = {}

function Pajang.baru(vp, nama) -- vp = ViewportFrame -> fungsi langkah(dt, putar), fungsi siap(fn) yang memanggil fn setelah teksturnya termuat
	local m = Wujud.potret(nama)
	local akar = m:FindFirstChild("HumanoidRootPart")
	local spec = RigSpec[nama]
	local gerak = Gerak.baru(nama, Config.Karakter[nama].Gaya)
	local pamer = Pose.Pamer[nama]
	if pamer then -- sikap khusus pajangan
		gerak.siaga = table.clone(gerak.siaga)
		gerak.diam = nil -- sikap pajangan tidak ditimpa rangkaian gestur diam
		for k, v in pamer do
			gerak.siaga[k] = v
		end
	end
	local bagian = {}
	for _, d in m:GetDescendants() do -- letak tiap potongan terhadap sendinya (termasuk arah diam tulangnya); di jendela 3D sendi tidak dihitung Roblox
		if d:IsA("BasePart") and d ~= akar then
			d.Anchored = true
			local j = d:GetAttribute("Sendi") or d:GetAttribute("Tulang") or d.Name == "RokLentur" and "LowerTorso" or d.Name -- aksesori dan senjata skin mengikuti bagian badan yang disebutkannya
			local s = spec.Sendi[j]
			table.insert(bagian, { p = d, j = s and j, cf = (s and CFrame.new(s) * gerak.A[j] or CFrame.identity):Inverse() * akar.CFrame:ToObjectSpace(d.CFrame) })
		end
	end
	local rok = {} -- tulang kain lentur
	for j, s in Rakit.sendi(m) do
		rok[j] = s.rok
	end
	m.Parent = vp
	vp.ImageTransparency = 1 -- baru ditampilkan setelah teksturnya selesai dimuat, supaya tidak tampak abu-abu
	local tunggu, sudah = {}, false
	task.spawn(function()
		local siap = false
		task.spawn(function()
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync({ m })
			end)
			siap = true
		end)
		local t0 = os.clock()
		repeat
			task.wait(0.05)
		until siap or os.clock() - t0 > 3 -- internet lambat: jangan menunggu selamanya
		game:GetService("TweenService"):Create(vp, TweenInfo.new(0.35), { ImageTransparency = 0 }):Play()
		sudah = true
		for _, fn in tunggu do
			fn()
		end
	end)
	local kam = Instance.new("Camera")
	kam.FieldOfView = 30
	kam.Parent = vp
	vp.CurrentCamera = kam
	local melayang = Config.Karakter[nama].Gaya == "Melayang"
	local puncak = spec.Atas -- topi, mahkota, dan tanduk ikut dihitung supaya tidak terpotong
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d ~= akar then
			puncak = math.max(puncak, akar.CFrame:PointToObjectSpace(d.Position).Y + d.Size.Y / 2)
		end
	end
	local tinggi = puncak - spec.Bawah
	local tengah = (puncak + spec.Bawah) / 2 + (melayang and 0.75 or 0)
	tinggi *= melayang and 1.12 or 1
	local function langkah(dt, putar)
		gerak:langkah(dt, Vector3.zero, 0)
		local dasar = CFrame.Angles(0, math.pi + putar, 0)
		for _, b in bagian do
			b.p.CFrame = dasar * (b.j and gerak:letak(b.j) or CFrame.identity) * b.cf
		end
		for j, t in rok do
			t.Transform = gerak.hasil[j]
		end
		kam.CFrame = CFrame.lookAt(Vector3.new(0, tengah + 0.5, tinggi * 2.02), Vector3.new(0, tengah - 0.05, 0))
	end
	return langkah, function(fn)
		if sudah then
			fn()
		else
			table.insert(tunggu, fn)
		end
	end
end

return Pajang
