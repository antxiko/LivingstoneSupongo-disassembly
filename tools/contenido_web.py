#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Livingstone Supongo'
EDITOR = 'Opera Soft'
ANIO = 1986
REPOSITORIO = 'https://github.com/antxiko/LivingstoneSupongo-disassembly'
SHA1 = 'a89be1e42c2844e7410ab1cd3b974277ccefe83a'
TAM = 41218
CODIGO = 11850
DATOS = 29368
RUTINAS = 691
INSTRUCCIONES = 5509
COMENTARIOS = 2766


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Livingstone Supongo</em> es un juego de Opera Soft de 1986 para MSX. Todos los derechos sobre el juego siguen siendo '
       'de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Livingstone Supongo</em> is a 1986 Opera Soft game for the MSX. All rights in the game remain with their holders. '
       'This is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Livingstone Supongo - desensamblado comentado',
        'claim': 'Una selva, un poblado, un templo y unas cuevas: 61 salas para encontrar al doctor. Aqu&iacute; est&aacute; '
                 '<b>el mapa entero, d&oacute;nde est&aacute;n las cinco gemas y qu&eacute; hace el &iacute;dolo con ellas</b>. '
                 'Y sus secretos: <b>un solo byte que da 194 vidas</b>, un &iacute;dolo que se equivoca de puerta y <b>lo que '
                 'contesta Livingstone al final</b>.',
        'ficha': ['Opera Soft - <b>1986</b>',
                  '<b>61</b> salas y <b>5</b> gemas',
                  '<b>cinta</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>a89be1e4...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. A muchas escenas se llega escribiendo en la memoria la sala y el '
                 'sitio del explorador.'},
 'en': {'titulo': 'Livingstone Supongo - commented disassembly',
        'claim': 'A jungle, a village, a temple and some caves: 61 rooms to find the doctor. Here is <b>the whole map, where the '
                 'five gems are and what the idol does with them</b>. And its secrets: <b>a single byte that gives 194 '
                 'lives</b>, an idol that sends you to the wrong place and <b>what Livingstone answers at the end</b>.',
        'ficha': ['Opera Soft - <b>1986</b>',
                  '<b>61</b> rooms and <b>5</b> gems',
                  '<b>tape</b>',
                  '<b>MSX</b>, 64 KB',
                  'Dump <b>a89be1e4...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on an emulator of ours. Many scenes are reached by writing the room and the '
                 "explorer's position into memory."}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the keys, the four tools, food, water and the ending',
   'las teclas, las cuatro armas, los v&iacute;veres, el agua y el final'),
  ('THE-MAP.html',
   'EL-MAPA.html',
   'The map',
   'El mapa',
   'the 61 rooms, the five gems and the idol',
   'las 61 salas, las cinco gemas y el &iacute;dolo'),
  ('THE-DANGERS.html',
   'LOS-PELIGROS.html',
   'The dangers',
   'Los peligros',
   'natives, animals and traps, and what each one does',
   'ind&iacute;genas, animales y trampas, y qu&eacute; hace cada uno'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'the music and nine effects in MP3',
   'la m&uacute;sica y nueve efectos en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'the few words it writes, translated',
   'las pocas palabras que escribe, traducidas')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   "194 lives, the idol's bug and the joke at the end",
   '194 vidas, el fallo del &iacute;dolo y el chiste del final')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the backwards tape and how the jungle is built',
   'la cinta al rev&eacute;s y c&oacute;mo est&aacute; hecha la selva')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_titulo.png'
