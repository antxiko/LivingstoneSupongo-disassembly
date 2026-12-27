#!/usr/bin/env python3
"""Hace src/<modulo>.notes con lo escrito a mano (src/<modulo>.mano) y, para el juego, los nombres de las variables (src/variables.txt).

Lo escrito a mano manda. Lo demas se comenta solo: la llamada, con lo que hace la rutina; el acceso a una variable, con su nombre; lo que va
con IX o IY, con el campo de la ficha, del canal de musica o de la ventana; y los bits de estado, los puertos y la BIOS.
Las lineas "= direccion a|b||c" reparten comentarios entre las instrucciones que siguen.
Uso: anota.py [--faltan]    con --faltan dice que instrucciones quedan sin comentar
"""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from z80trace import Tracer  # noqa: E402

S, W = os.path.join(RAIZ, "src"), os.path.join(RAIZ, "work")
ORG = {"cargador": 0x9000, "lector": 0xE045, "cola": 0x90D0, "juego": 0x4000}
FICHA = {0: "estado", 1: "que bordes toca", 2: "cuenta o rumbo", 3: "X anterior, fraccion", 4: "X anterior", 5: "Y anterior, fraccion", 6: "Y anterior",
         7: "tipo, al crearla", 8: "postura, al crearla", 0xA: "marca de recogido", 0xB: "X, fraccion", 0xC: "X, en losetas", 0xD: "Y, fraccion",
         0xE: "Y, en losetas", 0xF: "tipo", 0x10: "postura", 0x11: "suelo, paredes y salto", 0x12: "su objeto, o cuenta", 0x13: "velocidad en X",
         0x14: "velocidad en Y", 0x15: "cuenta de la postura", 0x16: "columna del rectangulo", 0x17: "fila del rectangulo", 0x18: "sus sprites o su tamano",
         0x19: "sus sprites o su tamano, byte alto", 0x1A: "su dibujo", 0x1B: "su dibujo, byte alto", 0x1C: "ancho, en losetas", 0x1D: "alto, en puntos",
         0x1E: "tramos de su guion, o pasos", 0x1F: "tramos de su guion, byte alto", 0x20: "su guion", 0x21: "su guion, byte alto"}
CANAL = {0: "estado del canal", 1: "periodo", 2: "periodo, byte alto", 3: "lo que queda de nota", 4: "lo que queda, byte alto", 5: "envolvente de volumen",
         6: "envolvente de volumen, byte alto", 7: "por donde va la de volumen", 8: "por donde va, byte alto", 9: "espera de la de volumen",
         0xA: "ritmo de la de volumen", 0xB: "envolvente de tono", 0xC: "envolvente de tono, byte alto", 0xD: "por donde va la de tono",
         0xE: "por donde va, byte alto", 0xF: "espera de la de tono", 0x10: "ritmo de la de tono", 0x11: "por donde va la partitura",
         0x12: "la partitura, byte alto", 0x13: "la pila del canal", 0x14: "la pila, byte alto", 0x15: "volumen que suena", 0x16: "volumen de la nota",
         0x17: "fondo de la pila", 0x18: "fondo de la pila, byte alto"}
SALA = {-1: "marca de recogido", 0: "tipo, y bit 7 si ya se cogio", 1: "postura", 2: "X, fraccion", 3: "X", 4: "Y, fraccion", 5: "Y", 6: "su guion",
        7: "su guion, byte alto"}
