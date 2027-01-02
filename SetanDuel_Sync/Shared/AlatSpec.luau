--!strict
-- DIBUAT OTOMATIS dari Blender: ukuran dan titik tengah alat skill (keris, boneka, dst). Pegangan ada di titik nol, ujung ke +Y.
local V = Vector3.new
return {
	UjungManusia = { Ukuran = V(0.17642, 0.32767, 0.16554), Pusat = V(-0.00072, 0.08168, 0.0051) },
	LenganKoko = { Ukuran = V(0.71379, 0.758, 0.64979), Pusat = V(0.00027, -0.641, 0.00226) },
	LenganBatik = { Ukuran = V(0.71379, 0.758, 0.64979), Pusat = V(0.00027, -0.641, 0.00226) },
	Keris = { Ukuran = V(0.39835, 2.11552, 0.18008), Pusat = V(-0.02032, 0.87224, 0.00056) },
	Boneka = { Ukuran = V(0.92944, 1.24133, 0.39548), Pusat = V(0.00298, 0.15023, 0.00085) },
	Jarum = { Ukuran = V(0.03487, 0.64694, 0.01883), Pusat = V(0.0046, 0.29758, 0.00035) },
	Pentungan = { Ukuran = V(0.35305, 2.13483, 0.35699), Pusat = V(-0.00155, 0.85761, -0.00378) },
	Kentongan = { Ukuran = V(0.74352, 1.59974, 0.74937), Pusat = V(-0.00987, 0.00014, -0.00184) },
	MesinSlot = { Ukuran = V(2.7943, 4.9227, 2.0878), Pusat = V(-0.0209, 2.4614, -0.2152) },
	TuasSlot = { Ukuran = V(0.4051, 1.7351, 0.373), Pusat = V(-0.1007, 0.7664, -0.0026) },
	SapuLidi = { Ukuran = V(1.1095, 4.6411, 1.1347), Pusat = V(0.016, 0.8205, -0.0089) },
	SandalJepit = { Ukuran = V(0.4754, 1.2718, 0.2372), Pusat = V(0.0113, 0.0206, 0.0736) },
} :: { [string]: any }
