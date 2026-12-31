--!strict
-- DIBUAT OTOMATIS dari Blender: ukuran dan titik tengah tiap potongan tangan setan (panjang telapak = 1).
local V = Vector3.new
return {
	Telapak = { Ukuran = V(0.80111, 2.25335, 0.40095), Pusat = V(0.0055, -0.10863, 0.00959) },
	TelapakKiri = { Ukuran = V(0.80111, 2.25335, 0.40095), Pusat = V(-0.0055, -0.10863, 0.00959) },
	Ruas1 = { Ukuran = V(0.22294, 0.63505, 0.20886), Pusat = V(-0.00245, 0.21437, 0.00304) },
	Ruas2 = { Ukuran = V(0.19712, 0.46612, 0.18352), Pusat = V(-0.00226, 0.1412, 0.00528) },
	Ujung = { Ukuran = V(0.17797, 0.62673, 0.16663), Pusat = V(-0.00083, 0.22802, 0.00562) },
	Kafan = { Ukuran = V(0.62017, 1.05687, 0.59912), Pusat = V(0.04061, -0.59984, -0.06501) },
	Robek = { Ukuran = V(0.83022, 0.93631, 0.71283), Pusat = V(-0.00222, -0.53258, -0.00421) },
	Bulu = { Ukuran = V(0.69302, 1.3132, 0.62316), Pusat = V(-0.00257, -0.61597, 0.00361) },
} :: { [string]: any }
