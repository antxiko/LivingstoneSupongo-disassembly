# Secrets and bugs

## 194 lives from a single byte

Before loading:

1. Type `SCREEN 1` and press RETURN.
2. Clear the screen with SHIFT and HOME. The cursor is now at the very top.
3. Type `OPERA` and press RETURN. The computer will say it does not understand; never mind.
4. Load the game as usual: `BLOAD"CAS:",R`.

When the tape ends, the loader checks whether **the first five letters on the screen say OPERA** (0xE09F in `lector.asm`). If they do, it puts a zero in 0xB4FF. Nothing else.

That byte is half of an address. When you die, the game does "read the lives, which are at 0xE008, and take one away". With the zero it reads **0x0008, which is the computer's ROM**. There is always a 195 there, so there are always 194 left.

We checked it by loading the whole tape on our emulator, with the word and without it. Without `SCREEN 1` it does not work.

## The idol that gets the room wrong

If the first gem you lack is the third, the idol sends you to room 23. But it leaves you **against the right edge and facing right** (0xB17C in `juego.asm`). The game thinks you are walking out, and in the same turn **moves you on to 22**.

With the other four it gets it right. We checked all six cases by running them.

## Livingstone says no

![the one who waits](imagenes/fig_livingstone.png) ![the answers](imagenes/fig_respuesta.png)

To "Livingstone, I presume" the man on the throne answers **"NO"**. Then comes "To be continued", and he replies "OK". Opera Soft later released a *Livingstone Supongo II*.

## It slows itself down

With fewer than 11 characters and objects on screen, the game **wastes time on purpose** (0xB6F4): as many waits as it is short of. That way it runs at much the same speed in an empty room and in a crowded one.

## Leftovers

- **The grenade that explodes on contact.** At 0xBD1A there is a routine to make the grenade go off when it hits somebody. Nobody calls it: it only explodes on the ground.
- **More loose code.** Three routines to speed up, slow down and add friction (0xCDCD, 0xCDD7 and 0xCE17), a sum and another that would switch off the music. Nobody calls them either.
- **Five pieces of scenery** that are in no room.

## The editions

- Opera Soft's own and the Opera Storys series carry the same game. The 1986 copy we have has one different byte, at 0x5B8C, inside a drawing; it is 0x60 in the other copies and 0 in that one. It looks like a misread of that tape.
- Philips' edition changes 12 bytes at the very end, where there is no game any more.
- The English one, *Livingstone, I Presume?*, is a different build, and we have not taken it apart.
- There is an MSX2 version on disk: the same game, in 256 colours. It has [its own site](https://antxiko.github.io/LivingstoneSupongoMSX2-disassembly/).
