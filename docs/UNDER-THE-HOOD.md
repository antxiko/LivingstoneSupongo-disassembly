# Under the hood

## The numbers

| | |
|---|---|
| Dump | sha1 `a89be1e42c2844e7410ab1cd3b974277ccefe83a` |
| Bytes in the listings | 41,218 |
| Code | 11,850 bytes |
| Data, all of it named | 29,368 bytes |
| Instructions | 5,509, 2,766 of them commented: 50.2% |

Reassembled, the four listings give **the original tape byte for byte**.

## The tape

A short program loaded with `BLOAD"CAS:",R` and a block of 40,961 bytes with the game.

- `cargador.asm` finds which slot has memory at 0x4000 and copies the reader to 0xE000.
- `lector.asm` reads the game. **It is recorded from the last byte to the first**: it writes from 0xE000 downwards, as far as 0x4000.
- `juego.asm` is the game.
- `cola.asm`, 49 bytes of padding.

## How it is built

What moves are records of 35 bytes, and there is room for 12: one for the explorer, four for his tools and seven for everybody else. There are **56 kinds of record**, and a table says which routine each one uses (0xA5C8).

Most enemies share a routine and differ by a **script** of 12 bytes: their size, their poses, how they aim and what they throw. The animals carry their route after it, in stretches.

Each room is a record of a few bytes: four exits, who is there and which routines of its own it has. One runs the platform, another the spears, another the water. The backdrops are put together from 145 pieces.

| In `juego.asm` | |
|---|---|
| `vuelta` (0xB19B) | the main loop |
| `jugador_libre` (0xB1D8) | the explorer |
| `pierde_vida` (0xB4FA) | losing a life, and the cheat |
| `carga_arma` (0xB580) | building up strength |
| `mira_salidas` (0xB8D3) | going from room to room |
| `rut_pertiga` (0xBF80) | the pole vault |
| `rut_buitre` (0xC0D9) | the bird |
| `gasta_comida` (0xC1C6) | using up food and water |
| `mueve_plataforma` (0xC206) | the platforms |
| `rut_planta` (0xC33A) | the man-eating plant |
| `idolo_28` (0xC6BF) | the idol |
| `final` (0xC75F) | the ending |
| `monta_decorado` (0xC7EA) | building a backdrop |
| `curva_bumeran` (0xCD45) | the boomerang's curve |
| `dispara` (0xD055) | what the enemies throw |

The drawing of the figures and the music are **almost the same as in *Cosa Nostra***, from the same year: 1,397 instructions are identical.

## Checked

- The 62 backdrops, drawn from the data, against the screen the game paints: **0 dots different**.
- The address of every drawing of the 56 kinds, equal to what the game works out.
- The OPERA cheat, the six cases of the idol and the gem that gives a life, all executed.

**Not checked:** we have not played it from start to finish, nor on a real MSX.

## Rebuilding it

Put your tape in the root as `livingstone.tsx` and run `make`. With an MSX1 BIOS in the `MSX_BIOS` variable, `make imagenes`, `make gif`, `make sonidos` and `make test_juego` rebuild the rest.
