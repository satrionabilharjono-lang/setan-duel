"""
VERSI — menjaga skrip di folder Sumber dan di SetanDuel_Rilis.rbxlx tetap sama.
Hanya isi skrip yang disentuh. Map, model, suara, dan pengaturan place tidak pernah diubah.

  python versi.py cek     bandingkan saja, tidak mengubah apa pun
  python versi.py ambil   place -> Sumber   (setelah skrip diedit di Studio)
  python versi.py pasang  Sumber -> place   (cadangan otomatis ke _Arsip/Cadangan, disimpan 3 terakhir)

"pasang" menolak jalan kalau file sedang dibuka di Studio, atau kalau ada skrip yang diedit di Studio dan belum di-"ambil".
"""
import hashlib, html, json, os, re, shutil, sys, time

SINI = os.path.dirname(os.path.abspath(__file__))
INDUK = os.path.dirname(SINI)
PLACE = os.path.join(INDUK, "SetanDuel_Rilis.rbxlx")
CADANGAN = os.path.join(INDUK, "_Arsip", "Cadangan")
CATATAN = os.path.join(SINI, "sinkron.json")
PETA = {  # letak di place -> folder di sini
    "StarterPlayer/StarterPlayerScripts/Client": "client",
    "ServerScriptService/Server": "server",
    "ReplicatedStorage/Shared": "shared",
    "StarterPlayer/StarterPlayerScripts": "client_kosong",
}
AKHIRAN = {"ModuleScript": ".luau", "Script": ".server.luau", "LocalScript": ".client.luau"}
TOKEN = re.compile(
    r'<Item class="(?P<kelas>[^"]+)"'
    r'|(?P<tutup></Item>)'
    r'|<string name="Name">(?P<nama>[^<]*)</string>'
    r'|<(?P<tag>ProtectedString|string) name="Source">(?P<isi><!\[CDATA\[.*?\]\]>|[^<]*)</(?P=tag)>'
    r'|<!\[CDATA\[.*?\]\]>', re.S)


def baca(p):
    with open(p, encoding="utf-8", newline="") as f:
        return f.read()

def rapi(s):
    return s.replace("\r\n", "\n").rstrip("\n") + "\n"

def sidik(s):
    return hashlib.sha256(rapi(s).encode()).hexdigest()[:16]

def berkas(path, kelas):
    induk, nama = path.rsplit("/", 1)
    return f"{PETA[induk]}/{nama}{AKHIRAN[kelas]}" if induk in PETA else None

def isi_place(teks):
    """-> ({berkas: (isi, mulai, akhir)}, {letak folder: posisi </Item>}, [skrip di luar peta])"""
    tumpuk, skrip, folder, asing, utuh = [], {}, {}, [], {}
    for m in TOKEN.finditer(teks):
        if m["kelas"]:
            tumpuk.append({"kelas": m["kelas"], "nama": None, "src": None, "awal": m.start()})
        elif m["tutup"]:
            path = "/".join(t["nama"] or t["kelas"] for t in tumpuk)
            t = tumpuk.pop()
            if path in PETA:
                folder[path] = m.start()
            if t["src"]:
                isi, a, b = t["src"]
                isi = isi[9:-3] if isi.startswith("<![CDATA[") else html.unescape(isi)
                f = berkas(path, t["kelas"])
                if f is None:
                    asing.append(path)
                elif f in skrip:
                    raise SystemExit(f"BERHENTI: ada dua skrip dengan letak dan nama sama: {path}")
                else:
                    skrip[f] = (rapi(isi), a, b)
                    utuh[f] = (t["awal"], m.end())
        elif m["nama"] is not None and tumpuk and tumpuk[-1]["nama"] is None:
            tumpuk[-1]["nama"] = html.unescape(m["nama"])
        elif m["isi"] is not None and tumpuk:
            tumpuk[-1]["src"] = (m["isi"], m.start("isi"), m.end("isi"))
    if tumpuk or not skrip:
        raise SystemExit("BERHENTI: isi file place tidak terbaca utuh.")
    isi_place.utuh = utuh
    return skrip, folder, asing

def isi_sumber():
    hasil = {}
    for d in PETA.values():
        p = os.path.join(SINI, d)
        for n in sorted(os.listdir(p) if os.path.isdir(p) else []):
            if n.endswith(".luau"):
                hasil[f"{d}/{n}"] = rapi(baca(os.path.join(p, n)))
    return hasil

def catat(skrip):
    with open(CATATAN, "w", encoding="utf-8", newline="\n") as f:
        json.dump({k: sidik(v) for k, v in sorted(skrip.items())}, f, indent=1)

