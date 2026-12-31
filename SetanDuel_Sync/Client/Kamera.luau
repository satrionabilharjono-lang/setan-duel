--!nonstrict
-- KAMERA — di atas bahu, mengunci lawan, dengan pegas halus. T = lepas/kunci.
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Efek = require(script.Parent.Efek)
local Tembus = require(script.Parent.Tembus)
local Kamera = { kunci = true, yaw = 0, pitch = -0.12, mode = "Menu", samping = 1 }
local K = Config.Kamera
local acuan, lihat, waktu, serong = nil, nil, 0, 20
local fovKini = 42
Kamera.lembut = 0 -- detik tersisa saat kamera berpindah pelan dari adegan ke posisi bertarung
Kamera.sinema = nil -- fungsi(dt) -> letak, titik pandang, fov, miring dalam radian (mode "Sinema")

function Kamera.reset()
	acuan, lihat = nil, nil
end

function Kamera.putar(dx, dy)
	Kamera.yaw -= dx
	Kamera.pitch = math.clamp(Kamera.pitch - dy, -1.1, 0.7)
end

local function halus(a, b, laju, dt)
	return a:Lerp(b, 1 - math.exp(-laju * dt))
end

function Kamera.langkah(dt, saya, lawan, pusat)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	cam.CameraType = Enum.CameraType.Scriptable
	waktu += dt
	Kamera.lembut = math.max(0, Kamera.lembut - dt)
	local sinema = Kamera.mode == "Sinema" and Kamera.sinema ~= nil
	local fovTuju = Kamera.mode == "Menu" and 42 or K.FOV
	local posTuju, lihatTuju, gulir
	if Kamera.mode ~= "Akhir" then
		Kamera.mulaiAkhir = nil
	end
	if sinema then
		posTuju, lihatTuju, fovTuju, gulir = Kamera.sinema(dt)
	elseif Kamera.mode == "Menu" and Kamera.menu then
		posTuju, lihatTuju = Kamera.menu(waktu, dt)
	elseif saya then
		local kepala = saya + Vector3.new(0, 1.4, 0)
		if Kamera.mode == "Akhir" and lawan then -- mengitari pemenang
			local sejak = waktu - (Kamera.mulaiAkhir or waktu)
			Kamera.mulaiAkhir = Kamera.mulaiAkhir or waktu
			local naik = Kamera.naikAkhir or 0 -- pemenang yang melayang lebih tinggi
			local h = Kamera.hadap or Vector3.new(0, 0, -1)
			-- wajah pemenang di sisi kanan layar, kamera bergeser pelan dan mendekat
			local a = math.atan2(h.Z, h.X) + math.rad(34 - 40 * (1 - math.exp(-sejak * 0.3)) + 7 * math.sin(math.max(sejak - 4, 0) * 0.35))
			local ke = Vector3.new(math.cos(a), 0, math.sin(a))
			local kanan = Vector3.new(ke.Z, 0, -ke.X)
			posTuju = saya + ke * (8.6 - 0.25 * math.min(sejak, 6)) + Vector3.new(0, 1.1 + 0.5 * naik, 0)
			lihatTuju = saya - kanan * 2.1 + Vector3.new(0, 0.9 + naik, 0)
		elseif Kamera.kunci and lawan then
			local d = Vector3.new(lawan.X - saya.X, 0, lawan.Z - saya.Z)
			local jarak = d.Magnitude
			local ke = jarak > 0.5 and d / jarak or Vector3.new(-math.sin(Kamera.yaw), 0, -math.cos(Kamera.yaw))
			-- saat sangat dekat, arah kamera berputar pelan supaya tidak berpusing
			local yawTuju = math.atan2(-ke.X, -ke.Z)
			local beda = (yawTuju - Kamera.yaw + math.pi) % (2 * math.pi) - math.pi
			Kamera.yaw += beda * (1 - math.exp(-dt * (jarak < 3 and 3.5 or 8)))
			local s = math.clamp((jarak - 3) / 9, 0, 1)
			serong += (K.SerongDekat + (K.SerongJauh - K.SerongDekat) * s - serong) * (1 - math.exp(-dt * 3.5))
			local yk = Kamera.yaw + math.rad(serong) * Kamera.samping
			local depan = Vector3.new(-math.sin(yk), 0, -math.cos(yk))
			local kanan = Vector3.new(-depan.Z, 0, depan.X)
			local mundur = K.Belakang + math.clamp((jarak - 8) * 0.12, 0, 3)
			posTuju = kepala - depan * mundur + kanan * K.Samping * Kamera.samping + Vector3.new(0, K.Atas - 1, 0)
			lihatTuju = kepala:Lerp(lawan + Vector3.new(0, 0.6, 0), 0.55)
			Kamera.pitch = -0.15
		else
			local r = CFrame.fromEulerAnglesYXZ(Kamera.pitch, Kamera.yaw, 0)
			posTuju = kepala - r.LookVector * K.Belakang + r.RightVector * 1.4 + Vector3.new(0, 0.8, 0)
			lihatTuju = posTuju + r.LookVector * 20
		end
	else
		return
	end
	-- jangan keluar pagar / masuk tanah
	if pusat and not sinema and Kamera.mode ~= "Menu" then
		local r = Vector3.new(posTuju.X - pusat.X, 0, posTuju.Z - pusat.Z)
		local maks = Config.Umum.RadiusArena + 9
		if r.Magnitude > maks then
			posTuju -= r.Unit * (r.Magnitude - maks)
		end
		posTuju = Vector3.new(posTuju.X, math.max(posTuju.Y, pusat.Y + 1.2), posTuju.Z)
	end
	if not acuan or sinema then
		acuan, lihat, fovKini = posTuju, lihatTuju, fovTuju
	end
	local bebas = Kamera.mode == "Laga" and not Kamera.kunci
	local pelan = math.clamp(Kamera.lembut / 1.2, 0, 1) -- 1 = baru lepas dari adegan
	local laju = K.Halus * (1 - 0.68 * pelan)
	acuan = halus(acuan, posTuju, bebas and 22 or laju, dt)
	lihat = bebas and acuan + (lihatTuju - posTuju) or halus(lihat, lihatTuju, laju * 1.35, dt)
	fovKini += (fovTuju - fovKini) * (1 - math.exp(-dt * (pelan > 0 and 4 or 12)))

	-- pemain harus selalu ada di dalam bingkai, secepat apa pun ia bergerak
	local tatap = lihat
	if saya and Kamera.mode == "Laga" and Kamera.kunci then
		local v1, v2 = lihat - acuan, saya - acuan
		if v1.Magnitude > 0.1 and v2.Magnitude > 0.1 then
			v1, v2 = v1.Unit, v2.Unit
			local sudut = math.acos(math.clamp(v1:Dot(v2), -1, 1))
			local batas = math.rad(K.BatasBingkai + 40 * pelan)
			if sudut > batas then
				local t = (sudut - batas) / sudut
				local s = math.sin(sudut)
				if s > 1e-3 then
					tatap = acuan + (v1 * (math.sin((1 - t) * sudut) / s) + v2 * (math.sin(t * sudut) / s)) * 10
				end
			end
		end
	end
	Tembus.langkah(dt, Kamera.mode ~= "Menu" and not sinema and acuan or nil, saya, pusat)

	local g = Efek.guncang * Efek.guncang
	Efek.guncang = math.max(0, Efek.guncang - dt * 2.6)
	Efek.fov *= math.exp(-dt * 7)
	local goyang = CFrame.Angles(
		math.noise(waktu * 23, 0.3) * g * 0.075,
		math.noise(0.7, waktu * 23) * g * 0.075,
		math.noise(waktu * 19, 5.1) * g * 0.09
	)
	if (tatap - acuan).Magnitude > 0.05 then
		cam.CFrame = CFrame.lookAt(acuan, tatap) * (gulir and CFrame.Angles(0, 0, gulir) * goyang or goyang)
	end
	cam.FieldOfView = math.clamp(fovKini + Efek.fov, 20, 100)
end

function Kamera.mouse(terkunci)
	UserInputService.MouseBehavior = terkunci and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = not terkunci
end

return Kamera