DECORADO = {0: "columna de la pieza", 1: "fila de la pieza", 2: "que pieza", 3: "que pieza, byte alto"}
GUION = {0: "alto para chocar", 1: "ancho para chocar", 2: "el guion de lo que lanza", 3: "el guion, byte alto", 4: "que tipo lanza"}
TRAMO = {0: "pasos del tramo", 1: "velocidad en X", 2: "velocidad en Y"}
SPRITE = {0: "Y del sprite en la figura", 1: "X del sprite en la figura", 2: "color del sprite"}
CAMPOS = [(0xCA19, 0xCD45, "ix", CANAL), (0xBB4E, 0xBB95, "iy", SALA), (0xC80D, 0xC82E, "iy", DECORADO), (0xCEDE, 0xCEEB, "iy", GUION), (0xD07A, 0xD081, "iy", GUION),
          (0xD0A8, 0xD0BE, "iy", GUION), (0xD178, 0xD196, "iy", TRAMO), (0x40D9, 0x40EE, "iy", {}), (0xC866, 0xC8E6, "iy", {}), (0xB8D3, 0xB95C, "iy", {}),
          (0xB6B7, 0xB6F4, "iy", {}), (0xBE86, 0xBEB4, "iy", {}), (0xBE86, 0xBE94, "ix", {}), (0xBC38, 0xBC66, "iy", {}), (0xC2C7, 0xC2F3, "iy", {}),
          (0xBFED, 0xC03E, "iy", {}), (0xC54F, 0xC5CF, "iy", {}), (0xC6BF, 0xC75F, "iy", {}), (0xD1E7, 0xD1F8, "iy", {}), (0xD26B, 0xD2AB, "iy", {}),
          (0xD396, 0xD3D6, "ix", {}), (0xD4FE, 0xD518, "ix", {}), (0xD7B8, 0xD900, "iy", {}), (0xDD38, 0xDD9E, "ix", {}), (0xDE0C, 0xDE6C, "ix", {0: "loseta que toca"}),
          (0xDE0C, 0xDE6C, "iy", {0: "loseta que hay"}), (0xDA12, 0xDADF, "iy", SPRITE), (0xDADF, 0xDB26, "ix", {}), (0xDADF, 0xDB26, "iy", {})]
BITS = {0: {7: "viva", 6: "acaba de entrar", 4: "para borrar", 2: "dibujo del reves", 1: "de losetas", 0: "tiene fondo que reponer"},
        1: {7: "arriba del todo", 6: "abajo del todo", 5: "a la derecha del todo", 4: "a la izquierda del todo", 3: "saltando", 2: "hundiendose", 1: "muerto", 0: "clavado"},
        0x11: {7: "pared encima", 6: "suelo debajo", 5: "pared a la derecha", 4: "pared a la izquierda", 3: "salta", 2: "lanza", 1: "con la pertiga", 0: "por el aire"},
        0x13: {7: "hacia la izquierda"}, 0x14: {7: "hacia arriba"}}
BITS_CANAL = {7: "sonando", 6: "en silencio", 2: "envolvente de tono acabada", 1: "envolvente de volumen acabada", 0: "partitura acabada"}
BIOS = {0x24: "pone la ranura en la pagina", 0xE4: "lee un byte de la cinta", 0x4A: "lee un byte de la VRAM", 0x4D: "escribe un byte en la VRAM", 0x56: "llena la VRAM",
        0x5C: "copia a la VRAM", 0x5F: "cambia de pantalla", 0x62: "cambia los colores", 0xD5: "la palanca del mando A", 0xD8: "el disparo del mando A",
        0x141: "una fila del teclado", 0: "reinicia el ordenador"}
BITS_PUERTO = {0x99: "al VDP: direccion o registro", 0x98: "a la VRAM", 0xA0: "elige el registro del PSG", 0xA1: "su valor", 0xAB: "el motor de la cinta"}


def corta(t):
    t = re.split(r"[.:;(]", t)[0].strip()
    return t[0].lower() + t[1:] if t[1:2].islower() else t


class Modulo:
    def __init__(self, m):
        with open(os.path.join(W, m + ".raw"), "rb") as f:
            self.raw = f.read()
        self.org = ORG[m]
        with open(os.path.join(W, m + ".trace.json"), encoding="utf-8") as f:
            self.tr = json.load(f)
        self.t, self.ins = Tracer(self.raw, self.org), []
        for k, a, b in self.tr["blocks"]:
            while k == "c" and a < b:
                self.ins.append(a)
                a += self.t.ilen(a)
        self.k = {a: i for i, a in enumerate(self.ins)}

    def b(self, a, i=0):
        return self.raw[a - self.org + i]


def lee(n):
    with open(os.path.join(S, n), encoding="utf-8") as f:
        return [x.rstrip("\n") for x in f if x.strip() and not x.startswith("#")]


def reparte(lineas, mod, nombre):
    com, resto = {}, []
    for ln in lineas:
        if ln.startswith("= "):
            _i, a, t = ln.split(" ", 2)
            a = int(a, 16)
            if a not in mod.k:
                raise SystemExit("%s: %04X no es el principio de una instruccion" % (nombre, a))
            for i, c in enumerate(t.split("|")):
                if c.strip():
                    com[mod.ins[mod.k[a] + i]] = c.strip()
        elif ln.startswith("C "):
            _c, a, t = ln.split(" ", 2)
            a = int(a, 16)
            if a not in mod.k:
                raise SystemExit("%s: %04X no es el principio de una instruccion: %s" % (nombre, a, t))
            com[a] = t
        else:
            resto.append(ln)
    return resto, com