def bungkus(s):
    return "<![CDATA[" + s + "]]>" if "]]>" not in s else html.escape(s, quote=False)

def main(aksi):
    teks = baca(PLACE)
    di_place, folder, asing = isi_place(teks)
    place = {k: v[0] for k, v in di_place.items()}
    sumber = isi_sumber()
    lama = json.load(open(CATATAN, encoding="utf-8")) if os.path.exists(CATATAN) else {}
    beda = [k for k in place if k in sumber and place[k] != sumber[k]]
    baru = [k for k in sumber if k not in place]
    hilang = [k for k in place if k not in sumber]
    print(f"Skrip di place {len(place)}, di Sumber {len(sumber)}, isinya beda {len(beda)}")
    for judul, daftar in (("beda", beda), ("hanya di Sumber", baru), ("hanya di place", hilang), ("PERIKSA, skrip di luar folder game", asing)):
        for k in daftar:
            print(f"  {judul}: {k}")
    if aksi == "cek":
        return 1 if beda or baru or hilang or asing else 0
    if aksi == "ambil":
        belum = [k for k in beda if sidik(sumber[k]) != lama.get(k)]
        if belum and "--timpa" not in sys.argv:
            raise SystemExit("BERHENTI: skrip ini juga diubah di Sumber dan belum dipasang: " + ", ".join(belum) + "\nTambahkan --timpa kalau yang di place memang yang benar.")
        for k in beda + hilang:
            os.makedirs(os.path.dirname(os.path.join(SINI, k)), exist_ok=True)
            with open(os.path.join(SINI, k), "w", encoding="utf-8", newline="\n") as f:
                f.write(place[k])
        catat({**{k: v for k, v in sumber.items() if k in place}, **place})
        print(f"Selesai: {len(beda) + len(hilang)} skrip disalin ke Sumber.")
        return 0
    # pasang
    if os.path.exists(PLACE + ".lock"):
        raise SystemExit("BERHENTI: file sedang dibuka di Studio. Tutup dulu. (Kalau Studio sudah tertutup, hapus SetanDuel_Rilis.rbxlx.lock yang tertinggal.)")
    diedit = [k for k in beda + hilang if sidik(place[k]) != lama.get(k)]  # yang dihapus dari Sumber dan tidak diubah di Studio boleh dibuang
    if diedit:
        raise SystemExit("BERHENTI: skrip ini berubah di Studio dan belum ada di Sumber: " + ", ".join(diedit) + "\nJalankan 'ambil' dulu.")
    if not beda and not baru and not hilang:
        print("Sudah sama, tidak ada yang dipasang.")
        return 0
    ganti = [(di_place[k][1], di_place[k][2], bungkus(sumber[k])) for k in beda] + [(*isi_place.utuh[k], "") for k in hilang]
    for n, k in enumerate(baru):
        d, nama = k.split("/")
        kelas = next(c for c in ("Script", "LocalScript", "ModuleScript") if nama.endswith(AKHIRAN[c]))
        letak = folder[next(a for a, b in PETA.items() if b == d)]
        ref = "BARU" + hashlib.md5((k + str(time.time())).encode()).hexdigest().upper()[:28]
        ganti.append((letak, letak, f'<Item class="{kelas}" referent="{ref}"><Properties><string name="Name">{nama[:-len(AKHIRAN[kelas])]}</string><ProtectedString name="Source">{bungkus(sumber[k])}</ProtectedString></Properties></Item>\n'))
    hasil = teks
    for a, b, isi in sorted(ganti, reverse=True):
        hasil = hasil[:a] + isi + hasil[b:]
    if {k: v[0] for k, v in isi_place(hasil)[0].items()} != sumber:
        raise SystemExit("BERHENTI: hasil pemasangan tidak cocok, file tidak diubah.")
    os.makedirs(CADANGAN, exist_ok=True)
    shutil.copy2(PLACE, os.path.join(CADANGAN, time.strftime("SetanDuel_%Y-%m-%d_%H%M%S.rbxlx")))
    with open(PLACE + ".tmp", "w", encoding="utf-8", newline="") as f:
        f.write(hasil)
    os.replace(PLACE + ".tmp", PLACE)
    for n in sorted(x for x in os.listdir(CADANGAN) if re.fullmatch(r"SetanDuel_[\d_-]+\.rbxlx", x))[:-3]:
        os.remove(os.path.join(CADANGAN, n))
    catat(sumber)
    print(f"Selesai: {len(beda)} skrip diganti, {len(baru)} ditambah, {len(hilang)} dihapus. Cadangan ada di _Arsip/Cadangan.")
    return 0

if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in ("cek", "ambil", "pasang"):
        raise SystemExit(__doc__)
    sys.exit(main(sys.argv[1]))
