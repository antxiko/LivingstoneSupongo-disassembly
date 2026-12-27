#!/usr/bin/env python3
"""Los GIF: el juego ejecutado (tools/maquina.py) y las imagenes que pinta el haz, a su ritmo (50 cuadros por segundo).

Para llegar a cada escena se escribe en la memoria la situacion de partida; TOCADO dice que en cada una.
Uso: escenas.py carpeta [escena ...]
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pantalla  # noqa: E402
import partida as P  # noqa: E402
from maquina import VUELTA  # noqa: E402


class Camara:
    def __init__(self, g, borde=0):
        self.g, self.im, self.t, self.k, self.borde = g, [], [], 0, borde   # borde: puntos de borde que se ven alrededor

    def foto(self):
        i = np.frombuffer(bytes(self.g.cuadro), np.uint8).reshape(192, 256)
        if self.borde:
            i = np.pad(i, self.borde, constant_values=self.g.vr[7] & 15 or 1)
        if not self.im or (i != self.im[-1]).any():
            self.im.append(i.copy())
            self.t.append(self.k)
        self.k += 1

    def cuadros(self, n):
        for _ in range(n):
            self.g.un_cuadro()
            self.foto()

    def hasta(self, *pcs, tope=20000):
        """Hasta que el juego pase por una de esas direcciones."""
        for _ in range(tope):
            r = self.g.un_cuadro(*pcs)
            if r is not None and r in pcs:
                return r
            self.foto()
        raise RuntimeError("no llega a " + " ".join("%04X" % p for p in pcs))

    def vueltas(self, n=1):
        for _ in range(n):
            self.hasta(VUELTA)

    def guarda(self, ruta, escala=2, cola=1.0):
        """El GIF cuenta en centesimas y un cuadro son dos."""
        t = [2 * k for k in self.t] + [2 * self.k + int(100 * cola)]
        ims = [pantalla.a_imagen(i, escala) for i in self.im]
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=[10 * (b - a) for a, b in zip(t, t[1:])], loop=0, disposal=1, optimize=False)
        print("%-26s %5d imagenes %6.1f s %6d KB" % (os.path.basename(ruta), len(ims), t[-1] / 100, os.path.getsize(ruta) // 1024), flush=True)


def _arma(c, n, fuerza, mira=None, luego=60):
    """Elige el arma n, carga el disparo unas vueltas y lo suelta."""
    g = c.g
    g.pulsa(str(n))
    c.vueltas(2)
    if mira:
        g.pulsa(mira)
        c.vueltas(2)
    g.pulsa("espacio")
    c.vueltas(fuerza)
    g.pulsa()
    c.vueltas(luego)


def _solo(c, *deja):
    """Quita de la sala a todos menos a esos tipos."""
    for f in P.fichas(c.g):
        if f != P.JUGADOR and c.g.mem[f + 0x0F] not in deja:
            c.g.mem[f] |= 0x10
    c.vueltas(2)
    c.im, c.t, c.k = [], [], 0


def _hasta(c, cond, tope=300, cola=20):
    for _ in range(tope):
        c.vueltas()
        if cond():
            break
    else:
        raise AssertionError("no pasa")
    c.vueltas(cola)


def titulo(c):
    c.cuadros(50 * 16)


def paseo(c):
    g = c.g
    for t, n in ((("derecha",), 14), ((), 3), (("izquierda",), 8), ((), 2), (("arriba",), 2), ((), 14), (("abajo",), 5), ((), 3), (("derecha",), 10), (("derecha", "arriba"), 2), ((), 16)):
        g.pulsa(*t)
        c.vueltas(n)


def bumeran(c):
    P.a_sala(c.g, 26, 12, 14)
    _solo(c)
    _arma(c, 1, 8, None, 80)


def cuchillo(c):
    P.a_sala(c.g, 26, 12, 14)
    _solo(c, 9)
    _arma(c, 2, 14, None, 40)


def granada(c):
    P.a_sala(c.g, 26, 12, 14)
    _solo(c)
    _arma(c, 3, 9, None, 60)


def pertiga(c):
    P.a_sala(c.g, 26, 12, 14)
    _solo(c)
    _arma(c, 4, 26, None, 60)


def planta(c):
    P.a_sala(c.g, 4, 6, 14)
    _solo(c, 9)
    v = c.g.mem[P.VIDAS]
    c.g.pulsa("derecha")
    _hasta(c, lambda: c.g.mem[P.VIDAS] < v, 260)


def pajaro(c):
    """El pajaro sale al azar: se crea ya, con la rutina del juego, junto al jugador."""
    g = c.g
    P.a_sala(g, 26, 12, 14)
    c.vueltas(4)
    for _ in range(4000):
        if P.fichas(g, 7):
            break
        g.hasta_pc(VUELTA)
    f = P.fichas(g, 7)
    assert f, "no sale"
    P.pon(g, f[0], 6, 10)
    for _ in range(400):
        c.vueltas()
        f = P.fichas(g, 7)
        if g.mem[P.SALA] == 57:
            break
        if f and not g.mem[P.ESTADO] & 0x80:
            j = P.JUGADOR
            x, y = g.mem[f[0] + 0x0C], g.mem[f[0] + 0x0E]
            P.pon(g, f[0], x + (g.mem[j + 0x0C] > x) - (g.mem[j + 0x0C] < x), y + (g.mem[j + 0x0E] > y) - (g.mem[j + 0x0E] < y))
    assert g.mem[P.SALA] == 57, "no llega al nido"
    c.vueltas(80)


def trampilla(c):
    P.a_sala(c.g, 5, 8, 14)
    c.g.pulsa("derecha")
    _hasta(c, lambda: c.g.mem[P.SALA] in (55, 58), 60, 0)
    c.g.pulsa()
    c.vueltas(50)


def plataforma(c):
    P.a_sala(c.g, 0, 21, 12)
    _solo(c)
    c.vueltas(110)


def vagoneta(c):
    P.a_sala(c.g, 14, 4, 14)
    _hasta(c, lambda: bool(P.fichas(c.g, 24)), 900, 70)


def tornado(c):
    P.a_sala(c.g, 39, 6, 5)
    c.vueltas(3)
    c.g.llama(0xC63D, bc=0x0418)
    c.vueltas(90)


def lanzas(c):
    P.a_sala(c.g, 30, 4, 14)
    c.g.pulsa("derecha")
    c.vueltas(70)


def gema(c):
    """Cae sobre la gema desde lo alto de la cueva."""
    P.a_sala(c.g, 16, 9, 3, -1)
    _solo(c, 40)
    P.pon(c.g, P.JUGADOR, 6, 1)
    _hasta(c, lambda: c.g.mem[P.GEMAS] > 0, 60, 25)


def idolo_falta(c):
    P.a_sala(c.g, 27, 27, 10)
    c.g.pulsa("derecha")
    _hasta(c, lambda: c.g.mem[P.SALA] == 28, 60, 0)
    c.g.pulsa()
    _hasta(c, lambda: c.g.mem[P.SALA] != 28, 900, 20)


def idolo_abre(c):
    g = c.g
    g.mem[P.GEMAS] = 5
    for k in range(5):
        g.mem[g.w(0xA4B7 + 2 * k)] |= 0x80
    P.a_sala(g, 27, 27, 10)
    g.pulsa("derecha")
    _hasta(c, lambda: g.mem[P.SALA] == 28, 60, 0)
    g.pulsa()
    _hasta(c, lambda: g.mem[P.SALA] == 29, 1200, 25)


def fuego(c):
    P.a_sala(c.g, 35, 9, 8)
    _solo(c)
    v = c.g.mem[P.VIDAS]
    c.g.pulsa("derecha")
    _hasta(c, lambda: c.g.mem[P.VIDAS] < v, 200, 20)


def agua(c):
    P.a_sala(c.g, 0, 8, 6)
    _solo(c)
    v = c.g.mem[P.VIDAS]
    c.g.pulsa("derecha")
    _hasta(c, lambda: c.g.mem[P.VIDAS] < v, 200, 20)


def poblado(c):
    P.a_sala(c.g, 22, 15, 14)
    c.vueltas(90)


def sirenas(c):
    P.a_sala(c.g, 40, 14, 5)
    c.vueltas(80)


def templo(c):
    P.a_sala(c.g, 33, 4, 14)
    c.vueltas(80)


def cuevas(c):
    P.a_sala(c.g, 44, 12, 3)
    c.vueltas(80)


def final(c):
    P.a_sala(c.g, 60, 2, 12)
    c.g.mem[P.GRABA] = 1
    c.g.llama(0xB99C)
    n = 0
    for _ in range(50 * 45):
        c.cuadros(1)
        if c.g.mem[P.SALA] == 61:
            n += 1
            if n > 100:
                break


NADA = "nada"
SITIO = "la sala y el sitio del jugador"
SOLO = SITIO + ", y se ha quitado a quien estorbaba"
ESCENAS = {
    "titulo": (P.titulo, titulo, NADA),
    "paseo": (P.partida, paseo, NADA),
    "bumeran": (P.partida, bumeran, SOLO), "cuchillo": (P.partida, cuchillo, SOLO), "granada": (P.partida, granada, SOLO), "pertiga": (P.partida, pertiga, SOLO),
    "planta": (P.partida, planta, SOLO), "pajaro": (P.partida, pajaro, SITIO + ", y el del pajaro"), "trampilla": (P.partida, trampilla, SITIO),
    "plataforma": (P.partida, plataforma, SOLO), "vagoneta": (P.partida, vagoneta, SITIO), "tornado": (P.partida, tornado, SITIO + "; el tornado se ha llamado con su rutina"), "lanzas": (P.partida, lanzas, SITIO),
    "gema": (P.partida, gema, SOLO), "idolo_falta": (P.partida, idolo_falta, SITIO), "idolo_abre": (P.partida, idolo_abre, SITIO + ", y las cinco gemas"),
    "fuego": (P.partida, fuego, SOLO), "agua": (P.partida, agua, SOLO), "poblado": (P.partida, poblado, SITIO),
    "sirenas": (P.partida, sirenas, SITIO), "templo": (P.partida, templo, SITIO), "cuevas": (P.partida, cuevas, SITIO), "final": (P.partida, final, SITIO),
}
TOCADO = {k: v[2] for k, v in ESCENAS.items()}


def main(d, cuales):
    os.makedirs(d, exist_ok=True)
    for n in cuales or ESCENAS:
        monta, juega, _t = ESCENAS[n]
        c = Camara(monta())
        try:
            juega(c)
        except (AssertionError, RuntimeError, StopIteration) as e:
            print("MAL", n, repr(e))
        if c.im:
            c.guarda(os.path.join(d, n + ".gif"))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
