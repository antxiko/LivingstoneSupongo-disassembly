#!/usr/bin/env python3
"""Las figuras, los decorados y las salas, leidos de los datos del juego (work/juego.raw) igual que los lee el codigo."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "work", "juego.raw"), "rb") as _f:
    M = bytes(0x4000) + _f.read()

FIGURAS, DECORADOS, TABLA_DECORADOS, PIEZAS = 0x98CF, 0x62E9, 0x7A61, 0x8ECF
SALAS, TIPOS, LOSETAS, COLORES, LETRA, COLOR_LETRA = 0xA638, 0xA5C8, 0x7ADF, 0x82DF, 0x89DF, 0x8BD7
FILAS = 20


def w(a):
    return M[a] | M[a + 1] << 8


def _figuras():
    """{tipo: [direccion del dibujo de cada postura]}. Cada lista acaba donde empieza otra."""
    ini, a, tope = [], FIGURAS, 0xFFFF
    while a < tope:
        ini.append(w(a))
        tope = min(tope, w(a))
        a += 2
    out = {}
    for n, p in enumerate(ini):
        r, a = [], p
        while (a == p or a not in ini) and 0x4000 <= (w(a) & 0x7FFF) < DECORADOS:
            r.append(w(a))
            a += 2
        out[n] = r
    return out


FIG = _figuras()


def dibujo(d):
    """(ancho, alto, [filas de colores, 0 es transparente]) del dibujo d; el bit 15 le da la vuelta."""
    reves, d = d >> 15, d & 0x7FFF
    info, p = w(d), d + 2
    if M[info] & 0x80:
        alto, col = M[info] & 0x7F, M[info + 1]
        g = [[M[info + 2 + y] >> 4 if M[p + y * col + x // 8] & 0x80 >> (x & 7) else 0 for x in range(col * 8)] for y in range(alto)]
        ancho = col * 8
    else:
        n, alto, ancho = M[info], M[info + 1], M[info + 2]
        g = [[0] * ancho for _ in range(alto)]
        for k in range(n):
            y0, x0, c = M[info + 3 + 3 * k], M[info + 4 + 3 * k], M[info + 5 + 3 * k]
            for y in range(16):
                for x in range(16):
                    b = M[p + 32 * k + y + (16 if x > 7 else 0)]
                    if b & 0x80 >> (x & 7) and y0 + y < alto and x0 + x < ancho:
                        g[y0 + y][x0 + x] = c & 15
    return ancho, alto, [f[::-1] for f in g] if reves else g


def loseta(n):
    return M[LOSETAS + 8 * n:LOSETAS + 8 * n + 8], M[COLORES + 8 * n:COLORES + 8 * n + 8]


def decorado(n):
    """El mapa de losetas de un decorado, como lo monta 0xC7EA."""
    m = [[0] * 32 for _ in range(FILAS)]
    p = DECORADOS + w(TABLA_DECORADOS + 2 * n)
    for k in range(M[p]):
        x, y, z = M[p + 1 + 4 * k], M[p + 2 + 4 * k], PIEZAS + w(p + 3 + 4 * k)
        an, al = M[z], M[z + 1]
        for j in range(al):
            for i in range(an):
                v, q = M[z + 2 + j * an + i], (y + j) * 32 + x + i
                if v and q < FILAS * 32:
                    m[q // 32][q % 32] = v
    return m


def sala(n):
    """([cuatro salidas], [los nueve bytes de cada personaje], [rutinas propias])"""
    p = w(SALAS + 2 * n)
    sal, q = list(M[p:p + 4]), p + 5
    gente = [bytes(M[q + 9 * k:q + 9 * k + 9]) for k in range(M[p + 4])]
    q += 9 * len(gente)
    return sal, gente, [w(q + 1 + 2 * k) for k in range(M[q])]
