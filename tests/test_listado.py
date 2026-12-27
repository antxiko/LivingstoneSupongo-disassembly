"""Lo que dicen los listados, comprobado sin ejecutar el juego. Sin numpy ni PIL."""
import glob
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import monta_cinta  # noqa: E402

ORG = {"cargador": 0x9000, "lector": 0xE045, "cola": 0x90D0, "juego": 0x4000}


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def crudo(m):
    with open(os.path.join(RAIZ, "work", m + ".raw"), "rb") as f:
        return f.read()


class Cinta(unittest.TestCase):
    def test_la_cinta_se_monta(self):
        """Con los cuatro trozos sale el sha256 de la original. make verify lo hace con lo reensamblado."""
        d = tempfile.mkdtemp(dir=os.path.join(RAIZ, "work"))
        try:
            for m in ORG:
                with open(os.path.join(d, m + ".bin"), "wb") as f:
                    f.write(crudo(m))
            self.assertEqual(hashlib.sha256(monta_cinta.monta(d)).hexdigest(), monta_cinta.SHA)
        finally:
            shutil.rmtree(d)

    def test_del_reves(self):
        """El juego va del ultimo byte al primero, detras de 256 bytes 0xFF y un 0."""
        b = monta_cinta.bloques()[2]
        self.assertEqual((b[:257], b[257:][::-1]), (b"\xff" * 256 + b"\0", crudo("juego")))


class Listados(unittest.TestCase):
    def test_todo_explicado(self):
        for m, org in ORG.items():
            n = len(crudo(m))
            hecho = bytearray(n)
            for k, a, b in json.loads(lee("work", m + ".trace.json"))["blocks"]:
                if k == "c":
                    hecho[a - org:b - org] = b"\1" * (b - a)
            for ln in lee("src", m + ".notes").splitlines():
                if ln.startswith("D "):
                    a, b = (int(x, 0) for x in ln.split()[1:3])
                    hecho[max(0, a - org):b - org] = b"\1" * (min(b, org + n) - max(a, org))
            self.assertEqual(hecho.count(0), 0, m)

    def test_comentarios(self):
        ins = [x for x in lee("src", "juego.asm").splitlines() if re.match(r"^\t(?!defb|defw|org).*;[0-9a-f]{4}", x)]
        con = [x for x in ins if re.search(r";[0-9a-f]{4}\s+;", x)]
        self.assertGreaterEqual(100 * len(con) / len(ins), 50)

    def test_ninguna_rutina_llamada_sin_nombre(self):
        for m in ORG:
            self.assertEqual(re.findall(r"call L_[0-9A-F]{4}", lee("src", m + ".asm")), [], m)

    def test_segunda_linea(self):
        for m in ORG:
            self.assertRegex(lee("src", m + ".asm").splitlines()[1], r"^; LIVINGSTONE SUPONGO - MSX \(Opera Soft\) - ")

    def test_nada_de_mas(self):
        """En src no hay listados de otra division de la memoria."""
        self.assertEqual({os.path.basename(x)[:-4] for x in glob.glob(os.path.join(RAIZ, "src", "*.asm"))}, set(ORG))

    def test_nada_de_otros_juegos(self):
        malos = ["cosmic" + " sheriff", "turbo" + " girl", "turbo" + "girl", "target" + " plus", "mega" + "nova", "phan" + "tis", "hun" + "dra", "nona" + "med", "west " + "bank", "cosa " + "nostra",
                 "after " + "the war", "navy " + "moves", "mike " + "gunner", "con" + "sola"]
        for f in glob.glob(os.path.join(RAIZ, "src", "*")) + glob.glob(os.path.join(RAIZ, "tools", "*.*")) + [os.path.join(RAIZ, "Makefile")]:
            if os.path.isfile(f) and "contenido_web" not in f and not f.endswith("z80msx.dll"):
                with open(f, encoding="utf-8", errors="replace") as h:
                    t = h.read().lower()
                for x in malos:
                    self.assertNotRegex(t, r"\b%s\b" % re.escape(x), os.path.basename(f))


class Datos(unittest.TestCase):
    def test_salas(self):
        """62 fichas seguidas, sin huecos, hasta los guiones."""
        self.assertEqual(F.w(F.SALAS), F.SALAS + 2 * 62)
        p = F.w(F.SALAS)
        for n in range(62):
            self.assertEqual(F.w(F.SALAS + 2 * n), p)
            _s, gente, rut = F.sala(n)
            p += 6 + 9 * len(gente) + 2 * len(rut)
        self.assertEqual(p, 0xAF09)

    def test_gemas(self):
        self.assertEqual([n for n in range(62) for g in F.sala(n)[1] if g[1] == 40], [8, 16, 23, 38, 57])

    def test_objetos(self):
        """Viveres en siete salas y agua en otras siete."""
        self.assertEqual([[n for n in range(62) for g in F.sala(n)[1] if g[1] == t] for t in (41, 42)], VIVERES_AGUA)

    def test_tipos(self):
        self.assertEqual(len(F.FIG), 56)
        self.assertEqual(F.TIPOS + 2 * 56, F.SALAS)

    def test_el_truco(self):
        """0xB4FF es el byte alto de ld a,(0xE008)."""
        self.assertEqual(F.M[0xB4FD:0xB500], bytes([0x3A, 0x08, 0xE0]))


VIVERES_AGUA = [[5, 7, 13, 21, 34, 39, 49], [5, 10, 12, 22, 26, 41, 43]]


if __name__ == "__main__":
    unittest.main()
