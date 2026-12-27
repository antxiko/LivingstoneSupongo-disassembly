# Por dentro

## Las cifras

| | |
|---|---|
| Volcado | sha1 `a89be1e42c2844e7410ab1cd3b974277ccefe83a` |
| Bytes en los listados | 41.218 |
| Código | 11.850 bytes |
| Datos, todos con nombre | 29.368 bytes |
| Instrucciones | 5.509, comentadas 2.766: el 50,2 % |

Reensamblados, los cuatro listados dan **la cinta original byte a byte**.

## La cinta

Un programa corto que se carga con `BLOAD"CAS:",R` y un bloque de 40.961 bytes con el juego.

- `cargador.asm` busca qué ranura tiene memoria en 0x4000 y copia el lector a 0xE000.
- `lector.asm` lee el juego. **Está grabado del último byte al primero**: escribe desde 0xE000 hacia abajo, hasta 0x4000.
- `juego.asm` es el juego.
- `cola.asm`, 49 bytes de relleno.

## Cómo está hecho

Lo que se mueve son fichas de 35 bytes, y caben 12: una para el explorador, cuatro para sus armas y siete para los demás. Hay **56 tipos de ficha**, y una tabla dice qué rutina lleva cada uno (0xA5C8).

La mayoría de los enemigos comparte rutina y se distingue por un **guion** de 12 bytes: su tamaño, sus posturas, cómo apunta y qué lanza. Los animales llevan detrás su recorrido, por tramos.

Cada sala es una ficha de pocos bytes: cuatro salidas, quién hay y qué rutinas propias tiene. Una lleva la plataforma, otra las lanzas, otra el agua. Los decorados se montan con 145 piezas.

| En `juego.asm` | |
|---|---|
| `vuelta` (0xB19B) | la vuelta principal |
| `jugador_libre` (0xB1D8) | el explorador |
| `pierde_vida` (0xB4FA) | perder una vida, y el truco |
| `carga_arma` (0xB580) | cargar la fuerza |
| `mira_salidas` (0xB8D3) | pasar de sala |
| `rut_pertiga` (0xBF80) | el salto con pértiga |
| `rut_buitre` (0xC0D9) | el pájaro |
| `gasta_comida` (0xC1C6) | gastar víveres y agua |
| `mueve_plataforma` (0xC206) | las plataformas |
| `rut_planta` (0xC33A) | la planta carnívora |
| `idolo_28` (0xC6BF) | el ídolo |
| `final` (0xC75F) | el final |
| `monta_decorado` (0xC7EA) | montar un decorado |
| `curva_bumeran` (0xCD45) | la vuelta del bumerán |
| `dispara` (0xD055) | lo que lanzan los enemigos |

El dibujo de las figuras y la música son **casi iguales que en *Cosa Nostra***, del mismo año: 1.397 instrucciones son las mismas.

## Comprobado

- Los 62 decorados, dibujados con los datos, contra la pantalla que pinta el juego: **0 puntos distintos**.
- La dirección de cada dibujo de los 56 tipos, igual a la que calcula el juego.
- El truco OPERA, los seis casos del ídolo y la gema que da una vida, ejecutados.

**Sin comprobar:** no lo hemos jugado de principio a fin ni en un MSX de verdad.

## Rehacerlo

Pon tu cinta en la raíz como `livingstone.tsx` y ejecuta `make`. Con la BIOS de un MSX1 en la variable `MSX_BIOS`, `make imagenes`, `make gif`, `make sonidos` y `make test_juego` rehacen lo demás.