def automatico(mod, rut, va, datos):
    out = {}
    for i, a in enumerate(mod.ins):
        op, n, c = mod.b(a), mod.t.ilen(a), None
        op2 = mod.b(a, 1) if n > 1 else 0
        w = mod.b(a, 1) | mod.b(a, 2) << 8 if n == 3 and op not in (0xDD, 0xFD) else (
            mod.b(a, 2) | mod.b(a, 3) << 8 if n == 4 and (op == 0xED or op2 in (0x21, 0x22, 0x2A)) else None)
        salto = op in (0xC3, 0xCD) or (op & 0xC7) in (0xC2, 0xC4)
        if salto:
            c = BIOS.get(w) if w < 0x200 else rut.get(w)
        elif op in (0x18, 0x20, 0x28, 0x30, 0x38):
            c = rut.get(a + 2 + (op2 ^ 0x80) - 0x80)
        elif w is not None:
            guarda = op in (0x32, 0x22) or (op == 0xED and op2 in (0x43, 0x53, 0x63, 0x73)) or op2 == 0x22 and op in (0xDD, 0xFD)
            if w in va:
                c = ("guarda " if guarda else "") + va[w]
            elif w in datos and op != 0x01:
                c = datos[w]
            elif w in rut and w >= 0xB000 and op != 0x01:
                c = "la rutina: " + rut[w]
        elif op in (0xDD, 0xFD) and n >= 3:
            r, d = "ix" if op == 0xDD else "iy", mod.b(a, 2)
            d -= 256 * (d > 127)
            t = next((t for x, y, q, t in CAMPOS if x <= a < y and q == r), FICHA)
            c = t.get(d)
            if op2 == 0xCB:
                q = mod.b(a, 3)
                bit, que = q >> 3 & 7, q >> 6
                nom = BITS.get(d, {}).get(bit) if t is FICHA else BITS_CANAL.get(bit) if t is CANAL and d == 0 else None
                if nom:
                    c = {1: "%s?", 2: "quita: %s", 3: "marca: %s"}[que] % nom
        elif op in (0xD3, 0xDB):
            c = BITS_PUERTO.get(op2)
        elif op == 0xD9:
            c = "los otros registros"
        if c:
            out[a] = c
    return out


def etiquetas(mod, lineas):
    con = {int(x.split()[1], 16): x.split()[2] for x in lineas if x[0] == "L"}
    usados, out, base, n, ent = set(con.values()), [], None, 0, set(mod.tr["entries"])
    for a in mod.ins:
        if a in con:
            base, n = con[a], 0
        elif a in ent and base:
            n += 1
            while "%s_%d" % (base, n) in usados:
                n += 1
            out.append("L 0x%04x %s_%d" % (a, base, n))
            usados.add("%s_%d" % (base, n))
    return out


def main():
    va = {int(x[:4], 16): x[5:] for x in lee("variables.txt")}
    for m in ORG:
        if not os.path.exists(os.path.join(S, m + ".mano")):
            continue
        mod = Modulo(m)
        L, com = reparte(lee(m + ".mano"), mod, m)
        rut = {int(p[1], 16): corta(p[3]) for p in (x.split(" ", 3) for x in L) if p[0] == "L" and len(p) > 3}
        dat = {int(p[1], 16): corta(p[4]) for p in (x.split(" ", 4) for x in L) if p[0] == "D"}
        todo = automatico(mod, rut, va if m == "juego" else {}, dat)
        todo.update(com)
        if "--faltan" in sys.argv:
            print(m, len(mod.ins), "instrucciones,", len(todo), "comentadas, %.1f %%" % (100 * len(todo) / max(1, len(mod.ins))))
        L += ["C 0x%04x %s" % x for x in sorted(todo.items())] + etiquetas(mod, L)
        with open(os.path.join(S, m + ".notes"), "w", encoding="utf-8", newline="\n") as f:
            f.write("# Generado por tools/anota.py a partir de src/%s.mano. No se edita.\n" % m + "\n".join(L) + "\n")


if __name__ == "__main__":
    main()
