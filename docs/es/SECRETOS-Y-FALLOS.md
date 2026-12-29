# Secretos y fallos

## 194 vidas con un solo byte

Antes de cargar:

1. Escribe `SCREEN 1` y pulsa RETURN.
2. Borra la pantalla con SHIFT y HOME. El cursor queda arriba del todo.
3. Escribe `OPERA` y pulsa RETURN. El ordenador dirá que no lo entiende; da igual.
4. Carga el juego como siempre: `BLOAD"CAS:",R`.

Al acabar la cinta, el cargador mira si **las cinco primeras letras de la pantalla dicen OPERA** (0xE09F de `lector.asm`). Si es así, pone un cero en 0xB4FF. Nada más.

Ese byte es la mitad de una dirección. Cuando mueres, el juego hace «lee las vidas, que están en 0xE008, y quita una». Con el cero lee **0x0008, que es la ROM del ordenador**. Ahí siempre hay un 195, así que siempre quedan 194.

Lo hemos comprobado cargando la cinta entera en nuestro emulador, con la palabra y sin ella. Sin el `SCREEN 1` no funciona.

## El ídolo que se equivoca de sala

Si la primera gema que falta es la tercera, el ídolo te manda a la sala 23. Pero te deja **pegado al borde derecho y mirando a la derecha** (0xB17C de `juego.asm`). El juego cree que estás saliendo, y en la misma vuelta **te pasa a la 22**.

Con las otras cuatro lo hace bien. Está comprobado ejecutando los seis casos.

## Livingstone dice que no

![el que espera](../imagenes/fig_livingstone.png) ![las respuestas](../imagenes/fig_respuesta.png)

Al «Livingstone, supongo», el hombre del trono contesta **«NO»**. Sale entonces «CONTINUARÁ», y él responde «OK». Opera Soft sacó después un *Livingstone Supongo II*.

## Se frena solo

Con menos de 11 personajes y objetos en pantalla, el juego **pierde el tiempo a propósito** (0xB6F4): tantas esperas como le faltan. Así va parecido con la sala vacía y con la sala llena.

## Restos

- **La granada que explota al tocar.** En 0xBD1A hay una rutina para que la granada explote al chocar con alguien. No la llama nadie: solo explota en el suelo.
- **Más código suelto.** Tres rutinas para acelerar, frenar y rozar (0xCDCD, 0xCDD7 y 0xCE17), una cuenta y otra que apagaría la música. Tampoco las llama nadie.
- **Cinco piezas de decorado** que no están en ninguna sala.

## Las ediciones

- La de Opera Soft y la serie Opera Storys llevan el mismo juego. La copia de 1986 que tenemos trae un byte distinto, en 0x5B8C, dentro de un dibujo; en las demás copias es 0x60 y en esa es 0. Parece un fallo de lectura de esa cinta.
- La de Philips cambia 12 bytes al final del todo, donde ya no hay juego.
- La inglesa, *Livingstone, I Presume?*, es otra compilación, y no la hemos desmontado.
- Hay una versión para MSX2 en disco: el mismo juego, a 256 colores. Tiene [su propia web](https://antxiko.github.io/LivingstoneSupongoMSX2-disassembly/es/).
