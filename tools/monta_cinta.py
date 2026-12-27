#!/usr/bin/env python3
"""La cinta (un TSX), en las dos direcciones.

  prepara   de la cinta a los binarios que se desensamblan:
              cargador.raw  lo primero del BIN "living", 0x9000-0x9054: busca la RAM y sube el lector a 0xE000
              lector.raw    0xE045-0xE0BF: lee el juego de la cinta y lo arranca (en el BIN esta en 0x9055)
              cola.raw      0x90D0-0x9100: lo que sobra del BIN
              juego.raw     0x4000-0xE000, ya del derecho: en la cinta va del ultimo byte al primero
  monta     de lo ensamblado (work/monta/*.bin) y src/cinta.json a la cinta entera, y mira que su sha256 es el de la original
"""
import hashlib
import json
import os
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W = os.path.join(RAIZ, "work")
SHA = "110398e760d6d54663ad38a654979bd2b3576893645f9100880e11afe7001341"
CABECERA = b"\xD0" * 10 + b"living"
GUIA = 256                  # bytes 0xFF delante del juego, y luego un 0
LARGO = 0xA001


def lee(*r):
    with open(os.path.join(*r), "rb") as f:
        return f.read()


def bloques():
    """Los tres bloques de la cinta: el nombre, el cargador y el juego."""
    return [lee(W, "cinta", "block%02d.raw" % n) for n in (4, 5, 6)]


def prepara():
    bin_, jue = lee(W, "cinta", "block05.raw"), lee(W, "cinta", "block06.raw")
    assert lee(W, "cinta", "block04.raw") == CABECERA
    assert struct.unpack("<HHH", bin_[:6]) == (0x9000, 0x9100, 0x9010)
    assert jue[:GUIA + 1] == b"\xFF" * GUIA + b"\0" and len(jue) == GUIA + 1 + LARGO
    b = bin_[6:]
    for n, d in (("cargador", b[:0x55]), ("lector", b[0x55:0xD0]), ("cola", b[0xD0:]), ("juego", jue[GUIA + 1:][::-1])):
        with open(os.path.join(W, n + ".raw"), "wb") as f:
            f.write(d)


def monta(c):
    d = {n: lee(c, n + ".bin") for n in ("cargador", "lector", "cola", "juego")}
    datos = {"block04.raw": CABECERA,
             "block05.raw": struct.pack("<HHH", 0x9000, 0x9100, 0x9010) + d["cargador"] + d["lector"] + d["cola"],
             "block06.raw": b"\xFF" * GUIA + b"\0" + d["juego"][::-1]}
    with open(os.path.join(RAIZ, "src", "cinta.json"), encoding="utf-8") as f:
        man = json.load(f)
    out = bytearray(b"ZXTape!\x1a" + bytes(man["version"]))
    for b in man["blocks"]:
        head = bytes.fromhex(b["head"])
        pay = datos[b["data"]] if b.get("data") else b""
        out.append(b["id"])
        if b["id"] == 0x4B:
            out += struct.pack("<I", len(head) + len(pay))
        out += head + pay
    return bytes(out)


def main():
    if sys.argv[1] == "prepara":
        prepara()
        return 0
    t = monta(sys.argv[2])
    h = hashlib.sha256(t).hexdigest()
    print("  cinta: %d bytes  %s  %s" % (len(t), h, "IDENTICA a la original" if h == SHA else "DISTINTA"))
    return h != SHA


if __name__ == "__main__":
    sys.exit(main())
