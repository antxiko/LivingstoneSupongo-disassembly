"""El juego, ejecutado en nuestro emulador (tools/maquina.py). Hace falta la BIOS de un MSX1 (MSX_BIOS), numpy y PIL."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import numpy as np  # noqa: E402
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import partida as P  # noqa: E402
import sonidos  # noqa: E402
from maquina import VUELTA, Maquina  # noqa: E402
from vdp import PALETA  # noqa: E402


class Carga(unittest.TestCase):
    def test_opera_en_la_pantalla(self):
        """Con SCREEN 1 y OPERA en la primera fila, 0xB4FF vale 0; sin eso, 0xE0."""
        P.BASE.clear()
        for antes, v in ((b"SCREEN1\r\x0cOPERA\r", 0), (b"\x0cOPERA\r", 0xE0), (b"", 0xE0)):
            with self.subTest(antes=antes):
                self.assertEqual(Maquina().carga(antes=antes).mem[0xB4FF], v)


class Dibujos(unittest.TestCase):
    def test_los_decorados(self):
        """Los 62, montados por el juego y por formatos.py: 0 losetas distintas."""
        g = P.partida()
        for n in range(62):
            g.mem[P.SALA] = n
            g.llama(0xC7EA)
            self.assertEqual(bytes(g.mem[0xE2AF:0xE2AF + 640]), bytes(v for f in F.decorado(n) for v in f), n)

    def test_las_salas_en_la_pantalla(self):
        """Las 62, recien pintadas por el juego, contra las imagenes de la web sin gente: 0 puntos distintos."""
        from imagenes import sala
        for n in range(62):
            g = P.partida()
            g.mem[P.SALA] = n
            g.llama(0xDCCE)
            g.llama(0xC7EA)
            g.llama(0xDE0C)
            i = g.indices()[:160]
            v = np.array(PALETA, np.uint8)[i]
            v[i == 0] = PALETA[1]
            self.assertEqual(int((np.asarray(sala(n, gente=False)) != v).any(axis=2).sum()), 0, n)

    def test_las_figuras(self):
        """La direccion de cada dibujo, sacada por el juego (0xDB2F) y por formatos.py."""
        g = P.partida()
        for n, r in F.FIG.items():
            for k, x in enumerate(r):
                g.llama(0xDB2F, a=k, bc=n, ix=P.JUGADOR + 11 * P.LARGO)
                self.assertEqual(g.z.h << 8 | g.z.l, (x & 0x7FFF) + 2, (n, k))


class Reglas(unittest.TestCase):
    def test_empieza(self):
        g = P.partida()
        self.assertEqual([g.mem[a] for a in (P.SALA, P.VIDAS, P.COMIDA, P.BEBIDA, P.GEMAS)], [6, 7, 60, 60, 0])

    def test_vidas_con_y_sin_truco(self):
        for truco, queda in ((0xE0, 6), (0, 194)):
            g = P.partida()
            g.mem[0xB4FF] = truco
            g.llama(0xB4FA)
            self.assertEqual(g.mem[P.VIDAS], queda, truco)

    def test_la_gema_da_una_vida(self):
        g = P.partida()
        g.mem[P.VIDAS] = 3
        c = E.Camara(g)
        E.gema(c)
        self.assertEqual((g.mem[P.GEMAS], g.mem[P.VIDAS]), (1, 4))

    def test_el_idolo_manda_a_la_primera_que_falta(self):
        orden = (8, 16, 23, 38, 57)
        for k in range(6):
            g = P.partida()
            for j in range(k):
                g.mem[g.w(0xA4B7 + 2 * j)] |= 0x80
            g.mem[P.GEMAS] = 0                                # sin gemas que contar, decide en 256 vueltas
            P.a_sala(g, 28, 1, 10)
            g.hasta_pc(0xB980)
            self.assertEqual(g.mem[P.SALA], orden[k] if k < 5 else 29)
            g.hasta_pc(VUELTA)
            if k == 2:                                        # entra en el borde de la 23, y pasa de largo a la 22
                self.assertEqual(g.mem[P.SALA], 22)

    def test_viveres_y_agua(self):
        """Uno menos cada tres segundos: 60 son tres minutos."""
        g = P.partida()
        a = g.mem[P.COMIDA], g.mem[P.BEBIDA]
        g.mem[0xE028] = 0
        for _ in range(9):                                    # nueve avisos de la interrupcion, uno por segundo
            g.mem[0xE007] |= 0x40
            g.llama(0xC1C6)
        self.assertEqual((g.mem[P.COMIDA], g.mem[P.BEBIDA]), (a[0] - 3, a[1] - 3))


class Sonido(unittest.TestCase):
    def test_la_musica_vuelve(self):
        cu, v = sonidos.graba("musica")
        self.assertEqual((len(cu), v), (2785, 1))


if __name__ == "__main__":
    unittest.main()
