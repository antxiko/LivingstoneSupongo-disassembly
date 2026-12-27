#!/usr/bin/env python3
"""Lo que hace falta para llevar la partida a una escena: variables, fichas y salas (los nombres, en src/variables.txt)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import TITULO, VUELTA, Maquina  # noqa: E402

VIDAS, SALA, COMIDA, BEBIDA, GEMAS, ESTADO, PUNTOS, GRABA = 0xE008, 0xE00A, 0xE013, 0xE014, 0xE017, 0xE01A, 0xE05E, 0xE004
JUGADOR, LARGO = 0xE074, 0x23
BASE = {}


def titulo():
    """El juego recien arrancado, en el titulo."""
    if "titulo" not in BASE:
        BASE["g"] = BASE.get("g") or Maquina()
        g = BASE["g"].carga()
        g.hasta_pc(TITULO)
        BASE["titulo"] = g.guarda()
    g = BASE["g"].vuelve(BASE["titulo"])
    g.pulsa()
    return g


def partida():
    """El principio de la partida, en la sala 6."""
    if "partida" not in BASE:
        g = titulo()
        g.pulsa("espacio")
        while g.mem[SALA] == 61:
            g.un_cuadro()
        g.pulsa()
        for _ in range(3):
            g.hasta_pc(VUELTA)
        BASE["partida"] = g.guarda()
    g = BASE["g"].vuelve(BASE["partida"])
    g.pulsa()
    return g


def fichas(g, tipo=None):
    r = [JUGADOR + LARGO * k for k in range(12) if g.mem[JUGADOR + LARGO * k] & 0x80]
    return [f for f in r if tipo is None or g.mem[f + 0x0F] == tipo]


def pon(g, f, x=None, y=None):
    if x is not None:
        g.mem[f + 0x0B], g.mem[f + 0x0C] = 0, x
        g.mem[f + 3], g.mem[f + 4] = 0, x
    if y is not None:
        g.mem[f + 0x0D], g.mem[f + 0x0E] = 0, y
        g.mem[f + 5], g.mem[f + 6] = 0, y


def a_sala(g, n, x, y, mira=1):
    """Pone al jugador en X, Y y monta la sala n con las rutinas del juego."""
    g.mem[SALA] = n
    j = JUGADOR
    pon(g, j, x, y)
    g.mem[j] = 0xC0
    g.mem[j + 1] = g.mem[j + 0x11] = g.mem[j + 2] = 0
    g.mem[j + 0x13] = mira & 255
    g.mem[ESTADO] = 0
    g.llama(0xB9BC)
    g.llama(0xDCCE)
    g.llama(0xBB2D, ix=j)
    g.llama(0xBC38)
    g.llama(0xB99C)
