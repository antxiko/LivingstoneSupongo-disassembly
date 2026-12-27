; ==========================================================================
; LIVINGSTONE SUPONGO - MSX (Opera Soft) - el juego
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
ldc26h:	equ 0x0dc26

; ----------------------------------------------------------------------
; DATOS cabecera: Como la de un cartucho, AB y la direccion de arranque, y
;   detras codigo que la cinta no usa
;   0x4000..0x4012  (18 bytes)
DATA_cabecera:
	defb 041h,042h,012h,040h,0f3h,03ah,0c1h,0fch,0e6h,003h,05fh,0dbh,0a8h,0e6h,0fch,0b3h	; 4000  AB.@.:...._.....
	defb 0d3h,0a8h	; 4010

; ======================================================================
; CODIGO 0x4012..0x40ee  (220 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El arranque y el orden del juego  =====
; ----------------------------------------------------------------------
arranque:		; Pila y variables a cero, pantalla e interrupcion
	ld sp,0f000h		;4012   ; la pila, debajo de las variables
	ld hl,0e000h		;4015   ; todas las variables a cero
	ld (hl),000h		;4018
	ld de,0e001h		;401a   ; interrupciones que lleva el segundo
	ld bc,00dafh		;401d
	ldir		;4020
	call prepara_pantalla		;4022   ; la pantalla y la interrupcion
	call siete_vidas		;4025   ; siete vidas, y lo demas a cero
	call tecla_espacio		;4028   ; fila 8, el espacio
	call limpia_pantalla		;402b   ; colores a cero, marcador y mapa
a_empezar:		; El titulo y la partida: aqui se vuelve al acabar
	ld sp,0f000h		;402e   ; la pila, desde el principio
	call borra_estado		;4031   ; las variables de la sala, a cero
	call quita_sprites		;4034   ; quita los sprites y obliga a repintar
	call enciende_musica		;4037   ; empieza a tocar en la interrupcion
	call musica_presentacion		;403a   ; la musica de la presentacion, en los tres canales
	call repone_objetos		;403d   ; quita la marca de recogido a los objetos de las salas
	ld a,03dh		;4040   ; la sala 61 es la del titulo
	ld (0e00ah),a		;4042   ; guarda la sala
	call siete_vidas		;4045   ; siete vidas, y lo demas a cero
	call pon_grabacion		;4048   ; el mando sale de una grabacion
	call pinta_marcador		;404b   ; el marcador entero
	call quita_plataforma		;404e   ; borra la plataforma
	call monta_decorado		;4051   ; el decorado del titulo
	call crea_gente		;4054   ; y su gente
	call pinta_cambios		;4057   ; pinta las losetas que han cambiado
espera_titulo:		; El titulo se mueve solo hasta que se pulsa el espacio
	call vuelta		;405a   ; una vuelta del juego
	ld a,(0e004h)		;405d   ; 1 se juega, 0 grabacion, 0xFF grabacion acabada
	cp 0ffh		;4060   ; se ha acabado la grabacion?
	call z,pon_grabacion		;4062   ; vuelve a empezarla
	call tecla_espacio		;4065   ; fila 8, el espacio
	jr z,espera_titulo		;4068   ; sigue en el titulo
	call limpia_pantalla		;406a   ; colores a cero, marcador y mapa
	ld a,006h		;406d   ; la partida empieza en la sala 6
	ld (0e00ah),a		;406f   ; guarda la sala
	ld a,001h		;4072   ; el mando, de verdad
	ld (0e004h),a		;4074   ; guarda 1 se juega, 0 grabacion, 0xFF grabacion acabada
	xor a			;4077
	ld (0e005h),a		;4078   ; guarda no 0: el titulo, para salir de la vuelta
	ld (0e018h),a		;407b   ; guarda el arma elegida; en los bits altos, cuales estan en el aire
	ld (0e019h),a		;407e   ; guarda el arma marcada en el marcador
	call quita_sprites		;4081   ; quita los sprites y obliga a repintar
	call empieza_sala		;4084   ; a jugar
	jr a_empezar		;4087   ; al acabar, el titulo
siete_vidas:		; Siete vidas, y lo demas a cero
	ld a,007h		;4089   ; siete vidas
	ld (0e008h),a		;408b   ; guarda las vidas
reinicia_fichas:		; Borra las fichas y los puntos
	call borra_fichas		;408e   ; las doce fichas, a cero
	ld hl,00000h		;4091
	ld (0e05eh),hl		;4094   ; puntos a cero
lista_del_jugador:		; En la lista de fichas solo queda el jugador
	ld a,001h		;4097   ; solo una ficha
	ld (0e219h),a		;4099   ; guarda cuantas fichas hay en la lista
	ld hl,0e074h		;409c   ; la del jugador
	ld (0e21ah),hl		;409f   ; guarda la lista de fichas
	ret			;40a2
pon_grabacion:		; El mando sale de una grabacion
	xor a			;40a3
	ld (0e004h),a		;40a4   ; guarda 1 se juega, 0 grabacion, 0xFF grabacion acabada
	ld (0e017h),a		;40a7   ; sin gemas
	ld (0e02bh),a		;40aa   ; guarda vueltas que quedan de este mando grabado
	inc a			;40ad
	ld (0e005h),a		;40ae   ; guarda no 0: el titulo, para salir de la vuelta
	ld hl,0a4ech		;40b1   ; la grabacion del titulo
	ld (0e06eh),hl		;40b4   ; guarda por donde va la grabacion
	ret			;40b7
borra_fichas:		; Las doce fichas, a cero
	ld hl,0e074h		;40b8   ; la ficha del jugador
	ld (hl),000h		;40bb
	ld de,0e075h		;40bd   ; las fichas
	ld bc,001a3h		;40c0   ; doce fichas de 35 bytes
	ldir		;40c3
	ld hl,0e218h		;40c5   ; el final de las fichas
	ld (hl),0ffh		;40c8
	ret			;40ca
borra_estado:		; Las variables de la sala, a cero
	ld hl,0e01ah		;40cb   ; como esta el jugador
	ld (hl),000h		;40ce
	ld de,0e01bh		;40d0   ; fichas del tipo 39 a la vez
	ld bc,00014h		;40d3
	ldir		;40d6
	ret			;40d8
repone_objetos:		; Quita la marca de recogido a los objetos de las salas
	ld b,013h		;40d9   ; 19 objetos
	ld iy,0a4a3h		;40db   ; donde se marca que cada objeto se ha cogido
repone_objetos_1:
	ld l,(iy+000h)		;40df
	ld h,(iy+001h)		;40e2
	res 7,(hl)		;40e5   ; quita la marca
	inc iy		;40e7
	inc iy		;40e9
	djnz repone_objetos_1		;40eb
	ret			;40ed

; ----------------------------------------------------------------------
; DATOS dibujos: Las figuras: direccion de su tamano y sus sprites, y los
;   datos
;   0x40ee..0x62e9  (8699 bytes)
DATA_dibujos:
	defb 030h,041h,00ah,017h,02bh,06bh,0f7h,0ffh,0a9h,000h,000h,091h,0d3h,07fh,03fh,01eh	; 40ee  0A..+k........?.
	defb 009h,012h,0c0h,000h,081h,0a3h,0c6h,0eeh,0fch,0fch,0fch,0fch,0e6h,0c3h,080h,000h	; 40fe  ................
	defb 000h,000h,002h,00ch,016h,016h,00ch,000h,028h,000h,000h,010h,010h,000h,000h,008h	; 410e  ........(.......
	defb 009h,012h,0c0h,000h,001h,023h,086h,00eh,05ch,00ch,01ch,00ch,086h,003h,000h,000h	; 411e  .....#..\.......
	defb 000h,000h,002h,010h,010h,000h,000h,004h,000h,000h,006h,030h,041h,00ah,01fh,03fh	; 412e  ...........0A..?
	defb 06bh,077h,0ffh,0ffh,007h,0f9h,0ffh,07fh,07fh,03fh,01eh,009h,004h,080h,000h,0a0h	; 413e  kw.......?......
	defb 0a0h,0c3h,0e6h,0fch,0fch,0fch,0fch,0eeh,0c6h,083h,001h,000h,080h,002h,000h,000h	; 414e  ................
	defb 014h,008h,000h,000h,000h,000h,000h,000h,000h,000h,008h,009h,004h,080h,000h,020h	; 415e  ............... 
	defb 020h,003h,046h,00ch,00ch,024h,00ch,00eh,006h,003h,001h,000h,080h,09dh,041h,000h	; 416e   .F..$........A.
	defb 000h,000h,010h,030h,02ah,05bh,05dh,05dh,0a3h,0c3h,082h,080h,000h,000h,000h,000h	; 417e  ...0*[]]........
	defb 000h,000h,008h,00ch,054h,0dah,0bah,0bah,0c5h,0c3h,041h,001h,000h,000h,000h,001h	; 418e  ....T.....A.....
	defb 010h,010h,000h,000h,004h,09dh,041h,040h,040h,0e0h,0e0h,060h,072h,03bh,01dh,005h	; 419e  ......A@@..`r;..
	defb 003h,003h,002h,000h,000h,000h,000h,002h,002h,007h,007h,006h,04eh,0dch,0b8h,0a0h	; 41ae  ............N...
	defb 0c0h,0c0h,040h,000h,000h,000h,000h,09dh,041h,000h,000h,000h,000h,000h,012h,02bh	; 41be  ..@.....A......+
	defb 02dh,05dh,05bh,0b3h,0e2h,0c0h,0c0h,080h,080h,000h,000h,000h,000h,000h,048h,0d4h	; 41ce  -][...........H.
	defb 0b4h,0bah,0dah,0cdh,047h,003h,003h,001h,001h,009h,042h,000h,000h,000h,0c0h,060h	; 41de  ....G.....B....`
	defb 0f0h,00eh,017h,03fh,01fh,08fh,07fh,064h,0c9h,000h,000h,00ch,012h,012h,011h,009h	; 41ee  ...?...d........
	defb 001h,003h,006h,0ceh,0fch,0f8h,0e0h,090h,020h,000h,000h,001h,010h,010h,000h,000h	; 41fe  ........ .......
	defb 00ah,009h,042h,000h,000h,000h,0c0h,0e0h,070h,00eh,017h,03fh,01fh,00fh,0ffh,0e4h	; 420e  ..B.....p..?....
	defb 002h,000h,000h,030h,048h,048h,044h,024h,004h,004h,00ch,098h,0f8h,0f0h,0e0h,090h	; 421e  ...0HHD$........
	defb 048h,000h,000h,053h,042h,000h,00fh,072h,09bh,0ffh,07fh,019h,033h,000h,000h,000h	; 422e  H..SB..r....3...
	defb 000h,000h,000h,000h,000h,003h,004h,0cch,0b8h,030h,0e0h,080h,000h,000h,000h,000h	; 423e  .........0......
	defb 000h,000h,000h,000h,000h,001h,010h,010h,000h,000h,00ch,053h,042h,000h,01fh,072h	; 424e  ...........SB..r
	defb 09bh,0ffh,07fh,019h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h	; 425e  ................
	defb 0b0h,039h,0eeh,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,09dh,042h,041h	; 426e  .9............BA
	defb 0e3h,05dh,03eh,067h,05fh,0bfh,0bfh,0dfh,07eh,07fh,03ch,000h,040h,0e2h,040h,0c0h	; 427e  .]>g_...~.<.@.@.
	defb 0e0h,0f0h,030h,090h,0e0h,0c0h,040h,040h,080h,000h,030h,068h,030h,000h,000h,001h	; 428e  ..0...@@..0h0...
	defb 010h,010h,000h,000h,00dh,09dh,042h,000h,000h,004h,000h,001h,007h,00ch,00bh,00fh	; 429e  ......B.........
	defb 007h,001h,008h,01ch,008h,000h,000h,000h,000h,000h,006h,0cfh,0e6h,0e0h,0f0h,0f0h	; 42ae  ................
	defb 0e0h,0e4h,0c4h,000h,000h,000h,000h,09dh,042h,000h,000h,000h,000h,020h,006h,00fh	; 42be  ........B.... ..
	defb 01eh,01eh,00fh,006h,040h,000h,008h,000h,000h,000h,000h,060h,0f0h,060h,000h,002h	; 42ce  ....@......`.`..
	defb 080h,080h,000h,008h,01ch,008h,000h,000h,000h,029h,043h,000h,000h,000h,000h,000h	; 42de  .........)C.....
	defb 0e0h,0f8h,0feh,0ffh,0ffh,0ffh,00fh,0f7h,0fbh,0f7h,00fh,000h,000h,000h,038h,004h	; 42ee  ..............8.
	defb 002h,002h,002h,001h,081h,0c1h,0f3h,0ffh,0feh,038h,080h,000h,000h,000h,061h,0b2h	; 42fe  .........8....a.
	defb 0beh,0ffh,01fh,027h,009h,000h,013h,04fh,07ch,030h,000h,000h,000h,000h,080h,0c0h	; 430e  ...'...O|0......
	defb 0c0h,0e7h,0ffh,07fh,0bfh,0bfh,0fch,0fbh,03fh,01ch,03eh,002h,010h,020h,000h,010h	; 431e  ........?.>.. ..
	defb 006h,000h,000h,006h,029h,043h,000h,000h,000h,000h,000h,0e0h,0f8h,0feh,0ffh,0ffh	; 432e  ....)C..........
	defb 0ffh,00fh,0f7h,0efh,0eeh,01fh,000h,000h,000h,01ch,023h,020h,018h,00ch,006h,082h	; 433e  ..........# ....
	defb 0c6h,0feh,0fch,0f0h,000h,000h,000h,000h,000h,001h,002h,062h,0bfh,0bfh,0ffh,041h	; 434e  ...........b...A
	defb 03fh,003h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0e7h,0ffh,07fh,0bfh	; 435e  ?...............
	defb 07fh,0fch,0fbh,03fh,038h,07ch,0b6h,043h,000h,007h,007h,00fh,00fh,00fh,00fh,007h	; 436e  ...?8|.C........
	defb 03fh,05fh,0ffh,0bfh,00fh,001h,002h,005h,0f0h,0feh,0ffh,0feh,0fch,0f0h,0c1h,0c3h	; 437e  ?_..............
	defb 0e6h,0ffh,0f8h,0c0h,080h,000h,000h,000h,006h,009h,00bh,013h,017h,017h,017h,00bh	; 438e  ................
	defb 001h,020h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0feh,0ech,0b0h,0c0h,000h,080h	; 439e  . ..............
	defb 0c0h,080h,000h,000h,000h,000h,000h,000h,002h,010h,010h,000h,000h,006h,000h,000h	; 43ae  ................
	defb 00eh,0b6h,043h,000h,000h,000h,000h,000h,000h,010h,038h,05fh,0ffh,0bfh,00fh,001h	; 43be  ..C.......8_....
	defb 006h,00ah,000h,000h,000h,000h,000h,000h,001h,003h,006h,0ffh,0f8h,0e0h,080h,000h	; 43ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,027h,00fh,007h,003h,000h	; 43de  ...........'....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0feh,0f0h,000h	; 43ee  ................
	defb 000h,000h,000h,0b6h,043h,000h,000h,000h,000h,000h,010h,038h,05fh,0ffh,0bfh,00fh	; 43fe  ....C......8_...
	defb 000h,001h,000h,000h,000h,000h,000h,000h,000h,001h,003h,00eh,0ffh,0f8h,0e0h,080h	; 440e  ................
	defb 0c0h,078h,088h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,000h,006h,00dh	; 441e  .x.......... ...
	defb 01fh,01eh,00fh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h	; 442e  ...............@
	defb 038h,084h,070h,0f8h,000h,065h,044h,00ch,016h,03fh,00fh,03fh,019h,006h,00fh,007h	; 443e  8.p..eD..?.?....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,044h,0e8h,0b8h,010h	; 444e  ............D...
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,010h,000h,000h,005h,065h,044h,030h	; 445e  .............eD0
	defb 058h,0f8h,03ch,0fch,06eh,007h,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h	; 446e  X.<.n...........
	defb 000h,000h,000h,002h,011h,039h,0efh,0c6h,000h,000h,000h,000h,000h,000h,000h,0afh	; 447e  .....9..........
	defb 044h,020h,000h,000h,000h,020h,000h,040h,000h,000h,020h,080h,008h,000h,040h,0a0h	; 448e  D ... .@.. ...@.
	defb 040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 449e  @...............
	defb 000h,001h,010h,010h,000h,000h,00fh,0afh,044h,080h,000h,000h,000h,040h,000h,010h	; 44ae  ........D....@..
	defb 000h,080h,000h,040h,0a0h,040h,000h,020h,080h,000h,000h,000h,000h,000h,000h,000h	; 44be  ...@.@. ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0afh,044h,010h,000h,040h,000h,000h	; 44ce  ..........D..@..
	defb 020h,050h,020h,000h,000h,010h,000h,000h,020h,000h,080h,000h,000h,000h,000h,000h	; 44de   P ..... .......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03bh,045h,03fh,040h,08fh	; 44ee  ...........;E?@.
	defb 090h,0d0h,07fh,07fh,07fh,07fh,03fh,03fh,03fh,01fh,01eh,00eh,00eh,0e0h,010h,0e8h	; 44fe  ......???.......
	defb 008h,018h,0f0h,0f0h,0f0h,0a0h,0a0h,0a0h,040h,040h,080h,080h,080h,007h,003h,000h	; 450e  ........@@......
	defb 000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,040h,0a0h,0e0h	; 451e  .............@..
	defb 060h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,020h,010h	; 452e  `............. .
	defb 000h,000h,00eh,010h,000h,00eh,03bh,045h,007h,008h,017h,010h,018h,00fh,00fh,00fh	; 453e  ......;E........
	defb 005h,005h,005h,002h,002h,001h,001h,001h,0fch,002h,0f1h,009h,00bh,0feh,0feh,0feh	; 454e  ................
	defb 0feh,0fch,0fch,0fch,0f8h,078h,070h,070h,002h,003h,007h,006h,003h,001h,001h,000h	; 455e  .....xpp........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0e0h,0c0h,000h,000h,000h,000h,000h,000h	; 456e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0e8h,045h,003h,004h,00bh,009h,00bh,00bh	; 457e  .........E......
	defb 005h,001h,003h,00fh,01fh,03fh,07fh,079h,03fh,01bh,0c0h,020h,0d0h,0d0h,0d0h,0d2h	; 458e  .....?.y?.. ....
	defb 0bch,0b0h,0c0h,0f0h,0f8h,0fch,0feh,09eh,0fch,0d8h,007h,00fh,018h,01dh,018h,01ah	; 459e  ................
	defb 00ch,004h,004h,002h,000h,008h,013h,01fh,00ch,000h,080h,0c0h,060h,060h,060h,074h	; 45ae  ............```t
	defb 0f8h,0e0h,000h,000h,000h,040h,020h,0e0h,0c0h,000h,007h,00fh,01fh,01fh,01fh,01fh	; 45be  .....@ .........
	defb 00fh,00fh,007h,007h,003h,001h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0e0h,0e3h	; 45ce  ................
	defb 0c4h,086h,08fh,0d8h,0f0h,0e0h,000h,000h,000h,000h,003h,020h,011h,000h,000h,009h	; 45de  ........... ....
	defb 000h,001h,004h,010h,001h,004h,056h,046h,003h,004h,00bh,00bh,00bh,00bh,005h,001h	; 45ee  ......VF........
	defb 003h,00fh,01fh,03fh,07fh,079h,03fh,01bh,0c0h,020h,0d0h,090h,0d0h,0d0h,0a0h,080h	; 45fe  ...?.y?.. ......
	defb 0c0h,0f0h,0f8h,0fch,0feh,09eh,0fch,0d8h,001h,003h,006h,006h,006h,006h,003h,001h	; 460e  ................
	defb 001h,000h,000h,002h,004h,007h,003h,000h,0e0h,0f0h,018h,0b8h,018h,058h,030h,038h	; 461e  .............X08
	defb 03ch,084h,000h,010h,0c8h,0f8h,030h,000h,001h,003h,003h,007h,007h,007h,007h,007h	; 462e  <.....0.........
	defb 003h,003h,001h,000h,000h,000h,000h,000h,0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h	; 463e  ................
	defb 0c7h,0feh,0f2h,001h,000h,000h,000h,000h,003h,020h,011h,000h,001h,009h,000h,000h	; 464e  ......... ......
	defb 004h,010h,000h,004h,084h,046h,080h,030h,049h,0afh,0d5h,0bah,0d5h,06bh,055h,03ah	; 465e  .....F.0I....kU:
	defb 08dh,01bh,055h,0aeh,043h,010h,00ch,0d6h,0ech,0e0h,078h,0beh,05fh,0afh,057h,0aeh	; 466e  ..U.C.....x._.W.
	defb 058h,0bah,070h,0e6h,08bh,006h,001h,010h,010h,000h,000h,004h,084h,046h,064h,0b1h	; 467e  X.p..........Fd.
	defb 0dfh,0aah,0d5h,06ah,055h,03ah,04dh,0eah,055h,02ah,055h,069h,0b6h,01dh,0c6h,0ebh	; 468e  ...jU:M.U*Ui....
	defb 0e6h,0f0h,075h,0beh,05eh,0beh,05ch,0bch,058h,0fdh,03ch,048h,0e2h,040h,084h,046h	; 469e  ..u.^.\.X.<H.@.F
	defb 040h,0e0h,046h,01fh,0abh,03dh,06ah,0d5h,0aeh,055h,06ah,035h,0abh,016h,04dh,000h	; 46ae  @.F..=j..Uj5..M.
	defb 01ch,026h,02bh,017h,0dah,0ech,0e2h,078h,0bch,07ch,0bch,0f8h,032h,0c7h,065h,0c2h	; 46be  .&+....x.|..2.e.
	defb 010h,047h,000h,00eh,03fh,07fh,0e7h,003h,001h,001h,003h,0e7h,07fh,03fh,00eh,000h	; 46ce  .G..?........?..
	defb 000h,000h,000h,000h,080h,0c0h,0e0h,0f6h,0fch,0fch,0f6h,0e0h,0c0h,080h,000h,000h	; 46de  ................
	defb 000h,000h,003h,00ch,016h,00ch,000h,000h,000h,000h,000h,000h,000h,004h,024h,024h	; 46ee  ..............$$
	defb 012h,002h,080h,060h,000h,018h,083h,046h,024h,054h,026h,043h,080h,000h,000h,000h	; 46fe  ...`...F$T&C....
	defb 000h,000h,002h,010h,010h,000h,000h,00ch,000h,000h,006h,010h,047h,000h,00eh,03fh	; 470e  ............G..?
	defb 07fh,0ffh,0ffh,039h,0c7h,0ffh,0ffh,07fh,03fh,00eh,000h,000h,000h,000h,000h,080h	; 471e  ...9....?.......
	defb 0c2h,0eah,0f6h,0fch,0fch,0f6h,0e2h,0c0h,080h,000h,000h,000h,000h,003h,00ch,01ah	; 472e  ................
	defb 00ch,000h,000h,000h,000h,000h,000h,000h,004h,024h,013h,000h,000h,080h,040h,021h	; 473e  .........$....@!
	defb 013h,08ah,046h,026h,056h,026h,042h,083h,001h,000h,000h,000h,000h,0bdh,047h,000h	; 474e  ..F&V&B.......G.
	defb 000h,000h,003h,000h,000h,000h,001h,003h,00fh,01fh,03fh,03fh,03fh,03fh,01fh,060h	; 475e  ..........????.`
	defb 0f0h,0f0h,0fch,0f0h,0f8h,0f8h,0f0h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0f0h,0e0h,00fh	; 476e  ................
	defb 007h,001h,006h,00eh,01ch,038h,038h,01eh,00eh,000h,000h,000h,000h,000h,000h,0e0h	; 477e  .....88.........
	defb 0e0h,0e0h,0c0h,060h,072h,036h,03eh,01ch,018h,000h,000h,000h,000h,000h,000h,000h	; 478e  ...`r6>.........
	defb 000h,000h,000h,000h,000h,000h,000h,006h,00eh,018h,018h,008h,018h,030h,000h,0f0h	; 479e  .............0..
	defb 000h,030h,028h,078h,0f0h,040h,000h,020h,000h,020h,000h,020h,01ch,00eh,002h,003h	; 47ae  .0(x.@. . . ....
	defb 020h,010h,000h,000h,004h,010h,000h,005h,002h,000h,009h,0bdh,047h,000h,001h,001h	; 47be   ...........G...
	defb 007h,001h,001h,001h,001h,003h,00fh,01fh,03fh,03fh,03fh,03fh,01fh,0c0h,0e0h,0e0h	; 47ce  ........????....
	defb 0f8h,0e0h,0f0h,0f0h,0e0h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0f0h,0e0h,007h,007h,003h	; 47de  ................
	defb 001h,001h,003h,003h,003h,003h,003h,000h,000h,000h,000h,000h,000h,060h,0e0h,0e0h	; 47ee  .............`..
	defb 0c0h,080h,080h,000h,080h,0e0h,0e0h,000h,000h,000h,000h,000h,000h,001h,000h,000h	; 47fe  ................
	defb 000h,000h,001h,000h,000h,001h,003h,003h,006h,007h,003h,000h,000h,0e0h,000h,060h	; 480e  ...............`
	defb 050h,0f0h,0e0h,0c0h,000h,020h,080h,020h,000h,020h,0c0h,0c0h,040h,0bdh,047h,000h	; 481e  P.... . . ..@.G.
	defb 000h,000h,003h,000h,000h,000h,001h,003h,00fh,01fh,03fh,03fh,03fh,03fh,01fh,060h	; 482e  ..........????.`
	defb 0f0h,0f0h,0fch,0f0h,0f8h,0f8h,0f0h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0f0h,0e0h,00fh	; 483e  ................
	defb 007h,007h,006h,00eh,01ch,038h,038h,01eh,00eh,000h,000h,000h,000h,000h,000h,0e0h	; 484e  .....88.........
	defb 0e0h,0c0h,020h,060h,072h,036h,03eh,01ch,018h,000h,000h,000h,000h,000h,000h,000h	; 485e  .. `r6>.........
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,003h,001h,000h,030h,070h,0f0h	; 486e  .............0p.
	defb 000h,030h,028h,078h,0f0h,040h,000h,020h,000h,020h,080h,0f8h,0d8h,008h,000h,0bdh	; 487e  .0(x.@. . ......
	defb 047h,000h,000h,000h,001h,000h,000h,000h,000h,003h,00fh,01fh,03fh,03fh,03fh,03fh	; 488e  G...........????
	defb 01fh,030h,078h,078h,0feh,078h,07ch,07ch,0f8h,0e0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f0h	; 489e  .0xx.x||........
	defb 0e0h,007h,003h,001h,001h,007h,01fh,03ch,038h,01eh,00eh,000h,000h,000h,000h,000h	; 48ae  .......<8.......
	defb 000h,060h,0e0h,0e0h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 48be  .`..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,006h,007h,003h,000h	; 48ce  ................
	defb 000h,078h,000h,018h,014h,03ch,078h,020h,000h,020h,080h,020h,000h,020h,0c0h,0c0h	; 48de  .x...<x . . . ..
	defb 040h,0bdh,047h,001h,003h,003h,00fh,003h,003h,003h,003h,00fh,01fh,03fh,03fh,03fh	; 48ee  @.G..........???
	defb 03fh,01fh,00fh,080h,0c0h,0c0h,0f0h,0c0h,0e0h,0e0h,0c0h,080h,0c0h,0e0h,0e0h,0f0h	; 48fe  ?...............
	defb 0f0h,0f0h,0e0h,00fh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 490e  ................
	defb 000h,000h,000h,0f1h,0fbh,0dfh,0eeh,066h,072h,036h,03eh,01ch,018h,000h,000h,000h	; 491e  .......fr6>.....
	defb 000h,000h,000h,003h,000h,000h,000h,001h,003h,001h,000h,001h,003h,003h,003h,001h	; 492e  ................
	defb 000h,000h,000h,0c0h,000h,0c0h,0a0h,0e0h,0c0h,080h,000h,020h,018h,038h,0e8h,0c0h	; 493e  ........... .8..
	defb 080h,000h,000h,0bdh,047h,001h,003h,003h,00fh,003h,003h,003h,003h,003h,00fh,01fh	; 494e  ....G...........
	defb 03fh,03fh,03fh,03fh,01fh,080h,0c0h,0c0h,0f0h,0c0h,0e0h,0e0h,0c0h,080h,0c0h,0e0h	; 495e  ????............
	defb 0e0h,0f0h,0f0h,0f0h,0e0h,00fh,007h,007h,006h,00eh,00ch,018h,038h,03eh,03eh,000h	; 496e  ............8>>.
	defb 000h,000h,000h,000h,000h,0e0h,0e0h,0c0h,020h,060h,072h,036h,03eh,01ch,018h,000h	; 497e  ........ `r6>...
	defb 000h,000h,000h,000h,000h,000h,040h,060h,060h,021h,023h,021h,030h,03ch,01ch,008h	; 498e  ......@``!#!0<..
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0e0h,0c0h,080h,000h,020h,000h,02eh	; 499e  ............. ..
	defb 006h,002h,000h,000h,000h,0bdh,047h,000h,000h,000h,001h,000h,000h,000h,003h,00fh	; 49ae  ......G.........
	defb 01fh,03fh,03fh,03fh,03fh,01fh,00fh,030h,078h,078h,0feh,078h,07ch,07ch,0f8h,0e0h	; 49be  .????..0xx.x||..
	defb 0e0h,0e0h,0e0h,0f0h,0f0h,0f0h,0e0h,00fh,007h,001h,006h,00eh,01ch,038h,038h,01eh	; 49ce  .............88.
	defb 00eh,000h,000h,000h,000h,000h,000h,0e0h,0e0h,0c0h,0e0h,070h,030h,030h,018h,01eh	; 49de  ...........p00..
	defb 01eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,01ch,010h,000h,000h	; 49ee  ................
	defb 001h,000h,000h,000h,000h,000h,000h,078h,000h,018h,014h,03ch,078h,020h,003h,0c7h	; 49fe  .......x...<x ..
	defb 0fch,070h,000h,020h,000h,000h,000h,0bdh,047h,000h,000h,000h,000h,000h,000h,000h	; 4a0e  .p. ....G.......
	defb 000h,000h,000h,01eh,03fh,07fh,07fh,07fh,03fh,000h,000h,000h,000h,000h,000h,000h	; 4a1e  ....?...?.......
	defb 018h,03ch,03ch,0ffh,03ch,0feh,0feh,0fch,0f0h,00fh,00fh,00fh,007h,003h,003h,007h	; 4a2e  .<<.<...........
	defb 00eh,01fh,01fh,000h,000h,000h,000h,000h,000h,0e0h,0e0h,0f0h,038h,098h,0b8h,030h	; 4a3e  ............8..0
	defb 060h,078h,078h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4a4e  `xx.............
	defb 000h,000h,006h,00fh,00fh,008h,008h,018h,038h,000h,000h,000h,000h,000h,000h,000h	; 4a5e  ........8.......
	defb 03ch,000h,00ch,00ah,01eh,03ch,000h,01ch,014h,0b9h,04ah,082h,060h,03ch,03fh,03fh	; 4a6e  <....<....J.`<??
	defb 07fh,03fh,01fh,0ffh,03fh,01fh,05fh,03fh,03ch,060h,084h,008h,061h,0f6h,0feh,0feh	; 4a7e  .?..?._?<`..a...
	defb 0ffh,0fch,0ffh,0fch,0fch,0fdh,0fch,0fch,0c6h,022h,001h,000h,000h,00ch,011h,020h	; 4a8e  ........."..... 
	defb 022h,024h,014h,002h,008h,011h,010h,012h,00ch,000h,000h,000h,060h,090h,004h,062h	; 4a9e  "$..........`..b
	defb 012h,094h,040h,008h,024h,024h,0c4h,038h,0c0h,000h,000h,002h,010h,010h,000h,000h	; 4aae  ..@.$$.8........
	defb 008h,000h,000h,00fh,004h,04bh,000h,001h,045h,031h,01fh,04fh,00fh,01fh,03fh,00fh	; 4abe  .....K..E1.O..?.
	defb 01fh,01fh,03eh,044h,000h,000h,000h,022h,004h,0bch,0fch,0f8h,0f9h,0f8h,0fch,0f0h	; 4ace  ..>D..."........
	defb 0f8h,0f8h,0d8h,044h,040h,000h,000h,000h,000h,000h,006h,00fh,008h,004h,001h,009h	; 4ade  ...D@...........
	defb 010h,019h,00eh,000h,000h,000h,000h,000h,000h,030h,048h,008h,018h,090h,000h,050h	; 4aee  .........0H....P
	defb 008h,038h,010h,000h,000h,000h,002h,010h,010h,000h,000h,006h,000h,000h,00eh,04fh	; 4afe  .8.............O
	defb 04bh,000h,000h,000h,000h,003h,007h,00fh,00fh,007h,007h,00fh,00fh,006h,000h,000h	; 4b0e  K...............
	defb 000h,000h,000h,000h,000h,000h,0a0h,0f0h,0f8h,0f8h,0f0h,0f0h,060h,000h,000h,000h	; 4b1e  ............`...
	defb 000h,000h,000h,000h,000h,003h,004h,008h,008h,005h,000h,008h,009h,006h,000h,000h	; 4b2e  ................
	defb 000h,000h,000h,000h,000h,000h,0a0h,010h,0c8h,008h,050h,010h,060h,000h,000h,000h	; 4b3e  ..........P.`...
	defb 000h,002h,010h,010h,000h,000h,008h,000h,000h,00ah,07ah,04bh,011h,032h,012h,012h	; 4b4e  ..........zK.2..
	defb 012h,012h,039h,000h,000h,000h,000h,000h,000h,000h,000h,000h,08ch,052h,052h,052h	; 4b5e  ..9..........RRR
	defb 052h,052h,08ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,010h,000h	; 4b6e  RR..............
	defb 000h,00fh,0a2h,04bh,033h,04ah,00bh,010h,020h,042h,079h,000h,000h,000h,000h,000h	; 4b7e  ...K3J.. By.....
	defb 000h,000h,000h,000h,0cch,012h,092h,052h,052h,052h,08ch,000h,000h,000h,000h,000h	; 4b8e  .......RRR......
	defb 000h,000h,000h,000h,001h,010h,010h,000h,000h,00ah,0cah,04bh,079h,042h,072h,00ah	; 4b9e  ...........KyBr.
	defb 00ah,04ah,031h,000h,000h,000h,000h,000h,000h,000h,000h,000h,08ch,052h,052h,052h	; 4bae  .J1..........RRR
	defb 052h,052h,08ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,010h,000h	; 4bbe  RR..............
	defb 000h,008h,032h,04ch,000h,020h,000h,000h,006h,00fh,00fh,03fh,002h,002h,087h,00fh	; 4bce  ..2L. .....?....
	defb 00fh,00fh,00fh,00eh,000h,000h,010h,000h,000h,000h,000h,0c0h,000h,000h,008h,000h	; 4bde  ................
	defb 080h,080h,000h,000h,03ch,07ch,0feh,0feh,0ffh,0ffh,0ffh,07fh,03fh,01eh,000h,000h	; 4bee  ....<|......?...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,033h,0fbh,0ffh,0cfh,007h,003h,000h,000h	; 4bfe  ........3.......
	defb 000h,000h,000h,000h,000h,00fh,000h,002h,002h,000h,003h,002h,007h,00fh,006h,000h	; 4c0e  ................
	defb 000h,019h,01fh,00eh,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,070h	; 4c1e  ...............p
	defb 0d0h,080h,000h,000h,003h,020h,010h,000h,000h,004h,010h,000h,004h,005h,000h,009h	; 4c2e  ..... ..........
	defb 0a0h,04ch,000h,000h,040h,000h,000h,000h,000h,006h,08fh,00fh,03fh,00fh,00fh,00fh	; 4c3e  .L..@.......?...
	defb 00fh,00eh,000h,020h,000h,000h,000h,000h,000h,008h,000h,000h,0c0h,000h,080h,080h	; 4c4e  ... ............
	defb 000h,000h,03ch,07ch,0feh,0feh,0ffh,0ffh,0ffh,07fh,03fh,01eh,000h,000h,000h,000h	; 4c5e  ..<|......?.....
	defb 000h,000h,000h,000h,000h,000h,033h,0fbh,0ffh,0cfh,007h,003h,000h,000h,000h,000h	; 4c6e  ......3.........
	defb 000h,000h,000h,000h,000h,000h,00fh,000h,003h,003h,007h,00fh,006h,000h,000h,019h	; 4c7e  ................
	defb 01fh,00eh,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,000h,040h,0f0h	; 4c8e  ..............@.
	defb 0b0h,010h,003h,020h,010h,000h,000h,004h,010h,000h,004h,005h,000h,009h,0a0h,04ch	; 4c9e  ... ...........L
	defb 000h,000h,000h,000h,000h,000h,000h,006h,00fh,00fh,03fh,00fh,00fh,00fh,00fh,00eh	; 4cae  ..........?.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,000h,080h,080h,000h,000h	; 4cbe  ................
	defb 03ch,07ch,0feh,0feh,0ffh,0ffh,0ffh,07fh,03fh,01eh,000h,000h,000h,000h,000h,000h	; 4cce  <|......?.......
	defb 000h,000h,000h,000h,033h,0fbh,0ffh,0cfh,007h,003h,000h,000h,000h,000h,000h,000h	; 4cde  ....3...........
	defb 000h,000h,000h,000h,00fh,000h,003h,003h,007h,00fh,006h,000h,000h,019h,01fh,00eh	; 4cee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,000h,040h,0f0h,0b0h,010h	; 4cfe  ............@...
	defb 070h,04dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4d0e  pM..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03eh,03eh,006h,006h,006h,00ch	; 4d1e  ..........>>....
	defb 00ch,00ch,000h,000h,034h,07ch,0f8h,0f6h,07fh,0ffh,0bfh,01fh,000h,000h,000h,000h	; 4d2e  ....4|..........
	defb 000h,000h,00ch,01eh,01eh,01fh,06fh,0ffh,0ffh,0ffh,0feh,0fch,000h,000h,000h,000h	; 4d3e  ......o.........
	defb 000h,000h,000h,000h,000h,010h,024h,04eh,00eh,00ch,004h,000h,000h,000h,000h,000h	; 4d4e  ......$N........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c7h,0ffh,031h,000h,000h,000h,000h	; 4d5e  ...........1....
	defb 000h,000h,003h,020h,010h,000h,000h,004h,010h,000h,004h,010h,000h,009h,0beh,04dh	; 4d6e  ... ...........M
	defb 000h,010h,030h,071h,0f9h,0dbh,08bh,007h,00fh,01ch,038h,0f0h,0e0h,070h,038h,018h	; 4d7e  ..0q......8..p8.
	defb 000h,078h,0fch,0feh,0ffh,0ffh,0ffh,0ffh,08eh,000h,000h,000h,000h,000h,000h,000h	; 4d8e  .x..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4d9e  ................
	defb 000h,000h,000h,000h,018h,03ch,060h,040h,040h,040h,060h,020h,020h,000h,000h,000h	; 4dae  .....<`@@@`  ...
	defb 002h,010h,010h,000h,000h,004h,000h,000h,009h,0beh,04dh,000h,008h,018h,039h,079h	; 4dbe  ..........M...9y
	defb 079h,05bh,01fh,00fh,00ch,000h,000h,000h,000h,000h,000h,000h,078h,0fch,0feh,0ffh	; 4dce  y[..........x...
	defb 0ffh,0ffh,0ffh,08eh,040h,0c0h,060h,060h,060h,078h,078h,000h,000h,003h,006h,000h	; 4dde  ....@.```xx.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,070h,038h	; 4dee  ..............p8
	defb 018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,06bh,04eh,000h,000h,000h	; 4dfe  ...........kN...
	defb 000h,000h,000h,000h,001h,003h,003h,00fh,003h,003h,003h,003h,001h,000h,000h,000h	; 4e0e  ................
	defb 000h,000h,000h,000h,080h,0c0h,0c0h,0f0h,0c0h,0c0h,0c0h,0c0h,080h,007h,00fh,00fh	; 4e1e  ................
	defb 00eh,00fh,00eh,00fh,00eh,007h,007h,000h,000h,000h,000h,000h,000h,0e0h,0f0h,0f0h	; 4e2e  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4e3e  ................
	defb 040h,080h,0a0h,0c0h,0c3h,040h,041h,043h,060h,032h,039h,019h,010h,000h,000h,000h	; 4e4e  @....@AC`29.....
	defb 002h,001h,005h,003h,0c3h,002h,042h,0c2h,046h,04ch,09ch,098h,008h,003h,020h,010h	; 4e5e  ......B.FL.... .
	defb 000h,000h,004h,010h,000h,004h,002h,000h,009h,06bh,04eh,000h,000h,000h,000h,000h	; 4e6e  .........kN.....
	defb 000h,000h,001h,003h,003h,00fh,003h,003h,003h,003h,001h,000h,000h,000h,000h,000h	; 4e7e  ................
	defb 000h,000h,080h,0c0h,0c0h,0f0h,0c0h,0c0h,0c0h,0c0h,080h,007h,00fh,00fh,00eh,00fh	; 4e8e  ................
	defb 00eh,00fh,00eh,007h,007h,000h,000h,000h,000h,000h,000h,0e0h,0f0h,0f0h,0f0h,0f0h	; 4e9e  ................
	defb 0f0h,0f0h,0f0h,0e0h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4eae  ................
	defb 060h,080h,0c3h,080h,082h,083h,0c2h,0e2h,071h,039h,010h,000h,000h,000h,000h,000h	; 4ebe  `.......q9......
	defb 006h,001h,0c3h,001h,081h,0c1h,003h,047h,08eh,09ch,008h,03bh,04fh,000h,000h,000h	; 4ece  .......G...;O...
	defb 021h,010h,011h,001h,027h,007h,076h,078h,078h,030h,000h,000h,002h,030h,078h,020h	; 4ede  !...'.vxx0...0x 
	defb 0feh,078h,0f8h,0f8h,07ch,0beh,01eh,01fh,07fh,0ffh,0ffh,0ffh,0feh,000h,000h,000h	; 4eee  .x..|...........
	defb 000h,001h,000h,000h,003h,007h,006h,00ch,00ch,006h,006h,01eh,01eh,060h,030h,0e0h	; 4efe  .............`0.
	defb 080h,080h,000h,0ffh,0ffh,0feh,07ch,000h,000h,000h,000h,000h,000h,000h,001h,003h	; 4f0e  ......|.........
	defb 007h,007h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,0b8h,0f8h	; 4f1e  .............x..
	defb 018h,000h,008h,018h,00ch,00ch,006h,006h,00eh,03fh,000h,000h,000h,003h,017h,010h	; 4f2e  .........?......
	defb 000h,000h,005h,007h,000h,00fh,004h,000h,009h,03bh,04fh,000h,000h,000h,021h,040h	; 4f3e  .........;O...!@
	defb 041h,001h,027h,007h,076h,078h,078h,030h,000h,000h,002h,030h,078h,020h,0feh,078h	; 4f4e  A.'.vxx0...0x .x
	defb 0f8h,0f8h,07ch,0beh,01eh,01fh,07fh,0ffh,0ffh,0ffh,0feh,000h,000h,000h,000h,001h	; 4f5e  ..|.............
	defb 000h,001h,007h,08fh,09ch,0f8h,0f0h,070h,030h,000h,000h,060h,030h,0e0h,080h,080h	; 4f6e  .......p0..`0...
	defb 000h,0ffh,0ffh,0feh,07ch,000h,000h,000h,000h,000h,000h,000h,001h,003h,007h,007h	; 4f7e  ....|...........
	defb 002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,0b8h,0f8h,018h,000h	; 4f8e  ...........x....
	defb 008h,018h,00ch,00ch,006h,006h,00eh,03fh,000h,000h,000h,00bh,050h,000h,001h,001h	; 4f9e  .......?....P...
	defb 003h,001h,003h,003h,001h,000h,000h,001h,001h,043h,0ffh,01fh,001h,0c0h,0e0h,0e0h	; 4fae  .........C......
	defb 0e0h,0f0h,0f8h,0f0h,0e0h,0f0h,0f8h,0f8h,0fch,0fch,03ch,0fch,0f4h,001h,001h,000h	; 4fbe  ..........<.....
	defb 001h,001h,012h,01bh,01fh,00eh,006h,000h,000h,000h,000h,000h,000h,0e4h,0f8h,0e0h	; 4fce  ................
	defb 0d8h,09ch,08ah,007h,007h,01eh,01ch,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 4fde  ................
	defb 000h,001h,002h,007h,005h,000h,000h,000h,000h,000h,003h,033h,013h,000h,000h,080h	; 4fee  ...........3....
	defb 000h,080h,080h,0c0h,0e0h,080h,000h,060h,070h,038h,038h,0f8h,0f0h,003h,020h,010h	; 4ffe  .......`p88... .
	defb 000h,000h,00ch,010h,000h,006h,000h,000h,009h,00bh,050h,000h,000h,000h,001h,000h	; 500e  ..........P.....
	defb 001h,001h,000h,000h,000h,001h,041h,0ffh,03fh,013h,001h,060h,0f0h,0f0h,0f0h,0f8h	; 501e  ......A.?..`....
	defb 0fch,0f8h,0f0h,070h,0f8h,0f8h,0fch,03ch,03ch,0fch,0fch,001h,000h,000h,000h,000h	; 502e  ...p...<<.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fch,0f8h,0f0h,0e0h,060h	; 503e  ...............`
	defb 050h,030h,030h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 504e  P00.............
	defb 001h,003h,002h,000h,000h,000h,000h,003h,033h,013h,000h,000h,000h,0c0h,000h,0c0h	; 505e  ........3.......
	defb 040h,0e0h,0f0h,040h,000h,060h,070h,038h,0b8h,0f8h,070h,0dbh,050h,000h,001h,001h	; 506e  @..@.`p8..p.P...
	defb 003h,001h,003h,003h,001h,000h,000h,001h,001h,043h,0ffh,01fh,001h,0c0h,0e0h,0e0h	; 507e  .........C......
	defb 0e0h,0f0h,0f8h,0f0h,0e0h,0f0h,0f8h,0f8h,0fch,0fch,03ch,0fch,0f4h,001h,000h,001h	; 508e  ..........<.....
	defb 001h,001h,012h,01bh,01fh,00eh,006h,000h,000h,000h,000h,000h,000h,0e4h,0f8h,038h	; 509e  ...............8
	defb 0d8h,09ch,08ah,007h,007h,01eh,01ch,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 50ae  ................
	defb 000h,001h,002h,007h,005h,000h,000h,000h,000h,000h,003h,033h,013h,000h,000h,080h	; 50be  ...........3....
	defb 000h,080h,080h,0c0h,0e0h,080h,000h,060h,070h,038h,038h,0f8h,0f0h,003h,020h,010h	; 50ce  .......`p88... .
	defb 000h,000h,00ch,010h,000h,006h,000h,000h,009h,029h,052h,000h,000h,000h,000h,000h	; 50de  .........)R.....
	defb 000h,000h,000h,008h,02ah,01ah,03ch,00ch,00eh,007h,003h,000h,000h,002h,002h,00ah	; 50ee  ....*.<.........
	defb 00fh,00fh,00fh,00fh,007h,00fh,01fh,03dh,03dh,077h,0f6h,000h,000h,000h,000h,080h	; 50fe  .......==w......
	defb 0c0h,0c0h,0c1h,043h,0cfh,0beh,07ch,0f8h,0f0h,0e0h,0c0h,000h,000h,000h,000h,000h	; 510e  ...C..|.........
	defb 000h,000h,000h,080h,0c0h,0e0h,060h,038h,074h,028h,028h,001h,000h,000h,000h,000h	; 511e  ......`8t((.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,081h,003h,003h,007h	; 512e  ................
	defb 00bh,01ch,03fh,03ch,07ch,078h,0f0h,0f0h,0e0h,0e0h,040h,0c0h,080h,0c0h,0c0h,0e0h	; 513e  ..?<|x....@.....
	defb 0d0h,0f8h,0fch,03ch,03eh,05eh,00fh,00fh,007h,007h,002h,000h,000h,000h,000h,000h	; 514e  ...<>^..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 515e  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,020h,060h,000h,008h,018h	; 516e  ........... `...
	defb 018h,018h,03ch,0fch,0f8h,000h,000h,000h,000h,000h,000h,004h,006h,000h,010h,018h	; 517e  ..<.............
	defb 018h,018h,03ch,03fh,01fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 518e  ..<?............
	defb 000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,087h,00fh,00fh,01fh,015h	; 519e  ................
	defb 010h,010h,012h,038h,02ch,004h,004h,002h,002h,008h,00dh,0a0h,0c0h,0c0h,0e0h,068h	; 51ae  ...8,..........h
	defb 030h,020h,070h,0f8h,070h,040h,080h,080h,000h,010h,0b0h,00fh,006h,000h,000h,008h	; 51be  0 p.p@..........
	defb 004h,003h,003h,001h,002h,003h,001h,002h,003h,003h,001h,0f0h,060h,000h,000h,010h	; 51ce  ............`...
	defb 020h,0c0h,0c0h,080h,040h,0c0h,080h,040h,0c0h,0c0h,080h,0f0h,07ah,00dh,012h,002h	; 51de   ...@..@....z...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,0f0h,080h,060h,000h	; 51ee  ...........x..`.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,004h,003h,001h	; 51fe  ................
	defb 000h,002h,001h,000h,002h,001h,022h,061h,070h,030h,030h,000h,010h,020h,0c0h,080h	; 520e  ......"ap00.. ..
	defb 000h,040h,080h,000h,040h,080h,044h,086h,00eh,00ch,00ch,00ah,02fh,020h,000h,000h	; 521e  .@..@.D...../ ..
	defb 009h,000h,010h,009h,010h,000h,009h,010h,010h,009h,01fh,000h,009h,01fh,010h,009h	; 522e  ................
	defb 000h,008h,004h,010h,008h,004h,000h,008h,00fh,013h,008h,00ah,0ach,052h,0ffh,080h	; 523e  .............R..
	defb 09ch,0bfh,0a3h,0a3h,0a3h,0bfh,09dh,080h,0ffh,000h,000h,000h,000h,000h,0ffh,000h	; 524e  ................
	defb 0e7h,0ffh,018h,0ffh,0e8h,00fh,007h,000h,0ffh,000h,000h,000h,000h,000h,0ffh,000h	; 525e  ................
	defb 039h,0ffh,046h,07fh,07ah,0cah,046h,000h,0ffh,000h,000h,000h,000h,000h,0ffh,00fh	; 526e  9.F.z.F.........
	defb 0cfh,0ech,02bh,0ech,02fh,028h,02fh,00fh,0ffh,000h,000h,000h,000h,000h,0ffh,0ffh	; 527e  ..+./(/.........
	defb 0ffh,067h,0dah,0dah,05ah,0e6h,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,0ffh,0ffh	; 528e  .g..Z...........
	defb 0f7h,001h,0f7h,037h,0f7h,0f7h,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,003h,010h	; 529e  ...7............
	defb 030h,000h,000h,00fh,000h,010h,00fh,000h,020h,00fh,0dah,052h,020h,070h,0f8h,0f8h	; 52ae  0....... ..R p..
	defb 0f8h,0f8h,070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 52be  ..p.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,010h,000h	; 52ce  ................
	defb 000h,006h,002h,053h,018h,0f0h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 52de  ...S............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 52ee  ................
	defb 000h,000h,000h,000h,001h,010h,010h,000h,000h,00bh,02ah,053h,080h,040h,020h,010h	; 52fe  ..........*S.@ .
	defb 00eh,00fh,00ch,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 530e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,010h,000h	; 531e  ................
	defb 000h,006h,052h,053h,06ch,0feh,0feh,0feh,07ch,07ch,038h,010h,000h,000h,000h,000h	; 532e  ..RSl...||8.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 533e  ................
	defb 000h,000h,000h,000h,001h,010h,010h,000h,000h,008h,07ah,053h,030h,0ffh,030h,000h	; 534e  ..........zS0.0.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,000h,000h	; 535e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,010h,000h	; 536e  ................
	defb 000h,006h,0a2h,053h,030h,060h,060h,0ffh,060h,060h,020h,010h,000h,000h,000h,000h	; 537e  ...S0``.`` .....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 538e  ................
	defb 000h,000h,000h,000h,001h,010h,010h,000h,000h,00ah,0a2h,053h,010h,010h,010h,010h	; 539e  ...........S....
	defb 091h,0feh,07ch,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 53ae  ..|.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a2h,053h,008h,004h	; 53be  .............S..
	defb 006h,006h,0ffh,006h,006h,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 53ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a2h,053h	; 53de  ...............S
	defb 008h,03eh,07fh,089h,008h,008h,008h,008h,000h,000h,000h,000h,000h,000h,000h,000h	; 53ee  .>..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 53fe  ................
	defb 030h,054h,040h,0e0h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 540e  0T@.@...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 541e  ................
	defb 000h,000h,001h,010h,010h,000h,000h,00fh,058h,054h,000h,000h,078h,0ffh,078h,000h	; 542e  ........XT..x.x.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 543e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,010h,000h,000h,00eh	; 544e  ................
	defb 058h,054h,010h,010h,010h,038h,038h,038h,038h,010h,000h,000h,000h,000h,000h,000h	; 545e  XT...8888.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 546e  ................
	defb 000h,000h,058h,054h,000h,000h,000h,01eh,0ffh,01eh,000h,000h,000h,000h,000h,000h	; 547e  ..XT............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 548e  ................
	defb 000h,000h,000h,000h,058h,054h,008h,01ch,01ch,01ch,01ch,008h,008h,008h,000h,000h	; 549e  ....XT..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 54ae  ................
	defb 000h,000h,000h,000h,000h,000h,006h,055h,07fh,07fh,07fh,02ah,03fh,01dh,00fh,007h	; 54be  .......U...*?...
	defb 000h,001h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0a0h,0e0h,0c0h,080h,000h	; 54ce  ................
	defb 080h,0c0h,0e0h,050h,038h,038h,010h,000h,07fh,02ah,07fh,015h,000h,002h,000h,000h	; 54de  ...P88...*......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0a0h,0f0h,040h,000h,000h,000h,000h	; 54ee  ...........@....
	defb 000h,000h,000h,010h,038h,038h,010h,000h,002h,010h,010h,000h,000h,005h,000h,000h	; 54fe  ....88..........
	defb 00bh,006h,055h,07fh,07fh,07fh,02ah,03fh,01dh,00fh,007h,008h,01ch,038h,050h,0e0h	; 550e  ..U...*?.....8P.
	defb 0e0h,040h,000h,0f0h,0f0h,0f0h,0a0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; 551e  .@..............
	defb 000h,000h,000h,07fh,02ah,07fh,015h,000h,002h,000h,000h,000h,000h,000h,040h,0e0h	; 552e  ....*.........@.
	defb 0e0h,040h,000h,0f0h,0a0h,0f0h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 553e  .@....@.........
	defb 000h,000h,000h,073h,055h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 554e  ...sU...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 555e  ................
	defb 000h,000h,000h,000h,000h,001h,010h,010h,000h,000h,000h,09bh,055h,008h,010h,010h	; 556e  ............U...
	defb 008h,020h,004h,021h,084h,023h,0c4h,011h,088h,08bh,0d1h,065h,0a6h,01fh,0f8h,006h	; 557e  . .!.#.....e....
	defb 060h,00dh,0b0h,013h,0c8h,021h,084h,020h,004h,020h,004h,010h,008h,090h,002h,060h	; 558e  `....!. . .....`
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,060h,0cfh	; 559e  ..............`.
	defb 055h,004h,020h,008h,010h,010h,008h,011h,088h,013h,0c8h,051h,08ah,04bh,0d2h,025h	; 55ae  U. ........Q.K.%
	defb 0a4h,01fh,0f8h,006h,060h,00dh,0b0h,013h,0c8h,011h,088h,010h,008h,010h,008h,008h	; 55be  ....`...........
	defb 010h,090h,002h,060h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 55ce  ...`............
	defb 0c0h,0c0h,060h,0f7h,055h,007h,0e0h,008h,010h,013h,0c8h,027h,0e4h,02fh,0f4h,02fh	; 55de  ..`.U......'././
	defb 0f4h,027h,0e4h,013h,0c8h,008h,010h,007h,0e0h,08ah,002h,080h,080h,080h,080h,080h	; 55ee  .'..............
	defb 080h,080h,080h,080h,080h,019h,056h,007h,0e0h,008h,010h,013h,0c8h,026h,0e4h,029h	; 55fe  ......V......&.)
	defb 034h,02eh,0f4h,026h,0e4h,013h,0c8h,008h,010h,007h,0e0h,08ah,002h,080h,080h,080h	; 560e  4..&............
	defb 080h,080h,080h,080h,080h,080h,080h,037h,056h,022h,01ch,02ah,01ch,008h,008h,008h	; 561e  .......7V".*....
	defb 008h,008h,008h,008h,008h,02ah,03eh,01ch,008h,090h,001h,0a0h,0a0h,0a0h,0a0h,0f0h	; 562e  .....*>.........
	defb 060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,050h,050h,050h,050h,056h,056h,008h,049h,05ah	; 563e  `......PPPPVV.IZ
	defb 03eh,07fh,0feh,07eh,07fh,0beh,015h,004h,08bh,001h,080h,080h,080h,080h,080h,080h	; 564e  >..~............
	defb 080h,080h,080h,080h,080h,06eh,056h,000h,000h,00ah,05ch,03ch,03eh,07eh,01ch,02ah	; 565e  .....nV...\<>~.*
	defb 089h,001h,000h,000h,080h,080h,080h,080h,080h,080h,080h,0abh,056h,000h,0cch,0e0h	; 566e  ............V...
	defb 007h,073h,0f0h,00ah,077h,088h,03fh,0ffh,0fch,02ah,0aah,0ach,01fh,0ffh,0f8h,01fh	; 567e  .s..w.?..*......
	defb 0ffh,0f8h,01fh,0ffh,0f8h,00fh,0ffh,0f0h,00fh,0ffh,0f0h,01fh,0ffh,0f8h,01fh,0ffh	; 568e  ................
	defb 0f8h,005h,042h,0a0h,004h,042h,020h,007h,0c3h,0e0h,003h,081h,0c0h,090h,003h,0a0h	; 569e  ..B..B .........
	defb 0a0h,0a0h,0c0h,0c0h,060h,060h,080h,080h,090h,050h,050h,0e0h,0e0h,0e0h,0e0h,0efh	; 56ae  ....``...PP.....
	defb 056h,000h,000h,000h,000h,0cch,0e0h,007h,073h,0f0h,00ah,077h,088h,03fh,0ffh,0fch	; 56be  V.......s..w.?..
	defb 02ah,0aah,0ach,01fh,0ffh,0f8h,01fh,0ffh,0f8h,01fh,0ffh,0f8h,00fh,0ffh,0f0h,00fh	; 56ce  *...............
	defb 0ffh,0f0h,01fh,0ffh,0f8h,01fh,0ffh,0f8h,004h,042h,020h,007h,0c3h,0e0h,003h,081h	; 56de  .........B .....
	defb 0c0h,090h,003h,0a0h,0a0h,0a0h,0a0h,0c0h,0c0h,060h,060h,080h,080h,090h,050h,050h	; 56ee  .........``...PP
	defb 0e0h,0e0h,0e0h,01bh,057h,00fh,060h,015h,0d0h,01fh,070h,03bh,0e8h,02fh,0b8h,03ah	; 56fe  ....W.`...p;./.:
	defb 0f8h,01fh,0d0h,053h,0b8h,02dh,064h,010h,010h,01fh,0f0h,00fh,0e0h,08ch,002h,090h	; 570e  ...S.-d.........
	defb 090h,090h,090h,090h,090h,090h,0c0h,0c0h,090h,090h,080h,033h,057h,038h,038h,010h	; 571e  ...........3W88.
	defb 038h,07ch,07ch,07ch,038h,088h,001h,040h,040h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,04ch	; 572e  8|||8..@@......L
	defb 057h,018h,03ch,024h,024h,0bdh,07fh,07eh,07eh,07eh,03ch,018h,03ch,07eh,08dh,001h	; 573e  W.<$$..~~~<.<~..
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,07dh,057h,000h	; 574e  PPPPPPPPPPPPP}W.
	defb 060h,000h,0f0h,001h,0f8h,000h,0f8h,002h,068h,003h,0e8h,004h,0d0h,007h,0d0h,00bh	; 575e  `.......h.......
	defb 0d0h,009h,0a0h,00fh,0a0h,017h,040h,013h,040h,01eh,080h,01eh,080h,00fh,000h,090h	; 576e  ......@.@.......
	defb 002h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 577e  ................
	defb 0a0h,09fh,057h,002h,007h,03ah,042h,047h,087h,08fh,0bfh,063h,0cfh,0cfh,0e6h,07eh	; 578e  ..W..:BG...c...~
	defb 03ch,08eh,001h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 579e  <..`````````````
	defb 060h,0bfh,057h,00eh,038h,01fh,07ch,024h,092h,02eh,03ah,024h,092h,011h,044h,00eh	; 57ae  `.W.8.|$..:$..D.
	defb 038h,087h,002h,0e0h,0e0h,090h,090h,090h,090h,090h,0d8h,057h,00eh,038h,01fh,07ch	; 57be  8..........W.8.|
	defb 03fh,0feh,03fh,07eh,02eh,0bah,011h,044h,00eh,038h,087h,002h,0e0h,0e0h,0e0h,0e0h	; 57ce  ?.?~...D.8......
	defb 0e0h,090h,090h,0efh,057h,000h,000h,006h,030h,009h,048h,00bh,0e8h,009h,048h,006h	; 57de  ....W...0.H...H.
	defb 030h,086h,002h,090h,0e0h,0e0h,090h,090h,090h,003h,058h,000h,000h,000h,000h,003h	; 57ee  0.........X.....
	defb 060h,004h,090h,003h,060h,085h,002h,090h,090h,0e0h,090h,090h,042h,058h,007h,080h	; 57fe  `...`.......BX..
	defb 01fh,0c0h,03fh,0e0h,07fh,0f0h,0ffh,0f0h,03ah,078h,0d5h,0fch,06fh,0f6h,03fh,0e2h	; 580e  ..?.....:x..o.?.
	defb 01fh,0c3h,007h,081h,000h,001h,000h,001h,001h,0c3h,002h,062h,005h,0a6h,010h,01ch	; 581e  ...........b....
	defb 028h,03ah,05ch,065h,064h,0c2h,042h,0c0h,041h,09ch,001h,0beh,001h,043h,003h,081h	; 582e  (:\ed.B.A....C..
	defb 00dh,0a1h,003h,0c8h,09bh,002h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 583e  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 584e  ................
	defb 0c0h,097h,058h,003h,0e0h,01fh,0f0h,03bh,0f8h,006h,0fch,001h,0bch,000h,07eh,000h	; 585e  ..X....;......~.
	defb 03fh,000h,07dh,030h,0b9h,01fh,071h,007h,0e3h,003h,086h,000h,01ch,00ch,030h,01eh	; 586e  ?.}0..q.......0.
	defb 068h,013h,054h,008h,0c8h,000h,0c0h,011h,080h,029h,080h,05fh,09ch,067h,0beh,041h	; 587e  h.T......)._.g.A
	defb 0a3h,041h,041h,003h,082h,00dh,0a0h,003h,0c8h,09bh,002h,0c0h,0c0h,0c0h,0c0h,0c0h	; 588e  .AA.............
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 589e  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0ech,058h,007h,0e0h,00fh,0f0h,01fh,0f8h,01ch,038h	; 58ae  .......X.......8
	defb 038h,01ch,030h,00ch,030h,00ch,018h,018h,01ch,038h,00fh,0f0h,007h,0e0h,001h,080h	; 58be  8.0.0....8......
	defb 000h,080h,000h,088h,016h,0d4h,00fh,068h,000h,060h,010h,060h,038h,0c0h,05ch,0c0h	; 58ce  .......h.`.`8.\.
	defb 065h,080h,043h,09ch,021h,0beh,001h,042h,00bh,082h,005h,0a0h,00bh,0c8h,09bh,002h	; 58de  e.C.!..B........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 58ee  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,00eh,059h,020h,0ffh,020h	; 58fe  ............Y . 
	defb 083h,001h,0a0h,0a0h,0a0h,01ch,059h,03ch,07eh,006h,006h,006h,006h,004h,087h,001h	; 590e  ......Y<~.......
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,02eh,059h,002h,006h,006h,006h,07eh,03ch,000h	; 591e  ........Y....~<.
	defb 087h,001h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,040h,059h,020h,060h,060h,060h,060h	; 592e  .........@Y ````
	defb 07eh,03ch,087h,001h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,052h,059h,03ch,07eh,060h	; 593e  ~<.........RY<~`
	defb 060h,060h,060h,020h,087h,001h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,061h,059h,018h	; 594e  ``` .........aY.
	defb 03ch,038h,014h,084h,001h,0f0h,0f0h,0f0h,0f0h,06dh,059h,000h,008h,01ch,028h,084h	; 595e  <8.......mY...(.
	defb 001h,0f0h,0f0h,0f0h,0f0h,07ah,059h,0ffh,0ffh,0ffh,0ffh,0ffh,081h,005h,0f0h,0a7h	; 596e  .....zY.........
	defb 059h,0f8h,000h,000h,000h,000h,007h,0c0h,000h,000h,000h,000h,03eh,000h,000h,000h	; 597e  Y...........>...
	defb 000h,001h,0f0h,000h,000h,000h,000h,00fh,080h,000h,000h,000h,000h,07ch,000h,000h	; 598e  .............|..
	defb 000h,000h,003h,0e0h,000h,000h,000h,000h,01fh,088h,005h,0f0h,0f0h,0f0h,0f0h,0f0h	; 599e  ................
	defb 0f0h,0f0h,0f0h,0f3h,059h,0e0h,000h,000h,000h,01ch,000h,000h,000h,003h,080h,000h	; 59ae  ....Y...........
	defb 000h,000h,070h,000h,000h,000h,00ch,000h,000h,000h,003h,000h,000h,000h,000h,0c0h	; 59be  ..p.............
	defb 000h,000h,000h,030h,000h,000h,000h,00ch,000h,000h,000h,003h,000h,000h,000h,000h	; 59ce  ...0............
	defb 0c0h,000h,000h,000h,030h,000h,000h,000h,008h,000h,000h,000h,004h,000h,000h,000h	; 59de  ....0...........
	defb 002h,000h,000h,000h,001h,090h,004h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 59ee  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,04fh,05ah,0e0h,000h,000h,01ch,000h,000h,003h	; 59fe  .......OZ.......
	defb 080h,000h,000h,060h,000h,000h,018h,000h,000h,006h,000h,000h,001h,000h,000h,000h	; 5a0e  ...`............
	defb 080h,000h,000h,040h,000h,000h,020h,000h,000h,010h,000h,000h,010h,000h,000h,008h	; 5a1e  ...@.. .........
	defb 000h,000h,008h,000h,000h,004h,000h,000h,004h,000h,000h,004h,000h,000h,002h,000h	; 5a2e  ................
	defb 000h,002h,000h,000h,002h,000h,000h,001h,000h,000h,001h,000h,000h,001h,000h,000h	; 5a3e  ................
	defb 001h,098h,003h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5a4e  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0abh,05ah,0c0h,000h,030h	; 5a5e  ............Z..0
	defb 000h,008h,000h,004h,000h,002h,000h,001h,000h,000h,080h,000h,080h,000h,040h,000h	; 5a6e  ..............@.
	defb 040h,000h,020h,000h,020h,000h,010h,000h,010h,000h,008h,000h,008h,000h,008h,000h	; 5a7e  @. . ...........
	defb 004h,000h,004h,000h,004h,000h,004h,000h,002h,000h,002h,000h,002h,000h,002h,000h	; 5a8e  ................
	defb 002h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,0a0h,002h,0f0h	; 5a9e  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5aae  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f7h	; 5abe  ................
	defb 05ah,080h,040h,020h,020h,010h,010h,010h,008h,008h,008h,004h,004h,004h,004h,004h	; 5ace  Z.@  ...........
	defb 004h,004h,004h,004h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,001h,001h	; 5ade  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,0a8h,001h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5aee  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5afe  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5b0e  ................
	defb 0f0h,0f0h,0f0h,052h,05bh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5b1e  ...R[...........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5b2e  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5b3e  ................
	defb 080h,080h,080h,080h,0afh,001h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5b4e  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5b5e  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5b6e  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0b9h,05bh,001h,080h,003h,0c0h,004h,0e0h,006h,060h,00ch	; 5b7e  ......[.......`.
	defb 0e0h,01fh,0e0h,01bh,0c0h,007h,0c0h,00fh,0e0h,004h,0f0h,000h,0f0h,001h,0f8h,067h	; 5b8e  ...............g
	defb 098h,0ffh,078h,0e0h,0f8h,087h,0f8h,003h,0f0h,005h,068h,005h,0b8h,003h,070h,005h	; 5b9e  ..x.......h...p.
	defb 0e8h,006h,0d8h,00eh,01ch,00ch,00ch,03ch,03ch,07ch,07ch,09ah,002h,060h,060h,060h	; 5bae  .......<<||..```
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,0a0h,0a0h	; 5bbe  ``````````````..
	defb 0a0h,060h,060h,060h,060h,060h,080h,00bh,05ch,020h,078h,0ffh,0ffh,021h,0d8h,001h	; 5bce  .`````..\ x..!..
	defb 02ch,003h,096h,007h,03bh,007h,0fbh,001h,0f7h,003h,0eeh,021h,05ch,058h,0fch,03dh	; 5bde  ,...;......!\X.=
	defb 0f8h,04bh,0f0h,007h,0e8h,005h,0f8h,007h,0f8h,003h,0f0h,005h,068h,005h,0b8h,003h	; 5bee  .K..........h...
	defb 070h,025h,0e8h,066h,0d8h,07eh,01ch,03ch,00ch,01ch,03ch,00ch,07ch,09ah,002h,060h	; 5bfe  p%.f.~.<..<.|..`
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 5c0e  ````````````````
	defb 0a0h,0a0h,0a0h,060h,060h,060h,060h,060h,080h,05dh,05ch,001h,080h,003h,0c0h,007h	; 5c1e  ...`````.]\.....
	defb 0e0h,007h,0e0h,00ch,0e0h,01fh,0e0h,01bh,0c0h,007h,0c0h,0f7h,0e0h,0fbh,0f0h,030h	; 5c2e  ...............0
	defb 0f0h,019h,0f8h,01fh,098h,00fh,078h,000h,0f8h,007h,0f8h,002h,0b8h,001h,0d0h,001h	; 5c3e  ......x.........
	defb 060h,003h,0c0h,003h,080h,001h,0c0h,000h,0e0h,004h,060h,003h,0e0h,007h,0e0h,09ah	; 5c4e  `.........`.....
	defb 002h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 5c5e  .```````````````
	defb 060h,050h,050h,050h,060h,060h,060h,060h,060h,060h,080h,0afh,05ch,000h,060h,000h	; 5c6e  `PPP``````..\.`.
	defb 0f0h,001h,038h,001h,098h,003h,038h,007h,0f8h,006h,0f0h,001h,0f0h,03dh,0f0h,03eh	; 5c7e  ..8...8......=.>
	defb 078h,00ch,0f8h,005h,0f8h,007h,098h,003h,078h,004h,0f8h,007h,0f8h,002h,0b8h,001h	; 5c8e  x.......x.......
	defb 0d0h,001h,060h,003h,0c0h,003h,080h,001h,0c0h,000h,0e0h,004h,060h,003h,0e0h,007h	; 5c9e  ..`.........`...
	defb 0e0h,09ah,002h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 5cae  ...`````````````
	defb 060h,060h,060h,050h,050h,050h,060h,060h,060h,060h,060h,060h,080h,001h,05dh,027h	; 5cbe  ```PPP``````..]'
	defb 0f2h,048h,089h,057h,075h,075h,0d7h,034h,096h,014h,094h,017h,0f4h,016h,0b4h,00bh	; 5cce  .H.Wuu.4........
	defb 0e8h,004h,010h,002h,020h,001h,0c0h,063h,0e0h,0e7h,0e0h,0bfh,0f0h,09ch,0f0h,019h	; 5cde  .... ..c........
	defb 070h,013h,0f0h,00bh,0f0h,00ah,0a0h,001h,050h,003h,0f0h,006h,058h,001h,080h,003h	; 5cee  p.......P...X...
	defb 0e0h,007h,0e0h,09ah,002h,020h,020h,020h,020h,020h,020h,020h,020h,030h,030h,030h	; 5cfe  .....        000
	defb 030h,050h,050h,050h,050h,050h,050h,050h,050h,070h,070h,070h,060h,060h,060h,053h	; 5d0e  0PPPPPPPPppp```S
	defb 05dh,027h,0f2h,048h,089h,057h,075h,075h,0d7h,034h,096h,014h,094h,017h,0f4h,016h	; 5d1e  ]'.H.Wuu.4......
	defb 0b4h,00bh,0e8h,004h,010h,002h,020h,001h,0c0h,001h,0e0h,003h,0e0h,007h,0f0h,01eh	; 5d2e  ...... .........
	defb 0f0h,07ch,070h,099h,0f0h,0abh,0f0h,08ah,0a0h,001h,050h,043h,0f0h,006h,058h,0a1h	; 5d3e  .|p.......PC..X.
	defb 080h,003h,0e0h,057h,0e0h,09ah,002h,020h,020h,020h,020h,020h,020h,020h,020h,030h	; 5d4e  ...W...        0
	defb 030h,030h,030h,050h,050h,050h,050h,050h,050h,050h,050h,050h,070h,070h,060h,060h	; 5d5e  000PPPPPPPPPpp``
	defb 060h,0a5h,05dh,033h,030h,017h,0a0h,00bh,040h,013h,020h,013h,020h,01fh,0e0h,00ch	; 5d6e  `.]30...@. . ...
	defb 0c0h,008h,040h,007h,080h,004h,0c0h,08fh,0f1h,05fh,0fah,0f7h,0efh,06fh,0f6h,08fh	; 5d7e  ..@......_...o..
	defb 0f1h,007h,0e0h,007h,0e0h,00bh,0d0h,01dh,0b8h,038h,01ch,030h,00ch,030h,00ch,018h	; 5d8e  .........8.0.0..
	defb 018h,018h,018h,07ch,03eh,0fah,05fh,09ah,002h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0a0h	; 5d9e  ...|>._.........
	defb 0a0h,0e0h,060h,060h,060h,060h,060h,060h,0c0h,0c0h,0c0h,060h,060h,060h,060h,060h	; 5dae  ..``````...`````
	defb 060h,060h,060h,0f7h,05dh,003h,0a0h,004h,0c2h,00ah,067h,01ah,057h,00ch,0e7h,00fh	; 5dbe  ```.].....g.W...
	defb 0e7h,015h,0b7h,015h,0a2h,00ah,0d2h,003h,0e6h,007h,0ceh,00fh,0feh,00fh,038h,00fh	; 5dce  ..............8.
	defb 0c0h,007h,0e0h,003h,0e0h,003h,0f0h,003h,0f0h,001h,0c0h,001h,080h,001h,0c0h,000h	; 5dde  ................
	defb 0e0h,000h,060h,002h,070h,007h,0f0h,00fh,0e0h,09ah,002h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5dee  ..`.p...........
	defb 0e0h,0e0h,0e0h,0e0h,080h,080h,080h,080h,080h,080h,0c0h,0c0h,0c0h,080h,080h,080h	; 5dfe  ................
	defb 080h,080h,060h,060h,060h,049h,05eh,003h,0a0h,004h,0c0h,00ah,060h,01ah,050h,00ch	; 5e0e  ..```I^.....`.P.
	defb 0e0h,00fh,0e0h,015h,0b0h,015h,0a0h,00ah,0d0h,003h,0c0h,007h,0e0h,00dh,0e0h,063h	; 5e1e  ...............c
	defb 060h,0ffh,060h,08ch,0e0h,003h,0e0h,003h,0f0h,003h,0f0h,001h,0c0h,001h,080h,001h	; 5e2e  `.`.............
	defb 0c0h,000h,0e0h,000h,060h,002h,070h,007h,0f0h,00fh,0e0h,09ah,002h,0e0h,0e0h,0e0h	; 5e3e  ....`.p.........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,080h,080h,080h,080h,080h,080h,0c0h,0c0h,0c0h,080h	; 5e4e  ................
	defb 080h,080h,080h,080h,060h,060h,060h,09bh,05eh,003h,000h,017h,080h,01fh,0c0h,00fh	; 5e5e  ....```.^.......
	defb 0c0h,011h,040h,03bh,040h,00eh,0c0h,01fh,080h,003h,000h,003h,0c0h,007h,0e0h,00dh	; 5e6e  ..@;@...........
	defb 0e0h,063h,060h,0ffh,060h,08ch,0e0h,003h,0f0h,003h,0f0h,007h,0e0h,005h,080h,005h	; 5e7e  .c`.`...........
	defb 080h,005h,0c0h,004h,0e0h,004h,060h,00ch,0e0h,03bh,0e0h,03bh,0e0h,09ah,002h,0a0h	; 5e8e  ......`..;.;....
	defb 0a0h,0a0h,0a0h,090h,090h,090h,090h,090h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,050h,050h	; 5e9e  ..............PP
	defb 050h,050h,050h,050h,050h,0e0h,0e0h,0e0h,0c0h,0edh,05eh,001h,082h,00bh,0c7h,00fh	; 5eae  PPPPP.....^.....
	defb 0eah,007h,0e2h,008h,0a2h,01dh,0a2h,007h,062h,00fh,0c4h,001h,086h,003h,0cch,007h	; 5ebe  ........b.......
	defb 03ch,00fh,0f8h,00fh,0f0h,00fh,080h,007h,0e0h,003h,0f0h,003h,0f0h,003h,0e0h,001h	; 5ece  <...............
	defb 080h,001h,080h,001h,0c0h,000h,0e0h,000h,060h,000h,0e0h,003h,0e0h,003h,0e0h,09ah	; 5ede  ........`.......
	defb 002h,0a0h,0a0h,0a0h,0a0h,090h,090h,090h,090h,090h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5eee  ................
	defb 050h,050h,050h,050h,050h,050h,050h,0e0h,0e0h,0e0h,0c0h,03bh,05fh,000h,00ch,000h	; 5efe  PPPPPPP....;_...
	defb 01eh,000h,00eh,01ch,012h,0beh,09ch,0ffh,044h,0dbh,048h,07fh,0cch,047h,08ch,03bh	; 5f0e  ........D.H..G.;
	defb 01ch,04bh,038h,03bh,0f8h,007h,0f0h,00fh,0e0h,00fh,0f8h,00fh,0f4h,00dh,0f4h,01bh	; 5f1e  .K8;............
	defb 0fch,01bh,09ch,03bh,00eh,021h,087h,011h,087h,03ah,0cbh,017h,05dh,098h,002h,060h	; 5f2e  ...;.!...:..]..`
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 5f3e  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,087h,05fh,000h,000h,000h,000h,000h,000h,01ch	; 5f4e  ```````._.......
	defb 000h,0beh,080h,0ffh,040h,0dbh,040h,07fh,0c0h,047h,080h,03bh,000h,04bh,000h,03bh	; 5f5e  ....@.@..G.;.K.;
	defb 0c0h,007h,0e0h,01fh,060h,06eh,0f8h,0e1h,0f4h,0cfh,0f4h,05bh,0fch,01bh,09ch,03bh	; 5f6e  ....`n.....[...;
	defb 00eh,021h,087h,011h,087h,03ah,0cbh,017h,05dh,098h,002h,060h,060h,060h,060h,060h	; 5f7e  .!...:..]..`````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 5f8e  ````````````````
	defb 060h,060h,060h,0d7h,05fh,007h,000h,00fh,080h,012h,040h,017h,040h,01dh,0c0h,00fh	; 5f9e  ```._.....@.@...
	defb 080h,00dh,080h,007h,000h,003h,082h,007h,0e3h,01fh,0f6h,03fh,0ffh,071h,0dch,03eh	; 5fae  ...........?.q.>
	defb 0e8h,01fh,060h,03fh,0f8h,01fh,0f0h,01fh,0f0h,03fh,0f8h,07fh,0fch,07fh,0fch,07fh	; 5fbe  ..`?.....?......
	defb 0fch,07fh,0fch,03fh,0f8h,05fh,0f6h,0dfh,0f7h,09ah,002h,060h,060h,060h,060h,060h	; 5fce  ...?._.....`````
	defb 0f0h,0f0h,0f0h,060h,060h,060h,060h,060h,060h,060h,0f0h,0e0h,0e0h,0b0h,0b0h,0a0h	; 5fde  ...```````......
	defb 0a0h,090h,090h,060h,060h,029h,060h,001h,0c0h,003h,0e0h,004h,090h,005h,0d0h,007h	; 5fee  ...``)`.........
	defb 070h,003h,0e0h,002h,020h,001h,0c0h,043h,080h,0cfh,0e0h,0dfh,0f0h,0ffh,0f8h,077h	; 5ffe  p... ..C.......w
	defb 08ch,02fh,078h,00eh,0f0h,03fh,0f8h,01fh,0f0h,01fh,0f0h,03fh,0f8h,07fh,0fch,07fh	; 600e  ./x..?.....?....
	defb 0fch,07fh,0fch,07fh,0fch,03fh,0f8h,05fh,0f6h,0dfh,0f7h,09ah,002h,060h,060h,060h	; 601e  .....?._.....```
	defb 060h,060h,0f0h,0f0h,0f0h,060h,060h,060h,060h,060h,060h,060h,0f0h,0e0h,0e0h,0b0h	; 602e  ``...```````....
	defb 0b0h,0a0h,0a0h,090h,090h,060h,060h,07bh,060h,006h,000h,009h,000h,010h,080h,090h	; 603e  .....``{`.......
	defb 040h,060h,060h,070h,0b0h,079h,01bh,03dh,0bfh,02bh,0fbh,023h,079h,020h,0f1h,021h	; 604e  @``p.y.=.+.#y .!
	defb 0dbh,010h,0bfh,011h,07eh,00ah,0fch,00dh,0fch,001h,0fch,001h,0f8h,001h,0d8h,001h	; 605e  ....~...........
	defb 068h,002h,0f8h,007h,050h,017h,08ch,02fh,07ch,02fh,0feh,017h,087h,09ah,002h,060h	; 606e  h...P../|/.....`
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 607e  ````````````````
	defb 060h,030h,030h,030h,030h,060h,060h,060h,060h,0cdh,060h,006h,000h,008h,000h,010h	; 608e  `0000````.`.....
	defb 000h,010h,000h,060h,060h,070h,0b1h,079h,019h,03dh,0b9h,02bh,0fbh,023h,079h,020h	; 609e  ...``p.y.=.+.#y 
	defb 0f1h,021h,0dbh,010h,0bfh,010h,07eh,008h,0fch,00dh,0fch,001h,0fch,001h,0f8h,001h	; 60ae  .!....~.........
	defb 0d8h,001h,068h,002h,0f8h,007h,050h,017h,08ch,02fh,07ch,02fh,0feh,017h,087h,09ah	; 60be  ..h...P../|/....
	defb 002h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 60ce  .```````````````
	defb 060h,060h,060h,030h,030h,030h,030h,060h,060h,060h,060h,00bh,061h,000h,000h,000h	; 60de  ```0000````.a...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 60ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,090h,002h,000h	; 60fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,051h	; 610e  ...............Q
	defb 061h,00ch,0cch,005h,0e8h,002h,0d0h,004h,0c8h,004h,0c8h,007h,0f8h,003h,030h,002h	; 611e  a.............0.
	defb 0d0h,001h,0e0h,003h,020h,0cfh,0f3h,0ffh,0ffh,077h,0eeh,08fh,0f1h,00fh,0f0h,007h	; 612e  .... ....w......
	defb 0e0h,007h,0e0h,00bh,0d0h,01dh,0b8h,038h,01ch,038h,01ch,01ch,038h,00ch,030h,03eh	; 613e  .......8.8..8.0>
	defb 07ch,07dh,09eh,099h,002h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0a0h,0a0h,0e0h,060h,060h	; 614e  |}............``
	defb 060h,060h,060h,060h,0c0h,0c0h,0c0h,060h,060h,060h,060h,060h,060h,060h,0dah,061h	; 615e  ````...```````.a
	defb 01fh,0ffh,0ffh,0ffh,0feh,000h,07fh,0ffh,0ffh,0ffh,0ffh,080h,0dah,0a8h,088h,088h	; 616e  ................
	defb 088h,0c0h,0dah,0aah,0bbh,0dah,0a9h,0c0h,0dah,0aah,0ach,0dah,0abh,0c0h,0cbh,06ah	; 617e  ...............j
	defb 088h,0d8h,0a8h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh,0c0h,0feh,02ah,022h,022h,03fh,0c0h	; 618e  ...........*""?.
	defb 0feh,0eah,0aah,0aeh,0bfh,0c0h,0ffh,02ah,02ah,0aah,0bfh,0c0h,0feh,022h,0e2h,0a2h	; 619e  .......**...."..
	defb 03fh,0c0h,07fh,0ffh,0ffh,0ffh,0ffh,080h,01fh,0ffh,0ffh,0ffh,0feh,000h,000h,000h	; 61ae  ?...............
	defb 00eh,000h,000h,000h,000h,000h,00eh,000h,000h,000h,000h,000h,004h,000h,000h,000h	; 61be  ................
	defb 000h,000h,004h,000h,000h,000h,000h,000h,004h,000h,000h,000h,092h,006h,0f0h,0f0h	; 61ce  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 61de  ................
	defb 05ch,062h,01fh,0ffh,0ffh,0ffh,0feh,000h,07fh,0ffh,0ffh,0ffh,0ffh,080h,0ffh,0ffh	; 61ee  \b..............
	defb 0ffh,0ffh,0ffh,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh,0c0h,0c4h,044h,051h,051h,011h,0c0h	; 61fe  ...........DQQ..
	defb 0ddh,056h,0d5h,055h,055h,0c0h,0ddh,056h,0d5h,051h,011h,0c0h,0ddh,056h,0d5h,055h	; 620e  .V.UU..V.Q...V.U
	defb 035h,0c0h,0c4h,056h,0d5h,015h,055h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh,0c0h,0ffh,0ffh	; 621e  5..V..U.........
	defb 0ffh,0ffh,0ffh,0c0h,07fh,0ffh,0ffh,0ffh,0ffh,080h,01fh,0ffh,0ffh,0ffh,0feh,000h	; 622e  ................
	defb 000h,000h,00eh,000h,000h,000h,000h,000h,00eh,000h,000h,000h,000h,000h,004h,000h	; 623e  ................
	defb 000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,004h,000h,000h,000h,092h,006h	; 624e  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 625e  ................
	defb 0f0h,0f0h,086h,062h,01fh,000h,07fh,0c0h,0ffh,0e0h,0c4h,060h,0d5h,078h,0d5h,07ch	; 626e  ...b.......`.x.|
	defb 0d4h,067h,0ffh,0e0h,07fh,0c0h,01fh,000h,08ah,002h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 627e  .g..............
	defb 0f0h,0f0h,0f0h,0f0h,0a8h,062h,01fh,000h,07fh,0c0h,0ffh,0e0h,0c5h,060h,0d4h,0f8h	; 628e  .....b.......`..
	defb 0d5h,07ch,0c5h,067h,0ffh,0e0h,07fh,0c0h,01fh,000h,08ah,002h,0f0h,0f0h,0f0h,0f0h	; 629e  .|.g............
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,062h,0fbh,06fh,0beh,0cdh,0f7h,0c0h,0dbh,06dh	; 62ae  .......b.o.....m
	defb 0b6h,0cdh,0f6h,0c0h,0c3h,06dh,0b6h,0edh,006h,0c0h,0fbh,06dh,0b6h,0fdh,076h,0c0h	; 62be  .....m.....m..v.
	defb 01bh,06fh,0b6h,0ddh,036h,0c0h,0dbh,06ch,036h,0cdh,0f6h,0c0h,0fbh,0ech,03eh,0cdh	; 62ce  .o..6..l6.....>.
	defb 0f7h,0c0h,087h,006h,020h,020h,030h,030h,0a0h,0a0h,0b0h	; 62de  ....  00...

; ----------------------------------------------------------------------
; DATOS decorados: Los decorados: cuantas piezas, y por cada una columna, fila
;   y que pieza
;   0x62e9..0x7a61  (6008 bytes)
DATA_decorados:
	defb 03fh,012h,008h,011h,013h,000h,011h,00eh,001h,000h,018h,011h,013h,000h,00bh,003h	; 62e9  ?...............
	defb 08ch,000h,015h,005h,08ch,000h,01ah,000h,08ch,000h,000h,011h,013h,000h,004h,011h	; 62f9  ................
	defb 006h,001h,000h,00bh,03fh,000h,006h,00bh,001h,000h,000h,00eh,096h,000h,013h,011h	; 6309  ....?...........
	defb 006h,001h,00dh,011h,043h,001h,00eh,00eh,02dh,000h,016h,011h,013h,000h,010h,011h	; 6319  ....C...-.......
	defb 052h,001h,014h,010h,028h,009h,000h,004h,059h,000h,015h,000h,005h,0b0h,000h,000h	; 6329  R...(...Y.......
	defb 00dh,001h,000h,007h,001h,08ch,000h,013h,011h,013h,000h,000h,010h,052h,001h,000h	; 6339  .............R..
	defb 011h,052h,001h,006h,011h,013h,000h,00eh,011h,013h,000h,002h,010h,006h,001h,003h	; 6349  .R..............
	defb 011h,006h,001h,005h,010h,011h,001h,00dh,010h,011h,001h,015h,010h,011h,001h,003h	; 6359  ................
	defb 00fh,03dh,001h,019h,003h,059h,000h,01ah,007h,03fh,000h,018h,007h,02dh,000h,018h	; 6369  .=...Y...?...-..
	defb 010h,011h,001h,018h,011h,013h,000h,014h,000h,08ch,000h,007h,00fh,040h,001h,016h	; 6379  .............@..
	defb 015h,011h,013h,000h,000h,005h,03fh,000h,000h,005h,013h,000h,000h,00fh,011h,001h	; 6389  ......?.........
	defb 008h,00fh,011h,001h,010h,00fh,011h,001h,018h,00fh,011h,001h,00dh,011h,023h,001h	; 6399  ..............#.
	defb 005h,011h,013h,000h,003h,011h,023h,001h,000h,011h,006h,001h,005h,001h,08ch,000h	; 63a9  ......#.........
	defb 003h,012h,04eh,001h,000h,009h,0efh,001h,000h,008h,03ch,009h,004h,005h,0b0h,000h	; 63b9  ..N.......<.....
	defb 002h,008h,03ch,009h,007h,00eh,03dh,001h,00bh,00eh,040h,001h,018h,011h,023h,001h	; 63c9  ..<...=...@...#.
	defb 01ch,007h,02dh,000h,017h,002h,08ch,000h,020h,000h,005h,0b0h,000h,000h,009h,032h	; 63d9  ..-..... ......2
	defb 009h,006h,011h,023h,001h,000h,00dh,096h,000h,000h,00eh,096h,000h,000h,00dh,006h	; 63e9  ...#............
	defb 001h,003h,010h,006h,001h,004h,013h,03ch,009h,003h,00dh,011h,001h,00bh,00dh,011h	; 63f9  .......<........
	defb 001h,003h,00eh,011h,001h,006h,00fh,011h,001h,00eh,00fh,011h,001h,003h,00ch,03dh	; 6409  ...............=
	defb 001h,007h,00ch,040h,001h,018h,00eh,043h,001h,015h,011h,043h,001h,00dh,011h,023h	; 6419  ...@...C...C...#
	defb 001h,01bh,00dh,096h,000h,01bh,00eh,096h,000h,01ch,00eh,096h,000h,018h,011h,052h	; 6429  ...............R
	defb 001h,012h,00dh,011h,001h,018h,00ah,02dh,000h,010h,00fh,011h,001h,00bh,000h,08ch	; 6439  .......-........
	defb 000h,013h,003h,08ch,000h,013h,012h,04eh,001h,019h,004h,059h,000h,01ah,00ah,03fh	; 6449  .......N...Y...?
	defb 000h,01ah,00dh,052h,001h,01dh,00dh,052h,001h,01ah,000h,012h,05dh,001h,008h,000h	; 6459  ...R...R....]...
	defb 0b3h,001h,010h,000h,0b3h,001h,017h,002h,0a9h,001h,018h,000h,0d5h,001h,000h,000h	; 6469  ................
	defb 0b3h,001h,000h,007h,03fh,000h,004h,007h,001h,000h,000h,00ah,052h,001h,000h,00bh	; 6479  ....?.......R...
	defb 052h,001h,002h,00ah,0efh,001h,003h,004h,001h,002h,004h,00fh,001h,002h,00bh,003h	; 6489  R...............
	defb 0a9h,001h,00bh,005h,0a9h,001h,011h,002h,0a9h,001h,011h,007h,0a9h,001h,00ah,011h	; 6499  ................
	defb 00fh,002h,01ah,00bh,03fh,000h,017h,00bh,02dh,000h,019h,00eh,07fh,001h,01ch,00eh	; 64a9  ....?...-.......
	defb 096h,000h,010h,012h,05dh,001h,011h,012h,0a1h,001h,01ch,008h,001h,002h,014h,010h	; 64b9  ....]...........
	defb 091h,001h,01ch,000h,012h,05dh,001h,010h,012h,05dh,001h,008h,000h,0b3h,001h,010h	; 64c9  .....]...]......
	defb 000h,0b3h,001h,000h,007h,03fh,000h,000h,00ah,0efh,001h,000h,000h,0d5h,001h,018h	; 64d9  .....?..........
	defb 000h,0b3h,001h,001h,011h,00fh,002h,001h,006h,00fh,002h,004h,007h,001h,000h,009h	; 64e9  ................
	defb 002h,0a9h,001h,009h,008h,0a9h,001h,00ch,003h,0a9h,001h,00dh,00ah,02dh,000h,010h	; 64f9  .............-..
	defb 00ah,001h,000h,014h,003h,0a9h,001h,014h,009h,0a9h,001h,01ah,007h,03fh,000h,018h	; 6509  .............?..
	defb 007h,02dh,000h,01ah,00ah,07fh,001h,01dh,00ah,052h,001h,01dh,00bh,052h,001h,014h	; 6519  .-.......R...R..
	defb 012h,0a1h,001h,00dh,011h,00fh,002h,019h,011h,0f5h,007h,015h,00fh,001h,002h,008h	; 6529  ................
	defb 012h,017h,002h,020h,018h,000h,0b3h,001h,000h,000h,0d5h,001h,008h,000h,0d5h,001h	; 6539  ... ............
	defb 010h,000h,0b3h,001h,010h,002h,0a9h,001h,000h,00ah,001h,000h,001h,00dh,040h,009h	; 6549  ..............@.
	defb 000h,00dh,040h,009h,000h,00fh,040h,009h,007h,002h,0a9h,001h,009h,00ch,02dh,000h	; 6559  ..@...@.......-.
	defb 017h,007h,02dh,000h,00ch,00ch,03fh,000h,010h,00ch,001h,000h,00bh,00fh,07fh,001h	; 6569  ..-...?.........
	defb 00eh,00fh,0efh,001h,00eh,010h,052h,001h,000h,012h,05dh,001h,010h,010h,032h,009h	; 6579  ......R...]...2.
	defb 010h,012h,05dh,001h,014h,012h,017h,002h,01ah,011h,00fh,002h,01ch,003h,0a9h,001h	; 6589  ..].............
	defb 01ah,007h,03fh,000h,018h,006h,0f5h,007h,006h,00fh,001h,002h,00bh,00bh,00fh,002h	; 6599  ..?.............
	defb 014h,003h,0a9h,001h,014h,006h,0a9h,001h,007h,007h,0a9h,001h,01ch,00ah,07fh,001h	; 65a9  ................
	defb 01ch,00ah,03ch,009h,019h,000h,000h,07ah,002h,008h,000h,07ah,002h,010h,000h,068h	; 65b9  ..<....z...z...h
	defb 002h,010h,002h,05dh,002h,015h,002h,05dh,002h,000h,008h,04fh,002h,000h,012h,041h	; 65c9  ...]...]...O...A
	defb 003h,008h,012h,041h,003h,010h,012h,041h,003h,018h,000h,068h,002h,006h,008h,02bh	; 65d9  ...A...A...h...+
	defb 002h,000h,00ah,07ah,002h,000h,00bh,094h,002h,00ah,00fh,0dch,002h,00dh,00fh,0d1h	; 65e9  ...z............
	defb 002h,010h,010h,0fdh,002h,01ah,00dh,04fh,002h,018h,012h,041h,003h,01bh,00fh,0dch	; 65f9  .......O...A....
	defb 002h,019h,00dh,03dh,002h,01dh,00fh,036h,003h,01bh,006h,0a5h,002h,018h,002h,0a5h	; 6609  ...=...6........
	defb 002h,01bh,001h,0b6h,002h,008h,011h,081h,004h,01fh,000h,000h,07ah,002h,008h,000h	; 6619  ............z...
	defb 07ah,002h,018h,000h,07ah,002h,010h,000h,07ah,002h,000h,003h,0d1h,002h,000h,006h	; 6629  z...z...z.......
	defb 094h,002h,003h,004h,0fdh,002h,000h,012h,041h,003h,000h,010h,068h,002h,003h,011h	; 6639  ........A...h...
	defb 068h,002h,018h,008h,03dh,002h,018h,012h,041h,003h,01bh,00bh,0a5h,002h,01bh,009h	; 6649  h...=...A.......
	defb 036h,003h,01ah,008h,04fh,002h,01dh,00ah,036h,003h,00eh,011h,013h,000h,014h,012h	; 6659  6...O...6.......
	defb 041h,003h,012h,011h,00eh,003h,015h,010h,019h,003h,00fh,007h,01fh,003h,00fh,00ah	; 6669  A...............
	defb 01fh,003h,011h,001h,05dh,002h,00fh,000h,01fh,003h,00eh,010h,03dh,001h,012h,010h	; 6679  ....].......=...
	defb 040h,001h,00ch,011h,003h,003h,004h,012h,041h,003h,004h,010h,068h,002h,008h,00ch	; 6689  @.......A...h...
	defb 0e7h,002h,00ah,00ah,0fdh,002h,01dh,000h,000h,07ah,002h,008h,000h,07ah,002h,018h	; 6699  .........z...z..
	defb 010h,068h,002h,000h,00ch,0d1h,002h,003h,00fh,0d1h,002h,000h,009h,02bh,002h,000h	; 66a9  .h...........+..
	defb 00fh,036h,003h,006h,010h,0fdh,002h,000h,012h,041h,003h,008h,012h,041h,003h,010h	; 66b9  .6.......A...A..
	defb 012h,041h,003h,018h,012h,041h,003h,01dh,002h,0dch,002h,01bh,005h,0a5h,002h,00ch	; 66c9  .A...A..........
	defb 000h,0b6h,002h,00dh,000h,0b6h,002h,011h,000h,07ah,002h,018h,000h,07ah,002h,00ch	; 66d9  .........z...z..
	defb 000h,003h,003h,00fh,000h,00eh,003h,009h,003h,0a5h,002h,00ch,004h,07ah,002h,012h	; 66e9  .............z..
	defb 003h,0d1h,002h,012h,006h,05dh,002h,013h,00dh,0e7h,002h,013h,011h,068h,002h,011h	; 66f9  .....].......h..
	defb 010h,0fdh,002h,018h,00fh,03dh,008h,00bh,011h,081h,004h,01dh,000h,000h,07ah,002h	; 6709  .....=........z.
	defb 008h,000h,07ah,002h,000h,009h,0b6h,002h,010h,000h,07ah,002h,00bh,001h,05dh,002h	; 6719  ..z.......z...].
	defb 000h,012h,041h,003h,008h,012h,041h,003h,010h,012h,041h,003h,000h,00fh,036h,003h	; 6729  ..A...A...A...6.
	defb 002h,00fh,0d1h,002h,000h,00eh,036h,003h,000h,009h,04fh,002h,000h,00bh,068h,002h	; 6739  ......6...O...h.
	defb 000h,00ch,041h,003h,000h,00dh,036h,003h,007h,009h,02bh,002h,003h,009h,04fh,002h	; 6749  ..A...6...+...O.
	defb 00fh,00eh,0e7h,002h,00dh,010h,0fdh,002h,014h,011h,081h,004h,01ch,009h,03dh,002h	; 6759  ..............=.
	defb 01dh,00dh,0dch,002h,01bh,010h,0a5h,002h,01bh,00eh,019h,003h,018h,012h,041h,003h	; 6769  ..............A.
	defb 01bh,000h,0a5h,002h,018h,000h,036h,003h,018h,002h,05dh,002h,018h,000h,068h,002h	; 6779  ......6...]...h.
	defb 01bh,018h,000h,07ah,002h,010h,000h,07ah,002h,000h,012h,041h,003h,008h,012h,041h	; 6789  ...z...z...A...A
	defb 003h,010h,012h,041h,003h,000h,000h,068h,002h,000h,002h,068h,002h,000h,004h,07ah	; 6799  ...A...h...h...z
	defb 002h,008h,000h,068h,002h,008h,002h,094h,002h,008h,005h,05dh,002h,000h,00fh,0d1h	; 67a9  ...h.......]....
	defb 002h,00dh,001h,05dh,002h,000h,005h,077h,003h,000h,006h,05dh,003h,000h,00bh,02bh	; 67b9  ...]...w...]...+
	defb 002h,01ah,009h,04fh,002h,01bh,00bh,0a5h,002h,018h,009h,03dh,002h,01ah,00dh,0dch	; 67c9  ...O.......=....
	defb 002h,01ah,010h,0a5h,002h,018h,012h,041h,003h,01dh,00dh,036h,003h,01dh,00fh,036h	; 67d9  .......A...6...6
	defb 003h,00bh,00fh,0dch,002h,00eh,00fh,0d1h,002h,018h,010h,0fdh,002h,024h,008h,012h	; 67e9  .............$..
	defb 081h,003h,010h,012h,081h,003h,005h,000h,0b6h,002h,019h,000h,0b6h,002h,008h,005h	; 67f9  ................
	defb 077h,003h,010h,005h,077h,003h,018h,005h,077h,003h,00ah,000h,07ah,002h,011h,002h	; 6809  w...w...w...z...
	defb 0dch,002h,011h,006h,05dh,002h,00dh,003h,019h,003h,014h,000h,093h,003h,00dh,000h	; 6819  ....]...........
	defb 07ah,002h,019h,001h,0aeh,003h,000h,000h,0b6h,002h,000h,001h,0aeh,003h,00ch,006h	; 6829  z...............
	defb 00fh,004h,008h,011h,081h,004h,000h,00ah,077h,003h,003h,00bh,05dh,003h,000h,012h	; 6839  ........w...]...
	defb 081h,003h,000h,005h,0b6h,002h,004h,005h,094h,002h,000h,005h,0c0h,003h,018h,00bh	; 6849  ................
	defb 03dh,002h,018h,00fh,0dch,002h,018h,012h,068h,002h,00eh,006h,05dh,003h,01bh,006h	; 6859  =.......h...]...
	defb 05dh,003h,01ah,00bh,04fh,002h,01bh,00dh,0b6h,002h,00fh,00ah,053h,003h,01dh,000h	; 6869  ]...O.......S...
	defb 036h,003h,01dh,002h,036h,003h,002h,005h,0c0h,003h,003h,007h,036h,003h,015h,000h	; 6879  6...6.......6...
	defb 000h,077h,003h,008h,000h,077h,003h,010h,000h,077h,003h,018h,000h,077h,003h,000h	; 6889  .w...w...w...w..
	defb 009h,0c8h,003h,008h,009h,0c8h,003h,010h,012h,081h,003h,002h,001h,05dh,003h,001h	; 6899  .............]..
	defb 00ch,05dh,003h,000h,012h,081h,003h,00ch,009h,0c8h,003h,00eh,001h,05dh,003h,00dh	; 68a9  .]...........]..
	defb 00ch,05dh,003h,008h,012h,081h,003h,01ah,00bh,05dh,003h,01bh,001h,05dh,003h,018h	; 68b9  .].......]...]..
	defb 008h,0c8h,003h,018h,012h,081h,003h,015h,001h,00fh,004h,008h,001h,00fh,004h,011h	; 68c9  ................
	defb 00ch,00fh,004h,016h,000h,000h,077h,003h,008h,000h,077h,003h,010h,000h,077h,003h	; 68d9  ......w...w...w.
	defb 018h,000h,077h,003h,004h,001h,05dh,003h,010h,001h,05dh,003h,01ch,001h,05dh,003h	; 68e9  ..w...]...]...].
	defb 013h,001h,00fh,004h,016h,011h,081h,004h,00bh,00ch,00fh,004h,007h,00ch,05dh,003h	; 68f9  ..............].
	defb 013h,00ch,05dh,003h,000h,009h,0c8h,003h,008h,009h,0c8h,003h,010h,009h,0c8h,003h	; 6909  ..].............
	defb 018h,009h,0c8h,003h,000h,012h,081h,003h,008h,012h,081h,003h,010h,012h,081h,003h	; 6919  ................
	defb 018h,012h,081h,003h,012h,008h,03dh,008h,01ah,00ch,00fh,004h,011h,008h,012h,081h	; 6929  ......=.........
	defb 003h,000h,000h,077h,003h,008h,000h,077h,003h,010h,000h,077h,003h,018h,000h,077h	; 6939  ...w...w...w...w
	defb 003h,003h,001h,05dh,003h,000h,009h,0c8h,003h,004h,00ch,05dh,003h,000h,012h,081h	; 6949  ...].......]....
	defb 003h,001h,00ch,00fh,004h,018h,009h,0c8h,003h,018h,012h,081h,003h,013h,009h,0c8h	; 6959  ................
	defb 003h,017h,001h,05dh,003h,015h,001h,00fh,004h,016h,00ch,05dh,003h,010h,012h,081h	; 6969  ...].......]....
	defb 003h,01ch,010h,012h,081h,003h,010h,000h,077h,003h,018h,000h,077h,003h,000h,009h	; 6979  ........w...w...
	defb 0c8h,003h,000h,012h,081h,003h,008h,009h,0c8h,003h,010h,009h,0c8h,003h,018h,009h	; 6989  ................
	defb 0c8h,003h,008h,000h,041h,003h,002h,00bh,094h,002h,006h,00ch,00fh,004h,016h,011h	; 6999  ....A...........
	defb 081h,004h,000h,000h,0b6h,002h,000h,006h,094h,002h,000h,001h,0b6h,002h,005h,000h	; 69a9  ................
	defb 036h,003h,003h,002h,094h,002h,004h,006h,0d1h,002h,001h,006h,036h,003h,007h,008h	; 69b9  6...........6...
	defb 081h,004h,010h,001h,05dh,003h,01bh,001h,05dh,003h,013h,001h,00fh,004h,00bh,00ch	; 69c9  ....]...].......
	defb 05dh,003h,018h,00ch,05dh,003h,008h,012h,081h,003h,018h,012h,081h,003h,000h,00bh	; 69d9  ]...]...........
	defb 0c0h,003h,016h,010h,012h,05dh,001h,008h,000h,0b3h,001h,000h,000h,0b3h,001h,005h	; 69e9  .....]..........
	defb 002h,0b3h,001h,00ch,004h,0a9h,001h,004h,003h,0a9h,001h,000h,00bh,03fh,000h,000h	; 69f9  .............?..
	defb 00eh,0efh,001h,000h,012h,05dh,001h,002h,011h,00fh,002h,01ah,00bh,03fh,000h,018h	; 6a09  .....].......?..
	defb 00bh,02dh,000h,01ah,00eh,07fh,001h,01dh,00eh,052h,001h,01dh,00fh,052h,001h,019h	; 6a19  .-.......R...R..
	defb 004h,059h,000h,00eh,00bh,059h,000h,013h,011h,00fh,002h,004h,00bh,001h,000h,008h	; 6a29  .Y...Y..........
	defb 012h,017h,002h,002h,00eh,03ch,009h,00dh,000h,0d5h,001h,015h,010h,012h,05dh,001h	; 6a39  .....<........].
	defb 000h,012h,05dh,001h,002h,00fh,015h,004h,011h,011h,00fh,002h,00bh,011h,03dh,008h	; 6a49  ..]...........=.
	defb 015h,001h,08ch,000h,01dh,001h,0dch,002h,01dh,004h,036h,003h,01ah,005h,0dch,002h	; 6a59  ..........6.....
	defb 017h,008h,0dch,002h,017h,00bh,0a5h,002h,01dh,007h,036h,003h,01dh,00ah,036h,003h	; 6a69  ..........6...6.
	defb 01dh,00bh,036h,003h,01ah,008h,0b6h,002h,01ah,009h,0b6h,002h,006h,00fh,001h,002h	; 6a79  ..6.............
	defb 00bh,00bh,059h,000h,014h,011h,0f5h,007h,00ch,004h,08ch,000h,003h,001h,08ch,000h	; 6a89  ..Y.............
	defb 00dh,000h,012h,05dh,001h,007h,00ch,0f2h,006h,004h,00fh,001h,002h,00ch,00fh,073h	; 6a99  ...]...........s
	defb 004h,017h,00bh,059h,000h,012h,00eh,05fh,004h,012h,011h,05fh,004h,010h,012h,05dh	; 6aa9  ...Y..._..._...]
	defb 001h,00eh,001h,08ch,000h,018h,004h,08ch,000h,002h,004h,08ch,000h,005h,005h,01dh	; 6ab9  ................
	defb 004h,011h,007h,01dh,004h,011h,000h,012h,05dh,001h,000h,002h,01dh,004h,019h,011h	; 6ac9  ........].......
	defb 00fh,002h,018h,002h,08ch,000h,008h,002h,01dh,004h,009h,009h,05fh,004h,009h,00ch	; 6ad9  ............_...
	defb 05fh,004h,009h,00fh,05fh,004h,001h,009h,05fh,004h,001h,00ch,05fh,004h,001h,00fh	; 6ae9  _..._..._..._...
	defb 05fh,004h,012h,007h,01dh,004h,014h,00eh,0f2h,006h,010h,012h,05dh,001h,00fh,00fh	; 6af9  _...........]...
	defb 073h,004h,015h,004h,023h,002h,006h,000h,08ch,000h,012h,010h,012h,05dh,001h,000h	; 6b09  s...#........]..
	defb 012h,05dh,001h,002h,00fh,001h,002h,006h,00ch,05fh,004h,006h,00fh,05fh,004h,007h	; 6b19  .]......._..._..
	defb 001h,08ch,000h,00fh,004h,08ch,000h,005h,005h,01dh,004h,00dh,00fh,073h,004h,010h	; 6b29  .............s..
	defb 00ch,091h,001h,010h,00eh,091h,001h,010h,010h,091h,001h,018h,002h,01dh,004h,016h	; 6b39  ................
	defb 001h,08ch,000h,014h,012h,017h,002h,019h,009h,05fh,004h,019h,00ch,05fh,004h,019h	; 6b49  ........._..._..
	defb 00fh,05fh,004h,00fh,004h,003h,08ch,000h,018h,00ch,01dh,004h,017h,006h,08ch,000h	; 6b59  ._..............
	defb 01ah,010h,07eh,004h,01dh,010h,07eh,004h,000h,012h,05dh,001h,00eh,006h,01dh,004h	; 6b69  ..~...~...].....
	defb 010h,00dh,0f2h,006h,00ah,011h,00fh,002h,004h,00dh,05fh,004h,004h,00fh,05fh,004h	; 6b79  .........._..._.
	defb 003h,007h,01dh,004h,010h,012h,05dh,001h,00fh,000h,08ch,000h,016h,00fh,073h,004h	; 6b89  ......].......s.
	defb 013h,000h,012h,05dh,001h,010h,012h,05dh,001h,00ch,011h,0f5h,007h,015h,001h,08ch	; 6b99  ...]...]........
	defb 000h,007h,003h,08ch,000h,014h,012h,017h,002h,019h,00ch,05fh,004h,019h,00fh,05fh	; 6ba9  ..........._..._
	defb 004h,018h,005h,01dh,004h,00eh,006h,05fh,004h,00eh,009h,05fh,004h,00eh,00ch,05fh	; 6bb9  ......._..._..._
	defb 004h,00eh,00fh,05fh,004h,014h,00fh,001h,002h,00dh,000h,01dh,004h,000h,005h,01dh	; 6bc9  ..._............
	defb 004h,001h,00ch,05fh,004h,001h,00fh,05fh,004h,007h,00fh,073h,004h,011h,000h,012h	; 6bd9  ..._..._...s....
	defb 05dh,001h,010h,012h,05dh,001h,000h,007h,03fh,000h,003h,00ah,0efh,001h,000h,00ah	; 6be9  ]...]...?.......
	defb 052h,001h,000h,00dh,052h,001h,000h,00fh,052h,001h,002h,010h,057h,004h,005h,011h	; 6bf9  R...R...R...W...
	defb 0f5h,007h,00ch,003h,08ch,000h,015h,005h,08ch,000h,00dh,012h,0a1h,001h,010h,012h	; 6c09  ................
	defb 0a1h,001h,00dh,00fh,001h,002h,016h,011h,00fh,002h,005h,007h,001h,000h,004h,00ah	; 6c19  ................
	defb 03ch,009h,00fh,010h,012h,05dh,001h,000h,012h,05dh,001h,000h,009h,03fh,000h,000h	; 6c29  <....]...]...?..
	defb 00ch,096h,000h,003h,00ch,0efh,001h,001h,00fh,052h,001h,005h,011h,00fh,002h,003h	; 6c39  .........R......
	defb 001h,08ch,000h,013h,011h,03dh,008h,005h,009h,001h,000h,004h,00ch,03ch,009h,00dh	; 6c49  .....=.......<..
	defb 00fh,001h,002h,00ch,004h,08ch,000h,017h,005h,08ch,000h,003h,00eh,032h,009h,00ch	; 6c59  .............2..
	defb 010h,012h,05dh,001h,000h,012h,05dh,001h,004h,006h,08ch,000h,00ch,001h,08ch,000h	; 6c69  ..]...].........
	defb 010h,011h,00fh,002h,001h,011h,00fh,002h,011h,005h,08ch,000h,019h,003h,08ch,000h	; 6c79  ................
	defb 00eh,011h,081h,004h,012h,011h,03dh,008h,017h,00fh,001h,002h,007h,00fh,001h,002h	; 6c89  ......=.........
	defb 011h,010h,012h,05dh,001h,000h,012h,05dh,001h,005h,006h,08ch,000h,01ah,000h,085h	; 6c99  ...]...]........
	defb 004h,017h,010h,0cfh,004h,002h,00fh,001h,002h,011h,002h,08ch,000h,014h,000h,085h	; 6ca9  ................
	defb 004h,01ch,006h,0bdh,004h,015h,006h,0bdh,004h,015h,00fh,0bdh,004h,01ch,00fh,0bdh	; 6cb9  ................
	defb 004h,01dh,007h,0abh,004h,016h,007h,0abh,004h,013h,010h,0cfh,004h,010h,010h,0c3h	; 6cc9  ................
	defb 004h,007h,011h,00fh,002h,011h,000h,001h,001h,005h,004h,005h,06bh,005h,000h,010h	; 6cd9  ............k...
	defb 09bh,005h,01ah,001h,021h,005h,00fh,002h,06bh,005h,01ah,005h,06bh,005h,00ah,010h	; 6ce9  ....!...k...k...
	defb 04fh,005h,00eh,010h,04fh,005h,00ah,00fh,061h,005h,00eh,00fh,061h,005h,00ch,00dh	; 6cf9  O...O...a...a...
	defb 04fh,005h,00ch,00ch,061h,005h,000h,012h,0e3h,004h,00eh,012h,0e3h,004h,012h,012h	; 6d09  O...a...........
	defb 0e3h,004h,000h,000h,0e7h,009h,017h,000h,0e7h,009h,01bh,000h,012h,0e3h,004h,000h	; 6d19  ................
	defb 000h,041h,005h,00ch,000h,041h,005h,00eh,012h,0e3h,004h,003h,001h,079h,005h,00fh	; 6d29  .A...A.......y..
	defb 001h,079h,005h,006h,001h,0bdh,004h,007h,002h,0abh,004h,007h,009h,0abh,004h,006h	; 6d39  .y..............
	defb 011h,0bdh,004h,000h,001h,001h,005h,00ch,004h,08dh,005h,00ch,00ah,08dh,005h,00ch	; 6d49  ................
	defb 00ch,08dh,005h,014h,000h,041h,005h,012h,012h,0e3h,004h,019h,001h,0bdh,004h,019h	; 6d59  .....A..........
	defb 011h,0bdh,004h,01ah,002h,0abh,004h,01ah,009h,0abh,004h,015h,004h,08dh,005h,015h	; 6d69  ................
	defb 00ah,08dh,005h,015h,00ch,08dh,005h,00dh,001h,079h,005h,004h,012h,073h,005h,018h	; 6d79  .........y...s..
	defb 012h,073h,005h,00eh,012h,073h,005h,01bh,000h,012h,0e3h,004h,000h,000h,041h,005h	; 6d89  .s...s........A.
	defb 00ch,000h,041h,005h,00eh,012h,0e3h,004h,010h,010h,0e3h,004h,01ah,00fh,0a5h,005h	; 6d99  ..A.............
	defb 014h,000h,041h,005h,012h,012h,0e3h,004h,012h,010h,0e3h,004h,01bh,009h,0cdh,005h	; 6da9  ..A.............
	defb 01ah,008h,0a5h,005h,008h,011h,0a5h,005h,00eh,010h,0e3h,004h,00dh,010h,0a5h,005h	; 6db9  ................
	defb 012h,00fh,0a5h,005h,016h,00fh,0a5h,005h,013h,00eh,0bdh,004h,014h,006h,0abh,004h	; 6dc9  ................
	defb 004h,012h,073h,005h,00eh,010h,073h,005h,015h,00fh,073h,005h,004h,001h,079h,005h	; 6dd9  ..s...s...s...y.
	defb 006h,001h,079h,005h,010h,001h,079h,005h,014h,002h,0abh,004h,013h,001h,0bdh,004h	; 6de9  ..y...y.........
	defb 003h,006h,06bh,005h,019h,000h,012h,0e3h,004h,000h,000h,041h,005h,00ch,000h,041h	; 6df9  ..k........A...A
	defb 005h,00eh,012h,0e3h,004h,00fh,001h,079h,005h,000h,010h,0e3h,004h,000h,00fh,0a5h	; 6e09  .......y........
	defb 005h,006h,00fh,0a5h,005h,000h,009h,0adh,005h,000h,008h,0a5h,005h,012h,012h,0e3h	; 6e19  ................
	defb 004h,012h,011h,0a5h,005h,004h,010h,0e3h,004h,00dh,010h,0a5h,005h,008h,00fh,0a5h	; 6e29  ................
	defb 005h,007h,00fh,073h,005h,00eh,010h,073h,005h,018h,012h,073h,005h,008h,001h,0bdh	; 6e39  ...s...s...s....
	defb 004h,008h,00eh,0bdh,004h,009h,002h,0abh,004h,009h,006h,0abh,004h,014h,000h,041h	; 6e49  ...............A
	defb 005h,00dh,001h,079h,005h,01ah,007h,06bh,005h,01bh,000h,012h,0e3h,004h,000h,000h	; 6e59  ...y...k........
	defb 041h,005h,00ch,000h,041h,005h,00eh,012h,0e3h,004h,010h,010h,0e3h,004h,01ah,00fh	; 6e69  A...A...........
	defb 0a5h,005h,014h,000h,041h,005h,012h,012h,0e3h,004h,012h,010h,0e3h,004h,008h,011h	; 6e79  ....A...........
	defb 0a5h,005h,00eh,010h,0e3h,004h,00dh,010h,0a5h,005h,012h,00fh,0a5h,005h,016h,00fh	; 6e89  ................
	defb 0a5h,005h,004h,012h,073h,005h,00eh,010h,073h,005h,015h,00fh,073h,005h,006h,001h	; 6e99  ....s...s...s...
	defb 079h,005h,010h,001h,079h,005h,004h,001h,079h,005h,002h,001h,0bdh,004h,002h,011h	; 6ea9  y...y...y.......
	defb 0bdh,004h,003h,002h,0abh,004h,003h,009h,0abh,004h,012h,001h,079h,005h,018h,00ch	; 6eb9  ............y...
	defb 04fh,005h,018h,00dh,04fh,005h,015h,000h,012h,0e3h,004h,000h,000h,041h,005h,00ch	; 6ec9  O...O........A..
	defb 000h,041h,005h,00eh,012h,0e3h,004h,000h,010h,0e3h,004h,00eh,010h,0e3h,004h,000h	; 6ed9  .A..............
	defb 00ch,0edh,005h,008h,00ch,0edh,005h,010h,00ch,0edh,005h,018h,00ch,0edh,005h,000h	; 6ee9  ................
	defb 00ch,047h,009h,000h,00eh,047h,009h,012h,010h,0e3h,004h,012h,012h,0e3h,004h,014h	; 6ef9  .G...G..........
	defb 000h,041h,005h,010h,001h,001h,005h,00ah,001h,021h,005h,01dh,00dh,0dch,002h,01dh	; 6f09  .A.......!......
	defb 00ch,04fh,009h,006h,002h,06bh,005h,017h,002h,06bh,005h,015h,00ch,000h,041h,005h	; 6f19  .O...k...k....A.
	defb 000h,000h,041h,005h,000h,012h,041h,003h,008h,012h,041h,003h,010h,012h,041h,003h	; 6f29  ..A...A...A...A.
	defb 018h,012h,041h,003h,000h,00dh,094h,002h,003h,00fh,0d1h,002h,000h,00ch,0f7h,005h	; 6f39  ..A.............
	defb 000h,00fh,036h,003h,000h,001h,041h,005h,006h,011h,03dh,008h,00dh,00ch,0f7h,005h	; 6f49  ..6...A...=.....
	defb 014h,000h,041h,005h,00ah,001h,021h,005h,010h,001h,001h,005h,014h,001h,041h,005h	; 6f59  ..A...!.......A.
	defb 01bh,00dh,0a5h,002h,019h,00ch,0f7h,005h,01ah,00fh,0dch,002h,01dh,00fh,036h,003h	; 6f69  ..............6.
	defb 021h,00ch,000h,041h,005h,008h,012h,04fh,005h,010h,012h,04fh,005h,018h,012h,04fh	; 6f79  !..A...O...O...O
	defb 005h,000h,00eh,0f7h,005h,000h,010h,0f7h,005h,00eh,011h,077h,003h,006h,00fh,007h	; 6f89  ...........w....
	defb 006h,00eh,00fh,007h,006h,000h,012h,04fh,005h,004h,004h,0abh,004h,003h,00bh,0bdh	; 6f99  .......O........
	defb 004h,000h,000h,041h,005h,003h,004h,0bdh,004h,006h,011h,077h,003h,014h,000h,041h	; 6fa9  ...A.......w...A
	defb 005h,000h,00ch,0f7h,005h,019h,00ch,0f7h,005h,014h,003h,041h,005h,004h,00ch,0f7h	; 6fb9  ...........A....
	defb 005h,019h,00eh,0f7h,005h,019h,010h,0f7h,005h,012h,011h,077h,003h,012h,00fh,007h	; 6fc9  ...........w....
	defb 006h,019h,004h,0bdh,004h,01ah,005h,0abh,004h,019h,00bh,0bdh,004h,015h,00ch,0f7h	; 6fd9  ................
	defb 005h,000h,003h,041h,005h,002h,003h,041h,005h,012h,003h,041h,005h,014h,00ch,0f7h	; 6fe9  ...A...A...A....
	defb 005h,005h,00ch,0f7h,005h,014h,009h,00dh,09bh,005h,00dh,00fh,09bh,005h,000h,012h	; 6ff9  ................
	defb 05dh,001h,010h,012h,05dh,001h,000h,010h,0cfh,004h,004h,00fh,0cfh,004h,009h,010h	; 7009  ]...]...........
	defb 0c3h,004h,00fh,010h,09bh,005h,007h,010h,0cfh,004h,000h,000h,085h,004h,002h,006h	; 7019  ................
	defb 0bdh,004h,003h,007h,0abh,004h,000h,00ch,0cfh,004h,000h,00eh,0cfh,004h,002h,00bh	; 7029  ................
	defb 0bdh,004h,007h,002h,08ch,000h,003h,000h,085h,004h,015h,011h,00fh,002h,011h,006h	; 7039  ................
	defb 08ch,000h,01ah,001h,08ch,000h,020h,000h,000h,077h,003h,003h,001h,05dh,003h,000h	; 7049  ...... ..w...]..
	defb 008h,04fh,002h,004h,008h,02bh,002h,000h,00ch,094h,002h,000h,00ah,036h,003h,001h	; 7059  .O...+.......6..
	defb 00ah,036h,003h,000h,00eh,036h,003h,003h,011h,003h,003h,000h,011h,036h,003h,01ah	; 7069  .6...6.......6..
	defb 000h,041h,006h,015h,006h,019h,006h,018h,006h,019h,006h,012h,006h,033h,006h,015h	; 7079  .A...........3..
	defb 002h,067h,006h,017h,000h,041h,006h,012h,009h,0a8h,006h,003h,00fh,011h,001h,00bh	; 7089  .g...A..........
	defb 00fh,011h,001h,013h,00fh,011h,001h,018h,00fh,011h,001h,014h,00bh,0a8h,006h,006h	; 7099  ................
	defb 011h,023h,001h,00eh,011h,013h,000h,018h,011h,013h,000h,014h,011h,023h,001h,016h	; 70a9  .#...........#..
	defb 009h,08bh,006h,018h,009h,041h,006h,01ah,009h,041h,006h,012h,000h,08ch,000h,00ah	; 70b9  .....A...A......
	defb 004h,08ch,000h,006h,00eh,028h,009h,020h,010h,011h,023h,001h,018h,011h,023h,001h	; 70c9  .....(. ..#...#.
	defb 010h,00fh,011h,001h,018h,00fh,011h,001h,000h,006h,019h,006h,004h,006h,0beh,006h	; 70d9  ................
	defb 000h,009h,041h,006h,008h,009h,079h,006h,006h,00dh,041h,006h,00bh,00eh,079h,006h	; 70e9  ..A...y...A...y.
	defb 000h,00fh,011h,001h,008h,00fh,011h,001h,000h,011h,023h,001h,008h,011h,023h,001h	; 70f9  ..........#...#.
	defb 002h,009h,041h,006h,001h,002h,079h,006h,001h,000h,096h,006h,000h,000h,08bh,006h	; 7109  ..A...y.........
	defb 000h,003h,08bh,006h,00eh,012h,04eh,001h,00ch,00eh,028h,009h,018h,006h,019h,006h	; 7119  ......N...(.....
	defb 015h,006h,033h,006h,018h,002h,067h,006h,01ah,000h,041h,006h,015h,009h,0a8h,006h	; 7129  ..3...g...A.....
	defb 01ah,009h,041h,006h,017h,00bh,0a8h,006h,019h,009h,08bh,006h,005h,001h,08ch,000h	; 7139  ..A.............
	defb 00dh,003h,08ch,000h,012h,000h,08ch,000h,024h,010h,011h,023h,001h,018h,011h,023h	; 7149  ........$..#...#
	defb 001h,010h,00fh,011h,001h,000h,006h,019h,006h,000h,00fh,011h,001h,000h,011h,023h	; 7159  ...............#
	defb 001h,001h,002h,079h,006h,001h,000h,096h,006h,000h,000h,08bh,006h,000h,003h,08bh	; 7169  ...y............
	defb 006h,004h,009h,096h,006h,005h,00bh,079h,006h,000h,009h,041h,006h,008h,011h,013h	; 7179  .......y...A....
	defb 000h,008h,00fh,011h,001h,018h,00fh,011h,001h,018h,006h,019h,006h,01bh,002h,067h	; 7189  ...............g
	defb 006h,01bh,000h,0a8h,006h,01dh,000h,08bh,006h,01dh,003h,08bh,006h,018h,009h,0a8h	; 7199  ................
	defb 006h,01ch,009h,08bh,006h,01ch,00ch,08bh,006h,01dh,009h,08bh,006h,01dh,00ch,08bh	; 71a9  ................
	defb 006h,014h,000h,08ch,000h,013h,006h,0cch,006h,018h,006h,033h,006h,005h,006h,0cch	; 71b9  ...........3....
	defb 006h,004h,006h,0beh,006h,00dh,007h,0eah,006h,012h,007h,0eeh,006h,009h,009h,0f2h	; 71c9  ................
	defb 006h,014h,009h,0f2h,006h,007h,001h,08ch,000h,01dh,010h,00fh,011h,001h,008h,00fh	; 71d9  ................
	defb 011h,001h,000h,011h,023h,001h,008h,011h,023h,001h,010h,011h,013h,000h,000h,006h	; 71e9  ....#...#.......
	defb 0beh,006h,000h,009h,096h,006h,000h,00ch,079h,006h,000h,00fh,011h,001h,004h,006h	; 71f9  ........y.......
	defb 0cch,006h,000h,004h,0bah,006h,008h,004h,08ch,000h,018h,00fh,011h,001h,018h,011h	; 7209  ................
	defb 023h,001h,018h,006h,019h,006h,016h,006h,033h,006h,019h,000h,067h,006h,019h,004h	; 7219  #.......3...g...
	defb 08bh,006h,01ch,004h,08bh,006h,01dh,004h,08bh,006h,01dh,000h,08bh,006h,01dh,001h	; 7229  ................
	defb 08bh,006h,016h,009h,0a8h,006h,01ah,009h,041h,006h,013h,001h,08ch,000h,009h,006h	; 7239  ........A.......
	defb 0cch,006h,011h,007h,0eah,006h,005h,009h,0f2h,006h,00ch,009h,0f2h,006h,025h,010h	; 7249  ..............%.
	defb 00fh,011h,001h,018h,00fh,011h,001h,010h,011h,013h,000h,000h,006h,019h,006h,004h	; 7259  ................
	defb 006h,0beh,006h,004h,004h,0bah,006h,000h,003h,08bh,006h,001h,004h,08bh,006h,003h	; 7269  ................
	defb 002h,0bah,006h,000h,001h,0e6h,006h,001h,001h,0bah,006h,000h,002h,08bh,006h,000h	; 7279  ................
	defb 009h,041h,006h,005h,009h,08bh,006h,005h,00ch,041h,006h,008h,011h,023h,001h,000h	; 7289  .A.......A...#..
	defb 00fh,011h,001h,008h,00fh,011h,001h,008h,008h,079h,006h,009h,00ch,08bh,006h,00ch	; 7299  .........y......
	defb 00eh,028h,009h,000h,011h,013h,000h,018h,011h,023h,001h,01ah,009h,03fh,000h,017h	; 72a9  .(.......#...?..
	defb 009h,02dh,000h,019h,00ch,07fh,001h,019h,00fh,043h,001h,017h,011h,043h,001h,01ah	; 72b9  .-.......C...C..
	defb 011h,052h,001h,01ch,00ch,052h,001h,01dh,00ch,052h,001h,01dh,00fh,052h,001h,01ch	; 72c9  .R...R...R...R..
	defb 00fh,052h,001h,01dh,011h,052h,001h,005h,001h,08ch,000h,00dh,003h,08ch,000h,017h	; 72d9  .R...R..........
	defb 005h,08ch,000h,012h,018h,011h,023h,001h,010h,011h,013h,000h,000h,011h,013h,000h	; 72e9  ......#.........
	defb 008h,011h,023h,001h,000h,009h,03fh,000h,006h,009h,001h,000h,003h,00ch,0efh,001h	; 72f9  ..#...?.........
	defb 000h,00ch,052h,001h,000h,00eh,052h,001h,003h,011h,006h,001h,000h,011h,052h,001h	; 7309  ..R...R.......R.
	defb 003h,002h,08ch,000h,005h,010h,028h,009h,01ah,009h,03fh,000h,018h,009h,02dh,000h	; 7319  ......(...?...-.
	defb 012h,004h,08ch,000h,01bh,000h,08ch,000h,009h,006h,08ch,000h,013h,000h,012h,05dh	; 7329  ...............]
	defb 001h,010h,012h,05dh,001h,008h,000h,08ch,000h,019h,011h,0f5h,007h,004h,007h,08ch	; 7339  ...]............
	defb 000h,00fh,010h,06dh,007h,005h,011h,0f5h,007h,01bh,000h,0b6h,002h,01bh,005h,0a5h	; 7349  ...m............
	defb 002h,01dh,007h,036h,003h,018h,00ah,03dh,002h,01ah,00ah,04fh,002h,01dh,00ah,036h	; 7359  ...6...=...O...6
	defb 003h,01ch,00ch,036h,003h,01bh,00eh,0a5h,002h,01bh,00fh,0dch,002h,01dh,00dh,036h	; 7369  ...6...........6
	defb 003h,01dh,00fh,036h,003h,013h,003h,08ch,000h,012h,000h,000h,0b6h,002h,005h,000h	; 7379  ...6............
	defb 0b6h,002h,000h,005h,0b6h,002h,000h,00ah,01ah,007h,000h,00fh,01ah,007h,01bh,004h	; 7389  ................
	defb 035h,007h,01bh,008h,035h,007h,01bh,00ch,035h,007h,01bh,00fh,035h,007h,00ah,000h	; 7399  5...5...5...5...
	defb 094h,002h,017h,000h,0a5h,002h,018h,001h,0a5h,002h,01bh,000h,035h,007h,003h,007h	; 73a9  ............5...
	defb 094h,002h,006h,003h,094h,002h,005h,004h,036h,003h,012h,00bh,050h,007h,005h,00eh	; 73b9  ........6...P...
	defb 08fh,007h,013h,000h,00ah,01ah,007h,000h,00fh,01ah,007h,000h,000h,01ah,007h,000h	; 73c9  ................
	defb 005h,01ah,007h,005h,008h,050h,007h,006h,007h,081h,004h,01bh,00fh,035h,007h,014h	; 73d9  .....P.......5..
	defb 00ch,050h,007h,01bh,00ch,035h,007h,005h,010h,07fh,007h,00ch,010h,07fh,007h,013h	; 73e9  .P...5..........
	defb 010h,07fh,007h,014h,010h,07fh,007h,019h,002h,035h,007h,01bh,000h,035h,007h,01bh	; 73f9  .........5...5..
	defb 002h,035h,007h,018h,000h,09dh,007h,017h,004h,050h,007h,005h,002h,08fh,007h,011h	; 7409  .5.......P......
	defb 000h,00fh,01ah,007h,000h,000h,01ah,007h,000h,005h,094h,002h,001h,007h,0d1h,002h	; 7419  ................
	defb 000h,007h,036h,003h,005h,00ah,03dh,008h,004h,00bh,050h,007h,000h,00ah,01ah,007h	; 7429  ..6...=...P.....
	defb 004h,001h,08fh,007h,01bh,000h,035h,007h,01bh,008h,035h,007h,01bh,00ch,035h,007h	; 7439  ......5...5...5.
	defb 01bh,00fh,035h,007h,018h,010h,09dh,007h,015h,006h,050h,007h,01bh,004h,035h,007h	; 7449  ..5.......P...5.
	defb 019h,003h,09dh,007h,013h,000h,00fh,01ah,007h,000h,003h,094h,002h,000h,000h,01ah	; 7459  ................
	defb 007h,003h,00ah,050h,007h,000h,00ah,01ah,007h,007h,010h,07fh,007h,00eh,010h,07fh	; 7469  ...P............
	defb 007h,015h,010h,07fh,007h,005h,010h,07fh,007h,01bh,000h,035h,007h,01bh,00fh,035h	; 7479  ...........5...5
	defb 007h,01bh,005h,0a5h,002h,01dh,008h,036h,003h,01bh,008h,0dch,002h,013h,00bh,050h	; 7489  .......6.......P
	defb 007h,01bh,00bh,035h,007h,00fh,00bh,050h,007h,00fh,008h,09dh,007h,012h,009h,08fh	; 7499  ...5...P........
	defb 007h,014h,000h,000h,01ah,007h,000h,00fh,0b6h,002h,007h,00fh,011h,001h,00fh,00fh	; 74a9  ................
	defb 011h,001h,000h,005h,094h,002h,000h,007h,036h,003h,002h,00ah,050h,007h,000h,00ah	; 74b9  ........6...P...
	defb 01ah,007h,005h,009h,081h,004h,006h,00ah,050h,007h,005h,011h,003h,003h,005h,00fh	; 74c9  ........P.......
	defb 011h,001h,01bh,000h,035h,007h,017h,00dh,050h,007h,017h,00fh,0b6h,002h,01bh,00fh	; 74d9  ....5...P.......
	defb 0b6h,002h,014h,011h,00eh,003h,00ch,011h,013h,000h,008h,011h,023h,001h,01dh,00ch	; 74e9  ............#...
	defb 03dh,008h,016h,000h,000h,0b6h,002h,000h,004h,094h,002h,005h,000h,050h,007h,002h	; 74f9  =............P..
	defb 002h,094h,002h,00eh,000h,050h,007h,017h,000h,050h,007h,000h,00fh,01ah,007h,000h	; 7509  .....P...P......
	defb 00ch,01ah,007h,005h,013h,0abh,007h,00dh,013h,0abh,007h,015h,013h,0abh,007h,01ah	; 7519  ................
	defb 002h,0a5h,002h,01dh,002h,036h,003h,01dh,005h,036h,003h,01ah,005h,0dch,002h,019h	; 7529  .....6...6......
	defb 008h,035h,007h,01bh,008h,035h,007h,01bh,00fh,035h,007h,010h,00bh,050h,007h,017h	; 7539  .5...5...5...P..
	defb 00ah,03dh,008h,019h,00dh,0a5h,002h,01bh,00ch,035h,007h,015h,000h,00fh,01ah,007h	; 7549  .=.......5......
	defb 000h,005h,01ah,007h,000h,00ah,01ah,007h,005h,013h,0abh,007h,00dh,013h,0abh,007h	; 7559  ................
	defb 015h,013h,0abh,007h,01bh,003h,0a5h,002h,005h,000h,050h,007h,003h,002h,094h,002h	; 7569  ..........P.....
	defb 000h,000h,01ah,007h,00eh,001h,0dfh,007h,00dh,000h,0abh,007h,015h,000h,050h,007h	; 7579  ..............P.
	defb 01bh,000h,035h,007h,005h,007h,050h,007h,017h,00ah,035h,007h,01bh,00ah,035h,007h	; 7589  ..5...P...5...5.
	defb 01bh,00fh,035h,007h,005h,006h,03dh,008h,004h,00dh,0abh,007h,005h,00eh,0abh,007h	; 7599  ..5...=.........
	defb 01bh,000h,00dh,050h,007h,000h,00fh,0b6h,002h,000h,000h,0b5h,007h,008h,000h,0b5h	; 75a9  ...P............
	defb 007h,010h,000h,0b5h,007h,018h,000h,0b5h,007h,00fh,00fh,0b6h,002h,014h,00fh,0b6h	; 75b9  ................
	defb 002h,000h,004h,0dfh,007h,00ah,004h,0dfh,007h,014h,004h,0dfh,007h,017h,00dh,050h	; 75c9  ...............P
	defb 007h,006h,00dh,050h,007h,005h,00fh,0b6h,002h,00ah,00fh,0b6h,002h,01bh,00fh,0b6h	; 75d9  ...P............
	defb 002h,017h,00fh,0b6h,002h,00fh,00fh,003h,003h,011h,011h,003h,003h,014h,011h,00eh	; 75e9  ................
	defb 003h,016h,00fh,00eh,003h,012h,00fh,0ebh,007h,00fh,00eh,03dh,008h,001h,00ch,0f5h	; 75f9  ...........=....
	defb 007h,006h,00ch,0f5h,007h,006h,00ch,03dh,008h,016h,004h,0dfh,007h,015h,000h,00dh	; 7609  .......=........
	defb 050h,007h,000h,00fh,0b6h,002h,000h,000h,0b5h,007h,009h,00dh,050h,007h,005h,00fh	; 7619  P...........P...
	defb 0b6h,002h,00ah,00fh,0b6h,002h,004h,00ch,03dh,008h,011h,00dh,050h,007h,017h,00dh	; 7629  ........=...P...
	defb 050h,007h,00fh,00fh,0b6h,002h,014h,00fh,0b6h,002h,019h,00fh,0b6h,002h,01bh,00fh	; 7639  P...............
	defb 0b6h,002h,002h,000h,0b5h,007h,000h,004h,0dfh,007h,00ah,000h,050h,007h,012h,000h	; 7649  ............P...
	defb 050h,007h,018h,000h,0b5h,007h,016h,000h,0b5h,007h,016h,004h,0dfh,007h,00ch,00bh	; 7659  P...............
	defb 0f2h,009h,029h,000h,000h,0b6h,002h,003h,003h,094h,002h,005h,000h,036h,003h,000h	; 7669  ..)..........6..
	defb 005h,0b6h,002h,000h,00ah,0b6h,002h,000h,00fh,0b6h,002h,005h,00eh,003h,003h,008h	; 7679  ................
	defb 011h,003h,003h,005h,011h,036h,003h,00bh,011h,023h,001h,008h,00fh,011h,001h,010h	; 7689  .....6...#......
	defb 00fh,011h,001h,00dh,00ch,011h,001h,015h,00ch,011h,001h,008h,00eh,011h,001h,010h	; 7699  ................
	defb 00eh,011h,001h,00ah,012h,04eh,001h,005h,00ch,011h,001h,007h,000h,094h,002h,013h	; 76a9  .....N..........
	defb 011h,013h,000h,019h,000h,0b6h,002h,01bh,000h,0b6h,002h,014h,00eh,011h,001h,014h	; 76b9  ................
	defb 00fh,011h,001h,017h,011h,00eh,003h,019h,00fh,00eh,003h,01ah,011h,036h,003h,01dh	; 76c9  .............6..
	defb 011h,036h,003h,01ch,00eh,036h,003h,01dh,00eh,036h,003h,01ch,00bh,036h,003h,01dh	; 76d9  .6...6...6...6..
	defb 00bh,036h,003h,019h,005h,0a5h,002h,01dh,005h,036h,003h,01ch,008h,036h,003h,01dh	; 76e9  .6.......6...6..
	defb 008h,036h,003h,014h,012h,04eh,001h,014h,000h,0a5h,002h,012h,000h,0a5h,002h,015h	; 76f9  .6...N..........
	defb 003h,05dh,002h,017h,003h,0a5h,002h,016h,000h,00fh,0b6h,002h,000h,000h,0b5h,007h	; 7709  .]..............
	defb 008h,000h,0b5h,007h,005h,00fh,0b6h,002h,00ah,00fh,0b6h,002h,010h,000h,050h,007h	; 7719  ..............P.
	defb 00fh,012h,068h,002h,017h,012h,068h,002h,018h,012h,068h,002h,00dh,010h,068h,002h	; 7729  ..h...h...h...h.
	defb 000h,004h,0dfh,007h,006h,004h,0dfh,007h,018h,012h,0abh,007h,013h,011h,0abh,007h	; 7739  ................
	defb 00eh,010h,0abh,007h,009h,00fh,0abh,007h,004h,00eh,0abh,007h,000h,00dh,0abh,007h	; 7749  ................
	defb 000h,00eh,0b6h,002h,001h,00eh,0b6h,002h,017h,000h,050h,007h,016h,010h,03dh,008h	; 7759  ..........P...=.
	defb 020h,008h,012h,068h,002h,010h,012h,068h,002h,018h,012h,068h,002h,003h,002h,07ah	; 7769   ..h...h...h...z
	defb 002h,000h,002h,036h,003h,000h,00ah,0b6h,002h,005h,00ah,0b6h,002h,000h,00fh,0b6h	; 7779  ...6............
	defb 002h,009h,00ah,0d1h,002h,007h,00dh,094h,002h,005h,00fh,094h,002h,003h,012h,068h	; 7789  ...............h
	defb 002h,000h,005h,031h,008h,005h,009h,081h,004h,008h,011h,03dh,008h,000h,000h,057h	; 7799  ...1.......=...W
	defb 009h,008h,001h,094h,002h,012h,002h,0a5h,002h,015h,003h,041h,003h,01bh,004h,0a5h	; 77a9  ...........A....
	defb 002h,00dh,000h,020h,008h,017h,001h,068h,002h,01dh,001h,036h,003h,012h,000h,057h	; 77b9  ... ...h...6...W
	defb 009h,01bh,00ah,0a5h,002h,01dh,007h,036h,003h,01bh,007h,0dch,002h,019h,00fh,0dch	; 77c9  .......6........
	defb 002h,01ch,00fh,036h,003h,01dh,00dh,036h,003h,01dh,00fh,036h,003h,01bh,00dh,0dch	; 77d9  ...6...6...6....
	defb 002h,011h,008h,012h,04fh,002h,000h,012h,068h,002h,000h,012h,0abh,007h,004h,011h	; 77e9  ....O...h.......
	defb 03dh,008h,00ch,011h,0f5h,007h,010h,011h,0f5h,007h,018h,011h,0f5h,007h,014h,011h	; 77f9  =...............
	defb 03dh,008h,000h,000h,050h,007h,005h,010h,03dh,008h,006h,011h,03dh,008h,00eh,012h	; 7809  =...P...=...=...
	defb 04fh,002h,014h,012h,04fh,002h,01ah,012h,04fh,002h,004h,004h,08ch,000h,00eh,002h	; 7819  O...O...O.......
	defb 08ch,000h,019h,005h,08ch,000h,027h,000h,007h,03fh,000h,003h,00fh,006h,001h,005h	; 7829  ......'..?......
	defb 011h,006h,001h,002h,011h,052h,001h,008h,011h,023h,001h,010h,011h,023h,001h,006h	; 7839  .....R...#...#..
	defb 00fh,011h,001h,00eh,00fh,011h,001h,012h,00fh,011h,001h,002h,001h,08ch,000h,004h	; 7849  ................
	defb 007h,001h,000h,002h,00ah,0efh,001h,000h,00ah,052h,001h,000h,00dh,052h,001h,000h	; 7859  .........R...R..
	defb 010h,052h,001h,000h,011h,052h,001h,00eh,007h,03dh,002h,012h,007h,04fh,002h,01bh	; 7869  .R...R...=...O..
	defb 003h,0a5h,002h,01ah,005h,0dch,002h,01bh,000h,036h,003h,01dh,000h,036h,003h,01dh	; 7879  .........6...6..
	defb 005h,036h,003h,016h,007h,04fh,002h,012h,009h,041h,003h,016h,011h,00eh,003h,018h	; 7889  .6...O...A......
	defb 00fh,00eh,003h,017h,00bh,0a5h,002h,018h,00ch,0a5h,002h,017h,009h,068h,002h,01ch	; 7899  .............h..
	defb 008h,036h,003h,01dh,008h,036h,003h,01bh,00bh,0b6h,002h,01bh,00fh,0b6h,002h,019h	; 78a9  .6...6..........
	defb 011h,036h,003h,016h,007h,041h,008h,013h,006h,081h,004h,00ah,005h,08ch,000h,013h	; 78b9  .6...A..........
	defb 002h,08ch,000h,01dh,000h,007h,0b6h,002h,000h,00ch,0b6h,002h,000h,00fh,0b6h,002h	; 78c9  ................
	defb 005h,007h,094h,002h,007h,00ah,0d1h,002h,00ah,00fh,0d1h,002h,005h,00dh,0b6h,002h	; 78d9  ................
	defb 005h,012h,068h,002h,004h,00ah,036h,003h,00dh,012h,068h,002h,015h,012h,068h,002h	; 78e9  ..h...6...h...h.
	defb 00dh,011h,03dh,008h,01bh,00fh,0b6h,002h,012h,000h,057h,009h,013h,002h,0a5h,002h	; 78f9  ..=.......W.....
	defb 016h,004h,07ah,002h,019h,005h,0a5h,002h,01bh,007h,0a5h,002h,018h,002h,068h,002h	; 7909  ..z...........h.
	defb 01dh,004h,036h,003h,01eh,00ah,031h,008h,019h,00fh,0dch,002h,017h,011h,081h,004h	; 7919  ..6...1.........
	defb 000h,000h,057h,009h,00eh,000h,020h,008h,009h,002h,094h,002h,003h,005h,041h,003h	; 7929  ..W... .......A.
	defb 000h,002h,0b6h,002h,005h,002h,0b6h,002h,00fh,000h,012h,04fh,002h,001h,011h,0f5h	; 7939  ...........O....
	defb 007h,00ch,011h,0f5h,007h,009h,011h,03dh,008h,006h,012h,04fh,002h,00ch,012h,04fh	; 7949  .......=...O...O
	defb 002h,012h,012h,04fh,002h,018h,012h,04fh,002h,01ah,012h,04fh,002h,01ah,000h,063h	; 7959  ...O...O...O...c
	defb 008h,01ah,010h,047h,008h,01ah,011h,047h,008h,016h,011h,047h,008h,015h,005h,08ch	; 7969  ...G...G...G....
	defb 000h,005h,002h,08ch,000h,024h,000h,013h,04fh,008h,008h,013h,04fh,008h,010h,013h	; 7979  .....$..O...O...
	defb 04fh,008h,018h,013h,04fh,008h,010h,012h,059h,008h,018h,012h,059h,008h,000h,011h	; 7989  O...O...Y...Y...
	defb 04fh,008h,000h,012h,04fh,008h,000h,000h,04fh,008h,008h,000h,04fh,008h,010h,000h	; 7999  O...O...O...O...
	defb 04fh,008h,018h,000h,04fh,008h,000h,001h,07dh,008h,003h,003h,0bdh,008h,006h,005h	; 79a9  O...O...}.......
	defb 06bh,005h,004h,011h,0cfh,008h,01ah,00dh,047h,008h,011h,010h,047h,008h,00eh,011h	; 79b9  k.......G...G...
	defb 047h,008h,008h,012h,059h,008h,014h,011h,04fh,008h,018h,011h,04fh,008h,016h,010h	; 79c9  G...Y...O...O...
	defb 04fh,008h,018h,010h,04fh,008h,018h,00fh,04fh,008h,018h,00eh,04fh,008h,017h,00eh	; 79d9  O...O...O...O...
	defb 047h,008h,014h,00fh,047h,008h,01ah,001h,09dh,008h,01bh,003h,0bdh,008h,008h,001h	; 79e9  G...G...........
	defb 0bdh,008h,016h,001h,0bdh,008h,00fh,001h,0bdh,008h,018h,005h,06bh,005h,000h,010h	; 79f9  ............k...
	defb 0cfh,008h,01bh,00bh,0c5h,008h,014h,004h,00ch,05dh,003h,002h,00ah,0d8h,008h,006h	; 7a09  .........]......
	defb 00ah,0ech,008h,004h,011h,0f5h,007h,00ch,011h,0f5h,007h,015h,011h,0f5h,007h,002h	; 7a19  ................
	defb 011h,03dh,008h,004h,005h,08ch,000h,010h,012h,05dh,001h,00eh,00ah,0e2h,008h,00ah	; 7a29  .=.......]......
	defb 008h,0e2h,008h,006h,008h,0d8h,008h,00dh,00ch,05dh,003h,011h,007h,08ch,000h,016h	; 7a39  .........]......
	defb 00bh,020h,009h,017h,00ch,0f2h,006h,014h,00fh,001h,002h,002h,000h,075h,009h,000h	; 7a49  . ...........u..
	defb 012h,05dh,001h,008h,005h,00ch,007h,000h	; 7a59  .]......

; ----------------------------------------------------------------------
; DATOS tabla_decorados: Donde empieza cada decorado, contando desde 0x62E9
;   0x7a61..0x7adf  (126 bytes)
DATA_tabla_decorados:
	defb 001h,000h,04ah,000h,09fh,000h,0f8h,000h,079h,001h,0e2h,001h,053h,002h,0d4h,002h	; 7a61  ..J.....y...S...
	defb 039h,003h,0b6h,003h,02bh,004h,0a0h,004h,00dh,005h,09eh,005h,0f3h,005h,04ch,006h	; 7a71  9...+.........L.
	defb 091h,006h,002h,007h,05bh,007h,0b0h,007h,0e5h,007h,02ah,008h,073h,008h,0b0h,008h	; 7a81  ....[.....*.s...
	defb 0fdh,008h,042h,009h,07fh,009h,0b0h,009h,0f5h,009h,03ah,00ah,0a7h,00ah,014h,00bh	; 7a91  ..B.......:.....
	defb 079h,00bh,0e6h,00bh,03bh,00ch,090h,00ch,015h,00dh,066h,00dh,0e7h,00dh,068h,00eh	; 7aa1  y...;.....f...h.
	defb 0f9h,00eh,06eh,00fh,003h,010h,04ch,010h,099h,010h,0e2h,010h,02fh,011h,074h,011h	; 7ab1  ..n...L...../.t.
	defb 0c1h,011h,012h,012h,06bh,012h,0c0h,012h,02dh,013h,082h,013h,027h,014h,080h,014h	; 7ac1  ....k...-...'...
	defb 001h,015h,046h,015h,0e3h,015h,058h,016h,095h,016h,026h,017h,077h,017h	; 7ad1  ..F...X...&.w.

; ----------------------------------------------------------------------
; DATOS losetas: El dibujo de las 256 losetas
;   0x7adf..0x82df  (2048 bytes)
DATA_losetas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,02ch,052h,080h,009h,014h,080h	; 7adf  ..........,R....
	defb 000h,003h,00dh,0f0h,0e0h,0c0h,080h,080h,000h,084h,031h,003h,003h,00fh,0c0h,000h	; 7aef  ..........1.....
	defb 000h,009h,002h,040h,020h,000h,00ch,0c0h,0c0h,080h,011h,088h,0c9h,0c3h,093h,081h	; 7aff  ...@ ...........
	defb 000h,038h,04dh,029h,084h,018h,000h,042h,000h,080h,040h,0c4h,01bh,006h,007h,003h	; 7b0f  .8M)...B..@.....
	defb 000h,0c4h,00dh,00fh,005h,003h,001h,003h,085h,0c3h,042h,083h,085h,0c3h,042h,081h	; 7b1f  ..........B...B.
	defb 000h,000h,000h,001h,003h,004h,00ah,008h,003h,0c0h,000h,0cah,020h,000h,001h,003h	; 7b2f  ............ ...
	defb 007h,00ch,012h,010h,028h,020h,000h,000h,003h,000h,000h,070h,0c0h,000h,000h,02ch	; 7b3f  ....( .....p...,
	defb 000h,000h,0c3h,000h,002h,050h,004h,038h,0f0h,000h,000h,002h,00fh,003h,000h,000h	; 7b4f  .....P.8........
	defb 00fh,0c2h,0a0h,0c0h,040h,000h,000h,000h,0f0h,000h,000h,027h,008h,000h,000h,0c0h	; 7b5f  ....@......'....
	defb 000h,000h,080h,0e0h,0f0h,030h,048h,008h,0c0h,0f0h,030h,058h,008h,014h,004h,004h	; 7b6f  .....0H...0X....
	defb 010h,089h,0c0h,090h,005h,0c0h,0c2h,0c3h,000h,000h,000h,006h,0e0h,098h,024h,020h	; 7b7f  ..............$ 
	defb 000h,000h,003h,007h,0c0h,000h,000h,000h,0e1h,000h,018h,024h,020h,040h,000h,000h	; 7b8f  ...........$ @..
	defb 000h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,000h,080h,080h,0c0h,00eh,000h,000h,000h	; 7b9f  ................
	defb 000h,008h,010h,090h,0cch,0c3h,0e0h,007h,000h,000h,000h,000h,000h,000h,00ch,0c0h	; 7baf  ................
	defb 013h,009h,009h,009h,093h,063h,007h,0e0h,020h,020h,020h,010h,010h,020h,040h,040h	; 7bbf  .....c..   .. @@
	defb 020h,020h,020h,020h,040h,040h,040h,040h,021h,010h,002h,027h,052h,020h,000h,010h	; 7bcf      @@@@!..'R ..
	defb 000h,000h,000h,0c0h,0e0h,00fh,007h,007h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bdf  ................
	defb 000h,030h,085h,021h,021h,08bh,006h,008h,0c0h,020h,020h,0a0h,0c0h,0a0h,0d0h,007h	; 7bef  .0.!!....  .....
	defb 055h,012h,0a6h,0a2h,0c4h,085h,074h,022h,0d1h,044h,098h,032h,051h,028h,0a2h,036h	; 7bff  U.....t".D.2Q(.6
	defb 020h,080h,008h,002h,020h,088h,00ch,003h,0e0h,003h,000h,000h,000h,000h,000h,000h	; 7c0f   ... ...........
	defb 008h,001h,020h,002h,0c8h,030h,022h,080h,003h,003h,001h,001h,001h,000h,000h,000h	; 7c1f  .. ..0".........
	defb 080h,040h,0d0h,06ah,049h,05ch,043h,091h,007h,008h,009h,00bh,006h,00ah,016h,0c0h	; 7c2f  .@.jI\C.........
	defb 000h,000h,080h,0c0h,0c0h,0f0h,043h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c3f  ......C.........
	defb 000h,003h,00fh,0c0h,0c0h,080h,080h,0c0h,000h,000h,0c0h,0e0h,0e0h,0d8h,013h,003h	; 7c4f  ................
	defb 021h,000h,080h,004h,020h,000h,088h,041h,003h,080h,0c0h,0e0h,0e0h,0f0h,0e0h,0c0h	; 7c5f  !... ..A........
	defb 000h,0c0h,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,003h,001h	; 7c6f  ................
	defb 008h,03ch,00fh,007h,007h,002h,003h,003h,043h,001h,008h,032h,018h,010h,040h,085h	; 7c7f  .<......C..2..@.
	defb 080h,0c0h,0f0h,087h,013h,043h,081h,008h,003h,003h,00fh,0e0h,0c0h,00ch,0c0h,000h	; 7c8f  .....C..........
	defb 0c8h,001h,023h,070h,0e0h,040h,0c0h,080h,000h,000h,000h,000h,003h,00fh,0c0h,080h	; 7c9f  ..#p.@..........
	defb 043h,081h,022h,014h,083h,0c1h,0c3h,04ah,020h,084h,0e1h,086h,092h,020h,003h,00dh	; 7caf  C."....J .... ..
	defb 0b0h,040h,0c0h,080h,008h,004h,000h,0c3h,0c8h,00dh,043h,010h,0b0h,0c8h,0a0h,000h	; 7cbf  .@........C.....
	defb 001h,003h,007h,007h,0f0h,0e0h,0c0h,000h,03ch,0c0h,020h,002h,000h,020h,000h,083h	; 7ccf  ........<. .. ..
	defb 039h,006h,002h,082h,002h,012h,00dh,033h,000h,003h,00fh,000h,000h,018h,002h,0c0h	; 7cdf  9......3........
	defb 0c1h,003h,007h,0f0h,0c0h,080h,0c0h,0e0h,002h,007h,007h,003h,089h,039h,00dh,006h	; 7cef  .............9..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0e0h,080h,041h,003h,070h,0e0h	; 7cff  .........`..A.p.
	defb 000h,000h,000h,080h,0c0h,0e0h,0f0h,003h,003h,00fh,0c4h,011h,01dh,027h,009h,000h	; 7d0f  .............'..
	defb 000h,000h,000h,001h,003h,007h,00fh,0c0h,000h,001h,003h,007h,007h,003h,001h,000h	; 7d1f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,00fh,007h,003h,003h,007h,00fh,0c0h	; 7d2f  ................
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0f0h,0e0h,0f0h,0e0h,0f0h,0e0h,0f0h	; 7d3f  ................
	defb 00fh,0e0h,031h,033h,0c1h,01dh,007h,005h,0e0h,0f0h,018h,098h,007h,070h,0c0h,040h	; 7d4f  ..13.........p.@
	defb 000h,018h,018h,081h,081h,018h,018h,000h,00eh,007h,00fh,00eh,006h,00bh,007h,00fh	; 7d5f  ................
	defb 0f0h,0f0h,060h,0d0h,0e0h,0e0h,070h,0f0h,000h,000h,030h,008h,030h,003h,000h,000h	; 7d6f  ..`...p...0.0...
	defb 009h,021h,044h,044h,042h,002h,010h,094h,001h,006h,0e0h,0c8h,092h,0a2h,024h,000h	; 7d7f  .!DDB.........$.
	defb 090h,092h,0c9h,01ah,0f0h,006h,003h,000h,009h,049h,053h,087h,00fh,0a0h,0c0h,000h	; 7d8f  .........IS.....
	defb 080h,0e0h,007h,033h,089h,041h,044h,012h,088h,040h,042h,004h,010h,092h,082h,044h	; 7d9f  ...3.AD..@B....D
	defb 091h,008h,01ch,018h,002h,030h,0a0h,081h,00fh,0e0h,031h,033h,0c1h,01dh,007h,007h	; 7daf  .....0....13....
	defb 0e0h,0f0h,018h,098h,007h,070h,0c0h,0c0h,080h,080h,040h,040h,0e0h,040h,040h,040h	; 7dbf  .....p....@@.@@@
	defb 080h,012h,040h,0b8h,08ch,043h,000h,099h,001h,01dh,046h,016h,06ch,03ah,001h,093h	; 7dcf  ..@..C....F.l:..
	defb 088h,0d0h,009h,007h,003h,002h,001h,000h,001h,013h,0d0h,0f0h,040h,080h,0c0h,000h	; 7ddf  ............@...
	defb 007h,003h,00ch,013h,001h,005h,00bh,001h,0c0h,080h,060h,090h,000h,040h,0a0h,000h	; 7def  ..........`..@..
	defb 003h,003h,003h,003h,003h,003h,003h,003h,007h,001h,0c0h,041h,041h,0c0h,001h,001h	; 7dff  ...........AA...
	defb 0c0h,000h,007h,004h,004h,007h,000h,000h,003h,00ch,0f0h,030h,00ch,0cch,00ch,003h	; 7e0f  ...........0....
	defb 007h,017h,04bh,003h,007h,0b0h,007h,064h,000h,00eh,01ch,038h,070h,0e0h,0c0h,080h	; 7e1f  ..K....d...8p...
	defb 000h,070h,038h,01ch,00eh,007h,003h,001h,0e0h,0e0h,0e0h,00fh,007h,007h,00fh,007h	; 7e2f  .p8.............
	defb 0f0h,0f0h,0f0h,0e0h,0c0h,0c0h,0e0h,0c0h,0e0h,0e4h,0e0h,001h,001h,00fh,0c0h,098h	; 7e3f  ................
	defb 0e0h,060h,0e0h,000h,000h,0e0h,090h,008h,0a1h,081h,0c1h,00fh,001h,001h,001h,001h	; 7e4f  .`..............
	defb 004h,004h,004h,070h,001h,038h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 7e5f  ...p.8..........
	defb 0ach,0b0h,0cch,001h,044h,088h,001h,024h,000h,000h,010h,00ch,043h,04dh,0c8h,021h	; 7e6f  ....D..$....CM.!
	defb 0c8h,00dh,083h,048h,000h,082h,009h,010h,000h,000h,020h,0c0h,080h,00dh,003h,020h	; 7e7f  ...H...... .... 
	defb 000h,040h,002h,010h,038h,038h,030h,018h,088h,0f0h,060h,018h,080h,0c0h,0b0h,040h	; 7e8f  .@..880...`....@
	defb 001h,005h,00eh,001h,007h,00ah,011h,002h,01ch,01ch,014h,00ch,01ch,014h,018h,01ch	; 7e9f  ................
	defb 01ch,0d1h,026h,018h,036h,0c5h,00ch,018h,000h,000h,040h,005h,018h,000h,000h,000h	; 7eaf  ..&.6.....@.....
	defb 00bh,043h,007h,0d0h,0e0h,040h,080h,000h,0e0h,0c4h,0d0h,01eh,00fh,007h,003h,000h	; 7ebf  .C...@..........
	defb 000h,001h,002h,007h,00bh,0e0h,0c2h,0d0h,000h,0c1h,078h,0f0h,050h,040h,000h,000h	; 7ecf  ..........x.P@..
	defb 000h,000h,000h,000h,010h,020h,040h,080h,000h,000h,000h,000h,008h,004h,002h,001h	; 7edf  ..... @.........
	defb 018h,024h,024h,018h,008h,00ch,018h,008h,030h,048h,030h,010h,014h,028h,008h,008h	; 7eef  .$$.....0H0..(..
	defb 080h,0e0h,0f0h,0f0h,0f0h,090h,060h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 7eff  ......`.........
	defb 030h,03ch,0c0h,030h,0c0h,0f0h,0cch,033h,0f0h,00ch,033h,00ch,00fh,033h,0cch,033h	; 7f0f  0<.0...3..3..3.3
	defb 0cch,000h,000h,000h,00ch,030h,0f0h,030h,0a2h,06ah,020h,018h,041h,08ah,041h,008h	; 7f1f  .....0.0.j .A.A.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,013h,00fh,040h,080h,080h,001h	; 7f2f  ............@...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,082h,0d4h,003h,001h,0a0h,0c0h	; 7f3f  ................
	defb 001h,007h,00dh,0e0h,0d0h,082h,0c0h,0e0h,080h,0e0h,070h,027h,003h,009h,043h,007h	; 7f4f  ..........p'..C.
	defb 007h,001h,007h,00fh,00fh,00fh,007h,001h,0e0h,080h,0e0h,0d0h,0d0h,0d0h,0e0h,080h	; 7f5f  ................
	defb 022h,01ch,02ah,01ch,008h,008h,008h,008h,008h,008h,008h,008h,02ah,0c1h,01ch,008h	; 7f6f  ".*.........*...
	defb 000h,040h,0a0h,070h,0f0h,070h,0a0h,040h,000h,002h,005h,00eh,0f0h,00eh,005h,002h	; 7f7f  .@.p.p.@........
	defb 000h,000h,007h,00eh,0c0h,00eh,007h,000h,000h,000h,0e0h,070h,003h,070h,0e0h,000h	; 7f8f  ...........p.p..
	defb 001h,001h,002h,002h,002h,004h,004h,004h,029h,029h,011h,012h,02ah,04ah,04ch,08ch	; 7f9f  ........))..*JL.
	defb 094h,064h,062h,092h,00ah,085h,08ch,00fh,001h,042h,034h,008h,0c8h,0c3h,01ch,0e0h	; 7faf  .db......B4.....
	defb 000h,000h,000h,000h,000h,000h,007h,006h,080h,080h,040h,040h,040h,020h,020h,020h	; 7fbf  ..........@@@   
	defb 094h,094h,088h,048h,054h,052h,032h,031h,029h,026h,046h,049h,050h,0a1h,031h,0f0h	; 7fcf  ...HTR21)&FIP.1.
	defb 080h,042h,02ch,010h,013h,0c3h,038h,007h,000h,000h,000h,000h,000h,000h,0e0h,060h	; 7fdf  .B,...8........`
	defb 000h,00ch,030h,001h,040h,008h,025h,000h,000h,000h,000h,000h,040h,000h,00ah,038h	; 7fef  ..0.@.%.....@..8
	defb 038h,038h,038h,038h,064h,021h,083h,038h,001h,001h,003h,003h,007h,00fh,0c0h,01ah	; 7fff  8888d!.8........
	defb 008h,043h,000h,040h,034h,000h,040h,004h,080h,080h,0c0h,0c0h,0e0h,00fh,007h,085h	; 800f  .C.@4.@.........
	defb 000h,000h,020h,0c4h,00bh,001h,0c0h,018h,004h,048h,00dh,040h,030h,002h,04ch,001h	; 801f  .. ......H.@0.L.
	defb 010h,0c4h,019h,000h,042h,025h,000h,080h,010h,020h,070h,020h,002h,007h,002h,060h	; 802f  ....B%... p ...`
	defb 000h,0a4h,0c0h,0d0h,01eh,007h,001h,000h,000h,000h,000h,002h,00fh,0c2h,090h,044h	; 803f  ...............D
	defb 000h,013h,0c1h,028h,000h,084h,011h,044h,04ch,003h,080h,0c0h,0e0h,0c0h,0b0h,043h	; 804f  ...(...DL......C
	defb 000h,000h,008h,004h,0b0h,0c0h,003h,024h,084h,0ach,0c0h,008h,030h,003h,080h,018h	; 805f  .......$....0...
	defb 0c0h,001h,003h,003h,00dh,0cah,0c0h,020h,08ah,0ach,010h,042h,09ch,004h,021h,0c8h	; 806f  ....... ...B..!.
	defb 0a2h,000h,044h,010h,081h,024h,000h,049h,000h,091h,043h,007h,060h,0c0h,000h,000h	; 807f  ..D..$.I..C.`...
	defb 010h,010h,010h,0c0h,0f0h,013h,041h,008h,040h,00fh,010h,084h,002h,010h,040h,002h	; 808f  ......A.@.....@.
	defb 010h,080h,008h,042h,000h,008h,022h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 809f  ...B..".........
	defb 000h,000h,000h,0e0h,0f0h,007h,003h,001h,000h,000h,003h,003h,003h,003h,001h,000h	; 80af  ................
	defb 000h,080h,0c0h,0c0h,0c0h,0c0h,000h,000h,080h,0c0h,080h,080h,080h,080h,080h,080h	; 80bf  ................
	defb 001h,003h,003h,003h,007h,0e0h,000h,001h,0c4h,0c2h,0c8h,0e0h,0c8h,0c1h,0c2h,0d0h	; 80cf  ................
	defb 000h,080h,040h,0a0h,0a0h,040h,080h,000h,000h,001h,002h,005h,005h,002h,001h,000h	; 80df  ..@..@..........
	defb 020h,012h,084h,002h,030h,043h,081h,081h,081h,008h,040h,001h,010h,084h,000h,021h	; 80ef   ...0C....@....!
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,003h,007h,0f0h,0c0h,000h	; 80ff  ................
	defb 087h,013h,08bh,043h,003h,013h,083h,027h,000h,090h,0c5h,063h,049h,0c1h,018h,03ch	; 810f  ...C...'...cI..<
	defb 000h,080h,080h,0c0h,0e0h,00fh,003h,000h,000h,080h,080h,0c0h,0e0h,070h,007h,023h	; 811f  .............p.#
	defb 00ch,0cch,034h,042h,000h,000h,000h,000h,03ch,042h,099h,0a5h,0a5h,099h,042h,03ch	; 812f  ..4B....<B....B<
	defb 084h,051h,000h,081h,000h,081h,011h,04ch,099h,099h,000h,000h,099h,099h,000h,000h	; 813f  .Q.....L........
	defb 004h,002h,006h,051h,006h,002h,004h,000h,040h,080h,0c0h,015h,0c0h,080h,040h,000h	; 814f  ...Q....@.....@.
	defb 081h,081h,024h,000h,066h,03ch,099h,0c3h,001h,003h,003h,003h,007h,00fh,000h,001h	; 815f  ..$.f<..........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,0aah,055h,0aah,055h,0aah,055h,0aah	; 816f  ..........U.U.U.
	defb 010h,028h,014h,014h,014h,014h,010h,000h,001h,082h,041h,041h,041h,041h,001h,000h	; 817f  .(........AAAA..
	defb 000h,000h,000h,098h,000h,088h,020h,056h,020h,0c2h,08bh,041h,083h,030h,008h,041h	; 818f  ...... V ..A.0.A
	defb 004h,013h,042h,010h,084h,0c8h,088h,000h,000h,032h,000h,044h,030h,008h,0a2h,044h	; 819f  ..B......2.D0..D
	defb 0c3h,042h,002h,002h,081h,018h,0c3h,000h,000h,01ch,01ch,000h,000h,000h,00ch,000h	; 81af  .B..............
	defb 001h,003h,006h,007h,00fh,0c4h,0c8h,000h,080h,0c0h,0c0h,0e0h,0f0h,030h,023h,000h	; 81bf  .............0#.
	defb 0c4h,092h,029h,055h,055h,069h,09ah,0c5h,001h,001h,003h,003h,006h,00fh,0c2h,014h	; 81cf  ..)UUi..........
	defb 000h,080h,0c0h,0c0h,0a0h,078h,074h,020h,080h,043h,007h,0e0h,0c0h,020h,0c0h,080h	; 81df  .....xt .C... ..
	defb 089h,0c2h,00fh,005h,003h,003h,001h,000h,080h,080h,0c0h,0e0h,0a0h,0d8h,003h,080h	; 81ef  ................
	defb 0c0h,01dh,00fh,007h,007h,00fh,0c4h,088h,000h,0aah,000h,000h,000h,000h,000h,000h	; 81ff  ................
	defb 003h,078h,0f0h,0e0h,0e0h,0f0h,003h,001h,080h,002h,028h,01ch,018h,020h,003h,040h	; 820f  .x........(.. .@
	defb 081h,002h,010h,0c0h,020h,006h,081h,0c3h,000h,000h,000h,003h,003h,0f0h,0c0h,000h	; 821f  .... ...........
	defb 007h,0e0h,023h,0b0h,0b0h,023h,018h,007h,000h,0c0h,00fh,007h,003h,003h,007h,00fh	; 822f  ..#..#..........
	defb 000h,000h,000h,007h,00fh,0e0h,0c0h,080h,000h,081h,081h,099h,099h,081h,081h,000h	; 823f  ................
	defb 000h,001h,040h,040h,030h,004h,000h,021h,080h,000h,002h,00ch,020h,021h,000h,040h	; 824f  ..@@0..!.... !.@
	defb 001h,003h,003h,007h,007h,00dh,0c8h,000h,040h,004h,018h,028h,014h,050h,082h,000h	; 825f  ........@..(.P..
	defb 000h,000h,007h,01eh,039h,0a2h,020h,040h,080h,0c0h,060h,0b0h,0b0h,0cch,009h,000h	; 826f  ....9. @..`.....
	defb 0c0h,030h,00ch,00ch,00ch,003h,003h,003h,000h,003h,00fh,0c0h,081h,003h,003h,000h	; 827f  .0..............
	defb 000h,0c0h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,003h,001h,0c0h,0c0h,000h	; 828f  ................
	defb 000h,000h,000h,00ch,0c0h,020h,001h,000h,008h,008h,014h,02eh,02eh,0c0h,01eh,0e1h	; 829f  ..... ..........
	defb 005h,03ch,03ah,03ch,03ah,083h,032h,048h,007h,003h,003h,007h,007h,003h,003h,007h	; 82af  .<:<:.2H........
	defb 001h,003h,003h,001h,001h,003h,003h,001h,0c0h,0e0h,0e0h,0c0h,0c0h,0e0h,0e0h,0c0h	; 82bf  ................
	defb 0f0h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h	; 82cf  ................

; ----------------------------------------------------------------------
; DATOS colores_losetas: El color de las losetas
;   0x82df..0x89df  (1792 bytes)
DATA_colores_losetas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00ch,0ach,0cah,0cah,01ah,01ah,01ah,01ah	; 82df  ................
	defb 00ch,01ch,00ch,0a0h,0a0h,0a0h,0a0h,0a0h,00ah,01ah,01ah,01ah,01ah,01ah,0a1h,001h	; 82ef  ................
	defb 00ah,01ah,01ah,01ah,01ah,00ah,01ah,0a1h,01ch,01ch,01ch,01ch,01ch,01ch,01ch,01ch	; 82ff  ................
	defb 00ch,0ach,0cah,0cah,01ah,01ah,00ah,01ah,00ch,01ch,01ch,01ah,0a0h,0a0h,0a0h,0a0h	; 830f  ................
	defb 00ah,01ah,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,016h,016h,061h,016h,016h,016h,061h,016h	; 831f  ..........a...a.
	defb 000h,000h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,01ch,00ch,0c0h,0c0h,000h,0c0h,0c0h	; 832f  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,000h,000h,01ch,00ch,00ch,01ch,01ch,00ch,00ch,01ch	; 833f  ................
	defb 000h,000h,0c0h,00ch,03ch,03ch,03ch,03ch,01ch,00ch,00ch,01ch,01ch,01ch,00ch,00ch	; 834f  ....<<<<........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,000h,000h,000h,0c0h,00ch,00ch,0c0h,0c0h,000h,000h,0c0h	; 835f  ................
	defb 000h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 836f  ................
	defb 01ch,01ch,01ch,01ch,01ch,01ch,0c1h,016h,000h,000h,000h,0f0h,01fh,01fh,01fh,01fh	; 837f  ................
	defb 000h,000h,0f0h,0f0h,01fh,00fh,00fh,00fh,01fh,00fh,01fh,01fh,01fh,01fh,00fh,00fh	; 838f  ................
	defb 000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,00fh,01fh,01fh,01fh,0f0h,000h,000h,000h	; 839f  ................
	defb 00fh,01fh,01fh,01fh,01fh,01fh,01fh,0f0h,00fh,00fh,00fh,00fh,00fh,00fh,01fh,0f0h	; 83af  ................
	defb 01fh,01fh,01fh,01fh,00fh,01fh,01fh,0f0h,060h,060h,060h,060h,060h,060h,060h,060h	; 83bf  ........````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,032h,032h,062h,062h,062h,062h,002h,032h	; 83cf  ````````22bbbb.2
	defb 001h,001h,001h,071h,071h,017h,017h,017h,007h,007h,007h,007h,007h,007h,007h,007h	; 83df  ...qq...........
	defb 002h,032h,023h,032h,032h,032h,032h,032h,040h,040h,040h,040h,040h,040h,040h,014h	; 83ef  .2#22222@@@@@@@.
	defb 0ach,0ach,0ach,0cah,0cah,0cah,0ach,0cah,0cah,0cah,0cah,0cah,0cah,0cah,0ach,0cah	; 83ff  ................
	defb 070h,070h,070h,070h,070h,070h,070h,070h,071h,017h,007h,007h,007h,007h,007h,007h	; 840f  ppppppppq.......
	defb 070h,070h,070h,070h,070h,070h,070h,070h,017h,017h,017h,017h,017h,007h,007h,007h	; 841f  pppppppp........
	defb 0ach,0ach,0ach,0ach,0cah,0ach,0cah,0cah,040h,040h,040h,040h,040h,040h,040h,014h	; 842f  ........@@@@@@@.
	defb 007h,007h,0a7h,0a7h,0a7h,0a7h,07ah,00ah,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 843f  ......z.........
	defb 007h,0a7h,0a7h,07ah,07ah,07ah,07ah,07ah,007h,007h,0a7h,0a7h,0a7h,0a7h,07ah,07ah	; 844f  ...zzzzz......zz
	defb 016h,006h,016h,016h,016h,006h,016h,016h,01bh,06bh,06bh,06bh,06bh,06bh,06bh,06bh	; 845f  .........kkkkkkk
	defb 000h,0b1h,01bh,00bh,00bh,00bh,00bh,00bh,000h,000h,000h,000h,0b0h,0b0h,01bh,01bh	; 846f  ................
	defb 016h,060h,060h,060h,060h,060h,060h,060h,016h,016h,016h,016h,016h,016h,016h,016h	; 847f  .```````........
	defb 060h,060h,060h,016h,016h,016h,016h,016h,060h,060h,060h,016h,016h,060h,016h,006h	; 848f  ```.....```..`..
	defb 016h,016h,016h,060h,060h,060h,060h,060h,000h,000h,000h,000h,0b0h,0b0h,01bh,01bh	; 849f  ...`````........
	defb 012h,012h,032h,032h,012h,012h,012h,021h,032h,032h,032h,023h,032h,032h,012h,012h	; 84af  ..22...!222#22..
	defb 07ah,07ah,07ah,07ah,01ah,07ah,00ah,01ah,0a0h,00ah,01ah,01ah,0a0h,0a0h,0a0h,000h	; 84bf  zzzz.z..........
	defb 07ah,07ah,07ah,07ah,0a7h,0a7h,0a7h,007h,01ah,01ah,01ah,01ah,00ah,01ah,00ah,01ah	; 84cf  zzzz............
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,000h,0b0h,0b0h,00bh,00bh,0abh,0abh,0abh	; 84df  ................
	defb 01bh,06bh,06bh,0b6h,0b6h,0b6h,0b6h,0b6h,0a6h,0a6h,0a6h,0a6h,016h,060h,060h,060h	; 84ef  .kk..........```
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0a6h,0a6h,0a6h,0a6h,016h,016h,060h,060h	; 84ff  ..............``
	defb 005h,007h,005h,01ah,01ah,01ah,01ah,0a0h,0a0h,0a0h,01ah,01ah,0a0h,0a0h,0a0h,000h	; 850f  ................
	defb 005h,007h,005h,01ah,01ah,01ah,01ah,0a0h,000h,050h,0f0h,0b0h,0b0h,0f0h,050h,000h	; 851f  .........P....P.
	defb 005h,005h,00fh,00bh,00bh,00fh,005h,005h,050h,015h,01fh,01bh,01bh,01fh,015h,050h	; 852f  ........P......P
	defb 008h,008h,008h,008h,008h,008h,008h,008h,086h,086h,086h,086h,086h,086h,086h,086h	; 853f  ................
	defb 0f0h,01fh,0f0h,0f0h,01fh,0f0h,0f0h,0e0h,0f0h,0f0h,0f0h,0f0h,00fh,0f0h,0f0h,0e0h	; 854f  ................
	defb 00fh,06fh,06fh,0f6h,0f6h,06fh,06fh,00fh,061h,061h,061h,061h,061h,061h,061h,061h	; 855f  .oo..oo.aaaaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,000h,000h,016h,016h,016h,016h,000h,000h	; 856f  aaaaaaaa........
	defb 01bh,01bh,01bh,01bh,01bh,01bh,01bh,01bh,0b1h,0b1h,01bh,01bh,01bh,01bh,01bh,00bh	; 857f  ................
	defb 01bh,01bh,01bh,0b1h,01bh,0b1h,0b1h,001h,01bh,01bh,01bh,01bh,01bh,0b1h,0b1h,001h	; 858f  ................
	defb 0b1h,0b1h,01bh,01bh,01bh,01bh,01bh,01bh,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; 859f  ................
	defb 012h,012h,012h,012h,012h,012h,012h,012h,0f7h,07fh,0f7h,0f7h,07fh,0f7h,0f7h,0e7h	; 85af  ................
	defb 0f7h,0f7h,0f7h,0f7h,07fh,0f7h,0f7h,0e7h,060h,060h,060h,030h,030h,030h,060h,060h	; 85bf  ........```000``
	defb 012h,032h,032h,032h,023h,023h,002h,012h,012h,032h,032h,032h,032h,032h,012h,012h	; 85cf  .222##...22222..
	defb 021h,021h,012h,012h,012h,012h,012h,002h,021h,021h,012h,012h,012h,012h,012h,002h	; 85df  !!......!!......
	defb 080h,081h,020h,020h,020h,020h,020h,020h,080h,080h,020h,020h,000h,020h,020h,000h	; 85ef  ..      ..  .  .
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,01eh,0e0h,0e0h,01eh,0e0h,0e0h	; 85ff  ................
	defb 0e0h,000h,01eh,0e0h,0e0h,01eh,000h,000h,00fh,00fh,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 860f  ................
	defb 068h,068h,068h,068h,068h,086h,068h,086h,000h,060h,060h,060h,060h,060h,060h,060h	; 861f  hhhhh.h..```````
	defb 000h,060h,060h,060h,060h,060h,060h,060h,017h,017h,017h,070h,070h,070h,050h,050h	; 862f  .```````...pppPP
	defb 070h,070h,070h,070h,070h,070h,050h,050h,01fh,01fh,01fh,0e0h,0e0h,060h,016h,016h	; 863f  ppppppPP.....`..
	defb 0f0h,0f0h,0f0h,000h,000h,060h,060h,060h,016h,016h,016h,060h,0e0h,0e0h,0e0h,0e0h	; 864f  .....```...`....
	defb 060h,060h,060h,005h,015h,050h,000h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 865f  ```..P..........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,000h,000h,0a0h,0a0h,0a0h,0a0h,01ah,01ah	; 866f  ................
	defb 0a1h,01ah,01ah,01ah,00ah,01ah,01ah,01ah,000h,000h,0a0h,0a0h,0a0h,01ah,01ah,01ah	; 867f  ................
	defb 008h,016h,016h,016h,061h,061h,061h,061h,060h,060h,0c0h,060h,060h,0c0h,060h,060h	; 868f  ....aaaa``.``.``
	defb 060h,0c0h,060h,060h,0c0h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 869f  `.``.```````````
	defb 061h,016h,0a6h,0a6h,0a6h,016h,061h,061h,000h,000h,016h,016h,016h,000h,000h,000h	; 86af  a.....aa........
	defb 016h,016h,016h,060h,060h,060h,060h,000h,016h,016h,016h,060h,060h,060h,060h,000h	; 86bf  ...````....````.
	defb 000h,060h,060h,060h,060h,016h,016h,016h,00ch,01ch,0c0h,0c0h,0c0h,0c0h,000h,000h	; 86cf  .````...........
	defb 000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h	; 86df  ................
	defb 060h,060h,060h,060h,020h,020h,020h,020h,0a0h,0a0h,0a0h,020h,020h,020h,020h,020h	; 86ef  ````    ...     
	defb 080h,080h,080h,060h,060h,060h,060h,060h,008h,008h,008h,008h,008h,008h,008h,008h	; 86ff  ...`````........
	defb 0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 870f  ................
	defb 0b0h,000h,000h,000h,0b0h,00bh,0b0h,00bh,0e1h,01eh,0ceh,0ceh,0ceh,0ech,03ch,03ch	; 871f  ..............<<
	defb 007h,007h,007h,007h,007h,007h,007h,007h,060h,060h,060h,060h,016h,016h,016h,0a6h	; 872f  ........````....
	defb 008h,008h,008h,000h,000h,000h,000h,000h,000h,060h,060h,060h,016h,016h,0a6h,0a6h	; 873f  .........```....
	defb 061h,061h,061h,016h,016h,016h,016h,016h,061h,061h,061h,016h,016h,016h,016h,016h	; 874f  aaa.....aaa.....
	defb 060h,030h,030h,030h,030h,030h,030h,030h,060h,030h,030h,030h,030h,030h,030h,030h	; 875f  `0000000`0000000
	defb 0a0h,0a0h,0a0h,0a0h,0f0h,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,050h,015h,050h,050h	; 876f  .....`......P.PP
	defb 000h,0a0h,0a0h,0a0h,0afh,0a0h,0a0h,0a0h,000h,0a0h,0a0h,0a0h,0fah,0a0h,0a0h,0a0h	; 877f  ................
	defb 000h,000h,050h,050h,015h,050h,050h,000h,000h,000h,050h,050h,015h,050h,050h,000h	; 878f  ..PP.PP...PP.PP.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 879f  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,00fh,0f0h,0f0h,0f0h,0f0h,0f0h,00fh,0f0h,0f0h,0f0h	; 87af  ................
	defb 000h,000h,000h,000h,000h,000h,0f0h,00fh,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 87bf  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,00fh,0f0h	; 87cf  ................
	defb 0f0h,0f0h,0f0h,0f0h,00fh,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,0f0h,00fh	; 87df  ................
	defb 00bh,0abh,0abh,0abh,0abh,01bh,01bh,001h,00ch,00ch,00ch,00ch,018h,006h,016h,06ch	; 87ef  ...............l
	defb 06ch,06ch,06ch,0bch,0b1h,01bh,01bh,0b0h,06bh,06bh,06bh,06bh,06bh,06bh,0b6h,061h	; 87ff  lll.....kkkkkk.a
	defb 0abh,0abh,00bh,0abh,0abh,00bh,0abh,0abh,06bh,06bh,06bh,06bh,06bh,0b6h,0b6h,016h	; 880f  ........kkkkk...
	defb 000h,000h,0c0h,0c0h,01ch,01ch,03ch,03ch,0c1h,0c1h,01ch,03ch,03ch,03ch,03ch,03ch	; 881f  ......<<...<<<<<
	defb 03ch,03ch,03ch,00ch,03ch,03ch,00ch,03ch,03ch,06ch,06ch,06ch,0bch,0bch,0bch,03ch	; 882f  <<<.<<.<<lll...<
	defb 00ah,01ah,01ah,01ah,0a0h,0a0h,0a0h,000h,000h,000h,000h,0a0h,0a0h,01ah,01ah,01ah	; 883f  ................
	defb 001h,0a1h,01ah,01ah,00ah,01ah,01ah,01ah,03ch,03ch,01ch,01ch,01ch,01ch,01ch,0c1h	; 884f  ........<<......
	defb 000h,000h,0c0h,0c0h,00ch,00ch,03ch,03ch,0c1h,01ch,01ch,03ch,03ch,03ch,03ch,03ch	; 885f  ......<<...<<<<<
	defb 03ch,01ch,01ch,01ch,01ch,0c0h,0c0h,0c0h,0c1h,01ch,03ch,03ch,03ch,03ch,03ch,03ch	; 886f  <.........<<<<<<
	defb 01ah,00ah,01ah,01ah,01ah,01ah,00ah,01ah,00ah,01ah,01ah,01ah,0a0h,0a0h,000h,000h	; 887f  ................
	defb 010h,010h,010h,0a1h,0a1h,01ah,01ah,01ah,0a1h,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; 888f  ................
	defb 01ah,01ah,01ah,01ah,00ah,01ah,01ah,001h,00eh,00eh,005h,002h,002h,00ah,002h,002h	; 889f  ................
	defb 00eh,00eh,005h,012h,012h,0a1h,031h,031h,00fh,00fh,0fah,0fah,0fah,0fah,0f6h,006h	; 88af  ......11........
	defb 00fh,06fh,06ah,06ah,06ah,06ah,006h,006h,013h,03eh,03eh,03eh,03eh,03eh,03eh,01ch	; 88bf  .ojjjj...>>>>>>.
	defb 013h,0ceh,0ceh,0ceh,0ceh,0ech,00ch,01ch,016h,016h,016h,016h,016h,016h,016h,016h	; 88cf  ................
	defb 00ch,0c1h,01ch,0c1h,0c1h,01ch,0c1h,00ch,00ch,0c1h,01ch,0c1h,0c1h,01ch,0c1h,00ch	; 88df  ................
	defb 01ch,01ch,01ch,0ech,01ch,0c0h,0c0h,0c0h,016h,016h,016h,016h,016h,016h,006h,016h	; 88ef  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,01eh,01eh,01eh,01eh,0e0h,0e0h,000h	; 88ff  ................
	defb 016h,016h,016h,016h,016h,016h,016h,016h,00eh,06eh,06eh,06eh,0e6h,0e6h,0a6h,0a6h	; 890f  .........nnn....
	defb 00eh,01eh,01eh,01eh,01eh,0e0h,0e0h,000h,000h,060h,060h,060h,060h,060h,016h,016h	; 891f  .........`````..
	defb 01ch,0c0h,0c0h,0c0h,000h,000h,000h,000h,060h,060h,060h,060h,060h,060h,060h,060h	; 892f  ........````````
	defb 0c0h,01ch,00ch,019h,008h,016h,0c0h,0c0h,070h,071h,007h,00fh,0f0h,0f0h,000h,000h	; 893f  ........pq......
	defb 01ch,01ch,0c1h,00ch,0c1h,01ch,01ch,000h,01ch,01ch,0c1h,01ch,0c1h,01ch,01ch,001h	; 894f  ................
	defb 080h,080h,018h,008h,085h,085h,085h,085h,01ah,06bh,06bh,06bh,06bh,06bh,006h,016h	; 895f  .........kkkkk..
	defb 01ah,0abh,0abh,0abh,0abh,0abh,0abh,016h,007h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h	; 896f  ................
	defb 016h,061h,016h,016h,016h,016h,016h,001h,016h,061h,016h,016h,016h,016h,016h,001h	; 897f  .a.......a......
	defb 009h,008h,008h,086h,006h,016h,016h,016h,0a1h,0a1h,01ah,09ah,09ah,0a9h,0f9h,0f9h	; 898f  ................
	defb 0a1h,0a1h,01ah,01ah,09ah,09ah,0f9h,009h,008h,068h,006h,086h,086h,016h,016h,016h	; 899f  .........h......
	defb 015h,051h,015h,015h,015h,051h,01eh,00eh,001h,051h,051h,00eh,00eh,001h,01eh,00eh	; 89af  .Q...Q...QQ.....
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,07ch,07ch,00ch,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,07ch,00ch	; 89bf  .....||.......|.
	defb 016h,016h,016h,016h,016h,016h,006h,016h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,01ch,01ch	; 89cf  ................

; ----------------------------------------------------------------------
; DATOS letra: La letra y los dibujos del marcador, ocho bytes cada uno
;   0x89df..0x8bd7  (504 bytes)
DATA_letra:
	defb 000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,01ch,01ch,01ch,01ch,0c0h,0c0h,0c0h,0c0h,0c0h	; 89df  ................
	defb 01ch,01ch,0c0h,0c0h,0c0h,0c0h,0c0h,000h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,01ah,01ah	; 89ef  ................
	defb 01eh,0e0h,0e0h,0e0h,0e0h,0e0h,01eh,01eh,00eh,01eh,00eh,00eh,00eh,00eh,00eh,00eh	; 89ff  ................
	defb 01eh,0e0h,0e0h,0e0h,0e0h,0e0h,01eh,01eh,01ch,0ech,01ch,01ch,01ch,01ch,0ech,0ech	; 8a0f  ................
	defb 01ch,01ch,0ech,01ch,01ch,0ech,01ch,01ch,00fh,00fh,00fh,00fh,00fh,0f0h,0f0h,000h	; 8a1f  ................
	defb 0e1h,01eh,0e1h,01eh,01eh,0e1h,0e1h,0e1h,001h,0e1h,01eh,01eh,01eh,01eh,01eh,01eh	; 8a2f  ................
	defb 00eh,00eh,005h,012h,012h,0a1h,021h,021h,005h,056h,056h,056h,056h,056h,056h,005h	; 8a3f  ......!!.VVVVVV.
	defb 00ah,01ah,01ah,01ah,01ah,01ah,00ah,01ah,01ah,00ah,01ah,01ah,01ah,01ah,00ah,01ah	; 8a4f  ................
	defb 0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,07ah,00ah,07ch,07ch,07ch,07ch,07ch,07ch,07ch,00ch	; 8a5f  ......z.|||||||.
	defb 007h,007h,0c7h,0c7h,0c7h,07ch,07ch,07ch,0c7h,0c7h,0c7h,0c7h,0c7h,0c7h,07ch,00ch	; 8a6f  .....|||......|.
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,030h,030h,013h,013h,013h,013h,003h	; 8a7f  .........00.....
	defb 000h,003h,003h,003h,000h,000h,000h,000h,000h,030h,030h,013h,013h,013h,013h,003h	; 8a8f  .........00.....
	defb 007h,007h,007h,0c7h,07ch,07ch,07ch,00ch,0a0h,0a0h,0a0h,0a0h,0a0h,01ah,0a0h,060h	; 8a9f  ....|||........`
	defb 016h,060h,060h,060h,060h,016h,060h,060h,013h,013h,013h,013h,01ah,01bh,01bh,01bh	; 8aaf  .````.``........
	defb 030h,030h,030h,030h,0a0h,0b0h,0b0h,0b0h,030h,030h,030h,030h,0a0h,0b0h,0b0h,0b0h	; 8abf  0000....0000....
	defb 013h,013h,013h,013h,01ah,01bh,01bh,01bh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 8acf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,018h,03ch,07eh,07eh,07eh,0ffh,0ffh,000h	; 8adf  .........<~~~...
	defb 000h,000h,080h,0e0h,0f0h,0f0h,0f0h,0fch,000h,000h,001h,001h,001h,001h,001h,000h	; 8aef  ................
	defb 000h,000h,0e0h,020h,0e0h,020h,0e0h,000h,000h,000h,00fh,009h,00fh,001h,00fh,000h	; 8aff  ... . ..........
	defb 000h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh,0ffh,080h,080h,083h,087h,08fh,08eh,08eh	; 8b0f  ................
	defb 0ffh,001h,0e1h,0e1h,0c1h,001h,001h,001h,08eh,08eh,08fh,087h,083h,080h,080h,0ffh	; 8b1f  ................
	defb 001h,001h,001h,0c1h,0e1h,0e1h,001h,0ffh,0ffh,080h,0b0h,0b9h,09fh,08fh,08fh,09fh	; 8b2f  ................
	defb 0ffh,001h,081h,081h,001h,001h,001h,081h,0b1h,080h,080h,080h,080h,080h,080h,0ffh	; 8b3f  ................
	defb 0c1h,0e1h,071h,039h,01dh,00dh,001h,0ffh,0ffh,080h,081h,082h,081h,083h,087h,08fh	; 8b4f  ..q9............
	defb 038h,06ch,06ch,06ch,06ch,06ch,038h,000h,018h,038h,038h,018h,018h,018h,03ch,000h	; 8b5f  8lllll8..88...<.
	defb 038h,04ch,00ch,018h,030h,064h,07ch,000h,038h,04ch,00ch,018h,00ch,04ch,038h,000h	; 8b6f  8L..0d|.8L...L8.
	defb 06ch,06ch,06ch,06ch,07eh,00ch,01eh,000h,07ch,060h,078h,01ch,00ch,04ch,038h,000h	; 8b7f  llll~...|`x..L8.
	defb 038h,064h,060h,078h,06ch,06ch,038h,000h,07ch,04ch,018h,030h,030h,030h,030h,000h	; 8b8f  8d`xll8.|L.0000.
	defb 038h,06ch,06ch,038h,06ch,06ch,038h,000h,038h,06ch,06ch,03ch,00ch,04ch,038h,000h	; 8b9f  8ll8ll8.8ll<.L8.
	defb 0ffh,001h,081h,041h,081h,0c1h,0e1h,0f1h,08fh,08fh,08fh,08fh,087h,083h,080h,0ffh	; 8baf  ...A............
	defb 0f1h,0f1h,0f1h,0f1h,0e1h,0c1h,001h,0ffh,0ffh,080h,098h,08ch,086h,083h,081h,080h	; 8bbf  ................
	defb 0ffh,001h,001h,001h,001h,001h,081h,0c1h	; 8bcf  ........

; ----------------------------------------------------------------------
; DATOS colores_letra: Y sus colores
;   0x8bd7..0x8ecf  (760 bytes)
DATA_colores_letra:
	defb 080h,080h,080h,080h,080h,080h,080h,0ffh,061h,061h,031h,031h,019h,019h,001h,0ffh	; 8bd7  ........aa11....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,01dh,011h,019h,011h,011h,000h,000h	; 8be7  ................
	defb 0c0h,0c0h,000h,0ffh,0ffh,000h,0ffh,0ffh,000h,000h,002h,006h,002h,002h,007h,000h	; 8bf7  ................
	defb 000h,000h,000h,0ffh,0ffh,000h,0ffh,0ffh,000h,05dh,051h,059h,051h,0ddh,000h,000h	; 8c07  .........]QYQ...
	defb 000h,000h,060h,090h,090h,090h,060h,000h,000h,0ddh,045h,0c9h,091h,05dh,000h,000h	; 8c17  ..`...`...E..]..
	defb 000h,0c0h,040h,0c0h,040h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c27  ..@.@@..........
	defb 000h,0aah,0aah,0aah,0aah,049h,000h,000h,000h,0bbh,0a2h,0b3h,0a3h,03ah,000h,000h	; 8c37  .....I.......:..
	defb 000h,07eh,07eh,07eh,07eh,07eh,07eh,000h,000h,0bbh,0a2h,0b1h,020h,0bbh,000h,000h	; 8c47  .~~~~~~..... ...
	defb 000h,080h,000h,000h,080h,080h,000h,000h,000h,0eeh,0a8h,0eah,0aah,0aeh,000h,000h	; 8c57  ................
	defb 000h,0aeh,0aah,0aeh,0aah,0eah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c67  ................
	defb 000h,000h,078h,008h,078h,040h,078h,000h,000h,000h,003h,000h,001h,000h,003h,000h	; 8c77  ..x.x@x.........
	defb 000h,000h,0c0h,040h,0c0h,040h,0c0h,000h,000h,000h,0f0h,080h,0f0h,010h,0f0h,000h	; 8c87  ...@.@..........
	defb 000h,000h,012h,012h,012h,01eh,002h,000h,000h,000h,007h,004h,007h,004h,007h,000h	; 8c97  ................
	defb 000h,000h,080h,000h,080h,080h,080h,000h,000h,000h,03ch,004h,008h,010h,010h,000h	; 8ca7  ..........<.....
	defb 000h,000h,018h,0e4h,02fh,018h,000h,000h,0feh,0feh,0fch,0fch,0f8h,0f0h,0c0h,000h	; 8cb7  ..../...........
	defb 000h,003h,00fh,01fh,03fh,03fh,07fh,07fh,07fh,07fh,03fh,03fh,01fh,00fh,003h,000h	; 8cc7  ....??....??....
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,050h,050h,050h,0a0h,0a0h,050h,010h,050h	; 8cd7  ........PPP..P.P
	defb 050h,050h,050h,050h,050h,0a0h,0a0h,050h,011h,0fch,01ch,01ch,01ch,01ch,01ch,0fch	; 8ce7  PPPPP..P........
	defb 0f1h,0fch,01ch,01ch,01ch,01ch,01ch,0fch,0f1h,0fch,01ch,01ch,01ch,01ch,01ch,01ch	; 8cf7  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h	; 8d07  ................
	defb 0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h	; 8d17  ................
	defb 0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h	; 8d27  ................
	defb 0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h	; 8d37  ................
	defb 0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h	; 8d47  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8d57  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8d67  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8d77  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8d87  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 8d97  ................
	defb 0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h	; 8da7  ................
	defb 0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h	; 8db7  ................
	defb 0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h	; 8dc7  ................
	defb 0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0e8h,0fch,0fch,04ch,0ach,0ach,0fch,0fch,0fch	; 8dd7  ..........L.....
	defb 0fch,06ch,06ch,06ch,06ch,06ch,0fch,060h,060h,060h,0f0h,0a0h,0a0h,0f0h,070h,070h	; 8de7  .lllll.```....pp
	defb 0f0h,0fch,00ch,00ch,00ch,00ch,00ch,0fch,060h,060h,0f0h,0a0h,0a0h,0f0h,071h,070h	; 8df7  ........``....qp
	defb 0fch,06ch,06ch,06ch,06ch,06ch,0fch,0f0h,070h,0fch,01ch,01ch,01ch,01ch,01ch,0fch	; 8e07  .lllll..p.......
	defb 0fch,06ch,06ch,06ch,06ch,06ch,0fch,0f0h,0fch,06ch,06ch,06ch,06ch,06ch,0fch,0f1h	; 8e17  .lllll...lllll..
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0f1h,0fch,0ach,0ach,0ach,0ach,0ach,0fch,0f1h	; 8e27  ................
	defb 0fch,0ach,0ach,0ach,0ach,0ach,0fch,0f1h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 8e37  ................
	defb 0fch,0ach,0ach,0ach,0ach,0ach,0fch,0f0h,0fch,0ach,0fch,0fch,0ach,0ach,0fch,0f1h	; 8e47  ................
	defb 0fch,07ch,07ch,07ch,07ch,07ch,0fch,0f1h,0fch,07ch,07ch,07ch,07ch,07ch,07ch,0f1h	; 8e57  .|||||...||||||.
	defb 0f1h,01ch,01ch,01ch,01ch,01ch,01ch,0fch,0f1h,0fch,01ch,01ch,01ch,01ch,01ch,0fch	; 8e67  ................
	defb 0f1h,0fch,01ch,01ch,01ch,01ch,01ch,0fch,0f1h,0fch,01ch,01ch,01ch,01ch,01ch,0fch	; 8e77  ................
	defb 0f1h,0fch,01ch,01ch,01ch,01ch,01ch,01ch,0f1h,0fch,01ch,01ch,01ch,01ch,01ch,0fch	; 8e87  ................
	defb 0f1h,0fch,01ch,01ch,01ch,01ch,01ch,01ch,0f1h,0fch,01ch,01ch,01ch,01ch,01ch,0fch	; 8e97  ................
	defb 0f1h,0fch,01ch,01ch,01ch,01ch,01ch,01ch,0f0h,0f0h,080h,081h,081h,080h,0f0h,0f0h	; 8ea7  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 8eb7  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 8ec7  ........

; ----------------------------------------------------------------------
; DATOS piezas: Las piezas de los decorados: ancho, alto y losetas
;   0x8ecf..0x98cf  (2560 bytes)
DATA_piezas:
	defb 091h,004h,004h,0b3h,0b3h,0a9h,0a8h,0aah,0abh,0abh,0b2h,001h,006h,002h,000h,004h	; 8ecf  ................
	defb 003h,000h,000h,008h,003h,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; 8edf  ................
	defb 08ah,08ah,08ah,08ah,08ah,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,004h,004h,0b0h	; 8eef  ................
	defb 0b1h,0b3h,0b3h,0afh,0aah,0abh,0aah,000h,007h,006h,001h,000h,000h,008h,004h,006h	; 8eff  ................
	defb 004h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0aah,0aah,0abh,0aah,0abh,0aah,001h,006h,006h	; 8f0f  ................
	defb 001h,006h,001h,004h,004h,004h,004h,004h,004h,007h,007h,00ah,00bh,00dh,00eh,00fh	; 8f1f  ................
	defb 011h,012h,000h,00ch,000h,014h,010h,013h,000h,000h,000h,000h,009h,000h,000h,000h	; 8f2f  ................
	defb 000h,000h,000h,009h,000h,000h,000h,000h,000h,000h,009h,000h,000h,000h,000h,000h	; 8f3f  ................
	defb 000h,009h,000h,000h,000h,000h,000h,000h,009h,000h,000h,000h,004h,002h,015h,016h	; 8f4f  ................
	defb 017h,018h,019h,01ah,01bh,01ch,004h,006h,0eeh,0efh,0efh,0eeh,0efh,0eeh,0eeh,0efh	; 8f5f  ................
	defb 0eeh,0efh,0efh,0eeh,0efh,0eeh,0efh,0efh,0eeh,0efh,0eeh,0efh,0efh,0eeh,0efh,0eeh	; 8f6f  ................
	defb 007h,00ch,08ah,08ah,08ah,08ah,08ah,027h,020h,02eh,02fh,08ah,02eh,02fh,021h,029h	; 8f7f  .......' ./../!)
	defb 03ch,03ch,03ch,0efh,03eh,021h,021h,03fh,040h,03fh,040h,021h,021h,021h,000h,000h	; 8f8f  <<<.>!!?@?@!!!..
	defb 000h,000h,021h,021h,021h,000h,000h,000h,000h,021h,021h,021h,000h,000h,000h,000h	; 8f9f  ..!!!....!!!....
	defb 021h,021h,021h,000h,000h,000h,000h,021h,021h,021h,000h,000h,000h,000h,021h,021h	; 8faf  !!!....!!!....!!
	defb 021h,000h,000h,000h,000h,021h,021h,021h,000h,000h,000h,000h,021h,021h,021h,000h	; 8fbf  !....!!!....!!!.
	defb 000h,000h,000h,021h,021h,021h,003h,003h,02ch,08ah,08ah,0efh,02ch,08ah,0eeh,0efh	; 8fcf  ...!!!..,...,...
	defb 02ch,008h,002h,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; 8fdf  ,...............
	defb 08ah,08ah,08ah,008h,003h,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah,08ah	; 8fef  ................
	defb 0f2h,0f3h,08ah,08ah,08ah,0f2h,0f3h,0f2h,0f1h,0f1h,0f3h,0f2h,0f3h,001h,001h,026h	; 8fff  ...............&
	defb 001h,001h,028h,003h,003h,08ah,08ah,0f0h,08ah,0f0h,0eeh,0f0h,0eeh,0efh,002h,001h	; 900f  ..(.............
	defb 05bh,05ch,003h,003h,0eeh,0efh,0efh,0efh,0eeh,0eeh,0eeh,0efh,0efh,010h,002h,0b3h	; 901f  [\..............
	defb 0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0aah	; 902f  ................
	defb 0aah,0abh,0aah,0abh,0aah,0abh,0abh,0aah,0aah,0abh,0aah,0aah,0aah,0abh,0aah,004h	; 903f  ................
	defb 004h,008h,0efh,0eeh,0efh,000h,008h,0eeh,0eeh,000h,000h,008h,0efh,000h,000h,000h	; 904f  ................
	defb 0eeh,007h,002h,00ah,00bh,00dh,00eh,00fh,011h,012h,000h,00ch,000h,005h,010h,013h	; 905f  ................
	defb 000h,006h,001h,089h,089h,089h,089h,089h,089h,001h,008h,01eh,01dh,05dh,01dh,01eh	; 906f  .............]..
	defb 01dh,05dh,01dh,008h,004h,022h,01fh,022h,01fh,022h,01fh,022h,022h,03ah,05eh,01fh	; 907f  .]..."."."."":^.
	defb 022h,01fh,022h,01fh,03bh,000h,000h,03ah,05eh,03bh,05eh,05fh,000h,000h,000h,000h	; 908f  ".".;..:^;^_....
	defb 000h,000h,03ah,000h,000h,008h,003h,022h,022h,01fh,022h,01fh,022h,01fh,03bh,03bh	; 909f  ..:...."".".".;;
	defb 01fh,05fh,05fh,03ah,05eh,05fh,03ah,000h,000h,03ah,000h,000h,03ah,000h,000h,004h	; 90af  .__:^_:..:..:...
	defb 004h,0eeh,0efh,0eeh,003h,0eeh,0efh,003h,000h,0efh,003h,000h,000h,003h,000h,000h	; 90bf  ................
	defb 000h,004h,003h,000h,061h,060h,000h,061h,022h,022h,060h,05eh,03bh,03bh,05fh,006h	; 90cf  ....a`.a""`^;;_.
	defb 001h,062h,063h,000h,000h,062h,063h,005h,002h,0cbh,0cch,0cbh,0cch,0cbh,0cah,0cah	; 90df  .bc..bc.........
	defb 0cah,0cah,0cah,002h,003h,071h,000h,065h,066h,071h,000h,004h,004h,0b4h,0b4h,0b7h	; 90ef  .....q.efq......
	defb 0b6h,0b8h,0b8h,0b8h,0b5h,0e7h,0f1h,0e1h,000h,0e8h,0e1h,000h,000h,004h,004h,0adh	; 90ff  ................
	defb 0aeh,0b4h,0b4h,0ach,0b8h,0b8h,0b8h,000h,0e2h,0e7h,0e8h,000h,000h,0e2h,0e8h,006h	; 910f  ................
	defb 002h,0b4h,0b4h,0b4h,0b4h,0b4h,0b4h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,003h,003h,0e2h	; 911f  ................
	defb 0e7h,0e1h,000h,0e8h,000h,000h,0e2h,000h,008h,002h,0f1h,0e7h,0e8h,0e7h,0e8h,0e7h	; 912f  ................
	defb 0e8h,0e8h,0e7h,0e8h,0f1h,0e8h,0f1h,0e7h,0e8h,0e7h,008h,003h,0e7h,0f1h,0e7h,0f1h	; 913f  ................
	defb 0e8h,0e7h,0f1h,0e8h,0e8h,0e1h,000h,0e2h,0e1h,000h,0e2h,0c2h,0e1h,000h,000h,000h	; 914f  ................
	defb 000h,000h,000h,000h,005h,003h,0e7h,0f1h,0e8h,0e7h,0e1h,0f1h,0e7h,0f1h,0e1h,000h	; 915f  ................
	defb 0e8h,0f1h,0e1h,000h,000h,005h,003h,0e2h,0f1h,0e8h,0e7h,0e8h,000h,0e2h,0f1h,0e8h	; 916f  ................
	defb 0e8h,000h,000h,0e2h,0e8h,0e7h,005h,005h,0e8h,0f1h,0e8h,0e7h,0e8h,0f1h,0e7h,0e8h	; 917f  ................
	defb 0e8h,0f1h,0e7h,0e8h,0e7h,0e8h,0e7h,0e8h,0e7h,0f1h,0e7h,0f1h,0e7h,0e8h,0e7h,0e7h	; 918f  ................
	defb 0e8h,003h,003h,0e0h,000h,000h,0f1h,0e0h,000h,0e7h,0e8h,0e0h,003h,003h,000h,000h	; 919f  ................
	defb 0dfh,000h,0dfh,0f1h,0dfh,0e8h,0e7h,005h,004h,000h,000h,0dfh,0e0h,000h,000h,0dfh	; 91af  ................
	defb 0e8h,0e8h,000h,000h,0e8h,0e7h,0e8h,0e0h,0dfh,0e7h,0f1h,0e8h,0e8h,002h,002h,08eh	; 91bf  ................
	defb 08fh,090h,091h,003h,003h,0ddh,08ah,08ah,0e7h,0ddh,08ah,0e8h,0f1h,0ddh,003h,003h	; 91cf  ................
	defb 08ah,08ah,0dch,08ah,0dch,0e7h,0dch,0f1h,0e8h,002h,002h,0dfh,0e0h,0e8h,0e0h,003h	; 91df  ................
	defb 007h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h	; 91ef  .!!!!!!!!!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,003h,003h,0e7h,0e8h,0f1h,0f1h,0e7h,0e8h,0e7h,0e8h	; 91ff  !!!!!!..........
	defb 0e7h,008h,002h,0f1h,0e7h,0e8h,0e7h,0e8h,0e7h,0e8h,0e8h,0e2h,0e1h,0e2h,0e1h,0e2h	; 920f  ................
	defb 0e1h,0e2h,0e1h,001h,008h,068h,068h,068h,068h,068h,068h,068h,068h,003h,008h,06ah	; 921f  .....hhhhhhhh..j
	defb 068h,069h,000h,068h,000h,000h,068h,000h,000h,068h,000h,000h,068h,000h,000h,068h	; 922f  hi.h..h..h..h..h
	defb 000h,000h,068h,000h,000h,068h,000h,008h,001h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h	; 923f  ..h..h..........
	defb 0d9h,008h,002h,0dbh,0dah,0dbh,0dah,0dbh,0dah,0dbh,0dah,0e7h,0e8h,0f1h,0e7h,0e8h	; 924f  ................
	defb 0e7h,0f1h,0e8h,005h,005h,0e8h,0e7h,0e8h,0e7h,024h,0f1h,0e7h,0e8h,025h,025h,0e7h	; 925f  .........$...%%.
	defb 0e8h,025h,025h,025h,0e8h,024h,025h,025h,025h,024h,025h,025h,025h,025h,004h,004h	; 926f  .%%%.$%%%$%%%%..
	defb 02ah,0f1h,0e8h,0e7h,025h,02ah,0e8h,0e8h,025h,025h,02ah,0e8h,025h,025h,025h,02ah	; 927f  *...%*..%%*.%%%*
	defb 002h,003h,02ah,025h,024h,02ah,024h,0e7h,008h,003h,0d8h,0d7h,0d8h,0d7h,0d8h,0d7h	; 928f  ..*%$*$.........
	defb 0d8h,0d7h,0e8h,0f1h,0e7h,0e8h,0e8h,0e7h,0e8h,0e7h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h	; 929f  ................
	defb 0d9h,0d9h,005h,005h,000h,000h,000h,000h,024h,000h,000h,000h,025h,025h,000h,000h	; 92af  ........$...%%..
	defb 025h,025h,025h,000h,024h,025h,025h,025h,024h,025h,025h,025h,025h,004h,004h,02ah	; 92bf  %%%.$%%%$%%%%..*
	defb 000h,000h,000h,025h,02ah,000h,000h,025h,025h,02ah,000h,025h,025h,025h,02ah,002h	; 92cf  ...%*..%%*.%%%*.
	defb 002h,02bh,023h,06bh,06ch,002h,003h,06dh,06eh,06fh,070h,071h,000h,008h,007h,000h	; 92df  .+#kl..mnopq....
	defb 000h,073h,072h,074h,075h,000h,000h,000h,047h,059h,059h,059h,059h,03dh,000h,000h	; 92ef  .srtu...GYYYY=..
	defb 000h,000h,054h,054h,000h,000h,000h,000h,000h,055h,054h,054h,058h,000h,000h,000h	; 92ff  ..TT.....UTTX...
	defb 000h,054h,05ah,05ah,054h,000h,000h,000h,000h,056h,05ah,05ah,057h,000h,000h,0d6h	; 930f  .TZZT....VZZW...
	defb 0d6h,0d6h,0d6h,0d6h,0d6h,0d6h,0d6h,003h,002h,0eeh,0e3h,000h,0efh,0efh,0e3h,006h	; 931f  ................
	defb 003h,051h,051h,000h,000h,052h,052h,051h,053h,053h,053h,053h,052h,051h,051h,000h	; 932f  .QQ..RRQSSSSRQQ.
	defb 000h,052h,052h,003h,003h,0e4h,0e5h,0e6h,0c4h,0c4h,0c4h,0c8h,0c7h,0c5h,001h,001h	; 933f  .RR.............
	defb 050h,002h,001h,04eh,04fh,006h,006h,0d5h,0d5h,0d5h,0d5h,0d5h,0d5h,0d4h,0d4h,0d4h	; 934f  P..NO...........
	defb 0d4h,0d4h,0d4h,0d5h,0d5h,0d5h,0d5h,0d5h,0d5h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d5h	; 935f  ................
	defb 0d5h,0d5h,0d5h,0d5h,0d5h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,002h,008h,04ch,04dh,04ch	; 936f  .............LML
	defb 04dh,04ch,04dh,04ch,04dh,04ch,04dh,04ch,04dh,04ch,04dh,04ch,04dh,004h,001h,049h	; 937f  MLMLMLMLMLMLM..I
	defb 04ah,04ah,04bh,005h,002h,000h,000h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,009h	; 938f  JJK.............
	defb 002h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h	; 939f  ................
	defb 0d3h,0d3h,0d3h,00eh,002h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,0d2h	; 93af  ................
	defb 0d1h,0d2h,0d1h,0d1h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h	; 93bf  ................
	defb 0d2h,006h,005h,0d5h,0d5h,0d5h,0d5h,0d5h,0d5h,0d4h,0d4h,0d4h,0d4h,0d4h,000h,0d5h	; 93cf  ................
	defb 0d5h,0d5h,000h,000h,000h,0d4h,0d4h,000h,000h,000h,000h,0d5h,000h,000h,000h,000h	; 93df  ................
	defb 000h,006h,005h,0d5h,0d5h,0d5h,0d5h,0d5h,0d5h,000h,0d4h,0d4h,0d4h,0d4h,0d4h,000h	; 93ef  ................
	defb 000h,000h,0d5h,0d5h,0d5h,000h,000h,000h,000h,0d4h,0d4h,000h,000h,000h,000h,000h	; 93ff  ................
	defb 0d5h,00ch,001h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,008h	; 940f  ................
	defb 002h,0cfh,0ceh,0cfh,0ceh,0cfh,0ceh,0cfh,0ceh,0ceh,0cfh,0ceh,0cfh,0ceh,0cfh,0ceh	; 941f  ................
	defb 0cfh,008h,001h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,002h,003h,08bh,08dh,043h	; 942f  ...............C
	defb 045h,046h,048h,004h,001h,0c0h,0c1h,0c0h,0c1h,009h,002h,092h,000h,000h,000h,092h	; 943f  EFH.............
	defb 000h,000h,000h,092h,093h,000h,000h,000h,093h,000h,000h,000h,093h,002h,006h,0fch	; 944f  ................
	defb 0fdh,0feh,0fbh,0fch,0fdh,0feh,0fbh,0fch,0fdh,0feh,0fbh,004h,002h,0d3h,0d3h,000h	; 945f  ................
	defb 000h,0d3h,0d3h,0d3h,0d3h,006h,001h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,005h,006h,0cfh	; 946f  ................
	defb 0ceh,094h,097h,000h,0ceh,0cfh,0ceh,094h,097h,0cfh,0ceh,094h,097h,000h,0ceh,0cfh	; 947f  ................
	defb 0ceh,094h,097h,0cfh,0ceh,094h,097h,000h,0ceh,0cfh,0ceh,094h,097h,005h,006h,000h	; 948f  ................
	defb 096h,095h,0cfh,0ceh,096h,095h,0cfh,0ceh,0cfh,000h,096h,095h,0cfh,0ceh,096h,095h	; 949f  ................
	defb 0cfh,0ceh,0cfh,000h,096h,095h,0cfh,0ceh,096h,095h,0cfh,0ceh,0cfh,008h,001h,0cdh	; 94af  ................
	defb 0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,0cdh,007h,002h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,0d2h	; 94bf  ................
	defb 0d1h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,008h,002h,08bh,08dh,08bh,08dh,08bh,08dh,08bh	; 94cf  ................
	defb 08dh,043h,045h,043h,045h,043h,045h,043h,045h,008h,003h,035h,035h,030h,035h,030h	; 94df  .CECECECE..55050
	defb 035h,030h,035h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a2h,0a2h,0a2h,0a2h,0a2h	; 94ef  505.............
	defb 0a2h,0a2h,0a2h,004h,003h,039h,041h,042h,030h,0a6h,0a6h,0a6h,0a6h,0a7h,0a2h,0a2h	; 94ff  .....9AB0.......
	defb 0a2h,006h,006h,030h,035h,030h,035h,030h,035h,030h,030h,035h,030h,035h,030h,035h	; 950f  ...0505050050505
	defb 030h,030h,035h,030h,035h,030h,035h,030h,035h,035h,030h,035h,030h,035h,030h,035h	; 951f  0050505055050505
	defb 030h,035h,035h,030h,035h,030h,035h,004h,004h,000h,000h,000h,037h,000h,000h,037h	; 952f  0550505.....7..7
	defb 030h,000h,037h,030h,035h,037h,035h,030h,035h,004h,004h,036h,000h,000h,000h,030h	; 953f  0.7057505..6...0
	defb 036h,000h,000h,035h,030h,036h,000h,030h,035h,030h,036h,003h,003h,035h,030h,035h	; 954f  6..506.0506..505
	defb 030h,035h,030h,035h,030h,030h,004h,004h,035h,030h,035h,038h,030h,035h,038h,000h	; 955f  050500..5058058.
	defb 035h,038h,000h,000h,038h,000h,000h,000h,004h,004h,034h,030h,035h,030h,000h,034h	; 956f  58..8.....4050.4
	defb 030h,035h,000h,000h,034h,030h,000h,000h,000h,034h,001h,002h,036h,030h,004h,003h	; 957f  05..40...4..60..
	defb 030h,031h,032h,033h,0a6h,0a6h,0a6h,0a6h,0a2h,0a2h,0a2h,0a5h,008h,003h,076h,076h	; 958f  0123..........vv
	defb 076h,076h,076h,076h,076h,076h,0a3h,0a3h,0a3h,0a3h,0a3h,0a3h,0a3h,0a3h,0a4h,0a4h	; 959f  vvvvvv..........
	defb 0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,001h,002h,037h,030h,001h,002h,077h,077h,001h,002h	; 95af  ........70..ww..
	defb 078h,078h,004h,006h,079h,079h,079h,079h,07ah,07bh,07bh,07ah,079h,079h,079h,079h	; 95bf  xx..yyyyz{{zyyyy
	defb 07ah,07bh,07bh,07ah,079h,079h,079h,079h,07ah,07bh,07bh,07ah,006h,002h,085h,085h	; 95cf  z{{zyyyyz{{z....
	defb 085h,085h,085h,085h,08ch,08ch,08ch,08ch,08ch,08ch,005h,005h,0f1h,0bdh,0beh,0bdh	; 95df  ................
	defb 0beh,0e8h,0beh,0bdh,0beh,0bdh,0e7h,0bdh,0beh,0bdh,0beh,0e8h,0beh,0bdh,0beh,0bdh	; 95ef  ................
	defb 0f1h,0bdh,0beh,0bdh,0beh,005h,005h,0bdh,0beh,0bdh,0beh,0e8h,0beh,0bdh,0beh,0bdh	; 95ff  ................
	defb 0e7h,0bdh,0beh,0bdh,0beh,0e8h,0beh,0bdh,0beh,0bdh,0e7h,0bdh,0beh,0bdh,0beh,0e7h	; 960f  ................
	defb 009h,003h,0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0beh	; 961f  ................
	defb 0bdh,0beh,0bdh,0beh,07fh,0e2h,07fh,0e2h,07fh,07fh,0e2h,07fh,07fh,008h,002h,0f5h	; 962f  ................
	defb 0f6h,0f6h,0f6h,0f6h,0f6h,0f6h,0f7h,0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0beh,007h	; 963f  ................
	defb 002h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0fah,0fah,0fah,0fah,0fah,0fah,0fah,003h	; 964f  ................
	defb 004h,09dh,000h,000h,09eh,080h,000h,09fh,0a0h,0a1h,0beh,0bdh,0beh,003h,004h,000h	; 965f  ................
	defb 000h,098h,000h,081h,099h,09ch,09bh,09ah,0bdh,0beh,0bdh,008h,001h,0bdh,0beh,0bdh	; 966f  ................
	defb 0beh,0bdh,0beh,0bdh,0beh,008h,005h,0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0beh,0beh	; 967f  ................
	defb 0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0beh,0beh	; 968f  ................
	defb 0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0bdh,0beh,0bdh,0beh,0bdh,0beh,0bdh,0beh,00ah	; 969f  ................
	defb 001h,07fh,0e2h,07fh,07fh,07fh,07fh,0e2h,07fh,0e2h,07fh,004h,002h,08ah,08ah,08ah	; 96af  ................
	defb 08ah,08ah,08ah,08ah,08ah,007h,001h,082h,000h,000h,083h,000h,000h,082h,010h,002h	; 96bf  ................
	defb 0aah,0aah,0abh,0aah,0abh,0abh,0abh,0abh,0aah,0aah,0abh,0aah,0aah,0aah,0abh,0aah	; 96cf  ................
	defb 0e7h,0f1h,0f1h,0e8h,0e7h,0f1h,0e8h,0e8h,0e7h,0f1h,0f1h,0e7h,0e8h,0e7h,0e8h,0f1h	; 96df  ................
	defb 005h,003h,0cbh,000h,000h,000h,0cbh,0cah,0cbh,000h,000h,0cbh,000h,000h,000h,000h	; 96ef  ................
	defb 0cah,002h,005h,0f9h,0f9h,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,002h,001h,0eah	; 96ff  ................
	defb 0ebh,004h,001h,086h,088h,088h,087h,006h,001h,0bah,0b9h,0b9h,0b9h,0b9h,0b9h,008h	; 970f  ................
	defb 001h,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,008h,001h,0b9h,0b9h,0b9h,0b9h,0b9h	; 971f  ................
	defb 0b9h,0b9h,0b9h,006h,004h,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch	; 972f  ................
	defb 0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,006h,005h,0bch	; 973f  ................
	defb 0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch,0bbh,0bch,000h,0bch,0bbh,0bch,000h,000h	; 974f  ................
	defb 000h,0bch,0bbh,000h,000h,000h,000h,0bch,000h,000h,000h,000h,000h,006h,005h,0bch	; 975f  ................
	defb 0bbh,0bch,0bbh,0bch,0bbh,000h,0bbh,0bch,0bbh,0bch,0bbh,000h,000h,000h,0bbh,0bch	; 976f  ................
	defb 0bbh,000h,000h,000h,000h,0bch,0bbh,000h,000h,000h,000h,000h,0bbh,002h,003h,0feh	; 977f  ................
	defb 0fbh,0fch,0fdh,0fch,0fdh,004h,002h,0edh,0edh,0edh,0edh,0edh,0edh,0edh,0edh,007h	; 978f  ................
	defb 001h,0b9h,0b9h,0b9h,0b9h,0b9h,0b9h,0ech,004h,002h,000h,000h,073h,072h,073h,072h	; 979f  ............srsr
	defb 059h,059h,004h,002h,074h,075h,000h,000h,059h,059h,074h,075h,008h,002h,074h,059h	; 97af  YY..tu..YYtu..tY
	defb 074h,059h,074h,059h,059h,059h,074h,059h,059h,074h,059h,074h,059h,074h,00ch,001h	; 97bf  tYtYYYtYYtYtYt..
	defb 0feh,0fbh,0fch,0fdh,0feh,0fbh,0fch,0fdh,0feh,0fbh,0fch,0fdh,002h,009h,0fch,0fdh	; 97cf  ................
	defb 0fch,0fdh,0fch,0fdh,0fch,0fdh,000h,000h,0fch,0fdh,0fch,0fdh,0fch,0fdh,0fch,0fdh	; 97df  ................
	defb 006h,001h,0d6h,0d6h,0d6h,0d6h,0d6h,0d6h,008h,001h,0deh,0d9h,0d9h,0d9h,0d9h,0d9h	; 97ef  ................
	defb 0d9h,084h,002h,004h,0eeh,0e3h,0eeh,0efh,0efh,003h,003h,000h,002h,001h,0eeh,0efh	; 97ff  ................
	defb 001h,005h,0eeh,0efh,0eeh,0efh,003h,003h,002h,0cfh,0ceh,0cfh,0ceh,0cfh,0ceh,003h	; 980f  ................
	defb 002h,0d2h,0d1h,0d2h,0d1h,0d2h,0d1h,00eh,002h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h	; 981f  ................
	defb 0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0b3h,0aah,0aah,0abh,0aah,0abh,0aah,0abh,0abh,0aah	; 982f  ................
	defb 0aah,0abh,0aah,0aah,0aah,01ch,004h,0bfh,000h,0bfh,0bfh,000h,0c6h,0c6h,07eh,0c3h	; 983f  ..............~.
	defb 0c3h,07eh,0c3h,0c6h,07eh,0c3h,0c6h,0c3h,0c3h,0c6h,07eh,0c3h,0c3h,07eh,0c3h,0c3h	; 984f  .~..~.....~..~..
	defb 07eh,0c3h,0c3h,0bfh,000h,0bfh,0bfh,000h,0c6h,0c6h,0bfh,000h,0bfh,0bfh,000h,000h	; 985f  ~...............
	defb 07dh,0c9h,000h,000h,0c6h,000h,0bfh,000h,0bfh,0bfh,000h,0bfh,0bfh,000h,000h,0bfh	; 986f  }...............
	defb 000h,0bfh,0bfh,000h,0c6h,0c6h,0bfh,000h,0bfh,0bfh,000h,0c6h,000h,07dh,0c9h,000h	; 987f  .............}..
	defb 0c6h,000h,0bfh,000h,0bfh,0bfh,000h,0bfh,0bfh,07ch,000h,0bfh,0c3h,0bfh,07dh,0c3h	; 988f  .........|....}.
	defb 07ch,0c6h,0bfh,000h,0bfh,0bfh,0c3h,07ch,0c3h,0c3h,07ch,000h,0c6h,000h,0bfh,0c3h	; 989f  |......|..|.....
	defb 07ch,0bfh,000h,0bfh,0bfh,0c3h,07ch,009h,001h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h,0d4h	; 98af  |.....|.........
	defb 0d4h,0d4h,006h,002h,0f5h,0f6h,0f6h,0f6h,0f6h,0f7h,0bdh,0beh,0bdh,0beh,0bdh,0beh	; 98bf  ................

; ----------------------------------------------------------------------
; DATOS tabla_figuras: Las dos tablas de las figuras: tipo y postura
;   0x98cf..0x9b15  (582 bytes)
DATA_tabla_figuras:
	defb 03fh,099h,085h,099h,08dh,099h,091h,099h,093h,099h,0afh,099h,0b5h,099h,0bdh,099h	; 98cf  ?...............
	defb 0cdh,099h,0d5h,099h,0e1h,099h,0e9h,099h,0f9h,099h,001h,09ah,019h,09ah,011h,09ah	; 98df  ................
	defb 009h,09ah,021h,09ah,029h,09ah,02bh,09ah,03bh,09ah,03fh,09ah,043h,09ah,047h,09ah	; 98ef  ..!.).+.;.?.C.G.
	defb 04fh,09ah,053h,09ah,05bh,09ah,063h,09ah,07bh,09ah,0a3h,09ah,09bh,09ah,0adh,09ah	; 98ff  O.S.[.c.{.......
	defb 0abh,09ah,097h,09ah,0bdh,09ah,0c3h,09ah,0c1h,09ah,0c7h,09ah,0d7h,09ah,0dfh,09ah	; 990f  ................
	defb 073h,09ah,06bh,09ah,06fh,09ah,0cfh,09ah,0e3h,09ah,0e7h,09ah,0f7h,09ah,083h,09ah	; 991f  s.k.o...........
	defb 08bh,09ah,0ffh,09ah,093h,09ah,007h,09bh,009h,09bh,00bh,09bh,00dh,09bh,011h,09bh	; 992f  ................
	defb 0c9h,047h,05bh,047h,0c9h,047h,02bh,048h,015h,04ah,0efh,048h,08dh,048h,051h,049h	; 993f  .G[G.G+H.J.H.HQI
	defb 0b3h,049h,0ach,04ch,00eh,04dh,0d0h,04bh,03eh,04ch,07ch,04dh,0c7h,04dh,009h,04eh	; 994f  .I.L.M.K>L|M.M.N
	defb 077h,04eh,0c9h,0c7h,05bh,0c7h,0c9h,0c7h,02bh,0c8h,015h,0cah,0efh,0c8h,08dh,0c8h	; 995f  wN..[...+.......
	defb 051h,0c9h,0b3h,0c9h,0ach,0cch,00eh,0cdh,0d0h,0cbh,03eh,0cch,07ch,0cdh,0c7h,0cdh	; 996f  Q.........>.|...
	defb 009h,0ceh,077h,0ceh,051h,055h,013h,059h,025h,059h,037h,059h,049h,059h,009h,059h	; 997f  ..w.QU.Y%Y7YIY.Y
	defb 009h,0d9h,029h,057h,073h,059h,07dh,059h,0b1h,059h,005h,05ah,069h,05ah,0cdh,05ah	; 998f  ..)WsY}Y.Y.ZiZ.Z
	defb 021h,05bh,073h,0d9h,07dh,0d9h,0b1h,0d9h,005h,0dah,069h,0dah,0cdh,0dah,021h,05bh	; 999f  ![s.}.....i...![
	defb 058h,04bh,080h,04bh,0a8h,04bh,00dh,04bh,0c2h,04ah,077h,04ah,0c2h,04ah,074h,0c3h	; 99af  XK.K.K.K.JwJ.Jt.
	defb 0bfh,0c3h,001h,0c4h,0bfh,0c3h,074h,043h,0bfh,043h,001h,044h,0bfh,043h,08dh,044h	; 99bf  ......tC.C.D.C.D
	defb 0b5h,044h,0d7h,044h,0b5h,044h,00ah,0d8h,05fh,0d8h,0b4h,058h,00ah,058h,05fh,058h	; 99cf  .D.D.D.._..X.X_X
	defb 0b4h,058h,00fh,055h,0c4h,054h,00fh,055h,0c4h,054h,0f7h,057h,0e1h,057h,0afh,057h	; 99df  .X.U.T.U.T.W.W.W
	defb 0c8h,057h,0afh,057h,0e1h,057h,0f7h,057h,0e9h,060h,009h,0dfh,055h,0dfh,009h,05fh	; 99ef  .W.W.W.W.`..U.._
	defb 055h,05fh,0b7h,0deh,065h,0deh,0b7h,05eh,065h,05eh,045h,0e0h,097h,0e0h,045h,060h	; 99ff  U_..e..^e^E...E`
	defb 097h,060h,0d5h,0dbh,083h,0dbh,0d5h,05bh,083h,05bh,079h,0dch,027h,0dch,079h,05ch	; 9a0f  .`.....[.[y.'.y\
	defb 027h,05ch,0cbh,0dch,01dh,0ddh,0cbh,05ch,01dh,05dh,0b8h,052h,080h,0d3h,0a8h,0d3h	; 9a1f  '\.....\.].R....
	defb 0cah,0d3h,0ech,0d3h,080h,053h,0a8h,053h,0cah,053h,0ech,053h,0e0h,0d2h,0e0h,052h	; 9a2f  .....S.S.S.S...R
	defb 058h,0d3h,058h,053h,008h,0d3h,008h,053h,0c5h,042h,0a3h,042h,07bh,042h,0a3h,042h	; 9a3f  X.XS...S.B.B{B.B
	defb 079h,056h,0bdh,056h,062h,046h,08ah,046h,0ach,046h,08ah,046h,0e7h,0c1h,00fh,0c2h	; 9a4f  yV.VbF.F.F.F....
	defb 0e7h,041h,00fh,042h,031h,0c2h,059h,0c2h,031h,042h,059h,042h,05bh,057h,001h,057h	; 9a5f  .A.B1.Y.1BYB[W.W
	defb 03dh,057h,08fh,057h,0e1h,055h,0e1h,055h,0e1h,055h,003h,056h,0c5h,041h,07bh,041h	; 9a6f  =W.W.U.U.U.V.A{A
	defb 0a3h,041h,07bh,041h,0eeh,0c0h,039h,0c1h,0eeh,040h,039h,041h,0ceh,0c6h,019h,0c7h	; 9a7f  .A{A..9..@9A....
	defb 0ceh,046h,019h,047h,0a1h,05fh,0f3h,05fh,0f9h,044h,044h,045h,086h,0c5h,0f4h,0c5h	; 9a8f  .F.G._._.DDE....
	defb 086h,045h,0f4h,045h,0c1h,0ddh,013h,0deh,0c1h,05dh,013h,05eh,030h,053h,036h,0d4h	; 9a9f  .E.E.....].^0S6.
	defb 05eh,0d4h,080h,0d4h,0a2h,0d4h,036h,054h,05eh,054h,080h,054h,0a2h,054h,025h,056h	; 9aaf  ^.....6T^T.T.T%V
	defb 025h,056h,0e7h,050h,0e7h,050h,0e7h,0d0h,0d9h,04eh,0d9h,04eh,047h,04fh,047h,04fh	; 9abf  %V.P.P...N.NGOGO
	defb 043h,0c4h,06bh,0c4h,043h,044h,06bh,044h,06fh,0ddh,01dh,0e1h,06fh,05dh,01dh,061h	; 9acf  C.k.CDkDo...o].a
	defb 049h,056h,063h,056h,079h,055h,0adh,055h,0a9h,0cfh,017h,0d0h,079h,0d0h,017h,0d0h	; 9adf  IVcVyU.U....y...
	defb 0a9h,04fh,017h,050h,079h,050h,017h,050h,067h,059h,05bh,059h,067h,059h,00eh,054h	; 9aef  .O.PyP.PgY[YgY.T
	defb 0e7h,0c2h,032h,0c3h,0e7h,042h,032h,043h,0e1h,055h,04ah,052h,0b4h,062h,06ch,061h	; 9aff  ..2..B2C.UJR.bla
	defb 0eeh,061h,070h,062h,092h,062h	; 9b0f

; ----------------------------------------------------------------------
; DATOS efectos: Los efectos de sonido y sus envolventes
;   0x9b15..0x9d80  (619 bytes)
DATA_efectos:
	defb 006h,00fh,00eh,00ah,0deh,09bh,010h,000h,0deh,09bh,00ah,004h,00eh,000h,012h,000h	; 9b15  ................
	defb 000h,006h,000h,00eh,002h,0ebh,09bh,010h,000h,0ebh,09bh,00ah,004h,03ch,000h,00fh	; 9b25  .............<..
	defb 000h,000h,006h,00dh,00eh,004h,0c0h,09bh,010h,002h,0cbh,09bh,008h,00ch,01fh,004h	; 9b35  ................
	defb 077h,000h,078h,000h,00ah,000h,006h,008h,00eh,002h,0afh,09bh,010h,003h,0b6h,09bh	; 9b45  w.x.............
	defb 00ah,004h,020h,000h,00ch,000h,000h,006h,00fh,00eh,003h,0d3h,09bh,010h,003h,0cfh	; 9b55  .. .............
	defb 09bh,00ah,004h,03ch,000h,007h,000h,000h,006h,008h,00eh,001h,0afh,09bh,010h,002h	; 9b65  ...<............
	defb 0b6h,09bh,00ah,004h,03ch,000h,005h,000h,000h,006h,00fh,00eh,001h,0cdh,09bh,010h	; 9b75  ....<...........
	defb 003h,0cfh,09bh,00ah,004h,0fdh,000h,00eh,000h,000h,006h,00fh,00eh,003h,0b8h,09bh	; 9b85  ................
	defb 010h,001h,0cbh,09bh,00ch,00ah,008h,004h,047h,000h,05ah,000h,00ah,000h,006h,00eh	; 9b95  ........G.Z.....
	defb 00eh,003h,0d3h,09bh,004h,012h,000h,05ah,000h,000h,000h,001h,001h,001h,001h,001h	; 9ba5  .......Z........
	defb 081h,00fh,080h,0feh,0feh,0feh,0feh,0feh,0feh,0feh,081h,000h,0ffh,0feh,0feh,0ffh	; 9bb5  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,081h,008h,080h,0ffh,080h,01eh,080h,081h,081h,0ffh,0ffh	; 9bc5  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh,081h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9bd5  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,081h,004h,080h,006h,00ah,00eh,001h,038h,0a4h,004h,03fh	; 9be5  ............8..?
	defb 000h,00ch,000h,004h,035h,000h,006h,000h,004h,03fh,000h,00ch,000h,004h,05fh,000h	; 9bf5  ....5....?...._.
	defb 00ch,000h,004h,050h,000h,036h,000h,004h,03ch,000h,00ch,000h,004h,035h,000h,006h	; 9c05  ...P.6..<....5..
	defb 000h,004h,03fh,000h,00ch,000h,004h,050h,000h,012h,000h,004h,035h,000h,002h,000h	; 9c15  ..?....P....5...
	defb 004h,032h,000h,002h,000h,004h,02fh,000h,00ch,000h,004h,032h,000h,010h,000h,004h	; 9c25  .2..../....2....
	defb 035h,000h,010h,000h,004h,03fh,000h,00ch,000h,004h,035h,000h,006h,000h,004h,03fh	; 9c35  5....?....5....?
	defb 000h,00ch,000h,004h,05fh,000h,00ch,000h,004h,047h,000h,036h,000h,004h,000h,000h	; 9c45  ...._....G.6....
	defb 00ch,000h,004h,050h,000h,00ch,000h,004h,043h,000h,00ch,000h,004h,035h,000h,00ch	; 9c55  ...P....C....5..
	defb 000h,004h,024h,000h,010h,000h,004h,028h,000h,010h,000h,004h,02dh,000h,010h,000h	; 9c65  ..$....(....-...
	defb 004h,02fh,000h,048h,000h,004h,028h,000h,008h,000h,004h,02dh,000h,008h,000h,004h	; 9c75  ./.H..(....-....
	defb 02fh,000h,008h,000h,004h,032h,000h,00ch,000h,004h,035h,000h,00ch,000h,004h,03ch	; 9c85  /....2....5....<
	defb 000h,00ch,000h,004h,043h,000h,00ch,000h,004h,04bh,000h,012h,000h,004h,03ch,000h	; 9c95  ....C....K....<.
	defb 012h,000h,004h,050h,000h,03ch,000h,004h,047h,000h,010h,000h,004h,03ch,000h,010h	; 9ca5  ...P.<..G....<..
	defb 000h,004h,035h,000h,010h,000h,004h,02fh,000h,012h,000h,004h,032h,000h,012h,000h	; 9cb5  ..5..../....2...
	defb 004h,035h,000h,06ch,000h,004h,047h,000h,010h,000h,004h,03ch,000h,010h,000h,004h	; 9cc5  .5.l..G....<....
	defb 035h,000h,010h,000h,004h,02fh,000h,012h,000h,004h,032h,000h,012h,000h,004h,035h	; 9cd5  5..../....2....5
	defb 000h,03ch,000h,014h,004h,03ch,000h,00ch,000h,004h,000h,000h,024h,000h,004h,03ch	; 9ce5  .<...<......$..<
	defb 000h,018h,000h,004h,03fh,000h,018h,000h,004h,043h,000h,054h,000h,004h,024h,000h	; 9cf5  ....?....C.T..$.
	defb 00ch,000h,004h,028h,000h,02ch,000h,004h,000h,000h,004h,000h,004h,028h,000h,010h	; 9d05  ...(.,.......(..
	defb 000h,004h,02fh,000h,010h,000h,004h,03ch,000h,010h,000h,004h,02dh,000h,024h,000h	; 9d15  ../....<....-.$.
	defb 004h,035h,000h,024h,000h,004h,028h,000h,048h,000h,004h,03ch,000h,018h,000h,004h	; 9d25  .5.$..(.H..<....
	defb 03fh,000h,018h,000h,004h,043h,000h,054h,000h,004h,024h,000h,00ch,000h,004h,028h	; 9d35  ?....C.T..$....(
	defb 000h,02ch,000h,004h,000h,000h,004h,000h,004h,028h,000h,010h,000h,004h,02fh,000h	; 9d45  .,.......(..../.
	defb 010h,000h,004h,028h,000h,010h,000h,004h,026h,000h,00ch,000h,004h,028h,000h,006h	; 9d55  ...(....&....(..
	defb 000h,004h,02dh,000h,00ch,000h,004h,032h,000h,00ch,000h,004h,038h,000h,066h,000h	; 9d65  ..-....2....8.f.
	defb 004h,04bh,000h,018h,000h,004h,043h,000h,018h,000h,014h	; 9d75  .K....C....

; ----------------------------------------------------------------------
; DATOS musica: La musica, a tres voces
;   0x9d80..0xa439  (1721 bytes)
DATA_musica:
	defb 002h,0edh,09bh,002h,0edh,09bh,002h,0e9h,09ch,012h,080h,09dh,006h,00ah,00eh,001h	; 9d80  ................
	defb 031h,0a4h,004h,07fh,000h,00ch,000h,004h,0beh,000h,00ch,000h,004h,09fh,000h,00ch	; 9d90  1...............
	defb 000h,004h,0efh,000h,00ch,000h,004h,07fh,000h,00ch,000h,004h,0beh,000h,006h,000h	; 9da0  ................
	defb 004h,09fh,000h,00ch,000h,004h,0efh,000h,012h,000h,004h,05fh,000h,00ch,000h,004h	; 9db0  ..........._....
	defb 08eh,000h,00ch,000h,004h,077h,000h,00ch,000h,004h,0b3h,000h,00ch,000h,004h,064h	; 9dc0  .....w.........d
	defb 000h,00ch,000h,004h,096h,000h,006h,000h,004h,077h,000h,00ch,000h,004h,0b3h,000h	; 9dd0  .........w......
	defb 012h,000h,004h,06ah,000h,00ch,000h,004h,09fh,000h,00ch,000h,004h,07fh,000h,00ch	; 9de0  ...j............
	defb 000h,004h,0beh,000h,00ch,000h,004h,077h,000h,00ch,000h,004h,09fh,000h,006h,000h	; 9df0  .......w........
	defb 004h,08eh,000h,00ch,000h,004h,0beh,000h,012h,000h,004h,059h,000h,00ch,000h,004h	; 9e00  ...........Y....
	defb 086h,000h,00ch,000h,004h,06ah,000h,00ch,000h,004h,09fh,000h,00ch,000h,004h,05fh	; 9e10  .....j........._
	defb 000h,00ch,000h,004h,086h,000h,006h,000h,004h,071h,000h,00ch,000h,004h,0b3h,000h	; 9e20  .........q......
	defb 012h,000h,004h,05fh,000h,00ch,000h,004h,08eh,000h,00ch,000h,004h,077h,000h,00ch	; 9e30  ..._.........w..
	defb 000h,004h,0b3h,000h,00ch,000h,004h,05fh,000h,00ch,000h,004h,08eh,000h,006h,000h	; 9e40  ......._........
	defb 004h,077h,000h,00ch,000h,004h,0b3h,000h,012h,000h,004h,064h,000h,00ch,000h,004h	; 9e50  .w.........d....
	defb 096h,000h,00ch,000h,004h,077h,000h,00ch,000h,004h,0b3h,000h,00ch,000h,004h,064h	; 9e60  .....w.........d
	defb 000h,00ch,000h,004h,096h,000h,006h,000h,004h,077h,000h,00ch,000h,004h,0b3h,000h	; 9e70  .........w......
	defb 012h,000h,004h,06ah,000h,00ch,000h,004h,09fh,000h,00ch,000h,004h,07fh,000h,00ch	; 9e80  ...j............
	defb 000h,004h,0beh,000h,00ch,000h,004h,06ah,000h,00ch,000h,004h,09fh,000h,006h,000h	; 9e90  .......j........
	defb 004h,07fh,000h,00ch,000h,004h,0beh,000h,012h,000h,004h,077h,000h,00ch,000h,004h	; 9ea0  ...........w....
	defb 09fh,000h,00ch,000h,004h,08eh,000h,00ch,000h,004h,0beh,000h,00ch,000h,004h,077h	; 9eb0  ...............w
	defb 000h,00ch,000h,004h,09fh,000h,006h,000h,004h,08eh,000h,00ch,000h,004h,0beh,000h	; 9ec0  ................
	defb 012h,000h,004h,077h,000h,00ch,000h,004h,0b3h,000h,00ch,000h,004h,08eh,000h,00ch	; 9ed0  ...w............
	defb 000h,004h,0d5h,000h,00ch,000h,004h,077h,000h,00ch,000h,004h,0b3h,000h,006h,000h	; 9ee0  .......w........
	defb 004h,08eh,000h,00ch,000h,004h,0d5h,000h,012h,000h,004h,07fh,000h,00ch,000h,004h	; 9ef0  ................
	defb 0b3h,000h,00ch,000h,004h,096h,000h,00ch,000h,004h,0d5h,000h,00ch,000h,004h,07fh	; 9f00  ................
	defb 000h,00ch,000h,004h,0b3h,000h,006h,000h,004h,096h,000h,00ch,000h,004h,0d5h,000h	; 9f10  ................
	defb 012h,000h,014h,00eh,001h,038h,0a4h,004h,0efh,000h,00ch,000h,004h,000h,000h,024h	; 9f20  .....8.........$
	defb 000h,004h,0efh,000h,018h,000h,004h,0fdh,000h,018h,000h,00eh,001h,031h,0a4h,004h	; 9f30  .............1..
	defb 08eh,000h,00ch,000h,004h,0d5h,000h,00ch,000h,004h,0b3h,000h,00ch,000h,004h,00ch	; 9f40  ................
	defb 001h,00ch,000h,004h,08eh,000h,00ch,000h,004h,0d5h,000h,006h,000h,004h,0b3h,000h	; 9f50  ................
	defb 00ch,000h,004h,00ch,001h,012h,000h,004h,09fh,000h,00ch,000h,004h,0efh,000h,00ch	; 9f60  ................
	defb 000h,004h,0beh,000h,00ch,000h,004h,01ch,001h,00ch,000h,004h,09fh,000h,00ch,000h	; 9f70  ................
	defb 004h,0efh,000h,006h,000h,004h,0beh,000h,00ch,000h,004h,01ch,001h,012h,000h,004h	; 9f80  ................
	defb 0b3h,000h,00ch,000h,004h,00ch,001h,00ch,000h,004h,0d5h,000h,00ch,000h,004h,03fh	; 9f90  ...............?
	defb 001h,00ch,000h,004h,0b3h,000h,00ch,000h,004h,00ch,001h,006h,000h,004h,0d5h,000h	; 9fa0  ................
	defb 00ch,000h,004h,03fh,001h,012h,000h,004h,0beh,000h,00ch,000h,004h,01ch,001h,00ch	; 9fb0  ...?............
	defb 000h,004h,0efh,000h,00ch,000h,004h,066h,001h,00ch,000h,004h,0beh,000h,00ch,000h	; 9fc0  .......f........
	defb 004h,01ch,001h,006h,000h,004h,0efh,000h,00ch,000h,004h,066h,001h,012h,000h,004h	; 9fd0  ...........f....
	defb 08eh,000h,00ch,000h,004h,0d5h,000h,00ch,000h,004h,0b3h,000h,00ch,000h,004h,00ch	; 9fe0  ................
	defb 001h,00ch,000h,004h,08eh,000h,00ch,000h,004h,0d5h,000h,006h,000h,004h,0b3h,000h	; 9ff0  ................
	defb 00ch,000h,004h,00ch,001h,012h,000h,004h,09fh,000h,00ch,000h,004h,0efh,000h,00ch	; a000  ................
	defb 000h,004h,0beh,000h,00ch,000h,004h,01ch,001h,00ch,000h,004h,09fh,000h,00ch,000h	; a010  ................
	defb 004h,0efh,000h,006h,000h,004h,0beh,000h,00ch,000h,004h,01ch,001h,012h,000h,004h	; a020  ................
	defb 077h,000h,00ch,000h,004h,0b3h,000h,00ch,000h,004h,096h,000h,00ch,000h,004h,0e1h	; a030  w...............
	defb 000h,00ch,000h,004h,077h,000h,00ch,000h,004h,0b3h,000h,006h,000h,004h,096h,000h	; a040  ....w...........
	defb 00ch,000h,004h,0e1h,000h,012h,000h,004h,077h,000h,00ch,000h,004h,0b3h,000h,00ch	; a050  ........w.......
	defb 000h,004h,096h,000h,00ch,000h,004h,0e1h,000h,00ch,000h,00eh,001h,038h,0a4h,004h	; a060  .............8..
	defb 02dh,001h,018h,000h,004h,00ch,001h,018h,000h,014h,006h,00ch,00eh,003h,01bh,0a4h	; a070  -...............
	defb 00ch,000h,004h,0deh,001h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h	; a080  ................
	defb 000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0deh,001h,012h,000h	; a090  ................
	defb 00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah	; a0a0  ................
	defb 00eh,003h,01bh,0a4h,004h,066h,001h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h	; a0b0  .....f..........
	defb 000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,066h,001h	; a0c0  ..............f.
	defb 012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch	; a0d0  ................
	defb 000h,00ah,00eh,003h,01bh,0a4h,004h,07bh,001h,012h,000h,00eh,001h,019h,0a4h,008h	; a0e0  .......{........
	defb 004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h	; a0f0  ................
	defb 038h,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h	; a100  8...............
	defb 000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,07eh,002h,012h,000h,00eh,001h,019h	; a110  .........~......
	defb 0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh	; a120  ................
	defb 0a4h,004h,0deh,001h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h	; a130  ................
	defb 004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0cch,002h,012h,000h,00eh	; a140  ................
	defb 001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh	; a150  ................
	defb 003h,01bh,0a4h,004h,0cch,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h	; a160  ................
	defb 012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0cch,002h,012h	; a170  ................
	defb 000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h	; a180  ................
	defb 00ah,00eh,003h,01bh,0a4h,004h,0cch,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h	; a190  ................
	defb 000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0f6h	; a1a0  ................
	defb 002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h	; a1b0  ................
	defb 00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0f6h,002h,012h,000h,00eh,001h,019h,0a4h	; a1c0  ................
	defb 008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h	; a1d0  ................
	defb 004h,038h,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h	; a1e0  .8..............
	defb 000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,038h,002h,012h,000h,00eh,001h	; a1f0  ..........8.....
	defb 019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h	; a200  ................
	defb 01bh,0a4h,004h,0aah,001h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h	; a210  ................
	defb 000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0aah,001h,012h,000h	; a220  ................
	defb 00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah	; a230  ................
	defb 00eh,003h,01bh,0a4h,004h,07eh,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h	; a240  .....~..........
	defb 000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,07eh,002h	; a250  ..............~.
	defb 012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch	; a260  ................
	defb 000h,00ah,014h,00eh,003h,01bh,0a4h,004h,0deh,001h,00ch,000h,004h,000h,000h,024h	; a270  ...............$
	defb 000h,004h,0deh,001h,018h,000h,004h,0bch,003h,018h,000h,004h,018h,002h,012h,000h	; a280  ................
	defb 00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah	; a290  ................
	defb 00eh,003h,01bh,0a4h,004h,018h,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h	; a2a0  ................
	defb 000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,038h,002h	; a2b0  ..............8.
	defb 012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch	; a2c0  ................
	defb 000h,00ah,00eh,003h,01bh,0a4h,004h,038h,002h,012h,000h,00eh,001h,019h,0a4h,008h	; a2d0  .......8........
	defb 004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h	; a2e0  ................
	defb 07eh,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h	; a2f0  ~...............
	defb 000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,07eh,002h,012h,000h,00eh,001h,019h	; a300  .........~......
	defb 0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh	; a310  ................
	defb 0a4h,004h,0cch,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h	; a320  ................
	defb 004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0cch,002h,012h,000h,00eh	; a330  ................
	defb 001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh	; a340  ................
	defb 003h,01bh,0a4h,004h,018h,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h	; a350  ................
	defb 012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,018h,002h,012h	; a360  ................
	defb 000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h	; a370  ................
	defb 00ah,00eh,003h,01bh,0a4h,004h,038h,002h,012h,000h,00eh,001h,019h,0a4h,008h,004h	; a380  ......8.........
	defb 000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,038h	; a390  ...............8
	defb 002h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h	; a3a0  ................
	defb 00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0c3h,001h,012h,000h,00eh,001h,019h,0a4h	; a3b0  ................
	defb 008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h	; a3c0  ................
	defb 004h,0c3h,001h,012h,000h,00eh,001h,019h,0a4h,008h,004h,000h,000h,012h,000h,004h	; a3d0  ................
	defb 000h,000h,00ch,000h,00ah,00eh,003h,01bh,0a4h,004h,0c3h,001h,012h,000h,00eh,001h	; a3e0  ................
	defb 019h,0a4h,008h,004h,000h,000h,012h,000h,004h,000h,000h,00ch,000h,00ah,00eh,003h	; a3f0  ................
	defb 01bh,0a4h,004h,05ah,002h,018h,000h,004h,018h,002h,018h,000h,014h,002h,07ah,0a0h	; a400  ...Z..........z.
	defb 002h,07ah,0a0h,002h,073h,0a2h,012h,00dh,0a4h,0f4h,081h,0ffh,0ffh,0ffh,0ffh,0ffh	; a410  .z..s...........
	defb 0ffh,0feh,0feh,0feh,081h,002h,08ch,09dh,002h,08ch,09dh,002h,023h,09fh,012h,025h	; a420  ............#..%
	defb 0a4h,0ffh,0ffh,0ffh,0ffh,0fdh,0fdh,081h,081h	; a430  .........

; ----------------------------------------------------------------------
; DATOS tamanos: Alto y ancho de cada tipo, para mirar suelo y paredes
;   0xa439..0xa4a3  (106 bytes)
DATA_tamanos:
	defb 01ah,002h,006h,001h,003h,001h,007h,001h,010h,002h,008h,002h,010h,002h,010h,002h	; a439  ................
	defb 010h,001h,01ah,002h,00dh,002h,006h,002h,017h,002h,019h,002h,019h,002h,019h,002h	; a449  ................
	defb 019h,002h,019h,002h,006h,001h,008h,001h,003h,001h,003h,002h,008h,001h,010h,002h	; a459  ................
	defb 00fh,003h,010h,002h,00eh,002h,008h,002h,010h,002h,019h,002h,01ch,002h,008h,001h	; a469  ................
	defb 008h,001h,017h,002h,00fh,001h,029h,004h,029h,004h,009h,002h,019h,002h,00ah,001h	; a479  ......).).......
	defb 009h,002h,00fh,002h,00fh,002h,009h,002h,00fh,002h,01ah,002h,004h,001h,010h,002h	; a489  ................
	defb 010h,002h,010h,004h,019h,002h,019h,002h,00bh,006h	; a499  ..........

; ----------------------------------------------------------------------
; DATOS recogidos: Donde se marca que cada objeto se ha cogido; las cinco
;   ultimas parejas, las gemas
;   0xa4a3..0xa4c9  (38 bytes)
DATA_recogidos:
	defb 066h,0a7h,06fh,0a7h,0c9h,0a7h,039h,0a8h,084h,0a8h,0a9h,0a8h,0eah,0a9h,021h,0aah	; a4a3  f.o...9.......!.
	defb 091h,0ach,054h,0ach,0eah,0a7h,015h,0a9h,054h,0aah,02dh,0ach,06eh,0aeh,0b9h,0aah	; a4b3  ..T.....T.-.n...
	defb 0a2h,0abh,0e6h,0ach,0abh,0adh	; a4c3

; ----------------------------------------------------------------------
; DATOS teclas: Parejas de fila y tecla, y cuantas son
;   0xa4c9..0xa4d2  (9 bytes)
DATA_teclas:
	defb 004h,020h,004h,010h,004h,040h,002h,040h,004h	; a4c9  . ...@.@.

; ----------------------------------------------------------------------
; DATOS premios: Los puntos: 100, 250 y 500
;   0xa4d2..0xa4d8  (6 bytes)
DATA_premios:
	defb 064h,000h,0fah,000h,0f4h,001h	; a4d2

; ----------------------------------------------------------------------
; DATOS tablas_varias: Teclas de las armas y losetas del agua
;   0xa4d8..0xa4ec  (20 bytes)
DATA_tablas_varias:
	defb 010h,008h,004h,002h,010h,040h,004h,010h,000h,040h,003h,000h,010h,002h,040h,001h	; a4d8  .....@...@....@.
	defb 088h,022h,000h,040h	; a4e8

; ----------------------------------------------------------------------
; DATOS grabacion_titulo: El mando grabado del titulo
;   0xa4ec..0xa512  (38 bytes)
DATA_grabacion_titulo:
	defb 006h,008h,084h,00ah,010h,03fh,000h,006h,004h,084h,00ah,010h,03fh,000h,00eh,008h	; a4ec  .....?......?...
	defb 081h,00ah,010h,07eh,000h,00eh,004h,005h,008h,082h,00fh,010h,03fh,000h,083h,00fh	; a4fc  ...~........?...
	defb 010h,03fh,000h,005h,004h,0ffh	; a50c

; ----------------------------------------------------------------------
; DATOS grabacion_final: El mando grabado del final
;   0xa512..0xa519  (7 bytes)
DATA_grabacion_final:
	defb 07eh,000h,018h,008h,03fh,000h,0ffh	; a512

; ----------------------------------------------------------------------
; DATOS plataforma: Las ocho losetas de la plataforma, y donde esta su dibujo
;   0xa519..0xa531  (24 bytes)
DATA_plataforma:
	defb 0deh,0cfh,081h,0d9h,0a7h,081h,0d9h,0a7h,081h,0d9h,0a7h,081h,0d9h,0a7h,081h,0d9h	; a519  ................
	defb 0a7h,081h,0d9h,0a7h,081h,084h,0ffh,07eh	; a529  .......~

; ----------------------------------------------------------------------
; DATOS columnas_lanzas: En que columnas caen lanzas en las salas 29 a 32
;   0xa531..0xa556  (37 bytes)
DATA_columnas_lanzas:
	defb 000h,00bh,00dh,00fh,011h,013h,015h,017h,0ffh,004h,006h,008h,00ah,00ch,00eh,010h	; a531  ................
	defb 018h,0ffh,00dh,00fh,011h,013h,015h,017h,0ffh,006h,008h,00ah,00ch,00eh,010h,012h	; a541  ................
	defb 014h,016h,018h,01ah,0ffh	; a551

; ----------------------------------------------------------------------
; DATOS posturas_jugador: Ritmo, posturas y velocidades de cada movimiento del
;   jugador
;   0xa556..0xa5af  (89 bytes)
DATA_posturas_jugador:
	defb 001h,000h,003h,001h,000h,000h,006h,005h,07fh,081h,001h,004h,004h,001h,000h,001h	; a556  ................
	defb 007h,008h,000h,000h,000h,005h,005h,000h,07fh,014h,009h,00ah,000h,000h,004h,00bh	; a566  ................
	defb 00ch,000h,000h,004h,00dh,00eh,000h,000h,004h,00fh,010h,000h,000h,001h,011h,014h	; a576  ................
	defb 0ffh,000h,000h,017h,016h,081h,081h,001h,015h,015h,0ffh,000h,001h,018h,019h,000h	; a586  ................
	defb 000h,000h,016h,016h,000h,07fh,014h,01ah,01bh,000h,000h,004h,01ch,01dh,000h,000h	; a596  ................
	defb 004h,01eh,01fh,000h,000h,004h,020h,021h,000h	; a5a6  ...... !.

; ----------------------------------------------------------------------
; DATOS sitios_paredes: Losetas que se miran alrededor del jugador
;   0xa5af..0xa5be  (15 bytes)
DATA_sitios_paredes:
	defb 000h,000h,020h,040h,060h,0ffh,001h,022h,042h,062h,0ffh,0ffh,000h,001h,0ffh	; a5af  .. @`.."Bb.....

; ----------------------------------------------------------------------
; DATOS recorrido_pertiga: Cuanto avanza en cada postura del salto con pertiga
;   0xa5be..0xa5c8  (10 bytes)
DATA_recorrido_pertiga:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,001h,001h,001h	; a5be  ..........

; ----------------------------------------------------------------------
; DATOS rutinas_tipos: La rutina de cada uno de los 56 tipos
;   0xa5c8..0xa638  (112 bytes)
DATA_rutinas_tipos:
	defb 051h,0c1h,0cah,0beh,00eh,0bfh,02eh,0bfh,051h,0c1h,0b5h,0c0h,063h,0bfh,0d9h,0c0h	; a5c8  Q.......Q...c...
	defb 0b6h,0c1h,03ah,0c3h,0c2h,0c3h,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh	; a5d8  ..:...Y.Y.Y.Y.Y.
	defb 059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh	; a5e8  Y.Y.Y.Y.Y.Y.Y.Y.
	defb 0e3h,0c3h,013h,0c4h,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh	; a5f8  ....Y.Y.Y.Y.Y.Y.
	defb 059h,0ceh,013h,0c4h,01eh,0c4h,047h,0c4h,051h,0c1h,059h,0ceh,059h,0ceh,050h,0c4h	; a608  Y.....G.Q.Y.Y.P.
	defb 059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,059h,0ceh,09bh,0c4h,059h,0ceh	; a618  Y.Y.Y.Y.Y.Y...Y.
	defb 059h,0ceh,059h,0ceh,059h,0ceh,0d2h,0c4h,051h,0c1h,051h,0c1h,051h,0c1h,051h,0c1h	; a628  Y.Y.Y...Q.Q.Q.Q.

; ----------------------------------------------------------------------
; DATOS tabla_salas: Donde esta la ficha de cada una de las 62 salas
;   0xa638..0xa6b4  (124 bytes)
DATA_tabla_salas:
	defb 0b4h,0a6h,0dbh,0a6h,002h,0a7h,017h,0a7h,035h,0a7h,058h,0a7h,086h,0a7h,0a9h,0a7h	; a638  ........5.X.....
	defb 0d3h,0a7h,0f6h,0a7h,019h,0a8h,043h,0a8h,06dh,0a8h,092h,0a8h,0b9h,0a8h,0d7h,0a8h	; a648  ......C.m.......
	defb 0feh,0a8h,023h,0a9h,048h,0a9h,06bh,0a9h,08ch,0a9h,0c1h,0a9h,0f8h,0a9h,02bh,0aah	; a658  ..#.H.k.......+.
	defb 060h,0aah,078h,0aah,099h,0aah,0c5h,0aah,0ddh,0aah,0f7h,0aah,013h,0abh,02dh,0abh	; a668  `.x...........-.
	defb 047h,0abh,061h,0abh,082h,0abh,0aeh,0abh,0c3h,0abh,0e6h,0abh,00dh,0ach,03dh,0ach	; a678  G.a...........=.
	defb 060h,0ach,07ah,0ach,0a1h,0ach,0bdh,0ach,0f4h,0ach,015h,0adh,038h,0adh,062h,0adh	; a688  `.z.........8.b.
	defb 07ch,0adh,094h,0adh,0b9h,0adh,0d5h,0adh,0dbh,0adh,0e3h,0adh,0fbh,0adh,013h,0aeh	; a698  |...............
	defb 034h,0aeh,04eh,0aeh,078h,0aeh,099h,0aeh,0bch,0aeh,0d6h,0aeh	; a6a8  4.N.x.......

; ----------------------------------------------------------------------
; DATOS salas: Las 62 salas: cuatro salidas, personajes de nueve bytes y
;   rutinas propias
;   0xa6b4..0xaf09  (2133 bytes)
DATA_salas:
	defb 0ffh,011h,081h,081h,003h,080h,007h,004h,000h,01ch,000h,003h,000h,000h,001h,00ch	; a6b4  ................
	defb 000h,000h,003h,060h,001h,012h,0afh,000h,02fh,000h,000h,007h,000h,011h,045h,0b0h	; a6c4  ...`..../.....E.
	defb 003h,03ch,0b7h,05ah,0b7h,063h,0b8h,007h,0ffh,018h,082h,003h,000h,01ah,000h,000h	; a6d4  .<.Z.c..........
	defb 019h,040h,005h,0d8h,0afh,000h,030h,002h,000h,01ah,000h,010h,06dh,0b0h,001h,00ch	; a6e4  .@....0.....m...
	defb 000h,000h,01ch,060h,000h,012h,0afh,003h,042h,0b7h,05ah,0b7h,024h,0b7h,0ffh,0ffh	; a6f4  ...`....B.Z.$...
	defb 039h,083h,001h,000h,02fh,002h,000h,01ah,000h,010h,06dh,0b0h,003h,042h,0b7h,05ah	; a704  9.../.....m..B.Z
	defb 0b7h,02ah,0b7h,0ffh,0ffh,006h,0ffh,002h,001h,00ch,002h,000h,01ch,060h,001h,012h	; a714  .*...........`..
	defb 0afh,000h,030h,000h,000h,005h,000h,00eh,095h,0b0h,003h,042h,0b7h,05ah,0b7h,030h	; a724  ..0........B.Z.0
	defb 0b7h,005h,005h,011h,011h,003h,080h,02dh,000h,000h,000h,0c0h,00eh,05eh,0b1h,000h	; a734  .......-.....^..
	defb 009h,000h,000h,00ch,0c0h,00eh,000h,000h,000h,02bh,002h,000h,00ch,000h,011h,018h	; a744  .........+......
	defb 0b0h,001h,06bh,0d2h,006h,006h,004h,004h,004h,080h,02dh,004h,000h,01eh,0c0h,00eh	; a754  ..k.......-.....
	defb 04eh,0b1h,000h,02ah,000h,000h,00fh,080h,010h,034h,0b1h,002h,029h,000h,000h,01ah	; a764  N..*.....4..)...
	defb 000h,010h,027h,0b1h,000h,02bh,000h,000h,019h,000h,006h,0d8h,0afh,002h,007h,0c5h	; a774  ..'..+..........
	defb 06bh,0d2h,0ffh,003h,005h,005h,003h,000h,000h,000h,000h,003h,0c0h,00eh,000h,000h	; a784  k...............
	defb 000h,009h,000h,000h,01ch,0c0h,00eh,000h,000h,000h,02bh,000h,000h,018h,000h,006h	; a794  ..........+.....
	defb 0f8h,0afh,001h,007h,0c5h,008h,008h,001h,001h,004h,000h,01bh,002h,000h,007h,000h	; a7a4  ................
	defb 007h,0e8h,0afh,000h,01ah,000h,000h,012h,040h,010h,0f8h,0afh,000h,01ch,000h,000h	; a7b4  ........@.......
	defb 00ch,000h,004h,07eh,0afh,004h,029h,001h,000h,000h,000h,007h,027h,0b1h,000h,009h	; a7c4  ...~..).....'...
	defb 009h,007h,007h,003h,000h,01bh,000h,000h,017h,000h,011h,0f8h,0afh,000h,030h,000h	; a7d4  ..............0.
	defb 000h,00dh,000h,011h,0bdh,0b0h,014h,028h,000h,000h,002h,000h,002h,041h,0b1h,001h	; a7e4  .......(.....A..
	defb 036h,0b7h,00ah,00ah,008h,008h,003h,080h,02dh,004h,000h,01eh,0c0h,00ch,04eh,0b1h	; a7f4  6.......-.....N.
	defb 000h,01ah,000h,000h,007h,020h,010h,008h,0b0h,000h,01ch,000h,000h,00dh,000h,007h	; a804  ..... ..........
	defb 07eh,0afh,001h,06bh,0d2h,00bh,00bh,009h,009h,004h,000h,01bh,000h,000h,015h,000h	; a814  ~..k............
	defb 011h,0f8h,0afh,000h,01ah,002h,000h,009h,020h,007h,018h,0b0h,000h,01ah,000h,000h	; a824  ........ .......
	defb 005h,020h,010h,008h,0b0h,006h,02ah,001h,000h,005h,060h,010h,034h,0b1h,000h,00ch	; a834  . ....*...`.4...
	defb 00ch,00ah,00ah,004h,000h,01ch,000h,000h,00ah,000h,006h,07eh,0afh,000h,01ch,000h	; a844  ...........~....
	defb 000h,018h,000h,003h,07eh,0afh,000h,01bh,000h,000h,004h,000h,011h,0d8h,0afh,000h	; a854  ....~...........
	defb 01ah,000h,000h,011h,040h,010h,0f8h,0afh,000h,00dh,00dh,00bh,00bh,003h,080h,02dh	; a864  ....@..........-
	defb 000h,000h,000h,0c0h,00eh,05eh,0b1h,000h,01ch,000h,000h,010h,000h,009h,07eh,0afh	; a874  .....^........~.
	defb 008h,02ah,000h,000h,007h,080h,008h,034h,0b1h,002h,00eh,0c6h,06bh,0d2h,00eh,00eh	; a884  .*.....4....k...
	defb 025h,00ch,003h,080h,02dh,000h,000h,000h,0c0h,005h,05eh,0b1h,001h,00dh,002h,000h	; a894  %...-.....^.....
	defb 018h,0c0h,004h,01eh,0afh,00ah,029h,000h,000h,00bh,040h,007h,027h,0b1h,003h,0cfh	; a8a4  ......)...@.'...
	defb 0c5h,00eh,0c6h,06bh,0d2h,00fh,00fh,00dh,00dh,002h,080h,02dh,004h,000h,01eh,0c0h	; a8b4  ...k.......-....
	defb 005h,04eh,0b1h,001h,00dh,000h,000h,016h,0c0h,005h,01eh,0afh,003h,0cfh,0c5h,00eh	; a8c4  .N..............
	defb 0c6h,06bh,0d2h,010h,010h,00eh,00eh,003h,080h,02dh,004h,000h,01eh,0c0h,005h,04eh	; a8d4  .k.......-.....N
	defb 0b1h,001h,00dh,002h,000h,014h,0c0h,005h,01eh,0afh,002h,00dh,000h,000h,006h,0c0h	; a8e4  ................
	defb 005h,01eh,0afh,003h,0cfh,0c5h,00eh,0c6h,06bh,0d2h,012h,018h,00fh,00fh,003h,001h	; a8f4  ........k.......
	defb 00dh,000h,000h,019h,0c0h,005h,01eh,0afh,002h,00dh,000h,000h,00ah,0c0h,005h,01eh	; a904  ................
	defb 0afh,016h,028h,000h,000h,005h,000h,005h,041h,0b1h,002h,0cfh,0c5h,00eh,0c6h,004h	; a914  ..(.....A.......
	defb 004h,000h,000h,003h,080h,007h,000h,000h,002h,000h,007h,000h,000h,001h,00ch,002h	; a924  ................
	defb 000h,01ch,060h,001h,012h,0afh,002h,00ch,000h,000h,011h,060h,008h,012h,0afh,002h	; a934  ..`........`....
	defb 063h,0b8h,007h,0c5h,013h,013h,0ffh,010h,003h,080h,007h,000h,000h,001h,000h,003h	; a944  c...............
	defb 000h,000h,001h,00ch,002h,000h,00fh,040h,008h,012h,0afh,000h,031h,000h,000h,005h	; a954  .......@....1...
	defb 000h,010h,028h,0b0h,001h,063h,0b8h,014h,014h,012h,012h,003h,001h,00fh,002h,000h	; a964  ..(..c..........
	defb 00bh,0e0h,007h,02ah,0afh,002h,00fh,000h,000h,014h,0e0h,003h,02ah,0afh,003h,010h	; a974  ...*........*...
	defb 000h,000h,010h,0e0h,00eh,05ah,0afh,000h,015h,015h,013h,013h,005h,080h,02dh,000h	; a984  .....Z........-.
	defb 000h,000h,0c0h,00eh,05eh,0b1h,001h,00eh,000h,000h,01bh,0e0h,00eh,036h,0afh,002h	; a994  ....^........6..
	defb 00fh,000h,000h,00eh,0e0h,004h,02ah,0afh,003h,011h,002h,000h,00fh,0e0h,00bh,042h	; a9a4  ......*........B
	defb 0afh,004h,010h,000h,000h,007h,0e0h,00eh,05ah,0afh,001h,06bh,0d2h,016h,016h,014h	; a9b4  ........Z..k....
	defb 014h,005h,080h,02dh,000h,000h,000h,0c0h,00eh,05eh,0b1h,001h,00fh,000h,000h,018h	; a9c4  ...-.....^......
	defb 0e0h,004h,02ah,0afh,002h,00eh,000h,000h,00bh,0e0h,007h,036h,0afh,003h,010h,000h	; a9d4  ..*........6....
	defb 000h,00eh,0e0h,00bh,05ah,0afh,00ch,029h,001h,000h,013h,0c0h,00ah,027h,0b1h,002h	; a9e4  ....Z..).....'..
	defb 007h,0c5h,06bh,0d2h,017h,017h,015h,015h,005h,001h,00fh,000h,000h,011h,0e0h,002h	; a9f4  ..k.............
	defb 02ah,0afh,002h,00eh,000h,000h,009h,0e0h,009h,036h,0afh,003h,011h,002h,000h,017h	; aa04  *........6......
	defb 0e0h,00bh,042h,0afh,004h,010h,002h,000h,00ch,0e0h,00eh,05ah,0afh,00eh,02ah,001h	; aa14  ..B........Z..*.
	defb 000h,014h,040h,010h,034h,0b1h,000h,018h,018h,016h,016h,005h,001h,00eh,000h,000h	; aa24  ..@.4...........
	defb 006h,0e0h,007h,036h,0afh,002h,00eh,000h,000h,018h,0e0h,007h,036h,0afh,003h,00fh	; aa34  ...6........6...
	defb 000h,000h,00dh,0e0h,002h,02ah,0afh,005h,011h,002h,000h,008h,0e0h,00bh,042h,0afh	; aa44  .....*........B.
	defb 018h,028h,000h,000h,013h,000h,004h,041h,0b1h,001h,007h,0c5h,0ffh,001h,017h,017h	; aa54  .(.....A........
	defb 002h,001h,00eh,000h,000h,006h,0e0h,00eh,036h,0afh,002h,010h,002h,000h,018h,0e0h	; aa64  ........6.......
	defb 00eh,05ah,0afh,000h,02ah,02ah,01ah,01ah,003h,000h,009h,000h,000h,019h,0c0h,00eh	; aa74  .Z..**..........
	defb 000h,000h,001h,010h,002h,000h,016h,0e0h,00eh,05ah,0afh,002h,00eh,000h,000h,007h	; aa84  .........Z......
	defb 0e0h,00eh,036h,0afh,000h,019h,019h,01bh,01bh,004h,080h,007h,000h,000h,002h,000h	; aa94  ..6.............
	defb 003h,000h,000h,000h,031h,000h,000h,005h,000h,010h,028h,0b0h,000h,009h,000h,000h	; aaa4  ....1.....(.....
	defb 01bh,0c0h,00eh,000h,000h,01eh,02ah,001h,000h,00ch,000h,010h,034h,0b1h,001h,063h	; aab4  ......*.....4..c
	defb 0b8h,01ah,01ah,01ch,01ch,002h,001h,00eh,000h,000h,00dh,0e0h,00eh,036h,0afh,002h	; aac4  .............6..
	defb 00eh,002h,000h,019h,0e0h,00ch,036h,0afh,000h,01bh,01bh,01dh,01dh,002h,000h,000h	; aad4  ......6.........
	defb 000h,000h,000h,0e0h,00ch,000h,000h,000h,023h,000h,000h,00eh,0e0h,006h,000h,000h	; aae4  ........#.......
	defb 001h,0bfh,0c6h,0ffh,0ffh,01eh,01eh,002h,001h,00ah,002h,000h,007h,000h,002h,025h	; aaf4  ...............%
	defb 0cfh,002h,00ah,002h,000h,01ah,000h,002h,02dh,0cfh,002h,038h,0ddh,05bh,0c5h,01dh	; ab04  ........-..8.[..
	defb 01dh,01fh,01fh,002h,001h,00fh,002h,000h,01bh,0e0h,004h,02ah,0afh,002h,010h,002h	; ab14  ...........*....
	defb 000h,019h,0e0h,00bh,05ah,0afh,001h,061h,0c5h,01eh,01eh,020h,020h,002h,001h,00fh	; ab24  ....Z..a...  ...
	defb 000h,000h,004h,0e0h,004h,02ah,0afh,002h,010h,002h,000h,014h,0e0h,00dh,05ah,0afh	; ab34  .....*........Z.
	defb 001h,067h,0c5h,01fh,01fh,021h,021h,002h,001h,00fh,002h,000h,01ch,0e0h,008h,02ah	; ab44  .g...!!........*
	defb 0afh,002h,00eh,002h,000h,013h,0e0h,00bh,036h,0afh,001h,06dh,0c5h,020h,020h,022h	; ab54  ........6..m.  "
	defb 022h,003h,001h,010h,000h,000h,007h,0e0h,00ch,066h,0afh,002h,010h,000h,000h,016h	; ab64  "........f......
	defb 0e0h,00ch,066h,0afh,003h,026h,000h,000h,01dh,0e0h,008h,005h,0b1h,000h,021h,021h	; ab74  ..f..&........!!
	defb 023h,023h,004h,080h,02dh,004h,000h,01eh,0c0h,008h,04eh,0b1h,000h,031h,000h,000h	; ab84  ##..-.....N..1..
	defb 008h,000h,010h,0e5h,0b0h,000h,031h,002h,000h,016h,000h,010h,0f5h,0b0h,020h,029h	; ab94  ......1....... )
	defb 000h,000h,008h,000h,010h,027h,0b1h,001h,06bh,0d2h,022h,022h,024h,024h,001h,080h	; aba4  .....'..k.""$$..
	defb 02dh,004h,000h,01eh,0c0h,008h,04eh,0b1h,003h,075h,0c6h,04fh,0c5h,06bh,0d2h,023h	; abb4  -.....N..u.O.k.#
	defb 023h,02bh,02bh,003h,080h,007h,000h,000h,01ch,000h,002h,000h,000h,000h,02bh,000h	; abc4  #++...........+.
	defb 000h,013h,000h,011h,008h,0b0h,000h,009h,000h,000h,01bh,0c0h,00eh,000h,000h,001h	; abd4  ................
	defb 063h,0b8h,0ffh,00dh,026h,0ffh,003h,001h,01eh,000h,000h,00bh,040h,010h,072h,0afh	; abe4  c...&.......@.r.
	defb 002h,01eh,002h,000h,01ch,000h,010h,072h,0afh,003h,01dh,002h,000h,012h,0c0h,003h	; abf4  .......r........
	defb 04eh,0afh,003h,054h,0b7h,05ah,0b7h,02dh,0c6h,0ffh,025h,027h,0ffh,004h,001h,01eh	; ac04  N..T.Z.-..%'....
	defb 000h,000h,016h,000h,010h,072h,0afh,002h,01dh,002h,000h,006h,0c0h,003h,04eh,0afh	; ac14  .....r........N.
	defb 003h,01dh,000h,000h,015h,0c0h,003h,04eh,0afh,01ah,028h,000h,000h,015h,000h,00bh	; ac24  .......N..(.....
	defb 041h,0b1h,003h,04eh,0b7h,05ah,0b7h,02dh,0c6h,0ffh,026h,028h,0ffh,003h,001h,01eh	; ac34  A..N.Z.-..&(....
	defb 000h,000h,010h,000h,010h,072h,0afh,002h,01dh,002h,000h,018h,0c0h,003h,04eh,0afh	; ac44  .....r........N.
	defb 012h,029h,001h,000h,005h,000h,005h,027h,0b1h,001h,02dh,0c6h,0ffh,027h,029h,0ffh	; ac54  .).....'..-..').
	defb 002h,001h,01eh,000h,000h,012h,000h,010h,072h,0afh,002h,01dh,000h,000h,016h,0c0h	; ac64  ........r.......
	defb 003h,04eh,0afh,001h,02dh,0c6h,0ffh,028h,02ah,0ffh,003h,001h,01eh,000h,000h,012h	; ac74  .N..-..(*.......
	defb 000h,010h,072h,0afh,002h,01dh,002h,000h,01ch,0c0h,005h,04eh,0afh,010h,02ah,000h	; ac84  ..r........N..*.
	defb 000h,018h,040h,007h,034h,0b1h,003h,04eh,0b7h,05ah,0b7h,02dh,0c6h,0ffh,029h,019h	; ac94  ..@.4..N.Z.-..).
	defb 081h,002h,000h,01ah,000h,000h,019h,000h,007h,0d8h,0afh,000h,02fh,002h,000h,01dh	; aca4  ............/...
	defb 000h,011h,06dh,0b0h,002h,048h,0b7h,05ah,0b7h,024h,024h,0ffh,0ffh,005h,080h,007h	; acb4  ..m..H.Z.$$.....
	defb 000h,000h,018h,000h,002h,000h,000h,001h,00ch,002h,000h,019h,040h,007h,012h,0afh	; acc4  ............@...
	defb 000h,009h,000h,000h,00dh,0c0h,00eh,000h,000h,000h,009h,000h,000h,017h,0c0h,00eh	; acd4  ................
	defb 000h,000h,022h,02ah,000h,000h,006h,040h,010h,034h,0b1h,002h,029h,0c5h,063h,0b8h	; ace4  .."*...@.4..).c.
	defb 0ffh,0ffh,0ffh,06dh,003h,000h,000h,000h,000h,013h,000h,000h,000h,000h,000h,01ch	; acf4  ...m............
	defb 000h,000h,00ch,000h,011h,07eh,0afh,000h,02ch,000h,000h,006h,000h,00fh,038h,0b0h	; ad04  .....~..,.....8.
	defb 000h,0ffh,0ffh,031h,06eh,003h,000h,01ch,000h,000h,013h,000h,005h,07eh,0afh,000h	; ad14  ...1n........~..
	defb 02bh,000h,000h,01bh,0c0h,00ah,0e8h,0afh,000h,02ch,000h,000h,018h,000h,001h,038h	; ad24  +........,.....8
	defb 0b0h,001h,043h,0c5h,0ffh,0ffh,0ffh,06fh,004h,000h,01ch,000h,000h,011h,000h,007h	; ad34  ..C....o........
	defb 07eh,0afh,000h,02ch,000h,000h,005h,000h,002h,038h,0b0h,000h,02ch,000h,000h,019h	; ad44  ~..,.....8..,...
	defb 000h,004h,038h,0b0h,000h,02ch,000h,000h,018h,000h,011h,038h,0b0h,000h,0ffh,032h	; ad54  ..8..,.....8...2
	defb 0ffh,070h,002h,000h,01ch,000h,000h,00ah,000h,006h,07eh,0afh,000h,02ch,000h,000h	; ad64  .p........~..,..
	defb 013h,000h,00ah,038h,0b0h,001h,043h,0c5h,0ffh,0ffh,033h,033h,002h,000h,01ch,000h	; ad74  ...8..C...33....
	defb 000h,014h,000h,007h,07eh,0afh,000h,01ah,000h,000h,003h,000h,008h,0f8h,0afh,000h	; ad84  ....~...........
	defb 02dh,02dh,0ffh,0ffh,003h,000h,00ah,002h,000h,00dh,000h,003h,009h,0c9h,000h,00bh	; ad94  --..............
	defb 000h,000h,01ah,000h,006h,009h,0afh,024h,029h,001h,000h,014h,000h,009h,027h,0b1h	; ada4  .......$).....'.
	defb 002h,0a1h,0c6h,043h,0c5h,0ffh,0ffh,02fh,02fh,002h,000h,00ah,002h,000h,009h,000h	; adb4  ...C...//.......
	defb 003h,018h,0c9h,000h,00bh,000h,000h,013h,000h,00ah,009h,0afh,002h,0b0h,0c6h,043h	; adc4  ...............C
	defb 0c5h,030h,030h,034h,034h,000h,000h,033h,033h,036h,036h,000h,001h,036h,0c5h,0ffh	; add4  .0044..3366..6..
	defb 0ffh,0ffh,0ffh,002h,000h,000h,000h,000h,00fh,000h,000h,000h,000h,000h,030h,000h	; ade4  ..............0.
	defb 000h,007h,000h,00dh,095h,0b0h,000h,034h,034h,038h,038h,002h,000h,01ch,000h,000h	; adf4  .......4488.....
	defb 01ah,000h,007h,07eh,0afh,000h,01ch,000h,000h,010h,000h,009h,07eh,0afh,000h,0ffh	; ae04  ...~........~...
	defb 0feh,0ffh,0ffh,003h,000h,000h,000h,000h,00fh,000h,000h,000h,000h,001h,00ah,002h	; ae14  ................
	defb 000h,016h,000h,005h,035h,0cfh,002h,00bh,000h,000h,00ch,000h,00ch,009h,0afh,000h	; ae24  ....5...........
	defb 036h,036h,03bh,03bh,002h,080h,02dh,004h,000h,01eh,0c0h,00eh,04eh,0b1h,000h,031h	; ae34  66;;..-.....N..1
	defb 000h,000h,008h,000h,010h,028h,0b0h,001h,06bh,0d2h,0ffh,002h,0ffh,0ffh,004h,000h	; ae44  .....(..k.......
	defb 000h,005h,000h,002h,0c0h,003h,000h,000h,000h,007h,000h,000h,002h,000h,002h,000h	; ae54  ................
	defb 000h,000h,030h,000h,000h,006h,000h,010h,095h,0b0h,01ch,028h,000h,000h,017h,080h	; ae64  ..0........(....
	defb 005h,041h,0b1h,000h,0ffh,0ffh,0feh,0feh,003h,000h,000h,000h,000h,010h,000h,000h	; ae74  .A..............
	defb 000h,000h,001h,00ah,002h,000h,018h,000h,005h,03bh,0cfh,002h,00bh,000h,000h,00ch	; ae84  .........;......
	defb 000h,00ch,009h,0afh,000h,038h,038h,03ch,03ch,003h,080h,007h,000h,000h,001h,000h	; ae94  .....88<<.......
	defb 006h,000h,000h,001h,00fh,002h,000h,01ch,0c0h,00ch,02ah,0afh,002h,00eh,002h,000h	; aea4  ..........*.....
	defb 010h,0c0h,00eh,036h,0afh,001h,063h,0b8h,03bh,03bh,0ffh,0ffh,002h,000h,000h,000h	; aeb4  ...6..c.;;......
	defb 000h,001h,0c0h,00ch,000h,000h,000h,025h,000h,000h,01ah,0c0h,008h,041h,0b1h,001h	; aec4  .......%.....A..
	defb 05fh,0c7h,0ffh,0ffh,0ffh,0ffh,005h,000h,000h,000h,000h,004h,0e0h,00eh,000h,000h	; aed4  _...............
	defb 000h,034h,000h,000h,008h,0e0h,004h,000h,000h,000h,035h,000h,000h,014h,000h,005h	; aee4  .4........5.....
	defb 000h,000h,000h,032h,000h,000h,016h,0c0h,007h,038h,0b0h,000h,032h,001h,000h,01ah	; aef4  ...2.....8..2...
	defb 0c0h,007h,038h,0b0h,000h	; af04

; ----------------------------------------------------------------------
; DATOS guiones: Los guiones: tamano, lo que lanzan, rutina, posturas y
;   tramos; y las puertas del idolo
;   0xaf09..0xb198  (655 bytes)
DATA_guiones:
	defb 006h,000h,007h,000h,007h,07eh,0ceh,00ah,008h,00ah,000h,001h,002h,003h,0c4h,0cfh	; af09  .....~..........
	defb 010h,018h,0a2h,0afh,012h,00ah,000h,001h,002h,003h,0f2h,0cfh,010h,018h,087h,0afh	; af19  ................
	defb 013h,00ah,000h,001h,002h,003h,012h,0d0h,010h,018h,0abh,0afh,015h,007h,000h,001h	; af29  ................
	defb 002h,003h,0f2h,0cfh,010h,018h,0b4h,0afh,014h,00fh,000h,001h,002h,003h,01eh,0d0h	; af39  ................
	defb 010h,018h,0cfh,0afh,017h,00ah,000h,001h,002h,003h,0f2h,0cfh,010h,018h,087h,0afh	; af49  ................
	defb 01fh,00ah,000h,001h,002h,003h,024h,0d0h,010h,018h,090h,0afh,016h,005h,000h,001h	; af59  ......$.........
	defb 002h,003h,04eh,0d0h,010h,018h,090h,0afh,016h,00fh,000h,001h,002h,003h,02eh,0d0h	; af69  ..N.............
	defb 010h,018h,099h,0afh,020h,002h,000h,003h,000h,003h,028h,0d2h,010h,008h,000h,000h	; af79  .... .....(.....
	defb 003h,004h,007h,0fbh,0d0h,007h,007h,000h,000h,000h,001h,001h,02eh,0d1h,007h,007h	; af89  ................
	defb 000h,000h,000h,000h,000h,050h,0d1h,008h,008h,000h,000h,000h,000h,000h,0bfh,0d0h	; af99  .....P..........
	defb 006h,006h,000h,000h,000h,001h,001h,018h,0d1h,00ch,003h,000h,000h,000h,001h,001h	; afa9  ................
	defb 0fbh,0d0h,004h,003h,002h,000h,003h,000h,003h,0bdh,0afh,014h,010h,002h,000h,001h	; afb9  ................
	defb 000h,001h,0c6h,0afh,010h,018h,002h,000h,003h,000h,003h,027h,0d1h,008h,00ah,002h	; afc9  ...........'....
	defb 000h,001h,002h,003h,05dh,0d1h,00eh,010h,010h,040h,000h,010h,0c0h,000h,0ffh,002h	; afd9  ....]....@......
	defb 000h,001h,002h,003h,05dh,0d1h,00eh,010h,01ch,0c0h,000h,01ch,040h,000h,0ffh,002h	; afe9  ....].......@...
	defb 000h,001h,002h,003h,05dh,0d1h,00eh,010h,018h,040h,000h,018h,0c0h,000h,0ffh,002h	; aff9  ....]....@......
	defb 000h,001h,002h,003h,05dh,0d1h,00eh,010h,024h,040h,000h,024h,0c0h,000h,0ffh,002h	; b009  ....]...$@.$....
	defb 000h,001h,002h,003h,05dh,0d1h,00eh,010h,020h,0c0h,000h,020h,040h,000h,0ffh,002h	; b019  ....]... .. @...
	defb 000h,001h,002h,003h,069h,0d1h,020h,010h,03ch,040h,000h,03ch,0c0h,000h,0ffh,002h	; b029  ....i. .<@.<....
	defb 000h,001h,000h,001h,05dh,0d1h,00ah,010h,064h,000h,000h,0ffh,002h,000h,001h,002h	; b039  ....]...d.......
	defb 003h,05dh,0d1h,00ch,00ch,00ch,040h,000h,010h,020h,0c0h,020h,040h,000h,010h,020h	; b049  .]....@.. . @.. 
	defb 040h,00ch,040h,000h,00ch,0c0h,000h,010h,0e0h,0c0h,020h,0c0h,000h,010h,0e0h,040h	; b059  @.@....... ....@
	defb 00ch,0c0h,000h,0ffh,002h,000h,001h,002h,003h,05dh,0d1h,00ch,00ch,020h,0c0h,000h	; b069  .........]... ..
	defb 00ch,0e0h,0c0h,014h,0c0h,000h,00ch,0e0h,040h,010h,0c0h,000h,010h,040h,000h,00ch	; b079  ........@....@..
	defb 020h,0c0h,014h,040h,000h,00ch,020h,040h,020h,040h,000h,0ffh,002h,000h,001h,002h	; b089   ..@.. @ @......
	defb 003h,05dh,0d1h,00ch,00ch,010h,040h,000h,00ch,020h,0c0h,010h,040h,000h,00ch,020h	; b099  .]....@.. ..@.. 
	defb 040h,010h,040h,000h,010h,0c0h,000h,00ch,0e0h,0c0h,010h,0c0h,000h,00ch,0e0h,040h	; b0a9  @.@............@
	defb 010h,0c0h,000h,0ffh,002h,000h,001h,002h,003h,05dh,0d1h,00ch,00ch,004h,040h,000h	; b0b9  .........]....@.
	defb 006h,020h,0c0h,006h,040h,000h,006h,020h,040h,004h,040h,000h,004h,0c0h,000h,006h	; b0c9  . ..@.. @.@.....
	defb 0e0h,0c0h,006h,0c0h,000h,006h,0e0h,040h,004h,0c0h,000h,0ffh,002h,000h,001h,002h	; b0d9  .......@........
	defb 003h,069h,0d1h,020h,010h,038h,040h,000h,038h,0c0h,000h,0ffh,002h,000h,001h,002h	; b0e9  .i. .8@.8.......
	defb 003h,069h,0d1h,020h,010h,038h,0c0h,000h,038h,040h,000h,0ffh,001h,000h,001h,002h	; b0f9  .i. .8..8@......
	defb 003h,05dh,0d1h,010h,018h,00ch,081h,0c0h,00ch,081h,040h,00ch,081h,0c0h,00ch,081h	; b109  .]........@.....
	defb 040h,00ch,07fh,0c0h,00ch,07fh,040h,00ch,07fh,0c0h,00ch,07fh,040h,0ffh,0ffh,000h	; b119  @.....@.....@...
	defb 000h,000h,000h,0a8h,0d1h,008h,00ah,064h,000h,000h,0ffh,0ffh,000h,000h,000h,000h	; b129  .......d........
	defb 0bah,0d1h,008h,00ah,064h,000h,000h,0ffh,005h,000h,003h,000h,003h,0cch,0d1h,00ch	; b139  ....d...........
	defb 00ch,064h,000h,000h,0ffh,002h,000h,003h,004h,007h,0abh,0d2h,010h,01ah,010h,0c0h	; b149  .d..............
	defb 000h,010h,040h,000h,0ffh,002h,000h,003h,004h,007h,0abh,0d2h,010h,01ah,010h,040h	; b159  ..@............@
	defb 000h,010h,0c0h,000h,0ffh,039h,000h,000h,000h,000h,0c0h,003h,026h,000h,000h,000h	; b169  .....9......&...
	defb 01dh,0c0h,003h,017h,000h,011h,000h,01dh,0c0h,00eh,010h,000h,000h,000h,000h,0c0h	; b179  ................
	defb 00eh,008h,000h,011h,000h,000h,0c0h,004h,000h,000h,000h,000h,000h,0c0h,00eh	; b189  ...............

; ======================================================================
; CODIGO 0xb198..0xb77c  (1508 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  La partida  =====
; ----------------------------------------------------------------------
empieza_sala:		; Monta la sala y entra en la partida
	call carga_sala		;b198   ; todo a cero y la sala nueva
vuelta:		; Una vuelta del juego
	call lee_mando_o_grabacion		;b19b   ; el mando
	call gasta_comida		;b19e   ; la comida y la bebida
	call elige_arma		;b1a1   ; las armas
	call rutinas_sala		;b1a4   ; lo propio de la sala
	call jugador		;b1a7   ; el jugador, segun lo que este haciendo
	call mueve_fichas		;b1aa   ; los demas
	call mira_salidas		;b1ad   ; pasar de sala
	call dibuja_fichas		;b1b0   ; recorre la lista
	call pausa_y_abandono		;b1b3   ; STOP para la partida hasta volver a pulsarlo
	call freno		;b1b6   ; pierde tiempo si hay pocas fichas
	ld a,(0e005h)		;b1b9   ; ha salido del titulo?
	or a			;b1bc
	ret nz			;b1bd
	jr vuelta		;b1be   ; otra vuelta
jugador:		; El jugador, segun lo que este haciendo
	ld hl,0e01ah		;b1c0   ; como esta el jugador
	bit 1,(hl)		;b1c3   ; ante el idolo no se mueve
	ret nz			;b1c5
	bit 7,(hl)		;b1c6   ; lo lleva el buitre
	jr z,jugador_libre		;b1c8   ; nadie lo sujeta
quita_pertiga:		; Marca la pertiga para borrarla
	ld ix,0e100h		;b1ca   ; la ficha de la pertiga
	bit 7,(ix+000h)		;b1ce   ; no hay pertiga
	ret z			;b1d2
	set 4,(ix+000h)		;b1d3   ; la quita
	ret			;b1d7
jugador_libre:		; Nadie lo sujeta: agua, caidas, armas y movimiento
	ld ix,0e074h		;b1d8   ; la ficha del jugador
	bit 5,(hl)		;b1dc   ; cogido por la planta
	jp nz,agarrado		;b1de   ; lo llevan cogido
	bit 2,(ix+001h)		;b1e1   ; hundiendose?
	jp nz,cae_al_agua		;b1e5   ; se hunde
	bit 0,(ix+001h)		;b1e8   ; clavado?
	jp nz,muere_pincho		;b1ec   ; se queda clavado
	call mira_suelo		;b1ef   ; bordes de la pantalla y suelo bajo los pies
	ld (0e00fh),a		;b1f2   ; guarda la loseta que pisa
	cp 08ah		;b1f5   ; agua
	jp z,cae_al_agua		;b1f7   ; se hunde
	cp 089h		;b1fa   ; pinchos
	jp z,muere_pincho		;b1fc   ; se queda clavado
	call mira_paredes		;b1ff   ; paredes a los lados, segun la tabla 0xA5AF
	bit 1,(ix+001h)		;b202   ; muerto?
	jp nz,muerto_cayendo		;b206   ; muerto en el aire
	ld hl,0e01ah		;b209   ; como esta el jugador
	bit 4,(hl)		;b20c   ; mareado
	jp nz,mareado		;b20e   ; no puede moverse hasta que se le pase
	call carga_arma		;b211   ; con el disparo apretado sube la fuerza
	bit 1,(ix+011h)		;b214   ; con la pertiga?
	jp nz,rut_pertiga		;b218   ; el salto con pertiga
	bit 2,(ix+011h)		;b21b   ; lanza?
	jp nz,lanza_arma		;b21f   ; acaba de lanzar
	call mira_salto		;b222   ; con arriba, salta
	bit 3,(ix+011h)		;b225   ; salta?
	jp nz,salta		;b229   ; el salto corto
	bit 6,(ix+011h)		;b22c   ; pisa algo?
	jr z,en_el_aire		;b230   ; sin suelo debajo
	res 0,(ix+011h)		;b232   ; quita: por el aire
	ld a,(0e000h)		;b236   ; el mando: arriba, abajo, izquierda, derecha y disparo
	bit 3,a		;b239   ; derecha
	jp nz,anda_derecha		;b23b   ; anda hacia la derecha
	bit 2,a		;b23e   ; izquierda
	jp nz,anda_izquierda		;b240   ; anda hacia la izquierda
	jp se_para		;b243   ; se queda quieto
en_el_aire:		; Sin suelo debajo: cae
	bit 0,(ix+011h)		;b246   ; por el aire?
	jr nz,vuela_pertiga		;b24a   ; por el aire despues de saltar con la pertiga
	bit 6,(ix+001h)		;b24c   ; abajo del todo?
	ret nz			;b250
	ld hl,0a56ah		;b251   ; la postura de caer
	bit 7,(ix+013h)		;b254   ; hacia la izquierda?
	jr z,en_el_aire_1		;b258
	ld hl,0a597h		;b25a   ; hacia la izquierda
en_el_aire_1:
	call lee_postura		;b25d   ; de la tabla HL
	call anima_una		;b260   ; postura siguiente, de C a B, cada E pasos
	ret nc			;b263   ; aun no cambia de postura
	ld a,(ix+011h)		;b264   ; suelo, paredes y salto
	or (ix+001h)		;b267   ; que bordes toca
	bit 7,(ix+013h)		;b26a   ; hacia la izquierda?
	jr nz,en_el_aire_2		;b26e   ; hacia donde mira
	bit 5,a		;b270
	jr z,en_el_aire_3		;b272
	ld (ix+013h),001h		;b274   ; algo hacia la derecha
	jr en_el_aire_3		;b278
en_el_aire_2:
	bit 4,a		;b27a   ; algo a la izquierda
	jr z,en_el_aire_3		;b27c
	ld (ix+013h),0ffh		;b27e   ; algo hacia la izquierda
en_el_aire_3:
	jp avanza		;b282   ; suma las dos velocidades a la posicion
vuela_pertiga:		; Por el aire despues de saltar con la pertiga
	call pose_salto		;b285   ; la postura del salto
	bit 7,(ix+001h)		;b288   ; da en el techo
	jr z,vuela_pertiga_1		;b28c
	ld (ix+014h),07fh		;b28e   ; cae deprisa
vuela_pertiga_1:
	bit 7,(ix+013h)		;b292   ; hacia donde va
	jr nz,vuela_pertiga_2		;b296
	bit 5,(ix+011h)		;b298   ; pared a la derecha?
	jr nz,vuela_pertiga_5		;b29c
	bit 5,(ix+001h)		;b29e   ; a la derecha del todo?
	ret nz			;b2a2
	jr vuela_pertiga_3		;b2a3
vuela_pertiga_2:
	bit 4,(ix+011h)		;b2a5   ; pared a la izquierda?
	jr nz,vuela_pertiga_5		;b2a9
	bit 4,(ix+001h)		;b2ab   ; a la izquierda del todo?
	ret nz			;b2af
vuela_pertiga_3:
	call avanza_doble		;b2b0   ; avanza de lado
	ld a,(ix+014h)		;b2b3   ; velocidad en Y
	bit 7,a		;b2b6
	jr z,vuela_pertiga_4		;b2b8
	add a,003h		;b2ba   ; la velocidad baja poco a poco
	ld (ix+014h),a		;b2bc   ; velocidad en Y
	ret			;b2bf
vuela_pertiga_4:
	ld (ix+014h),07fh		;b2c0   ; velocidad en Y
	ret			;b2c4
vuela_pertiga_5:
	res 0,(ix+011h)		;b2c5   ; ha dado en una pared
	ret			;b2c9
pose_salto:		; La postura del salto
	ld hl,0a55dh		;b2ca
	bit 7,(ix+013h)		;b2cd   ; hacia la izquierda?
	jr z,pose_salto_1		;b2d1
	ld hl,0a58ah		;b2d3
pose_salto_1:
	bit 7,(ix+014h)		;b2d6   ; sube o baja?
	jr z,pose_salto_2		;b2da
	dec hl			;b2dc   ; una postura antes
pose_salto_2:
	ld a,(hl)			;b2dd   ; la postura
	ld (ix+010h),a		;b2de   ; postura
	ret			;b2e1
muere_pincho:		; Se queda clavado: 20 pasos y una vida menos
	bit 0,(ix+001h)		;b2e2   ; clavado?
	jr nz,muere_pincho_2		;b2e6
	call clava_jugador		;b2e8   ; el jugador muere clavado
	ld e,001h		;b2eb
	bit 7,(ix+013h)		;b2ed   ; hacia la izquierda?
	jr z,muere_pincho_1		;b2f1
	ld e,0ffh		;b2f3
muere_pincho_1:
	ld a,(ix+00ch)		;b2f5   ; una columna mas adentro
	add a,e			;b2f8
	ld (ix+00ch),a		;b2f9   ; X, en losetas
	ld (ix+00bh),000h		;b2fc   ; X, fraccion
	ld (ix+002h),014h		;b300   ; veinte pasos
muere_pincho_2:
	ld hl,0a57eh		;b304
	call lee_postura		;b307   ; de la tabla HL
	call anima_una		;b30a   ; postura siguiente, de C a B, cada E pasos
	ret nc			;b30d
	dec (ix+002h)		;b30e   ; un paso menos
	jp z,pierde_vida		;b311   ; una vida menos
	ret			;b314
cae_al_agua:		; Se hunde
	bit 2,(ix+001h)		;b315   ; hundiendose?
	jr nz,cae_al_agua_1		;b319
	inc (ix+00eh)		;b31b   ; dos filas mas abajo
	inc (ix+00eh)		;b31e   ; Y, en losetas
	set 2,(ix+001h)		;b321   ; marca: hundiendose
	call busca_hueco		;b325   ; una ficha para las gotas
	jr c,cae_al_agua_1		;b328
	call sitio_jugador		;b32a   ; DE y HL, la posicion del jugador
	inc d			;b32d
	dec h			;b32e
	ld b,008h		;b32f   ; tipo 8
	ld c,000h		;b331
	xor a			;b333
	call ficha_con_datos		;b334   ; llena una ficha
cae_al_agua_1:
	ld ix,0e074h		;b337   ; la ficha del jugador
	ld hl,0a56fh		;b33b   ; la postura de hundirse
	bit 7,(ix+013h)		;b33e   ; hacia la izquierda?
	jr z,cae_al_agua_2		;b342
	ld hl,0a59ch		;b344
cae_al_agua_2:
	call lee_postura		;b347   ; de la tabla HL
	call anima_una		;b34a   ; postura siguiente, de C a B, cada E pasos
	jr nc,cae_al_agua_3		;b34d
	or a			;b34f
	jr nz,cae_al_agua_4		;b350
cae_al_agua_3:
	call mira_suelo		;b352   ; bordes de la pantalla y suelo bajo los pies
	cp 08ah		;b355   ; sigue en el agua?
	ret nz			;b357
	bit 0,(ix+015h)		;b358   ; cuenta de la postura
	ret z			;b35c
	inc (ix+00eh)		;b35d   ; una fila mas abajo
	ret			;b360
cae_al_agua_4:
	ld a,008h		;b361   ; las gotas
	call busca_tipo		;b363   ; IY, la primera ficha del tipo A
	jp c,pierde_vida		;b366   ; una vida menos
	set 4,(iy+000h)		;b369   ; quita las gotas
	jp pierde_vida		;b36d   ; una vida menos
agarrado:		; Lo llevan cogido
	ld hl,0a579h		;b370
	bit 7,(ix+013h)		;b373   ; hacia la izquierda?
	jr z,agarrado_1		;b377
	ld hl,0a5a6h		;b379
agarrado_1:
	call lee_postura		;b37c   ; de la tabla HL
	jp anima_una		;b37f   ; postura siguiente, de C a B, cada E pasos
anda_derecha:		; Anda hacia la derecha
	ld a,(ix+002h)		;b382   ; cuenta o rumbo
	cp 00ah		;b385   ; diez pasos seguidos como mucho
	jr z,anda_derecha_1		;b387
	inc a			;b389   ; un paso mas de carrerilla
	ld (ix+002h),a		;b38a   ; cuenta o rumbo
anda_derecha_1:
	ld hl,0a556h		;b38d   ; ritmo, posturas y velocidades de cada movimiento del jugador
	call lee_postura		;b390   ; de la tabla HL
	call anima_una		;b393   ; postura siguiente, de C a B, cada E pasos
	ret nc			;b396
	ld a,(ix+001h)		;b397   ; que bordes toca
	or (ix+011h)		;b39a   ; suelo, paredes y salto
	bit 5,a		;b39d   ; una pared
	ret nz			;b39f
	inc (ix+00ch)		;b3a0   ; una columna mas
	scf			;b3a3   ; acarreo: ha avanzado
	ret			;b3a4
anda_izquierda:		; Anda hacia la izquierda
	ld a,(ix+002h)		;b3a5   ; cuenta o rumbo
	cp 00ah		;b3a8
	jr z,anda_izquierda_1		;b3aa
	inc a			;b3ac
	ld (ix+002h),a		;b3ad   ; cuenta o rumbo
anda_izquierda_1:
	ld hl,0a583h		;b3b0
	call lee_postura		;b3b3   ; de la tabla HL
	call anima_una		;b3b6   ; postura siguiente, de C a B, cada E pasos
	ret nc			;b3b9
	ld a,(ix+001h)		;b3ba   ; que bordes toca
	or (ix+011h)		;b3bd   ; suelo, paredes y salto
	bit 4,a		;b3c0   ; una pared
	ret nz			;b3c2
	dec (ix+00ch)		;b3c3   ; una columna menos
	scf			;b3c6   ; acarreo: ha avanzado
	ret			;b3c7
salta:		; El salto corto
	bit 3,(ix+001h)		;b3c8   ; saltando?
	jr nz,salta_5		;b3cc
	ld a,(ix+002h)		;b3ce   ; lleva carrerilla?
	or a			;b3d1
	jr nz,salta_2		;b3d2
salta_1:
	xor a			;b3d4
	ld (ix+002h),a		;b3d5   ; cuenta o rumbo
	res 3,(ix+011h)		;b3d8   ; deja de saltar
	ret			;b3dc
salta_2:
	dec a			;b3dd   ; se gasta la carrerilla
	ld (ix+002h),a		;b3de   ; cuenta o rumbo
	ld a,(ix+011h)		;b3e1   ; suelo, paredes y salto
	or (ix+001h)		;b3e4   ; que bordes toca
	bit 7,a		;b3e7   ; da en el techo
	jr nz,salta_1		;b3e9
	bit 7,(ix+013h)		;b3eb   ; hacia la izquierda?
	jr nz,salta_3		;b3ef
	ld a,(ix+011h)		;b3f1   ; suelo, paredes y salto
	or (ix+001h)		;b3f4   ; que bordes toca
	bit 5,a		;b3f7   ; da en la pared
	jr nz,salta_1		;b3f9
	ld hl,0a55bh		;b3fb
	jr salta_4		;b3fe
salta_3:
	ld a,(ix+011h)		;b400   ; suelo, paredes y salto
	or (ix+001h)		;b403   ; que bordes toca
	bit 4,a		;b406
	jr nz,salta_1		;b408
	ld hl,0a588h		;b40a
salta_4:
	call lee_postura		;b40d   ; de la tabla HL
	ld (ix+010h),c		;b410   ; postura
	call avanza		;b413   ; suma las dos velocidades a la posicion
	jp pose_salto		;b416   ; la postura del salto
salta_5:
	dec (ix+012h)		;b419   ; ocho pasos en el sitio
	ret nz			;b41c
	res 3,(ix+001h)		;b41d   ; ya puede moverse
	res 3,(ix+011h)		;b421   ; quita: salta
	ret			;b425
lanza_arma:		; Acaba de lanzar
	ld hl,0a565h		;b426
	bit 7,(ix+013h)		;b429   ; hacia la izquierda?
	jr z,lanza_arma_1		;b42d
	ld hl,0a592h		;b42f
lanza_arma_1:
	call lee_postura		;b432   ; de la tabla HL
	call anima_una		;b435   ; postura siguiente, de C a B, cada E pasos
	ret nc			;b438
	or a			;b439
	ret z			;b43a
	ld (ix+010h),a		;b43b   ; postura
	res 2,(ix+011h)		;b43e   ; ya ha lanzado
	res 3,(ix+001h)		;b442   ; quita: saltando
	call crea_arma		;b446   ; crea el arma
	xor a			;b449   ; la fuerza, a cero
	ld (0e01ch),a		;b44a   ; guarda la fuerza del disparo
	ret			;b44d
mira_salto:		; Con arriba, salta; con abajo, se agacha
	bit 3,(ix+011h)		;b44e   ; salta?
	ret nz			;b452
	ld a,(0e000h)		;b453   ; el mando: arriba, abajo, izquierda, derecha y disparo
	bit 0,a		;b456   ; arriba?
	jr z,mira_salto_4		;b458
	bit 6,(ix+011h)		;b45a   ; hay que pisar suelo
	ret z			;b45e
	ld hl,0a55bh		;b45f   ; la postura de saltar
	bit 7,(ix+013h)		;b462   ; hacia la izquierda?
	jr z,mira_salto_1		;b466
	ld hl,0a588h		;b468
mira_salto_1:
	call lee_postura		;b46b   ; de la tabla HL
	set 3,(ix+011h)		;b46e   ; salta
	call anima_una		;b472   ; postura siguiente, de C a B, cada E pasos
	ld a,(ix+002h)		;b475   ; con carrerilla, salto largo
	or a			;b478
	jr z,mira_salto_2		;b479
	ld hl,09b26h		;b47b   ; su sonido
	jp pon_efecto		;b47e   ; efecto en el canal que este libre
mira_salto_2:
	ld a,(ix+00eh)		;b481   ; sin ella, da un salto en el sitio
	sub 002h		;b484
	ret c			;b486
	ld c,001h		;b487
	bit 7,(ix+013h)		;b489   ; hacia la izquierda?
	jr z,mira_salto_3		;b48d
	ld c,0ffh		;b48f
mira_salto_3:
	ld (ix+013h),c		;b491   ; mira hacia donde iba
	set 3,(ix+001h)		;b494   ; en el sitio
	ld (ix+012h),008h		;b498   ; ocho pasos
	dec (ix+00eh)		;b49c   ; dos filas mas arriba
	dec (ix+00eh)		;b49f   ; Y, en losetas
	ld hl,09b6dh		;b4a2
	jp pon_efecto		;b4a5   ; efecto en el canal que este libre
mira_salto_4:
	bit 1,a		;b4a8   ; abajo?
	ret z			;b4aa
	bit 6,(ix+011h)		;b4ab   ; suelo debajo?
	ret z			;b4af
	ld hl,0a560h		;b4b0   ; la postura de agacharse
	bit 7,(ix+013h)		;b4b3   ; hacia la izquierda?
	jr z,mira_salto_5		;b4b7
	ld hl,0a58dh		;b4b9
mira_salto_5:
	call lee_postura		;b4bc   ; de la tabla HL
	jp anima_una		;b4bf   ; postura siguiente, de C a B, cada E pasos
se_para:		; Se queda quieto
	bit 6,(ix+009h)		;b4c2
	ld (ix+00dh),0c0h		;b4c6   ; Y, fraccion
	ld a,(0e000h)		;b4ca   ; el mando: arriba, abajo, izquierda, derecha y disparo
	and 00fh		;b4cd   ; se mueve?
	ret nz			;b4cf
	xor a			;b4d0   ; pierde la carrerilla
	ld (ix+002h),a		;b4d1   ; cuenta o rumbo
	bit 7,(ix+013h)		;b4d4   ; hacia donde mira
	ld hl,0a557h		;b4d8
	jr z,se_para_1		;b4db
	ld hl,0a584h		;b4dd
se_para_1:
	ld a,(hl)			;b4e0   ; la postura de quieto
	ld (ix+010h),a		;b4e1   ; postura
	ret			;b4e4
lee_postura:		; De la tabla HL: ritmo, primera postura, ultima y velocidades
	ld e,(hl)			;b4e5   ; el ritmo
	inc hl			;b4e6
	ld c,(hl)			;b4e7   ; la primera postura
	inc hl			;b4e8
	ld b,(hl)			;b4e9   ; la ultima
	inc hl			;b4ea
	ld a,(hl)			;b4eb   ; velocidad en X; un 0 no la cambia
	or a			;b4ec
	jr z,lee_postura_1		;b4ed
	ld (ix+013h),a		;b4ef   ; velocidad en X
lee_postura_1:
	inc hl			;b4f2
	ld a,(hl)			;b4f3   ; velocidad en Y
	or a			;b4f4
	ret z			;b4f5
	ld (ix+014h),a		;b4f6   ; velocidad en Y
	ret			;b4f9
pierde_vida:		; Una vida menos. OPERA cambia aqui de donde se leen
	call borra_vida		;b4fa   ; borra una vida del marcador
	ld a,(0e008h)		;b4fd   ; el truco OPERA pone un 0 en 0xB4FF: lee la direccion 8 de la BIOS
	dec a			;b500
	ld (0e008h),a		;b501   ; guarda las vidas
	cp 0ffh		;b504   ; no quedaba ninguna
	jp z,a_empezar		;b506   ; el titulo y la partida
	ld a,03ch		;b509   ; comida y bebida, llenas
	ld (0e013h),a		;b50b   ; guarda los viveres
	ld (0e014h),a		;b50e   ; guarda el agua
	ld ix,0e074h		;b511   ; la ficha del jugador
	ld (ix+011h),000h		;b515   ; suelo, paredes y salto
	ld (ix+001h),000h		;b519   ; que bordes toca
	ld (ix+010h),022h		;b51d   ; la postura de reaparecer
	call dibuja_fichas		;b521   ; recorre la lista
	call vuelve_a_la_entrada		;b524   ; en el sitio por donde entro
	xor a			;b527
	ld (0e01ah),a		;b528   ; guarda como esta el jugador
	ld (0e00fh),a		;b52b   ; guarda la loseta que pisa
	jp quita_plataforma		;b52e   ; borra la plataforma
muerto_cayendo:		; Muerto en el aire: sigue cayendo
	bit 6,(ix+011h)		;b531   ; ha llegado al suelo?
	jr nz,muerto_cayendo_1		;b535
	ld (ix+014h),07fh		;b537   ; velocidad en Y
	jp avanza		;b53b   ; suma las dos velocidades a la posicion
muerto_cayendo_1:
	ld hl,0a56fh		;b53e
	bit 7,(ix+013h)		;b541   ; hacia la izquierda?
	jr z,muerto_cayendo_2		;b545
	ld hl,0a59ch		;b547
muerto_cayendo_2:
	call lee_postura		;b54a   ; de la tabla HL
	call anima_una		;b54d   ; hasta la ultima postura
	ret nc			;b550
	or a			;b551
	jp nz,pierde_vida		;b552   ; una vida menos
	ret			;b555
mareado:		; No puede moverse hasta que se le pase
	bit 6,(ix+011h)		;b556   ; suelo debajo?
	jr nz,mareado_1		;b55a
	ld (ix+014h),07fh		;b55c   ; velocidad en Y
	jp avanza		;b560   ; suma las dos velocidades a la posicion
mareado_1:
	ld hl,0a574h		;b563
	bit 7,(ix+013h)		;b566   ; hacia la izquierda?
	jr z,mareado_2		;b56a
	ld hl,0a5a1h		;b56c
mareado_2:
	call lee_postura		;b56f   ; de la tabla HL
	call anima_una		;b572   ; postura siguiente, de C a B, cada E pasos
	ret nc			;b575
	dec (ix+002h)		;b576   ; un paso menos mareado
	ret nz			;b579
	ld hl,0e01ah		;b57a   ; como esta el jugador
	res 4,(hl)		;b57d   ; ya puede moverse
	ret			;b57f
carga_arma:		; Con el disparo apretado sube la fuerza; al soltarlo, lanza
	bit 1,(ix+011h)		;b580   ; con la pertiga?
	ret nz			;b584
	bit 2,(ix+011h)		;b585   ; lanza?
	ret nz			;b589
	ld a,(0e000h)		;b58a   ; el mando: arriba, abajo, izquierda, derecha y disparo
	bit 4,a		;b58d   ; disparo?
	jr z,sube_fuerza_1		;b58f
	ld a,(0e018h)		;b591   ; el arma elegida; en los bits altos, cuales estan en el aire
	bit 2,a		;b594   ; el arma 4 es la pertiga
	jr z,sube_fuerza		;b596   ; dos puntos mas de fuerza, hasta 60
	set 1,(ix+011h)		;b598   ; con la pertiga
	jr planta_pertiga		;b59c   ; clava la pertiga en el suelo
sube_fuerza:		; Dos puntos mas de fuerza, hasta 60
	ld a,(0e01ch)		;b59e   ; la fuerza del disparo
	or a			;b5a1
	call z,fuerza_a_cero		;b5a2   ; la barra de la fuerza, a cero
	ld a,(0e01ch)		;b5a5   ; la fuerza que lleva
	cp 03ch		;b5a8   ; la fuerza llega a 60
	ret nc			;b5aa
	inc a			;b5ab
	inc a			;b5ac
	ld (0e01ch),a		;b5ad   ; guarda la fuerza del disparo
	jp barra_fuerza		;b5b0   ; pinta la barra
sube_fuerza_1:
	ld a,(0e01ch)		;b5b3   ; la fuerza del disparo
	or a			;b5b6
	ret z			;b5b7
	ld a,(ix+011h)		;b5b8   ; la ha soltado
	and 0f1h		;b5bb
	or 004h		;b5bd   ; lanza
	ld (ix+011h),a		;b5bf   ; suelo, paredes y salto
	ld hl,0a566h		;b5c2
	bit 7,(ix+013h)		;b5c5   ; hacia la izquierda?
	jr z,sube_fuerza_2		;b5c9
	ld hl,0a593h		;b5cb   ; a la izquierda, la otra postura
sube_fuerza_2:
	ld a,(hl)			;b5ce
	ld (ix+010h),a		;b5cf   ; postura
	ret			;b5d2
planta_pertiga:		; Clava la pertiga en el suelo
	ld hl,0a5beh		;b5d3   ; el recorrido hacia la derecha
	ld (0e068h),hl		;b5d6   ; guarda el recorrido del salto con pertiga
	call lee_sitio		;b5d9   ; DE y HL, la posicion de la ficha
	ld c,007h		;b5dc   ; a la izquierda, la postura 7
	ld a,0fch		;b5de   ; cuatro columnas atras
	jr nz,planta_pertiga_1		;b5e0
	ld bc,0a5c3h		;b5e2
	ld (0e068h),bc		;b5e5   ; guarda el recorrido del salto con pertiga
	ld c,000h		;b5e9
	ld a,001h		;b5eb
planta_pertiga_1:
	push af			;b5ed
	add a,d			;b5ee
	ld d,a			;b5ef
	push bc			;b5f0
	ld bc,00240h		;b5f1   ; dieciocho puntos mas abajo
	add hl,bc			;b5f4
	pop bc			;b5f5
	ld b,004h		;b5f6   ; tipo 4: la pertiga
	pop af			;b5f8
	bit 6,(ix+011h)		;b5f9   ; con suelo?
	jr z,planta_pertiga_2		;b5fd
	push ix		;b5ff
	ld ix,0e100h		;b601   ; la ficha de la pertiga
	call ficha_con_datos		;b605   ; llena una ficha
	ld a,004h		;b608   ; se dibuja la primera de las cuatro
	call mete_en_lista		;b60a   ; mete una ficha en su sitio de la lista de dibujo
	pop ix		;b60d
	ret			;b60f
planta_pertiga_2:
	res 1,(ix+011h)		;b610   ; no cabe: no hay salto
	jp fuerza_a_cero		;b614   ; la barra de la fuerza, a cero
mira_suelo:		; Bordes de la pantalla y suelo bajo los pies
	ld a,(ix+011h)		;b617   ; suelo, paredes y salto
	and 00fh		;b61a   ; los bordes de antes, fuera
	ld (ix+011h),a		;b61c   ; suelo, paredes y salto
	call tamano_ficha		;b61f   ; el tamano de la figura, de la tabla 0xA439
	call mira_bordes		;b622   ; los cuatro bordes de la pantalla
	call lee_sitio		;b625   ; DE y HL, la posicion de la ficha
	ld bc,00060h		;b628   ; tres puntos por debajo
	add hl,bc			;b62b
	ld bc,(0e066h)		;b62c   ; alto de la figura
	add hl,bc			;b630
	ex de,hl			;b631
	ld bc,(0e064h)		;b632   ; ancho de la figura
	srl b		;b636   ; la mitad del ancho
	rr c		;b638
	add hl,bc			;b63a
	ex de,hl			;b63b
	ld b,h			;b63c
	ld c,d			;b63d
	call dir_mapa		;b63e   ; la loseta de debajo
	ld a,(hl)			;b641
	cp 0a2h		;b642   ; desde la loseta 0xA2 es suelo
	ret c			;b644
	set 6,(ix+011h)		;b645   ; pisa suelo
	ret			;b649
tamano_ficha:		; El tamano de la figura, de la tabla 0xA439
	ld hl,0a439h		;b64a   ; alto y ancho de cada tipo, para mirar suelo y paredes
	ld e,(ix+00fh)		;b64d   ; tipo
	sla e		;b650   ; dos bytes por tipo
	ld d,000h		;b652
	add hl,de			;b654
	ld d,(hl)			;b655
	inc hl			;b656
	ld e,(hl)			;b657
	ld l,d			;b658
	ld h,000h		;b659
	add hl,hl			;b65b   ; x 32
	add hl,hl			;b65c
	add hl,hl			;b65d
	add hl,hl			;b65e
	add hl,hl			;b65f
	ld (0e066h),hl		;b660   ; guarda alto de la figura
	ld d,e			;b663
	ld e,000h		;b664
	ld (0e064h),de		;b666   ; guarda ancho de la figura
	ret			;b66a
mira_bordes:		; Los cuatro bordes de la pantalla
	ld a,(ix+001h)		;b66b   ; que bordes toca
	and 00fh		;b66e   ; los bordes, a cero
	ld (ix+001h),a		;b670   ; que bordes toca
	ld a,(ix+00eh)		;b673   ; Y, en losetas
	cp 001h		;b676   ; la fila 0
	call c,borde_arriba		;b678   ; bit 7
	ld de,(0e066h)		;b67b   ; alto de la figura
	ld h,(ix+00eh)		;b67f   ; Y, en losetas
	ld l,(ix+00dh)		;b682   ; Y, fraccion
	add hl,de			;b685
	ld de,01300h		;b686   ; la fila 19
	sbc hl,de		;b689
	call nc,borde_abajo		;b68b   ; bit 6
	ld h,(ix+00ch)		;b68e   ; X, en losetas
	ld l,(ix+00bh)		;b691   ; X, fraccion
	ld a,h			;b694
	cp 001h		;b695   ; la columna 0
	call c,borde_izquierdo		;b697   ; bit 4
	ld de,(0e064h)		;b69a   ; ancho de la figura
	add hl,de			;b69e
	ld a,01eh		;b69f   ; la columna 30
	sub h			;b6a1
	ret nc			;b6a2
	set 5,(ix+001h)		;b6a3   ; marca: a la derecha del todo
	ret			;b6a7
borde_arriba:		; Bit 7: toca el borde de arriba
	set 7,(ix+001h)		;b6a8   ; marca: arriba del todo
	ret			;b6ac
borde_izquierdo:		; Bit 4: toca el de la izquierda
	set 4,(ix+001h)		;b6ad   ; marca: a la izquierda del todo
	ret			;b6b1
borde_abajo:		; Bit 6: toca el de abajo
	set 6,(ix+001h)		;b6b2   ; marca: abajo del todo
	ret			;b6b6
mira_paredes:		; Paredes a los lados, segun la tabla 0xA5AF
	ld b,(ix+00eh)		;b6b7   ; Y, en losetas
	ld c,(ix+00ch)		;b6ba   ; X, en losetas
	call dir_mapa		;b6bd   ; HL, la loseta de la columna C y la fila B
	ld a,010h		;b6c0   ; empieza por el bit 4
	ld (0e058h),a		;b6c2   ; guarda para guardar un momento
	ld iy,0a5afh		;b6c5   ; losetas que se miran alrededor del jugador
	ld d,000h		;b6c9
mira_paredes_1:
	push hl			;b6cb   ; la primera loseta
	inc iy		;b6cc
	ld a,0ffh		;b6ce   ; el paso a la siguiente
	ld e,(iy+000h)		;b6d0
	cp e			;b6d3   ; 0xFF: acaba este lado
	jr z,mira_paredes_2		;b6d4
	add hl,de			;b6d6   ; donde esta
	ld a,(hl)			;b6d7
	cp 0b9h		;b6d8   ; desde la loseta 0xB9 es pared
	pop hl			;b6da
	jr c,mira_paredes_1		;b6db
	ld a,(0e058h)		;b6dd   ; para guardar un momento
	or (ix+011h)		;b6e0   ; el bit de ese lado
	ld (ix+011h),a		;b6e3   ; suelo, paredes y salto
	jr mira_paredes_1		;b6e6
mira_paredes_2:
	pop hl			;b6e8
	ld a,(0e058h)		;b6e9   ; para guardar un momento
	sla a		;b6ec   ; el bit siguiente
	ld (0e058h),a		;b6ee   ; guarda para guardar un momento
	jr nc,mira_paredes_1		;b6f1
	ret			;b6f3
freno:		; Pierde tiempo segun cuantas fichas falten para 11
	ld a,00bh		;b6f4   ; once menos las fichas que hay
	ld hl,0e219h		;b6f6   ; cuantas fichas hay en la lista
	sub (hl)			;b6f9
	ld de,000c8h		;b6fa   ; 200 vueltas por cada una
	call multiplica		;b6fd   ; HL = A x DE
	push hl			;b700
	pop bc			;b701
	jp espera_bc		;b702   ; cuenta BC hasta cero
carga_sala:		; Todo a cero y la sala nueva
	call quita_sprites		;b705   ; quita los sprites y obliga a repintar
	call reinicia_fichas		;b708   ; borra las fichas y los puntos
	call borra_estado		;b70b   ; las variables de la sala, a cero
monta_sala:		; Decorado, gente y pantalla de la sala
	xor a			;b70e
	ld (0e016h),a		;b70f   ; guarda lanzas a la vez
	ld (0e01bh),a		;b712   ; guarda fichas del tipo 39 a la vez
	call lista_del_jugador		;b715   ; en la lista de fichas solo queda el jugador
	call monta_decorado		;b718   ; monta el decorado de la sala con sus piezas
	call crea_gente		;b71b   ; crea los personajes de la sala que no se hayan recogido
	call pinta_cambios		;b71e   ; pinta las losetas que han cambiado
	jp calla		;b721   ; los tres canales, en silencio

; ----------------------------------------------------------------------
; =====  Rutinas propias de cada sala  =====
; ----------------------------------------------------------------------
agua_sala_1:		; Mueve el agua de la sala 1
	ld de,00f18h		;b724   ; el agua de esa columna, en la VRAM
	jp mueve_agua		;b727   ; gira los dibujos de las losetas del agua
agua_sala_2:		; Mueve el agua de la sala 2
	ld de,00e38h		;b72a
	jp mueve_agua		;b72d   ; gira los dibujos de las losetas del agua
agua_sala_3:		; Mueve el agua de la sala 3
	ld de,00c18h		;b730
	jp mueve_agua		;b733   ; gira los dibujos de las losetas del agua
agua_sala_8:		; Mueve la cascada de la sala 8
	ld de,01070h		;b736
	jp mueve_agua		;b739   ; gira los dibujos de las losetas del agua
plataforma_0:		; La plataforma de la sala 0: sale cuando se pisa
	ld b,010h		;b73c   ; fila 16, columna 20
	ld c,014h		;b73e
	jr plataforma_si_pisa		;b740   ; solo si el jugador esta encima
plataforma_agua:		; La plataforma de las salas 1 a 3
	ld b,004h		;b742   ; fila 4, desde fuera por la izquierda
	ld c,0fdh		;b744
	jr pon_plataforma		;b746   ; pone la plataforma en C, B
plataforma_42:		; La plataforma de la sala 42
	ld b,010h		;b748   ; fila 16, columna 5
	ld c,005h		;b74a
	jr pon_plataforma		;b74c   ; pone la plataforma en C, B
plataforma_38:		; La plataforma de las salas 38 y 41
	ld b,00eh		;b74e   ; fila 14, columna 12
	ld c,00ch		;b750
	jr pon_plataforma		;b752   ; pone la plataforma en C, B
plataforma_37:		; La plataforma de la sala 37
	ld b,00eh		;b754   ; fila 14, columna 6
	ld c,006h		;b756
	jr pon_plataforma		;b758   ; pone la plataforma en C, B
lleva_plataforma:		; Si hay plataforma, la mueve
	ld a,(0e025h)		;b75a   ; 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	or a			;b75d
	jp nz,mueve_plataforma		;b75e   ; la plataforma anda, baja y vuelve
	ret			;b761
plataforma_si_pisa:		; Solo si el jugador esta encima
	ld a,(0e00fh)		;b762   ; la loseta que pisa
	cp 0d9h		;b765   ; la loseta de la plataforma
	ret nz			;b767
pon_plataforma:		; Pone la plataforma en C, B
	ld a,(0e025h)		;b768   ; 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	or a			;b76b
	ret nz			;b76c
	ld (0e023h),bc		;b76d   ; donde empieza
	ld a,001h		;b771   ; hacia la derecha
	ld (0e025h),a		;b773   ; guarda 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	ld a,005h		;b776   ; se mueve cada seis vueltas
	ld (0e022h),a		;b778   ; guarda cuenta de la plataforma
	ret			;b77b

; ----------------------------------------------------------------------
; DATOS bits_armas: Un bit por arma
;   0xb77c..0xb780  (4 bytes)
DATA_bits_armas:
	defb 080h,040h,020h,010h	; b77c

; ======================================================================
; CODIGO 0xb780..0xbd19  (1433 bytes)
; ======================================================================


elige_arma:		; Las teclas de las cuatro armas
	call lee_numeros		;b780   ; las teclas de las cuatro armas
	ret z			;b783
pon_arma:		; Cambia el arma elegida si no esta en el aire
	ld a,(0e018h)		;b784   ; las que estan en el aire
	and 0f0h		;b787
	ld e,a			;b789
	ld a,(0e020h)		;b78a   ; la tecla de arma pulsada
	ld hl,0b77bh		;b78d   ; el bit de esa arma
	ld c,a			;b790
	ld b,000h		;b791
	add hl,bc			;b793
	ld a,(hl)			;b794
	and e			;b795   ; esta en el aire?
	ld a,(0e020h)		;b796   ; la tecla de arma pulsada
	jr z,pon_arma_1		;b799
	xor a			;b79b   ; entonces, ninguna
pon_arma_1:
	or e			;b79c
	ld (0e018h),a		;b79d   ; guarda el arma elegida; en los bits altos, cuales estan en el aire
	jp marca_arma		;b7a0   ; pone del reves el dibujo del arma elegida
crea_arma:		; Crea el arma elegida: 1 bumeran, 2 cuchillo, 3 granada
	ld a,(0e018h)		;b7a3   ; el arma elegida
	and 00fh		;b7a6
	ret z			;b7a8
	ld de,00023h		;b7a9   ; 35 bytes por ficha
	call multiplica		;b7ac   ; HL = A x DE
	ex de,hl			;b7af
	ld ix,0e074h		;b7b0   ; la ficha del jugador
	add ix,de		;b7b4
	bit 7,(ix+000h)		;b7b6   ; ya hay una
	ret nz			;b7ba
	ld hl,0e018h		;b7bb   ; el arma elegida; en los bits altos, cuales estan en el aire
	ld a,(0e018h)		;b7be   ; cual es
	and 00fh		;b7c1
	cp 001h		;b7c3
	jr nz,crea_cuchillo		;b7c5   ; el cuchillo
	bit 7,(hl)		;b7c7   ; el bumeran sigue en el aire
	ret nz			;b7c9
	ld a,084h		;b7ca   ; empieza la vuelta por el otro lado
	ld (0e01eh),a		;b7cc   ; guarda en que cuarto de la vuelta va el bumeran
	ld a,(0e01ch)		;b7cf   ; la fuerza del disparo
	sla a		;b7d2   ; el doble de la fuerza
	neg		;b7d4   ; en contra, para frenarse
	call sitio_jugador		;b7d6   ; DE y HL, la posicion del jugador
	jr nz,crea_arma_1		;b7d9
	inc d			;b7db
	inc d			;b7dc
	ld a,001h		;b7dd
	ld (0e01eh),a		;b7df   ; guarda en que cuarto de la vuelta va el bumeran
	ld a,(0e01ch)		;b7e2   ; la fuerza del disparo
	sla a		;b7e5
crea_arma_1:
	inc h			;b7e7
	inc h			;b7e8
	ld b,001h		;b7e9   ; tipo 1
	ld c,000h		;b7eb
	call ficha_con_datos		;b7ed   ; la crea
	ld a,(0e01ch)		;b7f0   ; la fuerza del disparo
	sla a		;b7f3
	ld (0e06ah),a		;b7f5   ; cuanto dura cada cuarto
	ld (0e06bh),a		;b7f8   ; guarda lo que dura cada cuarto
	ld a,001h		;b7fb
	call mete_en_lista		;b7fd   ; mete una ficha en su sitio de la lista de dibujo
	ld hl,09b15h		;b800   ; los efectos de sonido y sus envolventes
	jp pon_efecto		;b803   ; efecto en el canal que este libre
crea_cuchillo:		; El cuchillo
	cp 002h		;b806
	jr nz,crea_granada		;b808   ; la granada
	bit 6,(hl)		;b80a   ; el cuchillo sigue en el aire
	ret nz			;b80c
	call sitio_jugador		;b80d   ; DE y HL, la posicion del jugador
	ld c,001h		;b810
	jr nz,crea_cuchillo_1		;b812
	inc d			;b814
	inc d			;b815
	ld c,000h		;b816
crea_cuchillo_1:
	inc h			;b818
	ld b,002h		;b819   ; tipo 2
	ld a,(0e01ch)		;b81b   ; la fuerza del disparo
	sla a		;b81e
	bit 0,c		;b820
	jr z,crea_cuchillo_2		;b822
	neg		;b824
crea_cuchillo_2:
	call ficha_con_datos		;b826   ; la crea
	ld a,002h		;b829
	call mete_en_lista		;b82b   ; mete una ficha en su sitio de la lista de dibujo
	ld hl,09b7eh		;b82e
	jp pon_efecto		;b831   ; efecto en el canal que este libre
crea_granada:		; La granada
	cp 003h		;b834
	ret nz			;b836
	bit 5,(hl)		;b837   ; la granada sigue en el aire
	ret nz			;b839
	ld a,(0e01ch)		;b83a   ; la fuerza del disparo
	neg		;b83d
	call sitio_jugador		;b83f   ; DE y HL, la posicion del jugador
	jr nz,crea_granada_1		;b842
	inc d			;b844
	inc d			;b845
	neg		;b846
crea_granada_1:
	dec h			;b848
	ret z			;b849
	bit 7,h		;b84a
	ret nz			;b84c
	ld c,000h		;b84d
	ld b,003h		;b84f   ; tipo 3
	call ficha_con_datos		;b851   ; la crea
	ld a,(0e01ch)		;b854   ; la fuerza del disparo
	sla a		;b857   ; hacia arriba, el doble
	neg		;b859
	ld (ix+014h),a		;b85b   ; velocidad en Y
	ld a,003h		;b85e
	jp mete_en_lista		;b860   ; mete una ficha en su sitio de la lista de dibujo
llega_buitre:		; De vez en cuando, el pajaro que se lleva al jugador
	ld a,007h		;b863   ; con un buitre basta
	call busca_tipo		;b865   ; IY, la primera ficha del tipo A
	ret nc			;b868
	ld hl,0e01ah		;b869   ; como esta el jugador
	bit 0,(hl)		;b86c   ; uno por sala
	ret nz			;b86e
	call azar		;b86f   ; un numero al azar en A
	and 07fh		;b872   ; una vez de cada 128
	cp 00ch		;b874
	ret nz			;b876
	call busca_hueco		;b877   ; una ficha libre de las siete de los demas, y a la lista
	ret c			;b87a
	set 0,(hl)		;b87b   ; ya ha salido
	push iy		;b87d
	ld iy,(0e072h)		;b87f   ; la ficha de la sala
	ld de,00006h		;b883   ; sus datos, en la ficha de la sala
	add iy,de		;b886
	call ficha_de_sala		;b888   ; con ellos
	pop iy		;b88b
	ld c,004h		;b88d   ; hacia la izquierda
	ld a,(ix+00ch)		;b88f   ; X, en losetas
	cp 014h		;b892
	jr nc,llega_buitre_1		;b894
	ld c,008h		;b896   ; o hacia la derecha
llega_buitre_1:
	ld (ix+002h),c		;b898   ; cuenta o rumbo
	ld (ix+01eh),00fh		;b89b   ; quince pasos
	ret			;b89f
mete_en_lista:		; Mete una ficha en su sitio de la lista de dibujo
	push bc			;b8a0
	push de			;b8a1
	push hl			;b8a2
	ld d,000h		;b8a3
	ld b,d			;b8a5
	ld c,a			;b8a6
	sla c		;b8a7   ; dos bytes por ficha
	ld hl,0e219h		;b8a9   ; cuantas fichas hay en la lista
	cp (hl)			;b8ac   ; hay tantas?
	ld a,(hl)			;b8ad
	inc hl			;b8ae
	jr c,mete_en_lista_1		;b8af
	add a,a			;b8b1   ; va al final
	ld e,a			;b8b2
	add hl,de			;b8b3
	jr mete_en_lista_2		;b8b4
mete_en_lista_1:
	add a,a			;b8b6
	ld e,a			;b8b7
	add hl,de			;b8b8
	push hl			;b8b9
	pop de			;b8ba
	inc de			;b8bb
	dec hl			;b8bc
	sub c			;b8bd
	ld c,a			;b8be
	lddr		;b8bf   ; corre las de detras
	inc hl			;b8c1
mete_en_lista_2:
	push ix		;b8c2
	pop bc			;b8c4
	ld (hl),c			;b8c5   ; su direccion
	inc hl			;b8c6
	ld (hl),b			;b8c7
	ld a,(0e219h)		;b8c8   ; cuantas fichas hay en la lista
	inc a			;b8cb   ; una mas
	ld (0e219h),a		;b8cc   ; guarda cuantas fichas hay en la lista
	pop hl			;b8cf
	pop de			;b8d0
	pop bc			;b8d1
	ret			;b8d2

; ----------------------------------------------------------------------
; =====  Pasar de una sala a otra  =====
; ----------------------------------------------------------------------
mira_salidas:		; Si el jugador toca un borde, cambia de sala
	ld hl,0e01ah		;b8d3   ; como esta el jugador
	bit 7,(hl)		;b8d6
	ret nz			;b8d8
	ld ix,0e074h		;b8d9   ; la ficha del jugador
	ld a,(ix+001h)		;b8dd   ; que bordes toca
	and 070h		;b8e0   ; toca algun borde?
	ret z			;b8e2
	ld iy,(0e072h)		;b8e3   ; la ficha de la sala
	bit 6,a		;b8e7
	jr nz,mira_salidas_6		;b8e9
	bit 5,a		;b8eb
	jr nz,mira_salidas_3		;b8ed
	call mira_izquierda		;b8ef   ; no Z si va hacia la izquierda
	ret z			;b8f2
	ld de,00000h		;b8f3
	ld a,(ix+00eh)		;b8f6   ; Y, en losetas
	cp 009h		;b8f9   ; por arriba de la fila 9 hay otra salida
	jr nc,mira_salidas_1		;b8fb
	ld de,00001h		;b8fd
mira_salidas_1:
	add iy,de		;b900   ; la salida de ese lado
	ld a,(iy+000h)		;b902
	cp 0ffh		;b905   ; no hay sala
	jr nz,mira_salidas_2		;b907
	res 0,(ix+011h)		;b909   ; quita: por el aire
	ld (ix+00ch),000h		;b90d   ; se queda en la columna 0
	ret			;b911
mira_salidas_2:
	ld e,01dh		;b912   ; aparece por la derecha
	jp pasa_sala		;b914   ; entra en la sala A
mira_salidas_3:
	call mira_derecha		;b917   ; Z si va hacia la derecha
	ret nz			;b91a
	ld de,00002h		;b91b
	ld a,(ix+00eh)		;b91e   ; Y, en losetas
	cp 009h		;b921
	jr c,mira_salidas_4		;b923
	ld de,00003h		;b925
mira_salidas_4:
	add iy,de		;b928   ; la salida de ese lado
	ld a,(iy+000h)		;b92a
	cp 0ffh		;b92d
	jr nz,mira_salidas_5		;b92f
	res 0,(ix+011h)		;b931   ; quita: por el aire
	ret			;b935
mira_salidas_5:
	ld e,000h		;b936   ; aparece por la izquierda
	jr pasa_sala		;b938   ; entra en la sala A
mira_salidas_6:
	bit 7,(ix+014h)		;b93a   ; sube, no cae
	ret nz			;b93e
	ld de,00003h		;b93f
	add iy,de		;b942
	ld a,(iy+000h)		;b944
	cp 0ffh		;b947
	ret z			;b949
	bit 6,a		;b94a   ; solo si la salida de abajo lo es de verdad
	ret z			;b94c
	res 6,a		;b94d
	ld (0e00ah),a		;b94f   ; guarda la sala
	ld (ix+00eh),000h		;b952   ; arriba del todo
	ld (ix+00dh),040h		;b956   ; Y, fraccion
	jr entra_sala		;b95a   ; coloca al jugador y monta la sala
pasa_sala:		; Entra en la sala A
	cp 0feh		;b95c   ; 0xFE: sale del subterraneo
	jr nz,pasa_sala_1		;b95e
	ld a,0ffh		;b960
	ld (0e02ch),a		;b962   ; guarda 0xFF: vuelve de un subterraneo
	jr entra_sala		;b965   ; coloca al jugador y monta la sala
pasa_sala_1:
	bit 7,a		;b967   ; el bit 7: entra cayendo
	res 7,a		;b969
	ld (0e00ah),a		;b96b   ; guarda la sala
	jr z,pasa_sala_2		;b96e
	ld (ix+00eh),000h		;b970   ; desde arriba
	ld (ix+00dh),0c0h		;b974   ; Y, fraccion
	inc e			;b978
pasa_sala_2:
	ld (ix+00bh),000h		;b979   ; X, fraccion
	ld (ix+00ch),e		;b97d   ; en ese borde
entra_sala:		; Coloca al jugador y monta la sala
	res 1,(ix+011h)		;b980   ; quita: con la pertiga
	call quita_plataforma		;b984   ; quita la plataforma
	call quita_sprites		;b987   ; quita los sprites y obliga a repintar
	ld ix,0e074h		;b98a   ; la ficha del jugador
	set 6,(ix+000h)		;b98e   ; para que se pinte entero
	call fija_sitio		;b992   ; la posicion nueva pasa a ser la anterior
	call guarda_entrada		;b995   ; por aqui ha entrado
	xor a			;b998   ; sin nada raro
	ld (0e01ah),a		;b999   ; guarda como esta el jugador
limpia_y_monta:		; Borra las demas fichas y monta la sala
	ld hl,0e097h		;b99c   ; la ficha del bumeran
	ld (hl),000h		;b99f
	ld de,0e098h		;b9a1   ; las fichas, menos la del jugador
	ld bc,00180h		;b9a4   ; las once fichas de los demas
	ldir		;b9a7
	ld a,(0e00ah)		;b9a9   ; la sala
	cp 01ch		;b9ac   ; en la sala 28 y en la 60
	jr z,limpia_y_monta_1		;b9ae
	cp 03ch		;b9b0
	jr nz,limpia_y_monta_2		;b9b2
limpia_y_monta_1:
	ld hl,0e074h		;b9b4   ; la ficha del jugador
	ld (hl),000h		;b9b7   ; el jugador lo pone la sala
limpia_y_monta_2:
	jp monta_sala		;b9b9   ; decorado, gente y pantalla de la sala
quita_plataforma:		; Borra la plataforma
	ld a,(0e025h)		;b9bc   ; 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	or a			;b9bf
	call nz,borra_plataforma		;b9c0   ; repone el fondo de sus ocho losetas
	xor a			;b9c3
	ld (0e025h),a		;b9c4   ; guarda 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	ld a,005h		;b9c7
	ld (0e022h),a		;b9c9   ; guarda cuenta de la plataforma
	ret			;b9cc
mira_derecha:		; Z si va hacia la derecha
	ld a,(0e00fh)		;b9cd   ; la loseta que pisa
	cp 0d9h		;b9d0   ; va en la plataforma
	ret z			;b9d2
	bit 7,(ix+013h)		;b9d3   ; hacia la izquierda?
	ret			;b9d7
mira_izquierda:		; No Z si va hacia la izquierda
	ld a,(0e00fh)		;b9d8   ; la loseta que pisa
	cp 0d9h		;b9db
	jr z,mira_izquierda_1		;b9dd
	bit 7,(ix+013h)		;b9df   ; hacia la izquierda?
	ret			;b9e3
mira_izquierda_1:
	or a			;b9e4
	ret			;b9e5
lee_mando_o_grabacion:		; El mando de verdad, o el de la grabacion
	ld a,(0e004h)		;b9e6   ; 1 se juega, 0 grabacion, 0xFF grabacion acabada
	or a			;b9e9
	jp nz,lee_mando		;b9ea   ; 0xDA64
	ld ix,0e074h		;b9ed   ; la ficha del jugador
	ld a,(ix+011h)		;b9f1   ; suelo, paredes y salto
	and 0fdh		;b9f4
	or (ix+001h)		;b9f6   ; que bordes toca
	and 00fh		;b9f9   ; en medio de algo no cambia el mando
	ret nz			;b9fb
	ld hl,(0e06eh)		;b9fc   ; por donde va la grabacion
	ld a,(hl)			;b9ff
	cp 0ffh		;ba00   ; 0xFF: fin de la grabacion
	jr nz,lee_mando_o_grabacion_1		;ba02
	ld (0e004h),a		;ba04   ; guarda 1 se juega, 0 grabacion, 0xFF grabacion acabada
	xor a			;ba07
	ld (0e02bh),a		;ba08   ; guarda vueltas que quedan de este mando grabado
	ret			;ba0b
lee_mando_o_grabacion_1:
	bit 7,a		;ba0c   ; bit 7: elige un arma
	jr z,avanza_grabacion_1		;ba0e
	and 00fh		;ba10
	ld (0e020h),a		;ba12   ; guarda la tecla de arma pulsada
	push hl			;ba15
	call pon_arma		;ba16   ; cambia el arma elegida si no esta en el aire
	pop hl			;ba19
avanza_grabacion:		; El dato siguiente de la grabacion
	inc hl			;ba1a
	ld (0e06eh),hl		;ba1b   ; guarda por donde va la grabacion
	ret			;ba1e
avanza_grabacion_1:
	ld a,(0e02bh)		;ba1f   ; queda de este mando?
	or a			;ba22
	jr nz,avanza_grabacion_2		;ba23
	ld a,(hl)			;ba25
	ld (0e02bh),a		;ba26   ; cuantas vueltas dura
	call avanza_grabacion		;ba29   ; el dato siguiente de la grabacion
avanza_grabacion_2:
	ld a,(hl)			;ba2c   ; y el mando
	ld (0e000h),a		;ba2d   ; guarda el mando: arriba, abajo, izquierda, derecha y disparo
	ld a,(0e02bh)		;ba30   ; vueltas que quedan de este mando grabado
	dec a			;ba33   ; una vuelta menos
	ld (0e02bh),a		;ba34   ; guarda vueltas que quedan de este mando grabado
	ret nz			;ba37
	jr avanza_grabacion		;ba38   ; el dato siguiente de la grabacion
anima_una:		; Postura siguiente, de C a B, cada E pasos; con acarreo al cambiar
	inc b			;ba3a
	ld a,(ix+010h)		;ba3b   ; postura
	cp c			;ba3e   ; se ha salido de las posturas?
	jr c,anima_una_1		;ba3f
	cp b			;ba41
	jr c,anima_vuelta_4		;ba42
anima_una_1:
	ld (ix+010h),c		;ba44   ; vuelve a la primera
	xor a			;ba47
	ld (ix+015h),a		;ba48   ; cuenta de la postura
	ret			;ba4b
anima_vuelta:		; Lo mismo, dando la vuelta con la figura del reves
	inc b			;ba4c
	ld a,(ix+010h)		;ba4d   ; postura
	cp c			;ba50
	jr c,anima_vuelta_1		;ba51
	cp b			;ba53
	jr c,anima_vuelta_4		;ba54
anima_vuelta_1:
	ld a,c			;ba56
	or a			;ba57
	jr z,anima_vuelta_2		;ba58   ; posturas desde 0
	ld a,(ix+010h)		;ba5a   ; postura
	add a,c			;ba5d   ; la misma, del otro lado
	jr anima_vuelta_3		;ba5e
anima_vuelta_2:
	ld a,(ix+010h)		;ba60   ; postura
	sub b			;ba63
anima_vuelta_3:
	ld (ix+010h),a		;ba64   ; postura
	ld (ix+015h),000h		;ba67   ; cuenta de la postura
	xor a			;ba6b
	ret			;ba6c
anima_vuelta_4:
	ld a,(ix+015h)		;ba6d   ; cuenta de la postura
	cp e			;ba70   ; cada E pasos
	jr nc,anima_vuelta_5		;ba71
	inc (ix+015h)		;ba73   ; cuenta de la postura
	xor a			;ba76
	ret			;ba77
anima_vuelta_5:
	ld a,(ix+010h)		;ba78   ; la siguiente
	inc a			;ba7b   ; la postura siguiente
	cp b			;ba7c
	jr nc,anima_vuelta_6		;ba7d
	ld (ix+010h),a		;ba7f   ; postura
	xor a			;ba82
	ld (ix+015h),a		;ba83   ; y la cuenta, a cero
	scf			;ba86   ; acarreo: ha cambiado
	ret			;ba87
anima_vuelta_6:
	dec b			;ba88
	ld a,b			;ba89
	ld (ix+010h),c		;ba8a   ; postura
	ld (ix+015h),000h		;ba8d   ; cuenta de la postura
	scf			;ba91
	ret			;ba92
pausa_y_abandono:		; STOP para la partida hasta volver a pulsarlo; BS la abandona
	call tecla_abandona		;ba93   ; BS: al titulo
	jp nz,a_empezar		;ba96   ; el titulo y la partida
	call tecla_pausa		;ba99   ; STOP
	jr nz,pausa_y_abandono_1		;ba9c
	ret			;ba9e
pausa_y_abandono_1:
	call tecla_pausa		;ba9f   ; espera a que la suelte
	jr nz,pausa_y_abandono_1		;baa2
pausa_y_abandono_2:
	call tecla_pausa		;baa4   ; a que la pulse otra vez
	jr z,pausa_y_abandono_2		;baa7
pausa_y_abandono_3:
	call tecla_pausa		;baa9   ; y a que la suelte
	jr nz,pausa_y_abandono_3		;baac
	ret			;baae
azar:		; Un numero al azar en A
	push hl			;baaf
	push de			;bab0
	ld de,(0e04ch)		;bab1   ; la semilla del azar
	ld h,e			;bab5
	ld l,0fdh		;bab6   ; x 253
	ld a,d			;bab8
	sbc hl,de		;bab9
	sbc a,000h		;babb
	sbc hl,de		;babd
	sbc a,000h		;babf
	ld e,a			;bac1
	ld d,000h		;bac2
	sbc hl,de		;bac4
	jr nc,azar_1		;bac6
	inc hl			;bac8
azar_1:
	ld (0e04ch),hl		;bac9   ; guarda la semilla del azar
	ld a,l			;bacc
	pop de			;bacd
	pop hl			;bace
	ret			;bacf
multiplica:		; HL = A x DE
	push bc			;bad0
	ld hl,00000h		;bad1
	ld b,008h		;bad4
multiplica_1:
	rr a		;bad6
	jr nc,multiplica_2		;bad8
	add hl,de			;bada
multiplica_2:
	rl e		;badb
	rl d		;badd
	djnz multiplica_1		;badf
	pop bc			;bae1
	ret			;bae2
espera_bc:		; Cuenta BC hasta cero
	dec bc			;bae3
	ld a,b			;bae4
	or c			;bae5
	jr nz,espera_bc		;bae6   ; cuenta BC hasta cero
	ret			;bae8
resto_por_16:		; Resto: L x 16. Nadie lo llama
	ld h,000h		;bae9
	add hl,hl			;baeb
	add hl,hl			;baec
	add hl,hl			;baed
	add hl,hl			;baee
	ret			;baef
escribe:		; Escribe el texto HL: un 0 lleva detras fila y columna; 0xFF acaba
	ld a,(hl)			;baf0
	cp 0ffh		;baf1   ; 0xFF: fin
	ret z			;baf3
	or a			;baf4   ; un 0: fila y columna
	jr z,escribe_1		;baf5
	push hl			;baf7
	call pon_letra		;baf8   ; escribe una letra y avanza el cursor
	pop hl			;bafb
	inc hl			;bafc
	jr escribe		;bafd   ; escribe el texto HL
escribe_1:
	inc hl			;baff
	ld a,(hl)			;bb00
	inc hl			;bb01
	ld (0e05dh),a		;bb02   ; guarda la fila del cursor
	ld a,(hl)			;bb05
	ld (0e05ch),a		;bb06   ; guarda fila y columna del cursor
	inc hl			;bb09
	jr escribe		;bb0a   ; escribe el texto HL
pon_letra:		; Escribe una letra y avanza el cursor
	ld bc,(0e05ch)		;bb0c   ; donde va
	call vuelca_letra		;bb10   ; un caracter, con su color
	ld bc,(0e05ch)		;bb13   ; fila y columna del cursor
	inc c			;bb17
	ld a,027h		;bb18   ; cuarenta columnas
	cp c			;bb1a
	jr nc,pon_letra_1		;bb1b
	ld c,000h		;bb1d   ; a la linea siguiente
	inc b			;bb1f
	ld a,018h		;bb20   ; 25 filas
	cp b			;bb22
	jr nc,pon_letra_1		;bb23
	ld bc,00000h		;bb25   ; o arriba del todo
pon_letra_1:
	ld (0e05ch),bc		;bb28   ; guarda fila y columna del cursor
	ret			;bb2c
fija_sitio:		; La posicion nueva pasa a ser la anterior
	push ix		;bb2d
	pop hl			;bb2f
	ld bc,00003h		;bb30   ; la posicion
	add hl,bc			;bb33
	push hl			;bb34
	pop de			;bb35
	ld bc,00008h		;bb36   ; ocho bytes mas alla
	add hl,bc			;bb39
	ldir		;bb3a
	ret			;bb3c
vuelve_atras:		; La posicion anterior vuelve a ser la nueva
	push ix		;bb3d
	pop hl			;bb3f
	ld bc,00003h		;bb40   ; la posicion
	add hl,bc			;bb43
	push hl			;bb44
	pop de			;bb45
	ld bc,00008h		;bb46
	add hl,bc			;bb49
	ex de,hl			;bb4a
	ldir		;bb4b
	ret			;bb4d
ficha_de_sala:		; Llena una ficha con los nueve bytes de la sala
	call borra_ficha		;bb4e   ; una ficha a cero, viva y recien entrada
	ld a,(iy-001h)		;bb51   ; marca de recogido
	ld (ix+00ah),a		;bb54   ; marca de recogido
	ld a,(iy+000h)		;bb57   ; tipo, y bit 7 si ya se cogio
	ld (ix+007h),a		;bb5a   ; tipo, al crearla
	ld c,a			;bb5d
	ld a,(iy+001h)		;bb5e   ; postura
	ld (ix+008h),a		;bb61   ; postura, al crearla
	ld a,(iy+002h)		;bb64   ; X, fraccion
	ld (ix+003h),a		;bb67   ; X anterior, fraccion
	ld a,(iy+003h)		;bb6a   ; X
	ld (ix+004h),a		;bb6d   ; X anterior
	ld a,(iy+004h)		;bb70   ; Y, fraccion
	ld (ix+005h),a		;bb73   ; Y anterior, fraccion
	ld a,(iy+005h)		;bb76   ; Y
	ld (ix+006h),a		;bb79   ; Y anterior
	ld a,(iy+006h)		;bb7c   ; su guion
	ld (ix+020h),a		;bb7f   ; el guion, menos 7: ahi estan los tramos
	add a,007h		;bb82
	ld (ix+01eh),a		;bb84   ; tramos de su guion, o pasos
	ld a,(iy+007h)		;bb87   ; su guion, byte alto
	ld (ix+021h),a		;bb8a   ; su guion, byte alto
	adc a,000h		;bb8d
	ld (ix+01fh),a		;bb8f   ; tramos de su guion, byte alto
	ld a,(ix+008h)		;bb92   ; postura, al crearla
	jr ficha_con_datos_1		;bb95
ficha_con_datos:		; Llena una ficha: B, tipo; C, postura; DE, X; HL, Y; A, velocidad
	call borra_ficha		;bb97   ; una ficha a cero, viva y recien entrada
	ld (ix+007h),b		;bb9a   ; tipo, al crearla
	ld (ix+008h),c		;bb9d   ; postura, al crearla
	ld (ix+003h),e		;bba0   ; X anterior, fraccion
	ld (ix+004h),d		;bba3   ; X anterior
	ld (ix+005h),l		;bba6   ; Y anterior, fraccion
	ld (ix+006h),h		;bba9   ; Y anterior
	ld (ix+013h),a		;bbac   ; velocidad en X
	ld a,c			;bbaf
	ld c,b			;bbb0
ficha_con_datos_1:
	call busca_dibujo		;bbb1   ; busca su tamano
	ld (ix+01ch),c		;bbb4   ; ancho, en losetas
	ld (ix+01dh),b		;bbb7   ; alto, en puntos
	jr z,ficha_con_datos_2		;bbba
	set 2,(ix+000h)		;bbbc   ; va del reves
ficha_con_datos_2:
	jp vuelve_atras		;bbc0   ; la posicion anterior vuelve a ser la nueva
borra_ficha:		; Una ficha a cero, viva y recien entrada
	push ix		;bbc3
	exx			;bbc5   ; los otros registros
	pop hl			;bbc6
	ld (hl),000h		;bbc7   ; los 35 bytes, a cero
	push hl			;bbc9
	pop de			;bbca
	inc de			;bbcb
	ld bc,00022h		;bbcc
	ldir		;bbcf
	exx			;bbd1   ; los otros registros
	set 7,(ix+000h)		;bbd2   ; viva
	set 6,(ix+000h)		;bbd6   ; recien entrada
	ret			;bbda
busca_hueco:		; Una ficha libre de las siete de los demas, y a la lista; acarreo si no hay
	ld ix,0e123h		;bbdb   ; siete fichas
	ld de,00023h		;bbdf
	ld b,007h		;bbe2
busca_hueco_1:
	bit 7,(ix+000h)		;bbe4   ; viva?
	jr z,busca_hueco_2		;bbe8
	add ix,de		;bbea   ; la siguiente
	djnz busca_hueco_1		;bbec
	scf			;bbee   ; todas ocupadas
	ret			;bbef
busca_hueco_2:
	push hl			;bbf0
	ld a,(0e219h)		;bbf1   ; cuantas fichas hay en la lista
	add a,a			;bbf4   ; al final de la lista
	ld de,0e21ah		;bbf5   ; la lista de fichas
	ld h,000h		;bbf8
	ld l,a			;bbfa
	add hl,de			;bbfb
	push ix		;bbfc
	pop de			;bbfe
	ld (hl),e			;bbff
	inc hl			;bc00
	ld (hl),d			;bc01
	ld a,(0e219h)		;bc02   ; cuantas fichas hay en la lista
	inc a			;bc05   ; una mas en la lista
	ld (0e219h),a		;bc06   ; guarda cuantas fichas hay en la lista
	pop hl			;bc09
	or a			;bc0a
	ret			;bc0b
sube:		; Velocidad hacia arriba
	bit 7,(ix+001h)		;bc0c   ; arriba del todo?
	ret nz			;bc10
	ld (ix+014h),0c0h		;bc11   ; velocidad en Y
	ret			;bc15
baja:		; Velocidad hacia abajo
	bit 6,(ix+011h)		;bc16   ; suelo debajo?
	ret nz			;bc1a
	ld (ix+014h),040h		;bc1b   ; velocidad en Y
	ret			;bc1f
va_derecha:		; Velocidad hacia la derecha
	ld (ix+013h),040h		;bc20   ; velocidad en X
	push bc			;bc24
	call avanza		;bc25   ; suma las dos velocidades a la posicion
	pop bc			;bc28
	jp anima_vuelta		;bc29   ; lo mismo, dando la vuelta con la figura del reves
va_izquierda:		; Velocidad hacia la izquierda
	ld (ix+013h),0c0h		;bc2c   ; velocidad en X
	push bc			;bc30
	call avanza		;bc31   ; suma las dos velocidades a la posicion
	pop bc			;bc34
	jp anima_vuelta		;bc35   ; lo mismo, dando la vuelta con la figura del reves
guarda_entrada:		; Guarda por donde entro el jugador, para volver si muere
	ld a,(0e02ch)		;bc38   ; vuelve de un subterraneo?
	cp 0ffh		;bc3b
	jr z,guarda_entrada_2		;bc3d
	push iy		;bc3f
	push bc			;bc41
	ld iy,0e238h		;bc42   ; por donde entro el jugador
	ld b,004h		;bc46   ; X e Y
	ld ix,0e074h		;bc48   ; la ficha del jugador
	push ix		;bc4c
guarda_entrada_1:
	ld a,(ix+00bh)		;bc4e   ; un byte de la posicion
	ld (iy+000h),a		;bc51
	inc iy		;bc54
	inc ix		;bc56
	djnz guarda_entrada_1		;bc58
	pop ix		;bc5a
	ld a,(ix+013h)		;bc5c   ; y hacia donde mira
	ld (iy+000h),a		;bc5f
	pop bc			;bc62
	pop iy		;bc63
	ret			;bc65
guarda_entrada_2:
	ld hl,0e23dh		;bc66   ; la entrada de antes
	ld de,0e238h		;bc69   ; por donde entro el jugador
	ld bc,00005h		;bc6c
	ldir		;bc6f
	ld a,(hl)			;bc71   ; y la sala de antes
	ld (0e00ah),a		;bc72   ; guarda la sala
	xor a			;bc75
	ld (0e02ch),a		;bc76   ; guarda 0xFF: vuelve de un subterraneo
	jr vuelve_a_la_entrada		;bc79   ; pone al jugador donde entro
copia_entrada:		; Copia la entrada guardada, para volver de un subterraneo
	ld hl,0e238h		;bc7b   ; por donde entro el jugador
	ld de,0e23dh		;bc7e   ; la entrada guardada
	ld bc,00005h		;bc81
	ldir		;bc84
	ld a,(0e00ah)		;bc86   ; la sala
	ld (de),a			;bc89
	ret			;bc8a
vuelve_a_la_entrada:		; Pone al jugador donde entro
	ld ix,0e074h		;bc8b   ; la ficha del jugador
	ld hl,0e238h		;bc8f   ; por donde entro el jugador
	ld b,004h		;bc92
vuelve_a_la_entrada_1:
	ld a,(hl)			;bc94   ; un byte de la posicion
	ld (ix+00bh),a		;bc95   ; X, fraccion
	inc hl			;bc98
	inc ix		;bc99
	djnz vuelve_a_la_entrada_1		;bc9b
	ld ix,0e074h		;bc9d   ; la ficha del jugador
	ld a,(hl)			;bca1
	ld (ix+013h),a		;bca2   ; velocidad en X
	jp fija_sitio		;bca5   ; la posicion nueva pasa a ser la anterior

; ----------------------------------------------------------------------
; =====  Distancias y choques  =====
; ----------------------------------------------------------------------
distancia_y:		; Filas hasta el jugador; acarreo segun el lado
	ld a,(0e082h)		;bca8   ; la fila del jugador
	sub (ix+00eh)		;bcab   ; Y, en losetas
	ret nc			;bcae   ; acarreo: esta por debajo
	neg		;bcaf
	ret			;bcb1
distancia_x:		; Columnas hasta el jugador; acarreo segun el lado
	ld a,(0e080h)		;bcb2   ; la columna del jugador
	sub (ix+00ch)		;bcb5   ; X, en losetas
	ret nc			;bcb8   ; acarreo: a la izquierda
	neg		;bcb9
	ret			;bcbb
toca_jugador:		; Acarreo si la ficha toca al jugador
	or a			;bcbc
	ld iy,0e074h		;bcbd   ; la ficha del jugador
	bit 7,(iy+000h)		;bcc1   ; viva?
	ret z			;bcc5
	ld a,(iy+001h)		;bcc6   ; que bordes toca
	and 003h		;bcc9   ; muerto no choca
	ret nz			;bccb
	jr toca_agachado		;bccc   ; agachado es mas bajo
toca_de_pie:		; El jugador de pie: 26 puntos de alto y 16 de ancho
	ld b,01ah		;bcce
	ld c,010h		;bcd0
	jp se_tocan		;bcd2   ; acarreo si se cortan los dos rectangulos
toca_agachado:		; Agachado es mas bajo
	ld a,(iy+010h)		;bcd5   ; postura
	cp 004h		;bcd8   ; agachado?
	jr z,toca_agachado_1		;bcda
	cp 015h		;bcdc
	jr nz,toca_de_pie		;bcde   ; el jugador de pie
toca_agachado_1:
	inc (iy+00eh)		;bce0   ; dos filas mas abajo
	inc (iy+00eh)		;bce3   ; Y, en losetas
	call toca_de_pie		;bce6   ; el jugador de pie
	dec (iy+00eh)		;bce9   ; Y, en losetas
	dec (iy+00eh)		;bcec   ; Y, en losetas
	ret			;bcef
toca_bumeran:		; Acarreo si la toca el bumeran
	ld iy,0e097h		;bcf0   ; la ficha del bumeran
	or a			;bcf4
	bit 7,(iy+000h)		;bcf5   ; viva?
	ret z			;bcf9
	ld b,008h		;bcfa   ; ocho por ocho puntos
	ld c,008h		;bcfc
	jp se_tocan		;bcfe   ; acarreo si se cortan los dos rectangulos
toca_granada:		; Acarreo si la toca la granada, o su explosion
	ld iy,0e0ddh		;bd01   ; la ficha de la granada
	or a			;bd05
	bit 7,(iy+000h)		;bd06   ; viva?
	ret z			;bd0a
	ld a,(iy+00fh)		;bd0b   ; tipo
	cp 006h		;bd0e
	jr z,$+16		;bd10   ; la explosion coge 20 puntos
	ld b,007h		;bd12   ; la granada, sin explotar
	ld c,006h		;bd14
	jp se_tocan		;bd16   ; acarreo si se cortan los dos rectangulos

; ----------------------------------------------------------------------
; DATOS suelto: Un ret nc que no se ejecuta
;   0xbd19..0xbd1a  (1 bytes)
DATA_suelto:
	defb 0d0h	; bd19

; ======================================================================
; CODIGO 0xbd1a..0xc9a0  (3206 bytes)
; ======================================================================


resto_explota:		; Resto: haria explotar la granada al tocar. Nadie lo llama
	ld (iy+00fh),006h		;bd1a   ; tipo
	or a			;bd1e
	ret			;bd1f
toca_explosion:		; La explosion coge 20 puntos
	ld b,014h		;bd20
	ld c,014h		;bd22
	jr se_tocan		;bd24   ; acarreo si se cortan los dos rectangulos
toca_cuchillo:		; Acarreo si la toca el cuchillo
	ld iy,0e0bah		;bd26   ; la ficha del cuchillo
	or a			;bd2a
	bit 7,(iy+000h)		;bd2b   ; viva?
	ret z			;bd2f
	ld b,003h		;bd30
	ld c,008h		;bd32
	jp se_tocan		;bd34   ; acarreo si se cortan los dos rectangulos
se_tocan:		; Acarreo si se cortan los dos rectangulos
	push de			;bd37
	ld h,(ix+00ch)		;bd38   ; X, en losetas
	ld a,(ix+00bh)		;bd3b   ; X, fraccion
	rla			;bd3e   ; x 8
	rl h		;bd3f
	rla			;bd41
	rl h		;bd42
	rla			;bd44
	rl h		;bd45
	ld a,h			;bd47
	add a,l			;bd48   ; mas el ancho
	ld l,a			;bd49
	ld d,(iy+00ch)		;bd4a   ; la X del otro
	ld a,(iy+00bh)		;bd4d   ; X, fraccion
	rla			;bd50
	rl d		;bd51
	rla			;bd53
	rl d		;bd54
	rla			;bd56
	rl d		;bd57
	ld a,d			;bd59
	add a,c			;bd5a
	ld e,a			;bd5b
	call se_cortan		;bd5c   ; se cortan en X?
	pop de			;bd5f
	ret nc			;bd60   ; en X no se tocan
	ld h,(ix+00eh)		;bd61   ; Y, en losetas
	ld l,(ix+00dh)		;bd64   ; Y, fraccion
	add hl,hl			;bd67   ; x 8: en puntos
	add hl,hl			;bd68
	add hl,hl			;bd69
	ld a,h			;bd6a   ; mas el alto
	add a,e			;bd6b
	ld l,a			;bd6c
	push hl			;bd6d
	ld h,(iy+00eh)		;bd6e   ; la Y del otro
	ld l,(iy+00dh)		;bd71   ; Y, fraccion
	add hl,hl			;bd74
	add hl,hl			;bd75
	add hl,hl			;bd76
	ld d,h			;bd77
	ld a,h			;bd78
	add a,b			;bd79
	ld e,a			;bd7a
	pop hl			;bd7b
	jp se_cortan		;bd7c   ; y en Y?
rumbo_al_azar:		; Un rumbo y un tiempo al azar
	call azar		;bd7f   ; un numero al azar en A
	and 01fh		;bd82
	or 001h		;bd84   ; de 1 a 31 pasos
	ld d,008h		;bd86   ; a la derecha o a la izquierda
	bit 4,a		;bd88
	jr nz,rumbo_al_azar_1		;bd8a
	ld d,004h		;bd8c
rumbo_al_azar_1:
	ld (ix+002h),d		;bd8e   ; cuenta o rumbo
	ld (ix+01eh),a		;bd91   ; tramos de su guion, o pasos
	ret			;bd94
vuela_al_azar:		; Vuela con su rumbo y lo cambia al acabar el tiempo
	ld hl,0e01ah		;bd95   ; como esta el jugador
	bit 7,(hl)		;bd98
	jr nz,vuela_al_azar_1		;bd9a
	ld a,(ix+01eh)		;bd9c   ; se ha acabado el rumbo?
	or a			;bd9f
	call z,rumbo_al_azar		;bda0   ; un rumbo y un tiempo al azar
vuela_al_azar_1:
	bit 0,(ix+002h)		;bda3   ; bit 0: sube
	call nz,sube		;bda7   ; velocidad hacia arriba
	bit 1,(ix+002h)		;bdaa   ; bit 1: baja
	call nz,baja		;bdae   ; velocidad hacia abajo
	bit 3,(ix+002h)		;bdb1   ; bit 3: a la derecha
	call nz,va_derecha		;bdb5   ; velocidad hacia la derecha
	bit 2,(ix+002h)		;bdb8   ; bit 2: a la izquierda
	call nz,va_izquierda		;bdbc   ; velocidad hacia la izquierda
	jr nc,vuela_al_azar_2		;bdbf
	dec (ix+01eh)		;bdc1   ; tramos de su guion, o pasos
vuela_al_azar_2:
	call mira_suelo		;bdc4   ; bordes de la pantalla y suelo bajo los pies
	bit 6,(ix+011h)		;bdc7   ; suelo debajo?
	ret z			;bdcb
	bit 0,(ix+002h)		;bdcc   ; cuenta o rumbo
	ret nz			;bdd0
	res 1,(ix+002h)		;bdd1   ; cuenta o rumbo
	set 0,(ix+002h)		;bdd5   ; cuenta o rumbo
	jp vuelve_atras		;bdd9   ; la posicion anterior vuelve a ser la nueva
busca_tipo:		; IY, la primera ficha del tipo A; acarreo si no hay
	push bc			;bddc
	push de			;bddd
	ld b,00ch		;bdde   ; doce fichas
	ld de,00023h		;bde0
	ld iy,0e074h		;bde3   ; la ficha del jugador
busca_tipo_1:
	bit 7,(iy+000h)		;bde7   ; viva?
	jr z,busca_tipo_2		;bdeb
	cp (iy+00fh)		;bded   ; es de ese tipo?
	jr z,busca_tipo_3		;bdf0
busca_tipo_2:
	add iy,de		;bdf2   ; la siguiente
	djnz busca_tipo_1		;bdf4
	scf			;bdf6
	pop de			;bdf7
	pop bc			;bdf8
	ret			;bdf9
busca_tipo_3:
	pop de			;bdfa
	pop bc			;bdfb
	or a			;bdfc
	ret			;bdfd
busca_marca:		; IY, la ficha que lleva A en +0x12
	push bc			;bdfe
	push de			;bdff
	ld b,00ch		;be00
	ld de,00023h		;be02
	ld iy,0e074h		;be05   ; la ficha del jugador
busca_marca_1:
	bit 7,(iy+000h)		;be09   ; viva?
	jr z,busca_marca_2		;be0d
	cp (iy+012h)		;be0f   ; lleva esa marca?
	jr z,busca_marca_3		;be12
busca_marca_2:
	add iy,de		;be14   ; la siguiente
	djnz busca_marca_1		;be16
	scf			;be18
	pop de			;be19
	pop bc			;be1a
	ret			;be1b
busca_marca_3:
	pop de			;be1c
	pop bc			;be1d
	or a			;be1e
	ret			;be1f
mata_jugador:		; El jugador muere
	push ix		;be20
	ld ix,0e074h		;be22   ; la ficha del jugador
	set 1,(ix+001h)		;be26   ; muerto
	ld (ix+011h),000h		;be2a   ; suelo, paredes y salto
	call quita_pertiga		;be2e   ; marca la pertiga para borrarla
	ld hl,0e01ah		;be31   ; como esta el jugador
	set 3,(hl)		;be34   ; y la sala lo sabe
	pop ix		;be36
	ret			;be38
clava_jugador:		; El jugador muere clavado
	push ix		;be39
	ld ix,0e074h		;be3b   ; la ficha del jugador
	set 0,(ix+001h)		;be3f   ; marca: clavado
	ld (ix+011h),000h		;be43   ; suelo, paredes y salto
	call quita_pertiga		;be47   ; marca la pertiga para borrarla
	pop ix		;be4a
	ret			;be4c
marea_jugador:		; Lo deja sin moverse y le quita comida y bebida
	push ix		;be4d
	ld ix,0e074h		;be4f   ; la ficha del jugador
	ld (ix+002h),00fh		;be53   ; quince pasos
	ld (ix+011h),000h		;be57   ; suelo, paredes y salto
	call quita_pertiga		;be5b   ; marca la pertiga para borrarla
	pop ix		;be5e
	ld hl,0e01ah		;be60   ; como esta el jugador
	set 4,(hl)		;be63   ; no puede moverse
	ld a,(0e014h)		;be65   ; el agua
	or a			;be68
	jr z,marea_jugador_1		;be69
	dec a			;be6b
	ld (0e014h),a		;be6c   ; una menos de bebida
marea_jugador_1:
	ld a,(0e013h)		;be6f   ; los viveres
	cp 002h		;be72
	ret c			;be74
	sub 002h		;be75   ; dos menos de comida
	ld (0e013h),a		;be77   ; guarda los viveres
	ret			;be7a

; ----------------------------------------------------------------------
; =====  Las fichas  =====
; ----------------------------------------------------------------------
mueve_fichas:		; Llama a la rutina de cada ficha de la lista
	ld hl,0e219h		;be7b   ; cuantas fichas hay en la lista
	ld a,(hl)			;be7e   ; cuantas hay
	ld (0e011h),a		;be7f   ; guarda fichas que quedan por mover
	inc hl			;be82
	ld (0e062h),hl		;be83   ; guarda por donde va en la lista
mueve_fichas_1:
	ld ix,(0e062h)		;be86   ; por donde va en la lista
	ld e,(ix+000h)		;be8a
	ld d,(ix+001h)		;be8d
	ld ix,00000h		;be90
	add ix,de		;be94
	bit 7,(ix+000h)		;be96   ; viva?
	jr z,mueve_fichas_2		;be9a
	ld a,(ix+00fh)		;be9c   ; tipo
	sla a		;be9f   ; dos bytes por tipo
	push iy		;bea1
	ld iy,0a5c8h		;bea3   ; la rutina de cada uno de los 56 tipos
	ld e,a			;bea7
	ld d,000h		;bea8
	add iy,de		;beaa   ; la rutina de su tipo
	ld l,(iy+000h)		;beac
	ld h,(iy+001h)		;beaf
	pop iy		;beb2
	call salta_hl		;beb4   ; jp
mueve_fichas_2:
	ld hl,(0e062h)		;beb7   ; la siguiente de la lista
	inc hl			;beba
	inc hl			;bebb
	ld (0e062h),hl		;bebc   ; guarda por donde va en la lista
	ld a,(0e011h)		;bebf   ; fichas que quedan por mover
	dec a			;bec2
	ld (0e011h),a		;bec3   ; guarda fichas que quedan por mover
	jr nz,mueve_fichas_1		;bec6
	ret			;bec8
salta_hl:		; jp (hl)
	jp (hl)			;bec9
rut_bumeran:		; Tipo 1: va y vuelve; se puede recoger
	call curva_bumeran		;beca   ; la vuelta del bumeran, por cuartos
	ld a,(ix+00ch)		;becd   ; X, en losetas
	cp 020h		;bed0   ; se ha salido
	jr nc,rut_bumeran_1		;bed2
	call mira_suelo		;bed4   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;bed7   ; que bordes toca
	and 0f0h		;beda
	jr z,rut_bumeran_2		;bedc
rut_bumeran_1:
	set 4,(ix+000h)		;bede   ; marca: para borrar
	ld hl,0e018h		;bee2   ; el arma elegida; en los bits altos, cuales estan en el aire
	res 7,(hl)		;bee5   ; ya se puede volver a lanzar
	jp vuelve_atras		;bee7   ; la posicion anterior vuelve a ser la nueva
rut_bumeran_2:
	ld a,(0e01eh)		;beea   ; en que cuarto de la vuelta va el bumeran
	cp 001h		;beed   ; en los dos primeros cuartos no se recoge
	jr z,rut_bumeran_3		;beef
	cp 084h		;bef1
	jr z,rut_bumeran_3		;bef3
	ld l,008h		;bef5
	ld e,008h		;bef7
	call toca_jugador		;bef9   ; lo recoge el jugador
	jr c,rut_bumeran_1		;befc
rut_bumeran_3:
	ld bc,00300h		;befe
	ld e,000h		;bf01
	call anima_vuelta		;bf03   ; lo mismo, dando la vuelta con la figura del reves
	ld hl,0e018h		;bf06   ; el arma elegida; en los bits altos, cuales estan en el aire
	bit 7,(hl)		;bf09
	jr nz,rut_bumeran_1		;bf0b   ; lo han recogido
	ret			;bf0d
rut_cuchillo:		; Tipo 2: recto hasta dar en algo
	call cae_mas		;bf0e   ; mas velocidad hacia abajo
	call avanza_triple		;bf11   ; muy deprisa
	call mira_suelo		;bf14   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+00ch)		;bf17   ; X, en losetas
	cp 01eh		;bf1a   ; la columna 30
	jr c,rut_cuchillo_2		;bf1c
rut_cuchillo_1:
	set 4,(ix+000h)		;bf1e   ; marca: para borrar
	ret			;bf22
rut_cuchillo_2:
	ld a,(ix+011h)		;bf23   ; suelo, paredes y salto
	or (ix+001h)		;bf26   ; que bordes toca
	bit 6,a		;bf29   ; ha dado en el suelo
	jr nz,rut_cuchillo_1		;bf2b
	ret			;bf2d
rut_granada:		; Tipo 3: en parabola hasta el suelo
	bit 7,(ix+014h)		;bf2e   ; hacia arriba?
	jr nz,rut_granada_1		;bf32
	ld a,07fh		;bf34   ; a tope
	jr rut_granada_2		;bf36
rut_granada_1:
	ld a,(ix+014h)		;bf38   ; velocidad en Y
	add a,003h		;bf3b   ; cae cada vez mas
rut_granada_2:
	ld (ix+014h),a		;bf3d   ; velocidad en Y
	call avanza_doble		;bf40   ; avanza, y otra vez en X
	call mira_suelo		;bf43   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;bf46   ; que bordes toca
	and 0f0h		;bf49
	jr nz,rut_granada_3		;bf4b
	bit 6,(ix+011h)		;bf4d   ; suelo debajo?
	ret z			;bf51
	ld (ix+00fh),006h		;bf52   ; ahora es la explosion
	ld hl,09b37h		;bf56
	jp pon_efecto		;bf59   ; su sonido
rut_granada_3:
	set 4,(ix+000h)		;bf5c   ; marca: para borrar
	jp vuelve_atras		;bf60   ; la posicion anterior vuelve a ser la nueva
rut_explosion:		; Tipo 6: la explosion tambien mata al jugador
	ld l,014h		;bf63
	ld e,014h		;bf65
	call toca_jugador		;bf67   ; la explosion tambien le da a el
	jr nc,rut_explosion_1		;bf6a
	pop hl			;bf6c
	jp mata_jugador		;bf6d   ; el jugador muere
rut_explosion_1:
	ld bc,00300h		;bf70
	ld e,003h		;bf73
	call anima_una		;bf75   ; postura siguiente, de C a B, cada E pasos
	ret nc			;bf78
	or a			;bf79
	ret z			;bf7a
	set 4,(ix+000h)		;bf7b   ; marca: para borrar
	ret			;bf7f
rut_pertiga:		; El salto con pertiga
	ld ix,0e100h		;bf80   ; la pertiga
	ld (0e058h),ix		;bf84   ; guarda para guardar un momento
	bit 6,(ix+000h)		;bf88   ; acaba de entrar?
	call nz,cabe_pertiga		;bf8c   ; mira si cabe
	bit 3,(ix+011h)		;bf8f   ; salta?
	jr nz,rut_pertiga_3		;bf93
	ld a,(0e000h)		;bf95   ; el mando: arriba, abajo, izquierda, derecha y disparo
	bit 4,a		;bf98   ; aun aprieta el disparo?
	jr z,rut_pertiga_2		;bf9a
	call sube_fuerza		;bf9c   ; mas fuerza
	ld ix,0e074h		;bf9f   ; la ficha del jugador
	ld hl,0a557h		;bfa3
	bit 7,(ix+013h)		;bfa6   ; hacia la izquierda?
	jr z,rut_pertiga_1		;bfaa
	ld hl,0a584h		;bfac
rut_pertiga_1:
	ld a,(hl)			;bfaf
	ld (ix+010h),a		;bfb0   ; postura
	ret			;bfb3
rut_pertiga_2:
	set 3,(ix+011h)		;bfb4   ; empieza el salto
	jr rut_pertiga_3		;bfb8
rut_pertiga_3:
	ld bc,00600h		;bfba   ; posturas 0 a 6
	bit 7,(ix+013h)		;bfbd   ; hacia la izquierda?
	jr z,rut_pertiga_4		;bfc1
	ld bc,00d07h		;bfc3   ; posturas 7 a 13
rut_pertiga_4:
	ld e,001h		;bfc6
	call anima_vuelta		;bfc8   ; lo mismo, dando la vuelta con la figura del reves
	ret nc			;bfcb
	or a			;bfcc
	jr nz,suelta_pertiga		;bfcd   ; ha llegado arriba
	ld a,(ix+010h)		;bfcf   ; postura
	cp 001h		;bfd2
	jr z,rut_pertiga_5		;bfd4
	cp 008h		;bfd6   ; la primera postura del jugador
	jr nz,rut_pertiga_7		;bfd8
rut_pertiga_5:
	ld ix,0e074h		;bfda   ; la ficha del jugador
	ld hl,0a55ch		;bfde
	cp 001h		;bfe1
	jr z,rut_pertiga_6		;bfe3
	ld hl,0a589h		;bfe5
rut_pertiga_6:
	ld c,(hl)			;bfe8
	ld (ix+010h),c		;bfe9   ; postura
	ret			;bfec
rut_pertiga_7:
	call mira_suelo		;bfed   ; bordes de la pantalla y suelo bajo los pies
	call lee_sitio		;bff0   ; DE y HL, la posicion de la ficha
	ld iy,(0e068h)		;bff3   ; lo que avanza en cada una
	jr nz,rut_pertiga_8		;bff7
	ld a,(ix+001h)		;bff9   ; que bordes toca
	and 0b0h		;bffc
	jr nz,rut_pertiga_8		;bffe
	ld a,(iy+000h)		;c000
	add a,d			;c003
	ld d,a			;c004
rut_pertiga_8:
	dec h			;c005
	call pon_sitio		;c006   ; pone la posicion DE, HL
	ld ix,0e074h		;c009   ; la ficha del jugador
	bit 7,(ix+013h)		;c00d   ; hacia la izquierda?
	jr nz,rut_pertiga_9		;c011
	ld a,(ix+001h)		;c013   ; que bordes toca
	or (ix+011h)		;c016   ; suelo, paredes y salto
	and 0a0h		;c019
	jp nz,deja_pertiga		;c01b   ; ha dado en la pared
	jr rut_pertiga_10		;c01e
rut_pertiga_9:
	ld a,(ix+001h)		;c020   ; que bordes toca
	or (ix+011h)		;c023   ; suelo, paredes y salto
	and 090h		;c026
	jp nz,deja_pertiga		;c028   ; quita la pertiga
rut_pertiga_10:
	call lee_sitio		;c02b   ; DE y HL, la posicion de la ficha
	ld a,(iy+000h)		;c02e
	add a,d			;c031
	ld d,a			;c032
	dec h			;c033
	call pon_sitio		;c034   ; pone la posicion DE, HL
	inc iy		;c037
	ld (0e068h),iy		;c039   ; guarda el recorrido del salto con pertiga
	ret			;c03d
suelta_pertiga:		; Arriba del todo: sale volando segun la fuerza
	ld ix,0e074h		;c03e   ; la ficha del jugador
	ld a,(0e01ch)		;c042   ; la fuerza del disparo
	sla a		;c045   ; el doble de la fuerza, hacia arriba
	push af			;c047
	neg		;c048
	ld (ix+014h),a		;c04a   ; velocidad en Y
	pop af			;c04d
	sub 00ch		;c04e   ; y hacia delante, la fuerza menos 12
	or 001h		;c050
	bit 7,(ix+013h)		;c052   ; hacia la izquierda?
	jr z,suelta_pertiga_1		;c056
	neg		;c058
suelta_pertiga_1:
	ld (ix+013h),a		;c05a   ; velocidad en X
	set 0,(ix+011h)		;c05d   ; marca: por el aire
	jr deja_pertiga		;c061   ; quita la pertiga
cabe_pertiga:		; Mira si hay sitio y suelo para clavarla
	ld b,005h		;c063
	ld a,(ix+010h)		;c065   ; postura
	or a			;c068
	jr z,cabe_pertiga_1		;c069
	ld b,000h		;c06b
cabe_pertiga_1:
	call lee_sitio		;c06d   ; DE y HL, la posicion de la ficha
	ld a,b			;c070
	add a,d			;c071
	cp 01fh		;c072   ; no cabe en la pantalla
	jr nc,deja_pertiga		;c074   ; quita la pertiga
	ld c,a			;c076
	ld b,h			;c077
	ld (0e054h),hl		;c078   ; guarda para guardar un momento
	ld (0e056h),bc		;c07b   ; guarda para guardar un momento
	ld c,d			;c07f
	call dir_mapa		;c080   ; HL, la loseta de la columna C y la fila B
	ld b,005h		;c083   ; cinco losetas libres
cabe_pertiga_2:
	ld a,(hl)			;c085
	cp 0b9h		;c086   ; hay una pared
	jr nc,deja_pertiga		;c088   ; quita la pertiga
	inc hl			;c08a   ; la de al lado
	djnz cabe_pertiga_2		;c08b
	ld hl,(0e054h)		;c08d   ; para guardar un momento
	ld bc,(0e056h)		;c090   ; para guardar un momento
	ld de,00120h		;c094   ; nueve filas mas abajo
	add hl,de			;c097
	ld b,h			;c098
	call dir_mapa		;c099   ; HL, la loseta de la columna C y la fila B
	ld a,(hl)			;c09c
	cp 0a2h		;c09d   ; tiene que haber suelo
	ret nc			;c09f
deja_pertiga:		; Quita la pertiga
	ld ix,0e074h		;c0a0   ; la ficha del jugador
	res 1,(ix+011h)		;c0a4   ; deja la pertiga
	ld ix,(0e058h)		;c0a8   ; para guardar un momento
	set 4,(ix+000h)		;c0ac   ; marca: para borrar
	xor a			;c0b0
	ld (0e01ch),a		;c0b1   ; la fuerza, a cero
	ret			;c0b4
rut_puntos:		; Tipo 5: el numero sube y se suma a los puntos
	ld bc,(0e070h)		;c0b5   ; que numero de puntos sale
	ld e,00ah		;c0b9
	call anima_una		;c0bb   ; postura siguiente, de C a B, cada E pasos
	ret nc			;c0be
	ld e,a			;c0bf
	sla e		;c0c0
	ld d,000h		;c0c2
	ld hl,0a4d2h		;c0c4   ; cuantos puntos son
	add hl,de			;c0c7
	ld e,(hl)			;c0c8
	inc hl			;c0c9
	ld d,(hl)			;c0ca
	ld hl,(0e05eh)		;c0cb   ; los puntos que habia
	add hl,de			;c0ce   ; los suma
	ld (0e05eh),hl		;c0cf   ; guarda los puntos
	set 4,(ix+000h)		;c0d2   ; marca: para borrar
	jp pinta_puntos		;c0d6   ; y los pinta
rut_buitre:		; Tipo 7: vuela y, si toca al jugador, se lo lleva a su nido
	ld e,003h		;c0d9
	ld bc,00300h		;c0db
	bit 3,(ix+002h)		;c0de   ; cuenta o rumbo
	jr nz,rut_buitre_1		;c0e2
	ld bc,00704h		;c0e4
rut_buitre_1:
	call vuela_al_azar		;c0e7   ; vuela con su rumbo y lo cambia al acabar el tiempo
	ld a,(ix+001h)		;c0ea   ; que bordes toca
	and 0f0h		;c0ed
	jr z,rut_buitre_2		;c0ef
	ld hl,0e01ah		;c0f1   ; como esta el jugador
	bit 7,(hl)		;c0f4
	jp nz,al_nido		;c0f6   ; el jugador aparece en la sala 57
	set 4,(ix+000h)		;c0f9   ; se va
	res 0,(hl)		;c0fd
	ret			;c0ff
rut_buitre_2:
	ld hl,0e01ah		;c100   ; como esta el jugador
	bit 7,(hl)		;c103
	jr nz,rut_nada_1		;c105
	call azar		;c107   ; un numero al azar en A
	and 01fh		;c10a   ; de vez en cuando
	or 001h		;c10c
	cp 00fh		;c10e
	jr nz,rut_buitre_5		;c110
	call distancia_x		;c112   ; se tira hacia el jugador
	ld (ix+01eh),a		;c115   ; tramos de su guion, o pasos
	ld e,008h		;c118
	jr nc,rut_buitre_3		;c11a
	ld e,004h		;c11c
rut_buitre_3:
	call distancia_y		;c11e   ; filas hasta el jugador
	ld a,002h		;c121
	jr nc,rut_buitre_4		;c123
	ld a,001h		;c125
rut_buitre_4:
	or e			;c127
	ld (ix+002h),a		;c128   ; cuenta o rumbo
rut_buitre_5:
	ld l,010h		;c12b
	ld e,010h		;c12d
	call le_dan		;c12f   ; le han dado
	jr c,da_puntos		;c132   ; se convierte en el numero de sus puntos
	ld l,010h		;c134
	ld e,010h		;c136
	call toca_jugador		;c138   ; acarreo si la ficha toca al jugador
	ret nc			;c13b
	ld hl,0e01ah		;c13c   ; como esta el jugador
	bit 5,(hl)		;c13f   ; en la planta no lo coge
	ret nz			;c141
	set 7,(hl)		;c142   ; lo coge
	call sitio_jugador		;c144   ; DE y HL, la posicion del jugador
	dec h			;c147
	dec h			;c148
	call pon_sitio		;c149   ; pone la posicion DE, HL
	ld a,009h		;c14c   ; hacia arriba y a la derecha
	ld (ix+002h),a		;c14e   ; cuenta o rumbo
rut_nada:		; Los que no se mueven
	ret			;c151
rut_nada_1:
	res 5,(hl)		;c152
	call lee_sitio		;c154   ; el jugador cuelga de el
	inc h			;c157
	inc h			;c158
	push ix		;c159
	ld ix,0e074h		;c15b   ; la ficha del jugador
	call pon_sitio		;c15f   ; pone la posicion DE, HL
	ld hl,0a55dh		;c162
	bit 7,(ix+013h)		;c165   ; hacia la izquierda?
	jr z,rut_nada_2		;c169
	ld hl,0a58ah		;c16b
rut_nada_2:
	ld a,(hl)			;c16e
	ld (ix+010h),a		;c16f   ; cuelga
	pop ix		;c172
	ld a,(0e00ah)		;c174   ; la sala
	cp 039h		;c177   ; en el nido, lo suelta
	jp z,buitre_en_el_nido		;c179   ; en la sala 57 suelta al jugador y se va
	ret			;c17c
da_puntos:		; Se convierte en el numero de sus puntos
	ld b,001h		;c17d   ; 250 puntos
	ld c,001h		;c17f
	jp pon_puntos		;c181   ; tipo 5 con las posturas B y C, y su sonido
al_nido:		; El jugador aparece en la sala 57
	call quita_sprites		;c184   ; ha salido de la pantalla con el
	call quita_plataforma		;c187   ; borra la plataforma
	ld ix,0e074h		;c18a   ; la ficha del jugador
	ld (ix+000h),000h		;c18e   ; el jugador ya no esta
	ld a,039h		;c192   ; al nido: la sala 57
	ld (0e00ah),a		;c194   ; guarda la sala
	ld hl,0e01ah		;c197   ; como esta el jugador
	res 4,(hl)		;c19a   ; despierto
	pop hl			;c19c
	call limpia_y_monta		;c19d   ; borra las demas fichas y monta la sala
	jp guarda_entrada		;c1a0   ; guarda por donde entro el jugador, para volver si muere
pon_puntos:		; Tipo 5 con las posturas B y C, y su sonido
	ld (0e070h),bc		;c1a3   ; guarda que numero de puntos sale
	ld (ix+00fh),005h		;c1a7   ; se convierte en numeros
	ld e,00ah		;c1ab   ; diez pasos por postura
	call anima_una		;c1ad   ; postura siguiente, de C a B, cada E pasos
	ld hl,09b4bh		;c1b0
	jp pon_efecto		;c1b3   ; efecto en el canal que este libre
rut_sudor:		; Tipo 8: las gotas sobre la cabeza
	ld c,000h		;c1b6
	ld b,003h		;c1b8
	ld e,004h		;c1ba
	call anima_una		;c1bc   ; postura siguiente, de C a B, cada E pasos
	call sitio_jugador		;c1bf   ; va encima del jugador
	inc d			;c1c2
	jp pon_sitio		;c1c3   ; pone la posicion DE, HL
gasta_comida:		; Cada tres segundos, un punto menos de viveres y de agua; a cero se muere
	ld a,(0e004h)		;c1c6   ; 1 se juega, 0 grabacion, 0xFF grabacion acabada
	or a			;c1c9
	ret z			;c1ca
	call ha_pasado_un_segundo		;c1cb   ; solo al pasar un segundo
	ret z			;c1ce   ; con una grabacion, no
	ld a,(0e028h)		;c1cf   ; un segundo mas
	inc a			;c1d2
	ld (0e028h),a		;c1d3   ; guarda segundos para gastar comida
	cp 003h		;c1d6   ; cada tres
	ret nz			;c1d8
	xor a			;c1d9
	ld (0e028h),a		;c1da   ; guarda segundos para gastar comida
	ld a,(0e013h)		;c1dd   ; los viveres
	or a			;c1e0
	jr z,gasta_comida_1		;c1e1
	dec a			;c1e3   ; un punto menos de comida
	ld (0e013h),a		;c1e4   ; guarda los viveres
gasta_comida_1:
	ld a,(0e014h)		;c1e7   ; el agua
	or a			;c1ea
	jr z,gasta_comida_2		;c1eb
	dec a			;c1ed   ; y de bebida
	ld (0e014h),a		;c1ee   ; guarda el agua
gasta_comida_2:
	call barra_comida		;c1f1   ; la barra de la comida
	ld a,(0e013h)		;c1f4   ; los viveres
	or a			;c1f7
	jp z,mata_jugador		;c1f8   ; sin comida, muere
	call barra_bebida		;c1fb   ; y la de la bebida
	ld a,(0e014h)		;c1fe   ; el agua
	or a			;c201
	jp z,mata_jugador		;c202   ; sin bebida, muere
	ret			;c205
mueve_plataforma:		; La plataforma anda, baja y vuelve
	ld bc,(0e023h)		;c206   ; columna y fila de la plataforma
	ld a,c			;c20a
	cp 020h		;c20b   ; se ha salido
	jr c,mueve_plataforma_1		;c20d
	add a,008h		;c20f
	cp 020h		;c211
	jr c,mueve_plataforma_1		;c213
	xor a			;c215
	ld (0e025h),a		;c216   ; guarda 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	ret			;c219
mueve_plataforma_1:
	ld a,(0e022h)		;c21a   ; cuenta de la plataforma
	inc a			;c21d
	ld (0e022h),a		;c21e   ; guarda cuenta de la plataforma
	cp 006h		;c221   ; cada seis vueltas
	ret nz			;c223
	xor a			;c224
	ld (0e022h),a		;c225   ; guarda cuenta de la plataforma
	ld bc,(0e023h)		;c228   ; columna y fila de la plataforma
	bit 7,c		;c22c
	jr nz,mueve_plataforma_3		;c22e
	inc b			;c230   ; lo que hay debajo
	call dir_mapa		;c231   ; HL, la loseta de la columna C y la fila B
	ld a,(hl)			;c234
	or a			;c235
	jr nz,mueve_plataforma_2		;c236   ; esta apoyada
	ld a,003h		;c238   ; baja
	ld (0e025h),a		;c23a   ; guarda 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	call borra_plataforma		;c23d   ; repone el fondo de sus ocho losetas
	ld bc,(0e023h)		;c240   ; columna y fila de la plataforma
	inc b			;c244
	ld (0e023h),bc		;c245   ; una fila mas abajo
	call pinta_plataforma		;c249   ; pinta sus losetas
	jp arrastra_jugador		;c24c   ; si va encima, se mueve con ella
mueve_plataforma_2:
	ld a,(0e025h)		;c24f   ; 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	cp 002h		;c252   ; iba hacia la izquierda?
	jr z,mueve_plataforma_5		;c254
mueve_plataforma_3:
	ld bc,(0e023h)		;c256   ; columna y fila de la plataforma
	ld a,008h		;c25a   ; la columna de delante
	add a,c			;c25c
	cp 020h		;c25d
	jr nc,mueve_plataforma_4		;c25f
	ld c,a			;c261
	call dir_mapa		;c262   ; HL, la loseta de la columna C y la fila B
	ld a,(hl)			;c265
	or a			;c266
	jr nz,mueve_plataforma_5		;c267   ; hay algo delante
mueve_plataforma_4:
	ld a,001h		;c269
	ld (0e025h),a		;c26b   ; guarda 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	call borra_plataforma		;c26e   ; repone el fondo de sus ocho losetas
	ld bc,(0e023h)		;c271   ; columna y fila de la plataforma
	inc c			;c275
	ld (0e023h),bc		;c276   ; una columna mas
	call pinta_plataforma		;c27a   ; pinta sus losetas
	jp arrastra_jugador		;c27d   ; si va encima, se mueve con ella
mueve_plataforma_5:
	ld bc,(0e023h)		;c280   ; y detras?
	dec c			;c284
	call dir_mapa		;c285   ; HL, la loseta de la columna C y la fila B
	ld a,(hl)			;c288
	or a			;c289
	jr nz,mueve_plataforma_6		;c28a
	ld a,002h		;c28c
	ld (0e025h),a		;c28e   ; guarda 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	call borra_plataforma		;c291   ; repone el fondo de sus ocho losetas
	ld bc,(0e023h)		;c294   ; columna y fila de la plataforma
	dec c			;c298
	ld (0e023h),bc		;c299   ; una columna menos
	call pinta_plataforma		;c29d   ; pinta sus losetas
	jp arrastra_jugador		;c2a0   ; si va encima, se mueve con ella
mueve_plataforma_6:
	ld a,003h		;c2a3   ; quieta
	ld (0e025h),a		;c2a5   ; guarda 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	ret			;c2a8
borra_plataforma:		; Repone el fondo de sus ocho losetas
	ld bc,(0e023h)		;c2a9   ; columna y fila de la plataforma
	ld a,008h		;c2ad   ; ocho losetas
borra_plataforma_1:
	push af			;c2af
	push bc			;c2b0
	ld a,c			;c2b1
	cp 020h		;c2b2
	jr nc,borra_plataforma_2		;c2b4
	xor a			;c2b6
	call pon_loseta		;c2b7   ; escribe la loseta A en el mapa
	ld de,07adfh		;c2ba   ; la loseta vacia
	call vuelca_loseta		;c2bd   ; una loseta, con su color
borra_plataforma_2:
	pop bc			;c2c0
	inc c			;c2c1
	pop af			;c2c2
	dec a			;c2c3
	jr nz,borra_plataforma_1		;c2c4
	ret			;c2c6
pinta_plataforma:		; Pinta sus losetas
	ld iy,0a519h		;c2c7   ; las ocho losetas de la plataforma, y donde esta su dibujo
	ld bc,(0e023h)		;c2cb   ; columna y fila de la plataforma
pinta_plataforma_1:
	ld a,(iy+000h)		;c2cf   ; un 0: no hay mas
	or a			;c2d2
	ret z			;c2d3
	push bc			;c2d4
	ld a,c			;c2d5
	cp 020h		;c2d6
	jr nc,pinta_plataforma_2		;c2d8
	ld a,(iy+000h)		;c2da   ; la loseta
	call pon_loseta		;c2dd   ; escribe la loseta A en el mapa
	ld e,(iy+001h)		;c2e0   ; su dibujo
	ld d,(iy+002h)		;c2e3
	call vuelca_loseta		;c2e6   ; una loseta, con su color
pinta_plataforma_2:
	inc iy		;c2e9
	inc iy		;c2eb
	inc iy		;c2ed
	pop bc			;c2ef
	inc c			;c2f0
	jr pinta_plataforma_1		;c2f1
arrastra_jugador:		; Si va encima, se mueve con ella
	ld a,(0e00fh)		;c2f3   ; la loseta que pisa
	cp 0d9h		;c2f6   ; el jugador va encima?
	ret nz			;c2f8
	ld ix,0e074h		;c2f9   ; la ficha del jugador
	ld iy,0e100h		;c2fd   ; la ficha de la pertiga
	ld a,(0e025h)		;c301   ; 0 no hay plataforma, 1 a la derecha, 2 a la izquierda, 3 baja
	cp 001h		;c304
	jr nz,arrastra_jugador_1		;c306
	inc (ix+00ch)		;c308   ; los dos a la derecha
	inc (iy+00ch)		;c30b   ; X, en losetas
	ret			;c30e
arrastra_jugador_1:
	cp 002h		;c30f
	jr nz,arrastra_jugador_2		;c311
	dec (ix+00ch)		;c313   ; a la izquierda
	dec (iy+00ch)		;c316   ; X, en losetas
	ret			;c319
arrastra_jugador_2:
	cp 003h		;c31a
	ret nz			;c31c
	inc (ix+00eh)		;c31d   ; o hacia abajo
	inc (iy+00eh)		;c320   ; Y, en losetas
	ret			;c323
buitre_en_el_nido:		; En la sala 57 suelta al jugador y se va
	ld (ix+002h),008h		;c324   ; cuenta o rumbo
	ld a,(ix+00ch)		;c328   ; X, en losetas
	cp 016h		;c32b   ; hasta la columna 22
	ret c			;c32d
	set 4,(ix+000h)		;c32e   ; marca: para borrar
	ld hl,0e01ah		;c332   ; como esta el jugador
	res 7,(hl)		;c335
	res 0,(hl)		;c337
	ret			;c339
rut_planta:		; Tipo 9: la planta carnivora, que se traga al jugador
	bit 7,(ix+011h)		;c33a   ; pared encima?
	jr nz,rut_planta_5		;c33e
	ld l,010h		;c340
	ld e,01ah		;c342   ; 26 por 16 puntos
	call toca_jugador		;c344   ; acarreo si la ficha toca al jugador
	jr nc,rut_planta_1		;c347
	ld hl,0e01ah		;c349   ; como esta el jugador
	set 5,(hl)		;c34c
	ld (ix+002h),04bh		;c34e   ; 75 pasos con el dentro
	ld (ix+011h),0ffh		;c352   ; suelo, paredes y salto
	push ix		;c356
	call quita_pertiga		;c358   ; marca la pertiga para borrarla
	pop ix		;c35b
rut_planta_1:
	bit 0,(ix+001h)		;c35d   ; ya ha cerrado la boca?
	jr nz,rut_planta_4		;c361
	ld bc,00100h		;c363
	call distancia_x		;c366   ; columnas hasta el jugador
	jr nc,rut_planta_2		;c369
	ld bc,00403h		;c36b
rut_planta_2:
	or a			;c36e
	jr nz,rut_planta_3		;c36f   ; lo tiene al lado?
	set 0,(ix+001h)		;c371   ; marca: clavado
	jr rut_planta_4		;c375
rut_planta_3:
	ld e,007h		;c377
	call anima_una		;c379   ; postura siguiente, de C a B, cada E pasos
	ret			;c37c
rut_planta_4:
	ld b,002h		;c37d   ; se queda mirandolo
	ld c,002h		;c37f
	ld e,028h		;c381
	call anima_una		;c383   ; postura siguiente, de C a B, cada E pasos
	ret nc			;c386
	res 0,(ix+001h)		;c387   ; quita: clavado
	ret			;c38b
rut_planta_5:
	call lee_sitio		;c38c   ; DE y HL, la posicion de la ficha
	ld a,002h		;c38f
	ld bc,00100h		;c391   ; lo zarandea
	cp (ix+010h)		;c394   ; postura
	jr nc,rut_planta_6		;c397
	ld a,0feh		;c399
	ld bc,00403h		;c39b
rut_planta_6:
	push ix		;c39e
	push af			;c3a0
	add a,d			;c3a1
	ld d,a			;c3a2
	ld ix,0e074h		;c3a3   ; la ficha del jugador
	pop af			;c3a7
	neg		;c3a8   ; cambia de lado
	ld (ix+013h),a		;c3aa   ; velocidad en X
	call pon_sitio		;c3ad   ; pone la posicion DE, HL
	pop ix		;c3b0
	dec (ix+002h)		;c3b2   ; un paso menos
	jr z,rut_planta_7		;c3b5
	jp rut_planta_3		;c3b7
rut_planta_7:
	ld (ix+011h),000h		;c3ba   ; suelo, paredes y salto
	pop hl			;c3be
	jp pierde_vida		;c3bf   ; y se lo traga
rut_interruptor:		; Tipo 10: al darle con el bumeran hace lo que diga su rutina
	bit 7,(ix+001h)		;c3c2   ; ya esta cambiado
	ret nz			;c3c6
	ld l,008h		;c3c7
	ld e,010h		;c3c9
	call toca_bumeran		;c3cb   ; acarreo si la toca el bumeran
	ret nc			;c3ce
	set 7,(ix+001h)		;c3cf   ; ya no se puede volver a dar
	inc (ix+010h)		;c3d3   ; la otra postura
	ld hl,09ba3h		;c3d6
	call pon_efecto		;c3d9   ; efecto en el canal que este libre
	ld l,(ix+020h)		;c3dc   ; su guion
	ld h,(ix+021h)		;c3df   ; su guion, byte alto
	jp (hl)			;c3e2   ; abre lo que toque
rut_lapida:		; Tipo 24: cae sobre el jugador
	inc (ix+00eh)		;c3e3   ; Y, en losetas
	ld l,014h		;c3e6   ; 20 por 16 puntos
	ld e,010h		;c3e8
	call toca_jugador		;c3ea   ; acarreo si la ficha toca al jugador
	dec (ix+00eh)		;c3ed   ; Y, en losetas
	jr nc,rut_lapida_1		;c3f0
	pop hl			;c3f2
	jp mata_jugador		;c3f3   ; el jugador muere
rut_lapida_1:
	ld c,000h		;c3f6
	ld b,001h		;c3f8
	ld e,000h		;c3fa
	call anima_una		;c3fc   ; postura siguiente, de C a B, cada E pasos
	ret nc			;c3ff
	call avanza_triple		;c400   ; avanza, y dos veces mas en X
	call mira_suelo		;c403   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;c406   ; que bordes toca
	and 0f0h		;c409
	ret z			;c40b
	set 4,(ix+000h)		;c40c   ; marca: para borrar
	jp vuelve_atras		;c410   ; la posicion anterior vuelve a ser la nueva
rut_rebota:		; Tipos 25 y 33: va rebotando y mata al tocar
	call rebota_y_mata		;c413   ; se mueve y mata al tocar
	ret z			;c416
	set 4,(ix+000h)		;c417   ; marca: para borrar
	jp vuelve_atras		;c41b   ; la posicion anterior vuelve a ser la nueva
rut_lanzas:		; Tipo 34: las lanzas que caen del techo
	ld l,005h		;c41e
	ld e,010h		;c420
	call toca_jugador		;c422   ; cinco por 16
	jr nc,rut_lanzas_2		;c425
	pop hl			;c427
	call mata_jugador		;c428   ; el jugador muere
rut_lanzas_1:
	set 4,(ix+000h)		;c42b   ; la borra
	ld a,(0e016h)		;c42f   ; una lanza menos
	dec a			;c432
	ld (0e016h),a		;c433   ; guarda lanzas a la vez
	jp vuelve_atras		;c436   ; la posicion anterior vuelve a ser la nueva
rut_lanzas_2:
	inc (ix+00eh)		;c439   ; Y, en losetas
	call mira_suelo		;c43c   ; hasta que da en el suelo
	ld a,(ix+001h)		;c43f   ; que bordes toca
	and 070h		;c442
	jr nz,rut_lanzas_1		;c444
	ret			;c446
rut_idolo:		; Tipo 35: solo se anima
	ld c,000h		;c447
	ld b,001h		;c449
	ld e,008h		;c44b
	jp anima_vuelta		;c44d   ; lo mismo, dando la vuelta con la figura del reves
rut_fuego:		; Tipo 39: sale por un lado y baja
	ld l,008h		;c450   ; ocho por ocho
	ld e,008h		;c452
	call toca_jugador		;c454   ; acarreo si la ficha toca al jugador
	jr nc,rut_fuego_1		;c457
	pop hl			;c459
	jp mata_jugador		;c45a   ; el jugador muere
rut_fuego_1:
	bit 7,(ix+002h)		;c45d   ; cuenta o rumbo
	jr nz,rut_fuego_3		;c461
	ld e,0ffh		;c463
	bit 7,(ix+013h)		;c465   ; hacia la izquierda?
	jr nz,rut_fuego_2		;c469
	ld e,001h		;c46b
rut_fuego_2:
	ld a,(ix+00ch)		;c46d   ; X, en losetas
	add a,e			;c470
	ld (ix+00ch),a		;c471   ; X, en losetas
	cp 00fh		;c474   ; en la columna 15 baja
	jr nz,rut_fuego_4		;c476
	set 7,(ix+002h)		;c478   ; cuenta o rumbo
	jr rut_fuego_4		;c47c
rut_fuego_3:
	inc (ix+00eh)		;c47e   ; o una fila hacia abajo
rut_fuego_4:
	ld bc,00100h		;c481
	ld e,000h		;c484
	call anima_vuelta		;c486   ; lo mismo, dando la vuelta con la figura del reves
	call mira_suelo		;c489   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;c48c   ; que bordes toca
	and 0f0h		;c48f
	ret z			;c491
	ld hl,0e01bh		;c492   ; fichas del tipo 39 a la vez
	dec (hl)			;c495
	set 4,(ix+000h)		;c496   ; marca: para borrar
	ret			;c49a   ; uno menos
rut_gota:		; Tipo 46
	bit 7,(ix+002h)		;c49b   ; cuenta o rumbo
	jr nz,rut_gota_1		;c49f
	ld e,002h		;c4a1
	ld c,000h		;c4a3
	ld b,003h		;c4a5
	call anima_una		;c4a7   ; las posturas de caer
	ret nc			;c4aa
	or a			;c4ab
	ret z			;c4ac
	ld (ix+010h),a		;c4ad   ; postura
	set 7,(ix+002h)		;c4b0   ; cuenta o rumbo
rut_gota_1:
	ld l,004h		;c4b4
	ld e,004h		;c4b6
	call toca_jugador		;c4b8   ; acarreo si la ficha toca al jugador
	jr nc,rut_gota_2		;c4bb
	pop hl			;c4bd
	jp mata_jugador		;c4be   ; el jugador muere
rut_gota_2:
	call avanza_doble		;c4c1   ; avanza, y otra vez en X
	call mira_suelo		;c4c4   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;c4c7   ; que bordes toca
	and 0b0h		;c4ca
	ret z			;c4cc
	set 4,(ix+000h)		;c4cd   ; marca: para borrar
	ret			;c4d1
rut_letrero:		; Tipo 51: las gemas del final van a su sitio
	bit 7,(ix+001h)		;c4d2   ; arriba del todo?
	jr z,rut_letrero_1		;c4d6
	ld (ix+00dh),000h		;c4d8   ; Y, fraccion
	ld (ix+00bh),000h		;c4dc   ; X, fraccion
	ret			;c4e0
rut_letrero_1:
	ld a,(ix+00eh)		;c4e1   ; hasta la fila 0
	or a			;c4e4
	ld c,000h		;c4e5
	jr z,rut_letrero_2		;c4e7
	ld c,0c0h		;c4e9
rut_letrero_2:
	ld (ix+014h),c		;c4eb   ; velocidad en Y
	ld a,(ix+00ch)		;c4ee   ; X, en losetas
	cp (ix+002h)		;c4f1   ; y su columna
	ld b,000h		;c4f4
	jr z,rut_letrero_3		;c4f6
	ld b,060h		;c4f8
rut_letrero_3:
	ld (ix+013h),b		;c4fa   ; velocidad en X
	ld a,c			;c4fd
	or b			;c4fe
	jp nz,avanza_doble		;c4ff   ; avanza, y otra vez en X
	set 7,(ix+001h)		;c502   ; ya esta en su sitio
	ret			;c506

; ----------------------------------------------------------------------
; =====  Trampas y pasos de las salas  =====
; ----------------------------------------------------------------------
trampilla:		; Suelo falso: cae a la sala 55 o a la 58, al azar
	ld a,(0e00fh)		;c507   ; la loseta que pisa
	cp 0cah		;c50a   ; la loseta del suelo falso
	ret c			;c50c
	cp 0cdh		;c50d
	ret nc			;c50f
	call copia_entrada		;c510   ; se acuerda de donde estaba
	call azar		;c513   ; un numero al azar en A
	ld e,037h		;c516   ; a la sala 55
	bit 0,a		;c518
	jr z,cae_a_sala		;c51a   ; entra en la sala E
	ld e,03ah		;c51c   ; o a la 58
cae_a_sala:		; Entra en la sala E
	ld a,e			;c51e
	ld (0e00ah),a		;c51f   ; la sala nueva
	call carga_sala		;c522   ; monta la sala
	call guarda_entrada		;c525   ; y guarda la entrada
	ret			;c528
paso_43:		; Baja de la sala 43 a la 44
	ld a,(0e00fh)		;c529   ; la loseta que pisa
	cp 0f5h		;c52c
	ret c			;c52e
	cp 0f8h		;c52f
	ret nc			;c531
	ld e,02ch		;c532   ; a la sala 44
	jr cae_a_sala		;c534   ; entra en la sala E
paso_52:		; Sale de la sala 52 a la 53
	ld a,(0e00fh)		;c536   ; la loseta que pisa
	cp 0f5h		;c539
	ret c			;c53b
	cp 0f8h		;c53c
	ret nc			;c53e
	ld e,035h		;c53f   ; a la sala 53
	jr cae_a_sala		;c541   ; entra en la sala E
pinchos_suelo:		; Los pinchos de las salas 45, 47, 49 y 50 matan
	ld a,(0e00fh)		;c543   ; la loseta que pisa
	cp 0f9h		;c546   ; las losetas de los pinchos
	ret c			;c548
	cp 0fbh		;c549
	jp c,mata_jugador		;c54b   ; el jugador muere
	ret			;c54e
fuego_35:		; El fuego de la sala 35 mata
	ld a,(0e00fh)		;c54f   ; la loseta que pisa
	cp 08bh		;c552   ; las del fuego
	ret c			;c554
	cp 08eh		;c555
	jp c,mata_jugador		;c557   ; el jugador muere
	ret			;c55a
lanzas_29:		; Las baldosas de la sala 29 sueltan lanzas
	ld iy,0a531h		;c55b   ; en que columnas caen lanzas en las salas 29 a 32
	jr suelta_lanzas		;c55f   ; crea las lanzas que tocan, tres como mucho
lanzas_30:		; Las de la sala 30
	ld iy,0a539h		;c561
	jr suelta_lanzas		;c565   ; crea las lanzas que tocan, tres como mucho
lanzas_31:		; Las de la sala 31
	ld iy,0a542h		;c567
	jr suelta_lanzas		;c56b   ; crea las lanzas que tocan, tres como mucho
lanzas_32:		; Las de la sala 32
	ld iy,0a549h		;c56d
suelta_lanzas:		; Crea las lanzas que tocan, tres como mucho
	ld a,(0e016h)		;c571   ; lanzas a la vez
	cp 003h		;c574   ; tres lanzas como mucho
	ret nc			;c576
	ld a,(0e00fh)		;c577   ; la loseta que pisa
	cp 0c0h		;c57a   ; la baldosa que las suelta
	ret c			;c57c
	cp 0c2h		;c57d
	ret nc			;c57f
	ld a,001h		;c580
	ld (0e058h),a		;c582   ; guarda para guardar un momento
	ld a,022h		;c585   ; tipo 34
	ld (0e059h),a		;c587   ; guarda para guardar un momento
	ld ix,0e074h		;c58a   ; la ficha del jugador
	ld a,(ix+00ch)		;c58e   ; X, en losetas
	sub 006h		;c591   ; seis columnas antes que el jugador
	jr nc,suelta_lanzas_1		;c593
	xor a			;c595
suelta_lanzas_1:
	inc iy		;c596
	bit 7,(iy+000h)		;c598
	ret nz			;c59c
	cp (iy+000h)		;c59d   ; la primera desde ahi
	jr nc,suelta_lanzas_1		;c5a0
suelta_lanzas_2:
	bit 7,(iy+000h)		;c5a2   ; 0xFF: no hay mas
	ret nz			;c5a6
	ld a,(0e016h)		;c5a7   ; lanzas a la vez
	cp 003h		;c5aa
	ret z			;c5ac
	call busca_hueco		;c5ad   ; una ficha libre de las siete de los demas, y a la lista
	ret c			;c5b0
	ld a,(0e016h)		;c5b1   ; lanzas a la vez
	inc a			;c5b4   ; una lanza mas
	ld (0e016h),a		;c5b5   ; guarda lanzas a la vez
	ld a,(0e058h)		;c5b8   ; para guardar un momento
	ld h,a			;c5bb
	ld a,(iy+000h)		;c5bc   ; su columna
	ld d,a			;c5bf
	ld a,(0e059h)		;c5c0   ; para guardar un momento
	ld b,a			;c5c3
	xor a			;c5c4
	ld l,a			;c5c5
	ld e,a			;c5c6
	ld c,a			;c5c7
	inc iy		;c5c8
	call ficha_con_datos		;c5ca   ; la crea
	jr suelta_lanzas_2		;c5cd
llega_tipo_24:		; De vez en cuando entra uno del tipo 24
	ld a,018h		;c5cf
	call busca_tipo		;c5d1   ; IY, la primera ficha del tipo A
	ret nc			;c5d4
	call azar		;c5d5   ; un numero al azar en A
	cp 0fbh		;c5d8   ; cuatro veces de cada 256
	ret c			;c5da
	ld ix,0e074h		;c5db   ; la ficha del jugador
	ld d,000h		;c5df
	ld e,060h		;c5e1
	ld a,(ix+00ch)		;c5e3   ; X, en losetas
	cp 010h		;c5e6   ; en que mitad esta el jugador?
	jr nc,llega_tipo_24_1		;c5e8
	ld d,01ch		;c5ea   ; sale por la derecha
	ld e,0a0h		;c5ec
llega_tipo_24_1:
	ld (0e058h),de		;c5ee   ; guarda para guardar un momento
	call busca_hueco		;c5f2   ; una ficha libre de las siete de los demas, y a la lista
	ret c			;c5f5
	ld hl,0e219h		;c5f6   ; cuantas fichas hay en la lista
	dec (hl)			;c5f9   ; delante de todo
	xor a			;c5fa
	call mete_en_lista		;c5fb   ; mete una ficha en su sitio de la lista de dibujo
	ld de,(0e058h)		;c5fe   ; para guardar un momento
	ld h,010h		;c602   ; en la fila 16
	ld l,000h		;c604
	ld a,e			;c606
	ld b,018h		;c607
	ld c,l			;c609
	ld e,l			;c60a
	jp ficha_con_datos		;c60b   ; la crea
llega_tipo_25:		; De vez en cuando sale uno del tipo 25
	ld a,019h		;c60e
	call busca_tipo		;c610   ; IY, la primera ficha del tipo A
	ret nc			;c613
	call sitio_al_azar		;c614   ; un sitio al azar, y en A su loseta
	or a			;c617
	ret z			;c618
	call azar		;c619   ; un numero al azar en A
	or a			;c61c
	ret nz			;c61d   ; una vez de cada 256
	ld a,019h		;c61e
	ld (0e052h),a		;c620   ; guarda para guardar un momento
	call crea_hacia_jugador		;c623   ; una ficha que va hacia el jugador
	ld iy,0afc0h		;c626   ; rebota
	jp pon_guion		;c62a   ; los dos punteros del guion que hay en IY+2
llega_tornado:		; De vez en cuando, el tornado
	ld a,021h		;c62d
	call busca_tipo		;c62f   ; IY, la primera ficha del tipo A
	ret nc			;c632
	call sitio_al_azar		;c633   ; un sitio al azar, y en A su loseta
	or a			;c636
	ret nz			;c637
	call azar		;c638   ; un numero al azar en A
	or a			;c63b
	ret nz			;c63c
	ld a,021h		;c63d   ; tipo 33
	ld (0e052h),a		;c63f   ; guarda para guardar un momento
	call crea_hacia_jugador		;c642   ; una ficha que va hacia el jugador
	ld iy,0afc9h		;c645   ; rebota
	jp pon_guion		;c649   ; los dos punteros del guion que hay en IY+2
crea_hacia_jugador:		; Una ficha que va hacia el jugador
	ld (0e058h),bc		;c64c   ; guarda para guardar un momento
	call busca_hueco		;c650   ; una ficha libre de las siete de los demas, y a la lista
	ret c			;c653
	ld hl,(0e058h)		;c654   ; para guardar un momento
	ld d,l			;c657
	ld a,(0e052h)		;c658   ; para guardar un momento
	ld b,a			;c65b
	xor a			;c65c
	ld c,a			;c65d
	ld l,a			;c65e
	ld e,a			;c65f
	call ficha_con_datos		;c660   ; la crea, sin velocidad
	call apunta_x		;c663   ; y la apunta al jugador
	jp apunta_y		;c666   ; velocidad en Y hacia el jugador
toca_ahora:		; Al azar, y con menos de cuatro a la vez
	call azar		;c669   ; un numero al azar en A
	cp 019h		;c66c   ; una de cada diez
	ret nc			;c66e
quedan_menos_de_4:		; Acarreo si hay menos de cuatro
	ld a,(0e01bh)		;c66f   ; fichas del tipo 39 a la vez
	cp 004h		;c672   ; cuatro a la vez
	ret			;c674
llegan_fuegos:		; Salen los del tipo 39 por los dos lados
	call toca_ahora		;c675   ; al azar, y con menos de cuatro a la vez
	ret nc			;c678
	ld b,002h		;c679
	ld c,000h		;c67b
	ld a,027h		;c67d   ; tipo 39
	ld (0e052h),a		;c67f   ; guarda para guardar un momento
	call crea_hacia_jugador		;c682   ; una ficha que va hacia el jugador
	ld (ix+013h),07fh		;c685   ; hacia la derecha
	ld hl,0e01bh		;c689   ; uno mas
	inc (hl)			;c68c
	call quedan_menos_de_4		;c68d   ; acarreo si hay menos de cuatro
	ret nc			;c690
	ld b,002h		;c691
	ld c,01dh		;c693
	call crea_hacia_jugador		;c695   ; una ficha que va hacia el jugador
	ld (ix+013h),081h		;c698   ; hacia la izquierda
	ld hl,0e01bh		;c69c   ; uno mas
	inc (hl)			;c69f
	ret			;c6a0
puente_49:		; El interruptor de la sala 49
	ld a,00ah		;c6a1   ; el interruptor de esa sala
	call busca_tipo		;c6a3   ; IY, la primera ficha del tipo A
	ret c			;c6a6
	ld a,(iy+010h)		;c6a7   ; postura
	cp 002h		;c6aa   ; ya le han dado
	jp nz,alarga_puente_izq		;c6ac   ; una loseta mas del puente que sale por la izquierda
	ret			;c6af
puente_50:		; El interruptor de la sala 50
	ld a,00ah		;c6b0
	call busca_tipo		;c6b2   ; IY, la primera ficha del tipo A
	ret c			;c6b5
	ld a,(iy+010h)		;c6b6   ; postura
	cp 002h		;c6b9
	jp nz,alarga_puente_der		;c6bb   ; una loseta mas del que sale por la derecha
	ret			;c6be
idolo_28:		; El idolo cuenta las gemas y manda a la puerta que toque
	ld hl,0e01ah		;c6bf   ; como esta el jugador
	bit 1,(hl)		;c6c2   ; la primera vez
	jr nz,idolo_28_1		;c6c4
	set 1,(hl)		;c6c6
	ld a,(0e017h)		;c6c8   ; cuenta las gemas
	ld (0e02ah),a		;c6cb   ; guarda gemas que le quedan por contar al idolo
	or a			;c6ce
	jr z,elige_puerta		;c6cf   ; con las cinco gemas se va a la sala 29
	jp musica_presentacion		;c6d1   ; y toca la musica
idolo_28_1:
	ld a,(0e02ah)		;c6d4   ; gemas que le quedan por contar al idolo
	or a			;c6d7
	jr z,elige_puerta		;c6d8   ; con las cinco gemas se va a la sala 29
	ld a,(0e029h)		;c6da   ; cuenta del idolo
	inc a			;c6dd
	ld (0e029h),a		;c6de   ; guarda cuenta del idolo
	cp 032h		;c6e1   ; cada 50 vueltas
	ret nz			;c6e3
	xor a			;c6e4
	ld (0e029h),a		;c6e5   ; guarda cuenta del idolo
	ld a,(0e02ah)		;c6e8   ; gemas que le quedan por contar al idolo
	dec a			;c6eb
	ld (0e02ah),a		;c6ec   ; guarda gemas que le quedan por contar al idolo
	call busca_hueco		;c6ef   ; una ficha libre de las siete de los demas, y a la lista
	call sitio_jugador		;c6f2   ; DE y HL, la posicion del jugador
	inc h			;c6f5
	inc d			;c6f6
	xor a			;c6f7
	ld c,a			;c6f8
	ld b,033h		;c6f9   ; tipo 51: una gema
	call ficha_con_datos		;c6fb   ; llena una ficha
	ld a,(0e02ah)		;c6fe   ; gemas que le quedan por contar al idolo
	inc a			;c701
	ld e,a			;c702
	add a,a			;c703   ; x 3
	add a,e			;c704
	add a,006h		;c705
	ld (ix+002h),a		;c707   ; a que columna va
	ret			;c70a
elige_puerta:		; Con las cinco gemas se va a la sala 29; sin ellas, a la de la primera que falta
	ld a,(0e029h)		;c70b   ; cuenta del idolo
	inc a			;c70e
	ld (0e029h),a		;c70f   ; guarda cuenta del idolo
	ret nz			;c712   ; espera 256 vueltas
	call quita_sprites		;c713   ; quita los sprites y obliga a repintar
	ld b,005h		;c716
	ld iy,0a4b7h		;c718   ; donde se apuntan las gemas
elige_puerta_1:
	ld l,(iy+000h)		;c71c
	ld h,(iy+001h)		;c71f
	inc iy		;c722
	inc iy		;c724
	bit 7,(hl)		;c726   ; esta cogida?
	jr z,elige_puerta_2		;c728
	djnz elige_puerta_1		;c72a
	ld a,01dh		;c72c   ; las cinco: a la sala 29
	ld (0e00ah),a		;c72e   ; guarda la sala
	ld ix,0e074h		;c731   ; la ficha del jugador
	ld iy,0b192h		;c735   ; los datos del jugador en esa sala
	call ficha_de_sala		;c739   ; llena una ficha con los nueve bytes de la sala
	jp entra_sala		;c73c   ; coloca al jugador y monta la sala
elige_puerta_2:
	ld a,b			;c73f
	ld de,00007h		;c740   ; siete bytes por puerta
	call multiplica		;c743   ; HL = A x DE
	ex de,hl			;c746
	ld iy,0b167h		;c747
	add iy,de		;c74b
	ld a,(iy+000h)		;c74d   ; la sala de la primera que falta
	ld (0e00ah),a		;c750   ; guarda la sala
	inc iy		;c753
	ld ix,0e074h		;c755   ; la ficha del jugador
	call ficha_de_sala		;c759   ; llena una ficha con los nueve bytes de la sala
	jp entra_sala		;c75c   ; y entra
final:		; El encuentro con Livingstone
	ld a,(0e004h)		;c75f   ; 1 se juega, 0 grabacion, 0xFF grabacion acabada
	cp 0ffh		;c762
	jr z,final_1		;c764   ; ha acabado la grabacion?
	or a			;c766
	ret z			;c767
	xor a			;c768
	ld (0e004h),a		;c769   ; guarda 1 se juega, 0 grabacion, 0xFF grabacion acabada
	ld hl,0a512h		;c76c   ; anda solo hasta Livingstone
	ld (0e06eh),hl		;c76f   ; guarda por donde va la grabacion
	jp musica_presentacion		;c772   ; la musica de la presentacion, en los tres canales
final_1:
	call dice_livingstone		;c775   ; Livingstone, supongo
	call cinco_segundos		;c778   ; espera cinco segundos
	call responde		;c77b   ; le contesta que no
	call cinco_segundos		;c77e   ; espera cinco segundos
	call segundos_bocadillos		;c781   ; Continuara, y OK
	call cinco_segundos		;c784   ; espera cinco segundos
	call cinco_segundos		;c787   ; espera cinco segundos
	call limpia_pantalla		;c78a   ; colores a cero, marcador y mapa
	jp a_empezar		;c78d   ; el titulo y la partida
ha_pasado_un_segundo:		; No Z una vez por segundo
	ld hl,0e007h		;c790   ; bit 7, hay musica; bit 6, ha pasado un segundo
	bit 6,(hl)		;c793
	ret z			;c795
	res 6,(hl)		;c796
	ret			;c798
cinco_segundos:		; Espera cinco segundos
	ld a,005h		;c799   ; cinco
	ld (0e058h),a		;c79b   ; guarda para guardar un momento
cinco_segundos_1:
	call ha_pasado_un_segundo		;c79e   ; no Z una vez por segundo
	jr z,cinco_segundos_1		;c7a1
	ld a,(0e058h)		;c7a3   ; para guardar un momento
	dec a			;c7a6   ; uno menos
	ld (0e058h),a		;c7a7   ; guarda para guardar un momento
	jr nz,cinco_segundos_1		;c7aa
	ret			;c7ac
dice_livingstone:		; El bocadillo: Livingstone, supongo
	call busca_hueco		;c7ad   ; una ficha libre de las siete de los demas, y a la lista
	call sitio_jugador		;c7b0   ; DE y HL, la posicion del jugador
	dec h			;c7b3
	dec h			;c7b4
	dec d			;c7b5
	ld b,036h		;c7b6   ; tipo 54
	ld c,000h		;c7b8
	call ficha_con_datos		;c7ba   ; llena una ficha
	jp dibuja_fichas		;c7bd   ; recorre la lista
responde:		; El otro bocadillo: NO
	call busca_hueco		;c7c0   ; una ficha libre de las siete de los demas, y a la lista
	ld h,008h		;c7c3
	ld l,000h		;c7c5
	ld d,018h		;c7c7
	ld e,0e0h		;c7c9
	ld b,037h		;c7cb   ; tipo 55
	ld c,000h		;c7cd
	call ficha_con_datos		;c7cf   ; llena una ficha
	jp dibuja_fichas		;c7d2   ; recorre la lista
segundos_bocadillos:		; Continuara, y OK
	ld a,036h		;c7d5
	call busca_tipo		;c7d7   ; IY, la primera ficha del tipo A
	ld (iy+010h),001h		;c7da   ; la segunda postura
	ld a,037h		;c7de
	call busca_tipo		;c7e0   ; IY, la primera ficha del tipo A
	ld (iy+010h),001h		;c7e3   ; postura
	jp dibuja_fichas		;c7e7   ; recorre la lista

; ----------------------------------------------------------------------
; =====  Los decorados  =====
; ----------------------------------------------------------------------
monta_decorado:		; Monta el decorado de la sala con sus piezas
	ld hl,0e2afh		;c7ea   ; el mapa de losetas de la pantalla
	ld de,0e52fh		;c7ed   ; el mapa anterior, y el sitio donde se montan las figuras
	ld bc,00280h		;c7f0
	ldir		;c7f3
	call borra_mapa		;c7f5   ; el mapa de losetas a cero
	ld a,(0e00ah)		;c7f8   ; la sala
	sla a		;c7fb   ; dos bytes por decorado
	ld e,a			;c7fd
	ld d,000h		;c7fe
	ld hl,07a61h		;c800   ; donde empieza cada uno
	add hl,de			;c803
	ld e,(hl)			;c804
	inc hl			;c805
	ld d,(hl)			;c806
	ld iy,062e9h		;c807   ; el decorado
	add iy,de		;c80b
	ld b,(iy+000h)		;c80d   ; cuantas piezas lleva
	inc iy		;c810
monta_decorado_1:
	push bc			;c812   ; la fila
	ld h,000h		;c813
	ld l,(iy+001h)		;c815   ; fila de la pieza
	add hl,hl			;c818   ; x 32
	add hl,hl			;c819
	add hl,hl			;c81a
	add hl,hl			;c81b
	add hl,hl			;c81c
	ld e,(iy+000h)		;c81d   ; columna de la pieza
	ld d,000h		;c820
	add hl,de			;c822   ; mas la columna
	ld de,0e2afh		;c823   ; el mapa de losetas de la pantalla
	add hl,de			;c826
	ex de,hl			;c827
	ld l,(iy+002h)		;c828   ; que pieza
	ld h,(iy+003h)		;c82b   ; que pieza, byte alto
	ld bc,08ecfh		;c82e   ; la pieza
	add hl,bc			;c831
	ld b,(hl)			;c832   ; su ancho
	inc hl			;c833
	ld c,(hl)			;c834   ; y su alto
	inc hl			;c835
monta_decorado_2:
	push bc			;c836   ; las filas de la pieza
	push de			;c837
monta_decorado_3:
	ld a,(hl)			;c838   ; una loseta
	or a			;c839
	jr z,monta_decorado_4		;c83a   ; la 0 no tapa
	ld (de),a			;c83c   ; la pone en el mapa
monta_decorado_4:
	inc hl			;c83d
	inc de			;c83e
	djnz monta_decorado_3		;c83f   ; hasta el ancho de la pieza
	pop de			;c841   ; a la fila siguiente
	ld a,020h		;c842
	add a,e			;c844
	ld e,a			;c845
	jr nc,monta_decorado_5		;c846
	inc d			;c848
monta_decorado_5:
	pop bc			;c849
	dec c			;c84a
	jr nz,monta_decorado_2		;c84b
	ld de,00004h		;c84d   ; cuatro bytes por pieza
	add iy,de		;c850
	pop bc			;c852
	djnz monta_decorado_1		;c853   ; la pieza siguiente
	jp puentes_al_entrar		;c855   ; deja los puentes de las salas 45, 47, 49 y 50 como estaban
borra_mapa:		; El mapa de losetas a cero
	ld hl,0e2afh		;c858   ; el mapa entero
	ld de,0e2b0h		;c85b   ; el mapa de losetas de la pantalla
	ld bc,0027fh		;c85e
	ld (hl),000h		;c861
	ldir		;c863
	ret			;c865
crea_gente:		; Crea los personajes de la sala que no se hayan recogido
	ld a,(0e00ah)		;c866   ; la sala
	sla a		;c869
	ld d,000h		;c86b
	ld e,a			;c86d
	ld iy,0a638h		;c86e   ; donde esta la ficha de cada una de las 62 salas
	add iy,de		;c872
	ld e,(iy+000h)		;c874
	ld d,(iy+001h)		;c877
	ld (0e072h),de		;c87a   ; guarda la ficha de la sala
	push de			;c87e   ; la ficha de la sala
	pop iy		;c87f
	ld de,00004h		;c881
	add iy,de		;c884
	ld a,(iy+000h)		;c886   ; cuantos son
	ld b,a			;c889
	inc iy		;c88a
	or a			;c88c
	jr z,crea_gente_4		;c88d
crea_gente_1:
	push bc			;c88f
	bit 7,(iy+000h)		;c890   ; ya recogido?
	inc iy		;c894
	jr nz,crea_gente_3		;c896
	xor a			;c898
	cp (iy+000h)		;c899   ; tipo 0: es el jugador
	jr nz,crea_gente_2		;c89c
	ld ix,0e074h		;c89e   ; la ficha del jugador
	bit 7,(ix+000h)		;c8a2   ; el jugador ya esta?
	jr nz,crea_gente_3		;c8a6
	call ficha_de_sala		;c8a8   ; llena una ficha con los nueve bytes de la sala
	call guarda_entrada		;c8ab   ; guarda por donde entro el jugador, para volver si muere
	jr crea_gente_3		;c8ae
crea_gente_2:
	call busca_hueco		;c8b0   ; una ficha libre de las siete de los demas, y a la lista
	call nc,ficha_de_sala		;c8b3   ; llena una ficha con los nueve bytes de la sala
crea_gente_3:
	ld de,00008h		;c8b6   ; nueve bytes cada uno
	add iy,de		;c8b9
	pop bc			;c8bb
	djnz crea_gente_1		;c8bc
crea_gente_4:
	ld (0e06ch),iy		;c8be   ; guarda las rutinas propias de la sala
	ret			;c8c2
rutinas_sala:		; Ejecuta las rutinas propias de la sala
	ld iy,(0e06ch)		;c8c3   ; las rutinas propias de la sala
	ld a,(iy+000h)		;c8c7   ; cuantas rutinas
	or a			;c8ca
	ret z			;c8cb
	ld b,a			;c8cc   ; una por una
	inc iy		;c8cd
rutinas_sala_1:
	push bc			;c8cf
	push iy		;c8d0
	call rutina_iy		;c8d2   ; salta a la que apunta IY
	pop iy		;c8d5
	inc iy		;c8d7
	inc iy		;c8d9
	pop bc			;c8db
	djnz rutinas_sala_1		;c8dc
	ret			;c8de
rutina_iy:		; Salta a la que apunta IY
	ld l,(iy+000h)		;c8df
	ld h,(iy+001h)		;c8e2
	jp (hl)			;c8e5
pon_loseta:		; Escribe la loseta A en el mapa
	push hl			;c8e6
	push bc			;c8e7
	push de			;c8e8
	call dir_mapa		;c8e9   ; HL, la loseta de la columna C y la fila B
	ld (hl),a			;c8ec
	pop de			;c8ed
	pop bc			;c8ee
	pop hl			;c8ef
	ret			;c8f0
puentes_al_entrar:		; Deja los puentes de las salas 45, 47, 49 y 50 como estaban
	ld a,(0e00ah)		;c8f1   ; la sala
	cp 02dh		;c8f4   ; la sala 45
	jp z,hueco_izq_45		;c8f6   ; en la 45, el hueco
	cp 02fh		;c8f9   ; la 47
	jp z,hueco_der_47		;c8fb   ; en la 47, el hueco
	cp 031h		;c8fe   ; la 49
	jp z,puente_izq_49		;c900   ; losetas del puente en la sala 49
	cp 032h		;c903   ; la 50
	jp z,puente_der_50		;c905   ; losetas del puente en la sala 50
	ret			;c908
alarga_puente_izq:		; Una loseta mas del puente que sale por la izquierda
	ld a,(0e026h)		;c909   ; losetas del puente izquierdo
	cp 016h		;c90c
	ret z			;c90e
	inc a			;c90f
	ld (0e026h),a		;c910   ; guarda losetas del puente izquierdo
	add a,004h		;c913
	ld c,a			;c915
	jr alarga_puente_der_1		;c916
alarga_puente_der:		; Una loseta mas del que sale por la derecha
	ld a,(0e027h)		;c918   ; losetas del puente derecho
	cp 016h		;c91b
	ret z			;c91d
	inc a			;c91e
	ld (0e027h),a		;c91f   ; guarda losetas del puente derecho
	sub 01bh		;c922
	neg		;c924
	ld c,a			;c926
alarga_puente_der_1:
	ld b,010h		;c927
	ld a,0f9h		;c929
	call pon_loseta		;c92b   ; escribe la loseta A en el mapa
	ld de,082a7h		;c92e
	call vuelca_loseta		;c931   ; una loseta, con su color
	inc b			;c934
	ld a,0fah		;c935
	call pon_loseta		;c937   ; escribe la loseta A en el mapa
	ld de,082afh		;c93a
	jp vuelca_loseta		;c93d   ; una loseta, con su color
puente_izq_49:		; Losetas del puente en la sala 49
	ld b,0fah		;c940
	ld c,0f9h		;c942
	ld (0e058h),bc		;c944   ; las dos losetas del puente
	jr hueco_izq_45_1		;c948
hueco_izq_45:		; En la 45, el hueco
	ld bc,00000h		;c94a
	ld (0e058h),bc		;c94d   ; guarda para guardar un momento
hueco_izq_45_1:
	ld a,(0e026h)		;c951   ; losetas del puente izquierdo
	or a			;c954
	ret z			;c955
	ld b,a			;c956
hueco_izq_45_2:
	push bc			;c957   ; tantas como lleve puestas
	ld a,b			;c958
	add a,004h		;c959
	ld c,a			;c95b
	ld b,010h		;c95c   ; las filas 16 y 17
	ld a,(0e058h)		;c95e   ; para guardar un momento
	call pon_loseta		;c961   ; escribe la loseta A en el mapa
	inc b			;c964
	ld a,(0e059h)		;c965   ; para guardar un momento
	call pon_loseta		;c968   ; escribe la loseta A en el mapa
	pop bc			;c96b
	djnz hueco_izq_45_2		;c96c
	ret			;c96e
puente_der_50:		; Losetas del puente en la sala 50
	ld b,0fah		;c96f
	ld c,0f9h		;c971
	ld (0e058h),bc		;c973   ; guarda para guardar un momento
	jr hueco_der_47_1		;c977
hueco_der_47:		; En la 47, el hueco
	ld bc,00000h		;c979
	ld (0e058h),bc		;c97c   ; guarda para guardar un momento
hueco_der_47_1:
	ld a,(0e027h)		;c980   ; losetas del puente derecho
	or a			;c983
	ret z			;c984
	ld b,a			;c985
hueco_der_47_2:
	push bc			;c986
	ld a,b			;c987
	sub 01bh		;c988   ; desde la derecha
	neg		;c98a
	ld c,a			;c98c
	ld b,010h		;c98d
	ld a,(0e058h)		;c98f   ; para guardar un momento
	call pon_loseta		;c992   ; escribe la loseta A en el mapa
	inc b			;c995
	ld a,(0e059h)		;c996   ; para guardar un momento
	call pon_loseta		;c999   ; escribe la loseta A en el mapa
	pop bc			;c99c
	djnz hueco_der_47_2		;c99d
	ret			;c99f

; ----------------------------------------------------------------------
; DATOS ordenes_musica: Las doce ordenes de las partituras
;   0xc9a0..0xc9b8  (24 bytes)
DATA_ordenes_musica:
	defb 007h,0cch,011h,0cch,022h,0cch,069h,0cch,08fh,0cch,072h,0cch,0ach,0cch,0b7h,0cch	; c9a0  ....".i...r.....
	defb 0cah,0cch,0ddh,0cch,0e9h,0cch,00eh,0cdh	; c9b0  ........

; ----------------------------------------------------------------------
; DATOS envolvente_nula: Una envolvente que no cambia nada
;   0xc9b8..0xc9b9  (1 bytes)
DATA_envolvente_nula:
	defb 080h	; c9b8

; ======================================================================
; CODIGO 0xc9b9..0xd30f  (2390 bytes)
; ======================================================================


pon_musica:		; HL, DE y BC, las tres partituras
	di			;c9b9
	push hl			;c9ba
	push de			;c9bb
	push bc			;c9bc
	ld hl,0e243h		;c9bd   ; borra los tres canales
	ld (hl),000h		;c9c0
	ld de,0e244h		;c9c2
	ld bc,0004bh		;c9c5
	ldir		;c9c8
	ld a,0f8h		;c9ca   ; todos los tonos, sin ruido
	ld (0e28fh),a		;c9cc   ; guarda la mezcla del PSG: registro 7
	pop bc			;c9cf
	pop de			;c9d0
	pop hl			;c9d1
	ld a,000h		;c9d2   ; canal A
	call pon_canal		;c9d4   ; la partitura HL en el canal A
	push de			;c9d7
	pop hl			;c9d8
	ld a,001h		;c9d9   ; canal B
	call pon_canal		;c9db   ; la partitura HL en el canal A
	push bc			;c9de
	pop hl			;c9df
	ld a,002h		;c9e0   ; canal C
	call pon_canal		;c9e2   ; la partitura HL en el canal A
	ei			;c9e5
	ret			;c9e6
pon_efecto:		; Efecto en el canal que este libre
	xor a			;c9e7
	call pon_efecto_1		;c9e8
	jp z,pon_canal		;c9eb   ; la partitura HL en el canal A
	inc a			;c9ee
	call pon_efecto_1		;c9ef
	jp z,pon_canal		;c9f2   ; la partitura HL en el canal A
	inc a			;c9f5
	call pon_efecto_1		;c9f6
	jp z,pon_canal		;c9f9   ; la partitura HL en el canal A
	ret			;c9fc
pon_efecto_1:
	ld c,a			;c9fd
	or a			;c9fe
	jr z,pon_efecto_3		;c9ff
	dec a			;ca01
	jr z,pon_efecto_2		;ca02
	ld a,(0e275h)		;ca04   ; el canal C
	bit 7,a		;ca07
	ld a,c			;ca09
	ret			;ca0a
pon_efecto_2:
	ld a,(0e25ch)		;ca0b   ; el canal B
	bit 7,a		;ca0e
	ld a,c			;ca10
	ret			;ca11
pon_efecto_3:
	ld a,(0e243h)		;ca12   ; el canal A
	bit 7,a		;ca15
	ld a,c			;ca17
	ret			;ca18
pon_canal:		; La partitura HL en el canal A
	push ix		;ca19
	push de			;ca1b
	or a			;ca1c
	jr nz,pon_canal_1		;ca1d
	ld ix,0e243h		;ca1f   ; el canal A
	ld de,0e291h		;ca23   ; la pila del canal A
	jr pon_canal_3		;ca26
pon_canal_1:
	dec a			;ca28
	jr nz,pon_canal_2		;ca29
	ld ix,0e25ch		;ca2b   ; el canal B
	ld de,0e29bh		;ca2f   ; la pila del canal B
	jr pon_canal_3		;ca32
pon_canal_2:
	ld ix,0e275h		;ca34   ; el canal C
	ld de,0e2a5h		;ca38   ; la pila del canal C
pon_canal_3:
	ld (ix+011h),l		;ca3b   ; por donde va la partitura
	ld (ix+012h),h		;ca3e   ; la partitura, byte alto
	ld hl,0c9b8h		;ca41   ; una envolvente que no cambia nada
	ld (ix+005h),l		;ca44   ; envolvente de volumen
	ld (ix+006h),h		;ca47   ; envolvente de volumen, byte alto
	ld (ix+00bh),l		;ca4a   ; envolvente de tono
	ld (ix+00ch),h		;ca4d   ; envolvente de tono, byte alto
	ld (ix+013h),e		;ca50   ; la pila del canal
	ld (ix+017h),e		;ca53   ; fondo de la pila
	ld (ix+014h),d		;ca56   ; la pila, byte alto
	ld (ix+018h),d		;ca59   ; fondo de la pila, byte alto
	xor a			;ca5c
	set 7,a		;ca5d
	ld (ix+000h),a		;ca5f   ; estado del canal
	xor a			;ca62
	ld (ix+003h),a		;ca63   ; lo que queda de nota
	ld (ix+004h),a		;ca66   ; lo que queda, byte alto
	pop de			;ca69
	pop ix		;ca6a
	ret			;ca6c
toca:		; Un paso de los tres canales y sus registros del PSG
	push ix		;ca6d
	push iy		;ca6f
	ld ix,0e243h		;ca71   ; el canal A
	ld a,001h		;ca75
	call paso_canal		;ca77   ; un paso de un canal
	ld ix,0e25ch		;ca7a   ; el canal B
	ld a,002h		;ca7e
	call paso_canal		;ca80   ; un paso de un canal
	ld ix,0e275h		;ca83   ; el canal C
	ld a,003h		;ca87
	call paso_canal		;ca89   ; un paso de un canal
	call escribe_psg		;ca8c   ; periodos, volumenes, mezcla y ruido
	pop iy		;ca8f
	pop ix		;ca91
	ret			;ca93
escribe_psg:		; Periodos, volumenes, mezcla y ruido
	ld ix,0e243h		;ca94   ; el canal A
	bit 6,(ix+000h)		;ca98   ; en silencio?
	jr nz,escribe_psg_1		;ca9c
	ld a,00ah		;ca9e   ; volumen del canal A
	ld c,(ix+015h)		;caa0   ; volumen que suena
	call pon_psg		;caa3   ; escribe C en el registro A del PSG
	ld a,004h		;caa6   ; y su periodo
	ld c,(ix+001h)		;caa8   ; periodo
	sla c		;caab   ; el periodo, por dos
	push af			;caad
	call pon_psg		;caae   ; escribe C en el registro A del PSG
	pop af			;cab1
	ld a,005h		;cab2
	ld c,(ix+002h)		;cab4   ; periodo, byte alto
	rl c		;cab7   ; y su byte alto, con lo que se lleva
	call pon_psg		;cab9   ; escribe C en el registro A del PSG
escribe_psg_1:
	ld ix,0e25ch		;cabc   ; el canal B
	bit 6,(ix+000h)		;cac0   ; en silencio?
	jr nz,escribe_psg_2		;cac4
	ld a,009h		;cac6   ; volumen del canal B
	ld c,(ix+015h)		;cac8   ; volumen que suena
	call pon_psg		;cacb   ; escribe C en el registro A del PSG
	ld a,002h		;cace   ; y su periodo
	ld c,(ix+001h)		;cad0   ; periodo
	sla c		;cad3   ; el periodo, por dos
	push af			;cad5
	call pon_psg		;cad6   ; escribe C en el registro A del PSG
	pop af			;cad9
	ld a,003h		;cada
	ld c,(ix+002h)		;cadc   ; periodo, byte alto
	rl c		;cadf   ; y su byte alto
	call pon_psg		;cae1   ; escribe C en el registro A del PSG
escribe_psg_2:
	ld ix,0e275h		;cae4   ; el canal C
	bit 6,(ix+000h)		;cae8   ; en silencio?
	jr nz,escribe_psg_3		;caec
	ld a,008h		;caee   ; volumen del canal C
	ld c,(ix+015h)		;caf0   ; volumen que suena
	call pon_psg		;caf3   ; escribe C en el registro A del PSG
	ld a,000h		;caf6   ; y su periodo
	ld c,(ix+001h)		;caf8   ; periodo
	sla c		;cafb   ; el periodo, por dos
	push af			;cafd
	call pon_psg		;cafe   ; escribe C en el registro A del PSG
	pop af			;cb01
	ld a,001h		;cb02
	ld c,(ix+002h)		;cb04   ; periodo, byte alto
	rl c		;cb07   ; y su byte alto
	call pon_psg		;cb09   ; escribe C en el registro A del PSG
escribe_psg_3:
	ld a,(0e28fh)		;cb0c   ; la mezcla del PSG: registro 7
	ld c,a			;cb0f
	ld a,007h		;cb10   ; la mezcla
	call pon_psg		;cb12   ; escribe C en el registro A del PSG
	ld a,(0e28eh)		;cb15   ; periodo del ruido, con el bit 7 si ha cambiado
	bit 7,a		;cb18
	ret z			;cb1a   ; no ha cambiado
	res 7,a		;cb1b   ; el ruido, si ha cambiado
	ld (0e28eh),a		;cb1d   ; guarda periodo del ruido, con el bit 7 si ha cambiado
	ld c,a			;cb20
	ld a,006h		;cb21
	call pon_psg		;cb23   ; escribe C en el registro A del PSG
	ret			;cb26
paso_canal:		; Un paso de un canal: dura la nota o lee la orden siguiente
	bit 7,(ix+000h)		;cb27   ; sonando?
	jr nz,paso_canal_1		;cb2b
	set 6,(ix+000h)		;cb2d   ; marca: en silencio
	ret			;cb31
paso_canal_1:
	ld (0e290h),a		;cb32   ; guarda que canal se esta tocando
	ld c,(ix+003h)		;cb35   ; lo que queda de nota
	ld b,(ix+004h)		;cb38   ; lo que queda, byte alto
	ld a,c			;cb3b   ; queda nota?
	or b			;cb3c
	jr z,paso_canal_2		;cb3d
	dec bc			;cb3f
	ld (ix+003h),c		;cb40   ; lo que queda de nota
	ld (ix+004h),b		;cb43   ; lo que queda, byte alto
	call envolvente_volumen		;cb46   ; suma al volumen el dato siguiente
	call envolvente_tono		;cb49   ; lo mismo con el periodo
	ret			;cb4c
paso_canal_2:
	bit 0,(ix+000h)		;cb4d   ; la partitura ha dicho que pare
	jr nz,paso_canal_3		;cb51
	call lee_orden		;cb53   ; ejecuta la orden siguiente de la partitura
	jr paso_canal_2		;cb56   ; sigue leyendo ordenes
paso_canal_3:
	res 0,(ix+000h)		;cb58   ; quita: partitura acabada
	ret			;cb5c
envolvente_volumen:		; Suma al volumen el dato siguiente; 0x80 repite y 0x81 acaba
	bit 1,(ix+000h)		;cb5d   ; envolvente de volumen acabada?
	ret nz			;cb61   ; ya acabo
	ld a,(ix+009h)		;cb62   ; espera de la de volumen
	or a			;cb65
	jr z,envolvente_volumen_1		;cb66
	dec (ix+009h)		;cb68   ; espera de la de volumen
	ret			;cb6b
envolvente_volumen_1:
	ld a,(ix+00ah)		;cb6c   ; ritmo de la de volumen
	ld (ix+009h),a		;cb6f   ; espera de la de volumen
	ld l,(ix+007h)		;cb72   ; por donde va la de volumen
	ld h,(ix+008h)		;cb75   ; por donde va, byte alto
	ld a,080h		;cb78   ; 0x80: vuelta a empezar
	cp (hl)			;cb7a
	jr nz,envolvente_volumen_2		;cb7b
	ld l,(ix+005h)		;cb7d   ; envolvente de volumen
	ld h,(ix+006h)		;cb80   ; envolvente de volumen, byte alto
	cp (hl)			;cb83
	ret z			;cb84
	jr envolvente_volumen_3		;cb85
envolvente_volumen_2:
	ld a,081h		;cb87   ; 0x81: se queda asi
	cp (hl)			;cb89
	jr nz,envolvente_volumen_3		;cb8a
	set 1,(ix+000h)		;cb8c   ; marca: envolvente de volumen acabada
	ret			;cb90
envolvente_volumen_3:
	ld c,(hl)			;cb91
	inc hl			;cb92
	ld (ix+007h),l		;cb93   ; por donde va la de volumen
	ld (ix+008h),h		;cb96   ; por donde va, byte alto
	ld a,(ix+015h)		;cb99   ; volumen que suena
	add a,c			;cb9c   ; suma al volumen
	and 00fh		;cb9d   ; de 0 a 15
	ld (ix+015h),a		;cb9f   ; volumen que suena
	ret			;cba2
envolvente_tono:		; Lo mismo con el periodo
	bit 2,(ix+000h)		;cba3   ; envolvente de tono acabada?
	ret nz			;cba7
	ld a,(ix+00fh)		;cba8   ; espera de la de tono
	or a			;cbab
	jr z,envolvente_tono_1		;cbac
	dec (ix+00fh)		;cbae   ; espera de la de tono
	ret			;cbb1
envolvente_tono_1:
	ld a,(ix+010h)		;cbb2   ; ritmo de la de tono
	ld (ix+00fh),a		;cbb5   ; espera de la de tono
	ld l,(ix+00dh)		;cbb8   ; por donde va la de tono
	ld h,(ix+00eh)		;cbbb   ; por donde va, byte alto
	ld a,080h		;cbbe   ; 0x80: vuelta a empezar
	cp (hl)			;cbc0
	jr nz,envolvente_tono_2		;cbc1
	ld l,(ix+00bh)		;cbc3   ; envolvente de tono
	ld h,(ix+00ch)		;cbc6   ; envolvente de tono, byte alto
	cp (hl)			;cbc9
	ret z			;cbca
	jr envolvente_tono_3		;cbcb
envolvente_tono_2:
	ld a,081h		;cbcd   ; 0x81: se queda asi
	cp (hl)			;cbcf
	jr nz,envolvente_tono_3		;cbd0
	set 2,(ix+000h)		;cbd2   ; marca: envolvente de tono acabada
	ret			;cbd6
envolvente_tono_3:
	ld c,(hl)			;cbd7
	inc hl			;cbd8
	ld (ix+00dh),l		;cbd9   ; por donde va la de tono
	ld (ix+00eh),h		;cbdc   ; por donde va, byte alto
	ld l,(ix+001h)		;cbdf   ; periodo
	ld h,(ix+002h)		;cbe2   ; periodo, byte alto
	ld b,000h		;cbe5
	bit 7,c		;cbe7   ; con signo
	jr z,envolvente_tono_4		;cbe9
	dec b			;cbeb
envolvente_tono_4:
	add hl,bc			;cbec   ; suma al periodo
	ld (ix+001h),l		;cbed   ; periodo
	ld (ix+002h),h		;cbf0   ; periodo, byte alto
	ret			;cbf3
lee_orden:		; Ejecuta la orden siguiente de la partitura
	ld l,(ix+011h)		;cbf4   ; por donde va la partitura
	ld h,(ix+012h)		;cbf7   ; la partitura, byte alto
	ld e,(hl)			;cbfa   ; la orden
	ld d,000h		;cbfb
	push hl			;cbfd
	ld hl,0c9a0h		;cbfe   ; las doce ordenes de las partituras
	add hl,de			;cc01   ; dos bytes por orden
	ld e,(hl)			;cc02
	inc hl			;cc03
	ld d,(hl)			;cc04
	ex de,hl			;cc05
	jp (hl)			;cc06
mus_fin:		; Orden 0: fin
	pop hl			;cc07
	ld (ix+000h),001h		;cc08   ; estado del canal
	ld (ix+015h),000h		;cc0c   ; volumen que suena
	ret			;cc10
mus_llama:		; Orden 2: llama a otra partitura
	pop hl			;cc11
	inc hl			;cc12
	ld e,(hl)			;cc13   ; la partitura a la que va
	inc hl			;cc14
	ld d,(hl)			;cc15
	inc hl			;cc16
	ex de,hl			;cc17
	ld (ix+011h),l		;cc18   ; por donde va la partitura
	ld (ix+012h),h		;cc1b   ; la partitura, byte alto
	call mete_vuelta		;cc1e   ; guarda DE en la pila del canal
	ret			;cc21
mus_nota:		; Orden 4: nota, con su periodo y lo que dura
	pop hl			;cc22
	ld (ix+000h),081h		;cc23   ; estado del canal
	inc hl			;cc27
	ld e,(hl)			;cc28   ; el periodo
	inc hl			;cc29
	ld d,(hl)			;cc2a
	ld (ix+001h),e		;cc2b   ; periodo
	ld (ix+002h),d		;cc2e   ; periodo, byte alto
	inc hl			;cc31
	ld e,(hl)			;cc32   ; lo que dura
	inc hl			;cc33
	ld d,(hl)			;cc34
	dec de			;cc35
	ld (ix+003h),e		;cc36   ; lo que queda de nota
	ld (ix+004h),d		;cc39   ; lo que queda, byte alto
	ld a,(ix+016h)		;cc3c   ; volumen de la nota
	ld (ix+015h),a		;cc3f   ; volumen que suena
	ld e,(ix+005h)		;cc42   ; las envolventes, desde el principio
	ld d,(ix+006h)		;cc45   ; envolvente de volumen, byte alto
	ld (ix+007h),e		;cc48   ; por donde va la de volumen
	ld (ix+008h),d		;cc4b   ; por donde va, byte alto
	ld a,(ix+00ah)		;cc4e   ; ritmo de la de volumen
	ld (ix+009h),a		;cc51   ; espera de la de volumen
	ld e,(ix+00bh)		;cc54   ; envolvente de tono
	ld d,(ix+00ch)		;cc57   ; envolvente de tono, byte alto
	ld (ix+00dh),e		;cc5a   ; por donde va la de tono
	ld (ix+00eh),d		;cc5d   ; por donde va, byte alto
	ld a,(ix+010h)		;cc60   ; ritmo de la de tono
	ld (ix+00fh),a		;cc63   ; espera de la de tono
	jp mus_registro_2		;cc66
mus_volumen:		; Orden 6: volumen
	pop hl			;cc69
	inc hl			;cc6a
	ld a,(hl)			;cc6b
	ld (ix+016h),a		;cc6c   ; volumen de la nota
	jp mus_registro_2		;cc6f
mus_sin_ruido:		; Orden 10: quita el ruido del canal
	ld hl,0e28fh		;cc72   ; la mezcla del PSG: registro 7
	ld a,(0e290h)		;cc75   ; que canal es
	cp 003h		;cc78
	jr nz,mus_sin_ruido_1		;cc7a
	set 3,(hl)		;cc7c   ; canal C
	jp mus_registro_1		;cc7e
mus_sin_ruido_1:
	cp 002h		;cc81
	jr nz,mus_sin_ruido_2		;cc83
	set 4,(hl)		;cc85   ; canal B
	jp mus_registro_1		;cc87
mus_sin_ruido_2:
	set 5,(hl)		;cc8a   ; canal A
	jp mus_registro_1		;cc8c
mus_ruido:		; Orden 8: pone el ruido en el canal
	ld hl,0e28fh		;cc8f   ; la mezcla del PSG: registro 7
	ld a,(0e290h)		;cc92   ; que canal se esta tocando
	cp 003h		;cc95   ; que canal es
	jr nz,mus_ruido_1		;cc97
	res 3,(hl)		;cc99
	jp mus_registro_1		;cc9b
mus_ruido_1:
	cp 002h		;cc9e
	jr nz,mus_ruido_2		;cca0
	res 4,(hl)		;cca2
	jp mus_registro_1		;cca4
mus_ruido_2:
	res 5,(hl)		;cca7
	jp mus_registro_1		;cca9
mus_periodo_ruido:		; Orden 12: periodo del ruido
	pop hl			;ccac
	inc hl			;ccad
	ld a,(hl)			;ccae
	or 080h		;ccaf   ; marca que ha cambiado
	ld (0e28eh),a		;ccb1   ; guarda periodo del ruido, con el bit 7 si ha cambiado
	jp mus_registro_2		;ccb4
mus_env_volumen:		; Orden 14: envolvente de volumen
	pop hl			;ccb7
	inc hl			;ccb8
	ld a,(hl)			;ccb9
	ld (ix+00ah),a		;ccba   ; ritmo de la de volumen
	inc hl			;ccbd
	ld e,(hl)			;ccbe
	inc hl			;ccbf
	ld d,(hl)			;ccc0
	ld (ix+005h),e		;ccc1   ; envolvente de volumen
	ld (ix+006h),d		;ccc4   ; envolvente de volumen, byte alto
	jp mus_registro_2		;ccc7
mus_env_tono:		; Orden 16: envolvente de tono
	pop hl			;ccca
	inc hl			;cccb
	ld a,(hl)			;cccc
	ld (ix+010h),a		;cccd   ; ritmo de la de tono
	inc hl			;ccd0
	ld e,(hl)			;ccd1
	inc hl			;ccd2
	ld d,(hl)			;ccd3
	ld (ix+00bh),e		;ccd4   ; envolvente de tono
	ld (ix+00ch),d		;ccd7   ; envolvente de tono, byte alto
	jp mus_registro_2		;ccda
mus_salta:		; Orden 18: sigue en otra direccion
	pop hl			;ccdd
	inc hl			;ccde
	ld e,(hl)			;ccdf
	inc hl			;cce0
	ld d,(hl)			;cce1
	ld (ix+011h),e		;cce2   ; por donde va la partitura
	ld (ix+012h),d		;cce5   ; la partitura, byte alto
	ret			;cce8
mus_vuelve:		; Orden 20: vuelve de la llamada
	pop hl			;cce9
	ld l,(ix+013h)		;ccea   ; la pila del canal
	ld h,(ix+014h)		;cced   ; la pila, byte alto
	ld e,(ix+017h)		;ccf0   ; fondo de la pila
	ld d,(ix+018h)		;ccf3   ; fondo de la pila, byte alto
	or a			;ccf6
	sbc hl,de		;ccf7
	jr z,mus_vuelve_1		;ccf9   ; la pila esta vacia: fin
	call saca_vuelta		;ccfb   ; saca DE de la pila del canal
	ld (ix+011h),e		;ccfe   ; por donde va la partitura
	ld (ix+012h),d		;cd01   ; la partitura, byte alto
	ret			;cd04
mus_vuelve_1:
	ld (ix+000h),001h		;cd05   ; estado del canal
	ld (ix+015h),000h		;cd09   ; volumen que suena
	ret			;cd0d
mus_registro:		; Orden 22: escribe un registro del PSG
	pop hl			;cd0e
	inc hl			;cd0f
	ld a,(hl)			;cd10
	inc hl			;cd11
	ld c,(hl)			;cd12   ; el valor
	push hl			;cd13
	call pon_psg		;cd14   ; escribe C en el registro A del PSG
	jp mus_registro_1		;cd17
mus_registro_1:
	pop hl			;cd1a
mus_registro_2:
	inc hl			;cd1b
	ld (ix+011h),l		;cd1c   ; por donde va la partitura
	ld (ix+012h),h		;cd1f   ; la partitura, byte alto
	ret			;cd22
mete_vuelta:		; Guarda DE en la pila del canal
	ld l,(ix+013h)		;cd23   ; la pila del canal
	ld h,(ix+014h)		;cd26   ; la pila, byte alto
	ld (hl),e			;cd29
	inc hl			;cd2a
	ld (hl),d			;cd2b
	inc hl			;cd2c
	ld (ix+013h),l		;cd2d   ; la pila del canal
	ld (ix+014h),h		;cd30   ; la pila, byte alto
	ret			;cd33
saca_vuelta:		; Saca DE de la pila del canal
	ld l,(ix+013h)		;cd34   ; la pila del canal
	ld h,(ix+014h)		;cd37   ; la pila, byte alto
	dec hl			;cd3a
	ld d,(hl)			;cd3b
	dec hl			;cd3c
	ld e,(hl)			;cd3d
	ld (ix+013h),l		;cd3e   ; la pila del canal
	ld (ix+014h),h		;cd41   ; la pila, byte alto
	ret			;cd44

; ----------------------------------------------------------------------
; =====  Movimientos  =====
; ----------------------------------------------------------------------
curva_bumeran:		; La vuelta del bumeran, por cuartos
	ld hl,0e018h		;cd45   ; el arma elegida; en los bits altos, cuales estan en el aire
	bit 7,(hl)		;cd48   ; ya vuelve a la mano
	ret nz			;cd4a
	ld a,(0e01eh)		;cd4b   ; en que cuarto de la vuelta va el bumeran
	cp 005h		;cd4e   ; ha dado las cuatro partes
	jr nz,curva_bumeran_2		;cd50
curva_bumeran_1:
	ld hl,0e018h		;cd52   ; el arma elegida; en los bits altos, cuales estan en el aire
	set 7,(hl)		;cd55
	ret			;cd57
curva_bumeran_2:
	cp 080h		;cd58
	jr z,curva_bumeran_1		;cd5a
	and 00fh		;cd5c
	cp 001h		;cd5e   ; primer cuarto: hacia la izquierda y arriba
	jr nz,curva_bumeran_3		;cd60
	dec (ix+013h)		;cd62   ; velocidad en X
	dec (ix+014h)		;cd65   ; velocidad en Y
	jr curva_bumeran_6		;cd68
curva_bumeran_3:
	cp 002h		;cd6a   ; el segundo
	jr nz,curva_bumeran_4		;cd6c
	dec (ix+013h)		;cd6e   ; velocidad en X
	inc (ix+014h)		;cd71   ; velocidad en Y
	jr curva_bumeran_6		;cd74
curva_bumeran_4:
	cp 003h		;cd76   ; el tercero
	jr nz,curva_bumeran_5		;cd78
	inc (ix+013h)		;cd7a   ; velocidad en X
	inc (ix+014h)		;cd7d   ; velocidad en Y
	jr curva_bumeran_6		;cd80
curva_bumeran_5:
	inc (ix+013h)		;cd82   ; el cuarto
	dec (ix+014h)		;cd85   ; velocidad en Y
curva_bumeran_6:
	ld a,(0e06ah)		;cd88   ; lo que queda de este cuarto de vuelta
	dec a			;cd8b
	ld (0e06ah),a		;cd8c   ; un paso menos de este cuarto
	jp nz,avanza_triple		;cd8f   ; avanza, y dos veces mas en X
	ld a,(0e06bh)		;cd92   ; lo que dura cada cuarto
	ld (0e06ah),a		;cd95   ; guarda lo que queda de este cuarto de vuelta
	ld hl,0e01eh		;cd98   ; cuarto siguiente
	bit 7,(hl)		;cd9b
	jr nz,curva_bumeran_7		;cd9d
	inc (hl)			;cd9f   ; al cuarto siguiente
	ret			;cda0
curva_bumeran_7:
	dec (hl)			;cda1
	ret			;cda2
pon_sitio:		; Pone la posicion DE, HL
	ld (ix+00bh),e		;cda3   ; X, fraccion
	ld (ix+00ch),d		;cda6   ; X, en losetas
	ld (ix+00dh),l		;cda9   ; Y, fraccion
	ld (ix+00eh),h		;cdac   ; Y, en losetas
	ret			;cdaf
sitio_jugador:		; DE y HL, la posicion del jugador
	push ix		;cdb0
	ld ix,0e074h		;cdb2   ; la ficha del jugador
	call lee_sitio		;cdb6   ; DE y HL, la posicion de la ficha
	pop ix		;cdb9
	ret			;cdbb
lee_sitio:		; DE y HL, la posicion de la ficha; Z si mira a la derecha
	ld e,(ix+00bh)		;cdbc   ; X, fraccion
	ld d,(ix+00ch)		;cdbf   ; X, en losetas
	ld l,(ix+00dh)		;cdc2   ; Y, fraccion
	ld h,(ix+00eh)		;cdc5   ; Y, en losetas
	bit 7,(ix+013h)		;cdc8   ; hacia la izquierda?
	ret			;cdcc
resto_acelera:		; Resto: mas velocidad en X. Nadie lo llama
	ld a,(ix+013h)		;cdcd   ; velocidad en X
	cp 07fh		;cdd0
	ret z			;cdd2
	inc (ix+013h)		;cdd3   ; velocidad en X
	ret			;cdd6
resto_frena:		; Resto: menos velocidad en X. Nadie lo llama
	ld a,(ix+013h)		;cdd7   ; velocidad en X
	cp 081h		;cdda
	ret z			;cddc
	dec (ix+013h)		;cddd   ; velocidad en X
	ret			;cde0
cae_mas:		; Mas velocidad hacia abajo
	ld a,(ix+014h)		;cde1   ; velocidad en Y
	cp 07fh		;cde4   ; a tope
	ret z			;cde6
	inc (ix+014h)		;cde7   ; velocidad en Y
	ret			;cdea
sube_mas:		; Mas velocidad hacia arriba
	ld a,(ix+014h)		;cdeb   ; velocidad en Y
	cp 081h		;cdee   ; a tope
	ret z			;cdf0
	dec (ix+014h)		;cdf1   ; velocidad en Y
	ret			;cdf4
avanza_doble:		; Avanza, y otra vez en X
	call avanza		;cdf5   ; suma las dos velocidades a la posicion
	ld c,(ix+013h)		;cdf8   ; velocidad en X
	ld l,(ix+00bh)		;cdfb   ; X, fraccion
	ld h,(ix+00ch)		;cdfe   ; X, en losetas
	call con_signo		;ce01   ; BC, C con su signo
	add hl,bc			;ce04   ; otra vez la misma X
	ld (ix+00bh),l		;ce05   ; X, fraccion
	ld (ix+00ch),h		;ce08   ; X, en losetas
	ret			;ce0b
avanza_triple:		; Avanza, y dos veces mas en X
	call avanza_doble		;ce0c   ; avanza, y otra vez en X
	add hl,bc			;ce0f   ; y otra
	ld (ix+00bh),l		;ce10   ; X, fraccion
	ld (ix+00ch),h		;ce13   ; X, en losetas
	ret			;ce16
resto_rozamiento:		; Resto: pierde velocidad en X y avanza. Nadie lo llama
	ld a,(ix+013h)		;ce17   ; velocidad en X
	or a			;ce1a
	jr z,avanza		;ce1b   ; suma las dos velocidades a la posicion
	bit 7,a		;ce1d
	jr z,resto_rozamiento_1		;ce1f
	inc a			;ce21
	jr resto_rozamiento_2		;ce22
resto_rozamiento_1:
	dec a			;ce24
resto_rozamiento_2:
	ld (ix+013h),a		;ce25   ; velocidad en X
	jr avanza_doble		;ce28   ; avanza, y otra vez en X
avanza:		; Suma las dos velocidades a la posicion
	ld c,(ix+013h)		;ce2a   ; velocidad en X
	ld l,(ix+003h)		;ce2d   ; desde la posicion anterior
	ld h,(ix+004h)		;ce30   ; X anterior
	call con_signo		;ce33   ; BC, C con su signo
	add hl,bc			;ce36
	ld (ix+00bh),l		;ce37   ; X, fraccion
	ld (ix+00ch),h		;ce3a   ; X, en losetas
	ld c,(ix+014h)		;ce3d   ; velocidad en Y
	call con_signo		;ce40   ; BC, C con su signo
	ld l,(ix+005h)		;ce43   ; Y anterior, fraccion
	ld h,(ix+006h)		;ce46   ; Y anterior
	add hl,bc			;ce49
	ld (ix+00dh),l		;ce4a   ; Y, fraccion
	ld (ix+00eh),h		;ce4d   ; Y, en losetas
	ret			;ce50
con_signo:		; BC, C con su signo
	ld b,000h		;ce51
	bit 7,c		;ce53   ; negativo
	ret z			;ce55
	ld b,0ffh		;ce56
	ret			;ce58
rut_guion:		; Los demas tipos: la rutina de su guion (+5)
	ld l,(ix+020h)		;ce59   ; su guion
	ld h,(ix+021h)		;ce5c   ; su guion, byte alto
	ld de,00005h		;ce5f
	add hl,de			;ce62   ; en +5 esta la rutina
	ld a,(hl)			;ce63
	inc hl			;ce64
	ld h,(hl)			;ce65
	ld l,a			;ce66
	jp (hl)			;ce67
anima_guion:		; Se anima con lo que dice su guion
	ld l,(ix+020h)		;ce68   ; su guion
	ld h,(ix+021h)		;ce6b   ; su guion, byte alto
	ld e,(hl)			;ce6e   ; cada cuantos pasos cambia
	bit 7,(ix+013h)		;ce6f   ; mira a la izquierda: las otras posturas
	jr z,anima_guion_1		;ce73
	inc hl			;ce75
	inc hl			;ce76
anima_guion_1:
	inc hl			;ce77
	ld c,(hl)			;ce78   ; la primera
	inc hl			;ce79
	ld b,(hl)			;ce7a   ; la ultima
	jp anima_vuelta		;ce7b   ; lo mismo, dando la vuelta con la figura del reves

; ----------------------------------------------------------------------
; =====  Los enemigos  =====
; ----------------------------------------------------------------------
g_gusano:		; Sale, se esconde y vuelve en otro sitio
	bit 7,(ix+001h)		;ce7e   ; escondido?
	jr nz,g_gusano_2		;ce82
	call toca_por_guion		;ce84   ; mata al tocar
	jr nc,g_gusano_1		;ce87
	pop hl			;ce89
	jp mata_jugador		;ce8a   ; el jugador muere
g_gusano_1:
	call anima_guion		;ce8d   ; se anima con lo que dice su guion
	ret nc			;ce90
	or a			;ce91
	ret z			;ce92
	ld (ix+010h),a		;ce93   ; postura
	set 7,(ix+001h)		;ce96   ; se esconde
	ret			;ce9a
g_gusano_2:
	call sitio_al_azar		;ce9b   ; un sitio al azar, y en A su loseta
	or a			;ce9e   ; la loseta tiene que estar vacia
	ret nz			;ce9f
	call pon_en_sitio		;cea0   ; lo pone en la columna C y la fila B
	ret			;cea3
pon_en_sitio:		; Lo pone en la columna C y la fila B
	ld (ix+004h),c		;cea4   ; X anterior
	ld (ix+00ch),c		;cea7   ; X, en losetas
	ld (ix+006h),b		;ceaa   ; Y anterior
	ld (ix+00eh),b		;cead   ; Y, en losetas
	res 7,(ix+001h)		;ceb0   ; quita: arriba del todo
	ld (ix+010h),000h		;ceb4   ; empieza a salir
	ret			;ceb8
sitio_al_azar:		; Un sitio al azar, y en A su loseta
	call azar		;ceb9   ; un numero al azar en A
	and 01fh		;cebc
	cp 014h		;cebe   ; filas 0 a 19
	ret nc			;cec0
	ld b,a			;cec1
	call azar		;cec2   ; un numero al azar en A
	and 03fh		;cec5
	cp 01dh		;cec7   ; columnas 0 a 28
	ret nc			;cec9
	ld c,a			;ceca
	push bc			;cecb
	call dir_mapa		;cecc   ; HL, la loseta de la columna C y la fila B
	pop bc			;cecf
	ld a,(hl)			;ced0
	ret			;ced1
toca_por_guion:		; Toca al jugador, con el tamano de su guion
	call tamano_guion		;ced2   ; L y E, el tamano
	jp toca_jugador		;ced5   ; acarreo si la ficha toca al jugador
tamano_guion:		; L y E, el tamano
	ld e,(ix+01eh)		;ced8   ; tramos de su guion, o pasos
	ld d,(ix+01fh)		;cedb   ; tramos de su guion, byte alto
	ld iy,00000h		;cede
	add iy,de		;cee2
	ld l,(iy+000h)		;cee4   ; el alto
	ld e,(iy+001h)		;cee7   ; y el ancho
	ret			;ceea
tramo_guion:		; IY, el tramo de recorrido que toca
	ld a,(ix+001h)		;ceeb   ; que bordes toca
	add a,002h		;ceee   ; dos bytes mas alla
	ld h,000h		;cef0
	ld l,a			;cef2
	ld e,(ix+01eh)		;cef3   ; tramos de su guion, o pasos
	ld d,(ix+01fh)		;cef6   ; tramos de su guion, byte alto
	add hl,de			;cef9
	ex de,hl			;cefa
	ld iy,00000h		;cefb
	add iy,de		;ceff   ; los tramos
	ret			;cf01
le_han_dado:		; Acarreo si lo toca un arma
	call tamano_guion		;cf02   ; L y E, el tamano
le_dan:		; Lo mismo, con el tamano en L y E
	ld (0e054h),hl		;cf05   ; guarda para guardar un momento
	ld (0e056h),de		;cf08   ; guarda para guardar un momento
	call toca_bumeran		;cf0c   ; con el bumeran
	ret c			;cf0f
	ld hl,(0e054h)		;cf10   ; para guardar un momento
	ld de,(0e056h)		;cf13   ; para guardar un momento
	call toca_cuchillo		;cf17   ; con el cuchillo
	ret c			;cf1a
	ld hl,(0e054h)		;cf1b   ; para guardar un momento
	ld de,(0e056h)		;cf1e   ; para guardar un momento
	jp toca_granada		;cf22   ; o con la granada
abre_1:		; Interruptor: abre una pared de la columna 12
	ld b,004h		;cf25   ; fila 4, columna 12, 14 filas
	ld c,00ch		;cf27
	ld a,00eh		;cf29
	jr abre_pared		;cf2b   ; borra las dos columnas, A filas
abre_2:		; Interruptor: abre una de la columna 21
	ld b,004h		;cf2d   ; fila 4, columna 21
	ld c,015h		;cf2f
	ld a,00eh		;cf31
	jr abre_pared		;cf33   ; borra las dos columnas, A filas
abre_3:		; Interruptor: abre una de la columna 0
	ld b,005h		;cf35   ; fila 5, columna 0, 5 filas
	ld c,000h		;cf37
	jr abre_4_1		;cf39
abre_4:		; Interruptor: abre una de la columna 30
	ld b,00ah		;cf3b   ; fila 10, columna 30
	ld c,01eh		;cf3d
abre_4_1:
	ld a,005h		;cf3f
abre_pared:		; Borra las dos columnas, A filas
	ex af,af'			;cf41
	push bc			;cf42
	xor a			;cf43   ; la loseta vacia
	call pon_loseta		;cf44   ; escribe la loseta A en el mapa
	ld de,07adfh		;cf47   ; el dibujo de las 256 losetas
	call vuelca_loseta		;cf4a   ; una loseta, con su color
	inc c			;cf4d
	xor a			;cf4e
	call pon_loseta		;cf4f   ; escribe la loseta A en el mapa
	ld de,07adfh		;cf52   ; el dibujo de las 256 losetas
	call vuelca_loseta		;cf55   ; una loseta, con su color
	pop bc			;cf58
	inc b			;cf59   ; la fila de abajo
	ex af,af'			;cf5a
	dec a			;cf5b
	jr nz,abre_pared		;cf5c   ; borra las dos columnas, A filas
	ret			;cf5e
si_le_dan_puntos:		; Si le han dado, da sus puntos
	call le_han_dado		;cf5f   ; acarreo si lo toca un arma
	ret nc			;cf62
	ld b,002h		;cf63   ; 500 puntos
	ld c,002h		;cf65
	pop hl			;cf67
	jp pon_puntos		;cf68   ; tipo 5 con las posturas B y C, y su sonido
apunta_x:		; Velocidad en X hacia el jugador
	call distancia_x		;cf6b   ; columnas hasta el jugador
	call por_tres		;cf6e   ; E = A x 3
	jr c,apunta_x_1		;cf71   ; a la izquierda
	ld (ix+013h),e		;cf73   ; velocidad en X
	ret			;cf76
apunta_x_1:
	ld a,e			;cf77
	neg		;cf78
	ld (ix+013h),a		;cf7a   ; velocidad en X
	ret			;cf7d
apunta_y:		; Velocidad en Y hacia el jugador
	call distancia_y		;cf7e   ; filas hasta el jugador
	call por_tres		;cf81   ; E = A x 3
	jr c,apunta_y_1		;cf84   ; hacia arriba
	ld (ix+014h),e		;cf86   ; velocidad en Y
	ret			;cf89
apunta_y_1:
	neg		;cf8a
	ld (ix+014h),a		;cf8c   ; velocidad en Y
	ret			;cf8f
misma_altura:		; Acarreo si el jugador esta a su altura, y apunta a su lado
	call distancia_y		;cf90   ; filas hasta el jugador
	cp 003h		;cf93   ; tres filas de margen
	ret nc			;cf95
	call distancia_x		;cf96   ; columnas hasta el jugador
	ld e,060h		;cf99   ; hacia la derecha
	jr nc,misma_altura_1		;cf9b
	ld e,0a0h		;cf9d   ; o hacia la izquierda
misma_altura_1:
	ld (ix+013h),e		;cf9f   ; velocidad en X
	scf			;cfa2
	ret			;cfa3
jugador_encima:		; Acarreo si el jugador esta mas arriba
	call distancia_y		;cfa4   ; filas hasta el jugador
	ret nc			;cfa7
	ld (ix+014h),0e0h		;cfa8   ; hacia arriba
	call apunta_x		;cfac   ; velocidad en X hacia el jugador
	scf			;cfaf
	ret			;cfb0
jugador_a_tiro:		; Apunta en las dos direcciones
	call distancia_y		;cfb1   ; filas hasta el jugador
	ret nc			;cfb4
	call apunta_x		;cfb5   ; velocidad en X hacia el jugador
	call apunta_y		;cfb8   ; velocidad en Y hacia el jugador
	scf			;cfbb
	ret			;cfbc
por_tres:		; E = A x 3
	push af			;cfbd
	ld e,a			;cfbe
	add a,a			;cfbf   ; el triple
	add a,e			;cfc0
	ld e,a			;cfc1
	pop af			;cfc2
	ret			;cfc3
g_apunta:		; Tirador que apunta siempre
	call si_le_dan_puntos		;cfc4   ; si le han dado, da sus puntos
g_apunta_1:
	call apunta_x		;cfc7   ; velocidad en X hacia el jugador
	call apunta_y		;cfca   ; velocidad en Y hacia el jugador
g_apunta_3:
	ld a,(0e01ah)		;cfcd   ; como esta el jugador
	and 018h		;cfd0   ; muerto o mareado, no tira
	ret nz			;cfd2
	call anima_guion		;cfd3   ; se anima con lo que dice su guion
	ret nc			;cfd6
	bit 0,(ix+010h)		;cfd7   ; la postura de tirar
	ret z			;cfdb
	call azar		;cfdc   ; un numero al azar en A
	cp 0aah		;cfdf   ; una de cada tres veces
	jr c,g_apunta_4		;cfe1
	ld a,(ix+002h)		;cfe3   ; cuenta o rumbo
	cp 002h		;cfe6   ; dos disparos a la vez
	jr nc,g_apunta_4		;cfe8
	jp dispara		;cfea   ; crea lo que lanza, con el guion siguiente
g_apunta_4:
	res 0,(ix+010h)		;cfed   ; postura
	ret			;cff1
g_recto:		; Tirador que solo tira a su altura
	call si_le_dan_puntos		;cff2   ; si le han dado, da sus puntos
	call misma_altura		;cff5   ; acarreo si el jugador esta a su altura, y apunta a su lado
	ret nc			;cff8
	ld a,(0e01ah)		;cff9   ; como esta el jugador
	and 018h		;cffc
	ret nz			;cffe
	call anima_guion		;cfff   ; se anima con lo que dice su guion
	ret nc			;d002
	bit 0,(ix+010h)		;d003   ; postura
	ret z			;d007
	ld a,(ix+002h)		;d008   ; cuenta o rumbo
	cp 002h		;d00b
	jr nc,g_apunta_4		;d00d
	jp dispara		;d00f   ; crea lo que lanza, con el guion siguiente
g_lejos:		; Tirador que no tira de cerca
	call si_le_dan_puntos		;d012   ; si le han dado, da sus puntos
	call distancia_x		;d015   ; columnas hasta el jugador
	cp 004h		;d018   ; a menos de cuatro columnas no
	ret c			;d01a
	jp g_apunta_1		;d01b
g_apunta_2:		; Igual que el primero
	call si_le_dan_puntos		;d01e   ; si le han dado, da sus puntos
	jp g_apunta_1		;d021
g_hacia_arriba:		; Tirador que solo tira hacia arriba
	call si_le_dan_puntos		;d024   ; si le han dado, da sus puntos
	call jugador_encima		;d027   ; acarreo si el jugador esta mas arriba
	ret nc			;d02a
	jp g_apunta_3		;d02b
g_al_azar:		; Tirador hacia arriba, al azar
	call si_le_dan_puntos		;d02e   ; si le han dado, da sus puntos
	call jugador_encima		;d031   ; acarreo si el jugador esta mas arriba
	ret nc			;d034
	ld a,(0e01ah)		;d035   ; como esta el jugador
	and 018h		;d038
	ret nz			;d03a
	call anima_guion		;d03b   ; se anima con lo que dice su guion
	ret nc			;d03e
	call azar		;d03f   ; un numero al azar en A
	cp 0c8h		;d042   ; una de cada cinco veces
	ret c			;d044
	ld a,(ix+002h)		;d045   ; cuenta o rumbo
	cp 002h		;d048
	ret nc			;d04a
	jp dispara		;d04b   ; crea lo que lanza, con el guion siguiente
g_intocable:		; Tirador al que no se puede dar
	call jugador_a_tiro		;d04e   ; apunta en las dos direcciones
	ret nc			;d051
	jp g_apunta_3		;d052
dispara:		; Crea lo que lanza, con el guion siguiente
	call tamano_guion		;d055   ; L y E, el tamano
	ld (0e056h),iy		;d058   ; guarda para guardar un momento
	call lee_sitio		;d05c   ; DE y HL, la posicion de la ficha
	ld bc,000a0h		;d05f   ; cinco puntos mas abajo
	add hl,bc			;d062
	ld (0e052h),hl		;d063   ; guarda para guardar un momento
	ld (0e054h),de		;d066   ; guarda para guardar un momento
	ld (0e058h),ix		;d06a   ; guarda para guardar un momento
	call busca_hueco		;d06e   ; una ficha libre de las siete de los demas, y a la lista
	ret c			;d071
	ld hl,09b5ch		;d072   ; el sonido de lanzar
	call pon_efecto		;d075   ; efecto en el canal que este libre
	ld c,000h		;d078
	ld iy,(0e056h)		;d07a   ; para guardar un momento
	ld b,(iy+004h)		;d07e   ; que tipo lanza
	ld de,(0e054h)		;d081   ; para guardar un momento
	ld hl,(0e052h)		;d085   ; para guardar un momento
	call ficha_con_datos		;d088   ; llena una ficha
	ld iy,(0e058h)		;d08b   ; para guardar un momento
	ld a,(iy+012h)		;d08f   ; su objeto, o cuenta
	ld (ix+002h),a		;d092   ; la marca de quien lo lanza
	ld a,(iy+013h)		;d095   ; velocidad en X
	ld (ix+013h),a		;d098   ; velocidad en X
	ld a,(iy+014h)		;d09b   ; velocidad en Y
	ld (ix+014h),a		;d09e   ; velocidad en Y
	inc (iy+002h)		;d0a1   ; uno mas en el aire
	ld iy,(0e056h)		;d0a4   ; para guardar un momento
pon_guion:		; Los dos punteros del guion que hay en IY+2
	ld a,(iy+002h)		;d0a8   ; el guion
	ld (ix+020h),a		;d0ab   ; su guion
	add a,007h		;d0ae   ; los tramos van detras
	ld (ix+01eh),a		;d0b0   ; tramos de su guion, o pasos
	ld a,(iy+003h)		;d0b3   ; el guion, byte alto
	ld (ix+021h),a		;d0b6   ; su guion, byte alto
	adc a,000h		;d0b9
	ld (ix+01fh),a		;d0bb   ; tramos de su guion, byte alto
	ret			;d0be
p_marea:		; Proyectil que cae y marea
	call toca_por_guion		;d0bf   ; toca al jugador, con el tamano de su guion
	jr nc,p_marea_1		;d0c2
	call marea_jugador		;d0c4   ; marea y no mata
	jr p_acaba		;d0c7   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
p_marea_1:
	call anima_guion		;d0c9   ; se anima con lo que dice su guion
	ret nc			;d0cc
	call cae_mas		;d0cd   ; cae
	call avanza_doble		;d0d0   ; avanza, y otra vez en X
	call mira_suelo		;d0d3   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;d0d6   ; que bordes toca
	and 0f0h		;d0d9   ; toca un borde
	jr nz,p_acaba		;d0db   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
	bit 6,(ix+011h)		;d0dd   ; suelo debajo?
	jr nz,p_acaba		;d0e1   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
	ret			;d0e3
p_acaba:		; El proyectil se borra y quien lo lanzo puede tirar otra vez
	call vuelve_atras		;d0e4   ; la posicion anterior vuelve a ser la nueva
	set 4,(ix+000h)		;d0e7   ; marca: para borrar
	ld a,(ix+002h)		;d0eb   ; cuenta o rumbo
	call busca_marca		;d0ee   ; quien lo lanzo
	ret c			;d0f1
	ld a,(iy+002h)		;d0f2   ; cuenta o rumbo
	or a			;d0f5
	ret z			;d0f6
	dec (iy+002h)		;d0f7   ; uno menos en el aire
	ret			;d0fa
p_recto:		; Proyectil recto que mata
	call toca_por_guion		;d0fb   ; toca al jugador, con el tamano de su guion
	jr nc,p_recto_1		;d0fe
	pop hl			;d100
	call mata_jugador		;d101   ; el jugador muere
	jr p_acaba		;d104   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
p_recto_1:
	call anima_guion		;d106   ; se anima con lo que dice su guion
	ret nc			;d109
	call avanza_doble		;d10a   ; avanza, y otra vez en X
	call mira_suelo		;d10d   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;d110   ; que bordes toca
	and 0f0h		;d113
	jr nz,p_acaba		;d115   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
	ret			;d117
p_cae:		; Proyectil que cae y mata
	call toca_por_guion		;d118   ; toca al jugador, con el tamano de su guion
	jr nc,p_cae_1		;d11b
	pop hl			;d11d
	call mata_jugador		;d11e   ; el jugador muere
	jp p_acaba		;d121   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
p_cae_1:
	jp p_marea_1		;d124
p_rebota:		; Proyectil que rebota
	call rebota_y_mata		;d127   ; se mueve y mata al tocar
	jp nz,p_acaba		;d12a   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
	ret			;d12d
p_sube:		; Proyectil hacia arriba que mata
	call toca_por_guion		;d12e   ; toca al jugador, con el tamano de su guion
	jr nc,p_sube_1		;d131
	pop hl			;d133
	call mata_jugador		;d134   ; el jugador muere
	jp p_acaba		;d137   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
p_sube_1:
	call anima_guion		;d13a   ; se anima con lo que dice su guion
	ret nc			;d13d
	call sube_mas		;d13e   ; mas velocidad hacia arriba
	call avanza_doble		;d141   ; avanza, y otra vez en X
	call mira_suelo		;d144   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;d147   ; que bordes toca
	and 0b0h		;d14a
	jp nz,p_acaba		;d14c   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
	ret			;d14f
p_sube_marea:		; Proyectil hacia arriba que marea
	call toca_por_guion		;d150   ; toca al jugador, con el tamano de su guion
	jp nc,p_sube_1		;d153
	pop hl			;d156
	call marea_jugador		;d157   ; lo deja sin moverse y le quita comida y bebida
	jp p_acaba		;d15a   ; el proyectil se borra y quien lo lanzo puede tirar otra vez
g_recorrido:		; Animal con recorrido: mata, y se le puede dar
	call le_han_dado		;d15d   ; acarreo si lo toca un arma
	jr nc,g_recorrido_duro		;d160   ; animal con recorrido al que no se puede dar
	ld c,000h		;d162   ; 100 puntos
	ld b,000h		;d164
	jp pon_puntos		;d166   ; tipo 5 con las posturas B y C, y su sonido
g_recorrido_duro:		; Animal con recorrido al que no se puede dar
	call toca_por_guion		;d169   ; toca al jugador, con el tamano de su guion
	jr nc,sigue_recorrido		;d16c   ; tramos de pasos y velocidades, en bucle
	pop hl			;d16e
	jp mata_jugador		;d16f   ; el jugador muere
sigue_recorrido:		; Tramos de pasos y velocidades, en bucle
	ld a,(ix+002h)		;d172   ; cuenta o rumbo
	or a			;d175   ; quedan pasos en este tramo?
	jr nz,sigue_recorrido_2		;d176
	call tramo_guion		;d178   ; IY, el tramo de recorrido que toca
	ld a,(iy+000h)		;d17b   ; pasos del tramo
	cp 0ffh		;d17e   ; 0xFF: vuelve al primero
	jr nz,sigue_recorrido_1		;d180
	xor a			;d182
	ld (ix+001h),a		;d183   ; que bordes toca
	ret			;d186
sigue_recorrido_1:
	ld (ix+002h),a		;d187   ; pasos
	ld a,(iy+001h)		;d18a   ; la velocidad en X
	ld (ix+013h),a		;d18d   ; velocidad en X
	ld a,(iy+002h)		;d190   ; y en Y
	ld (ix+014h),a		;d193   ; velocidad en Y
	ld a,(ix+001h)		;d196   ; que bordes toca
	add a,003h		;d199   ; el tramo siguiente
	ld (ix+001h),a		;d19b   ; que bordes toca
sigue_recorrido_2:
	call anima_guion		;d19e   ; se anima
	ret nc			;d1a1
	dec (ix+002h)		;d1a2   ; un paso menos
	jp avanza		;d1a5   ; suma las dos velocidades a la posicion
g_comida:		; Al cogerla, los viveres al maximo
	call toca_por_guion		;d1a8   ; toca al jugador, con el tamano de su guion
	ret nc			;d1ab
	ld a,03ch		;d1ac   ; llena
	ld (0e013h),a		;d1ae   ; guarda los viveres
	call recoge		;d1b1   ; lo borra y apunta que ya se ha cogido
	ld hl,09ba3h		;d1b4
	jp pon_efecto		;d1b7   ; efecto en el canal que este libre
g_bebida:		; Al cogerla, el agua al maximo
	call toca_por_guion		;d1ba   ; toca al jugador, con el tamano de su guion
	ret nc			;d1bd
	ld a,03ch		;d1be   ; llena
	ld (0e014h),a		;d1c0   ; guarda el agua
	call recoge		;d1c3   ; lo borra y apunta que ya se ha cogido
	ld hl,09ba3h		;d1c6
	jp pon_efecto		;d1c9   ; efecto en el canal que este libre
g_gema:		; Una gema: tambien da una vida
	call sigue_recorrido		;d1cc   ; tramos de pasos y velocidades, en bucle
	call toca_por_guion		;d1cf   ; toca al jugador, con el tamano de su guion
	ret nc			;d1d2
	ld hl,0e017h		;d1d3   ; gemas recogidas
	inc (hl)			;d1d6   ; una gema mas
	call recoge		;d1d7   ; lo borra y apunta que ya se ha cogido
	call gana_vida		;d1da   ; y una vida
	ld hl,09ba3h		;d1dd
	jp pon_efecto		;d1e0   ; efecto en el canal que este libre
recoge:		; Lo borra y apunta que ya se ha cogido
	set 4,(ix+000h)		;d1e3   ; lo borra
	ld d,000h		;d1e7
	ld iy,0a4a3h		;d1e9   ; donde se marca que cada objeto se ha cogido
	ld e,(ix+012h)		;d1ed   ; que objeto es
	add iy,de		;d1f0
	ld l,(iy+000h)		;d1f2
	ld h,(iy+001h)		;d1f5
	set 7,(hl)		;d1f8   ; marcado
	ret			;d1fa
rebota_y_mata:		; Se mueve y mata al tocar
	call toca_por_guion		;d1fb   ; toca al jugador, con el tamano de su guion
	jr nc,rebota_y_mata_1		;d1fe
	ld (ix+002h),001h		;d200   ; vuelve a empezar
	pop hl			;d204
	pop hl			;d205
	jp mata_jugador		;d206   ; el jugador muere
rebota_y_mata_1:
	call anima_guion		;d209   ; se anima con lo que dice su guion
	jr nc,rebota_y_mata_3		;d20c
	call avanza_triple		;d20e   ; avanza, y dos veces mas en X
	bit 7,(ix+014h)		;d211   ; sube o baja?
	jr nz,rebota_y_mata_2		;d215
	call cae_mas		;d217   ; mas velocidad hacia abajo
	jr rebota_y_mata_3		;d21a
rebota_y_mata_2:
	call sube_mas		;d21c   ; mas velocidad hacia arriba
rebota_y_mata_3:
	call mira_suelo		;d21f   ; bordes de la pantalla y suelo bajo los pies
	ld a,(ix+001h)		;d222   ; que bordes toca
	and 0f0h		;d225
	ret			;d227
g_murcielago:		; Va hacia el jugador y se vuelve al chocar
	call le_han_dado		;d228   ; acarreo si lo toca un arma
	jr nc,g_murcielago_1		;d22b
	ld b,001h		;d22d   ; 250 puntos
	ld c,001h		;d22f
	jp pon_puntos		;d231   ; tipo 5 con las posturas B y C, y su sonido
g_murcielago_1:
	ld a,(ix+002h)		;d234   ; cuenta o rumbo
	or a			;d237   ; aun va hacia el
	jr nz,g_murcielago_2		;d238
	ld a,(0e01ah)		;d23a   ; como esta el jugador
	and 018h		;d23d
	jr nz,g_murcielago_3		;d23f
	call apunta_x		;d241   ; velocidad en X hacia el jugador
	call apunta_y		;d244   ; y tambien en Y
	ld (ix+002h),064h		;d247   ; cien pasos
g_murcielago_2:
	call rebota_y_mata		;d24b   ; se mueve y mata al tocar
	jr nz,g_murcielago_3		;d24e
	dec (ix+002h)		;d250   ; cuenta o rumbo
	ret			;d253
g_murcielago_3:
	ld a,(ix+013h)		;d254   ; media vuelta
	neg		;d257
	ld (ix+013h),a		;d259   ; velocidad en X
	ld a,(ix+014h)		;d25c   ; velocidad en Y
	neg		;d25f
	ld (ix+014h),a		;d261   ; velocidad en Y
	ld (ix+002h),032h		;d264   ; cincuenta pasos
	jp vuelve_atras		;d268   ; la posicion anterior vuelve a ser la nueva
sale_escondido:		; El que sale cuando el jugador esta cerca
	ld hl,0e01ah		;d26b   ; como esta el jugador
	bit 2,(hl)		;d26e   ; ya le han dado
	ret nz			;d270
	ld a,02dh		;d271   ; con uno basta
	call busca_tipo		;d273   ; IY, la primera ficha del tipo A
	ret nc			;d276
	call azar		;d277   ; un numero al azar en A
	and 07fh		;d27a
	cp 00ch		;d27c   ; una vez de cada 128
	ret nz			;d27e
	ld iy,(0e072h)		;d27f   ; la ficha de la sala
	ld de,00006h		;d283
	add iy,de		;d286
	ld hl,0e082h		;d288   ; la fila del jugador
	ld a,(iy+005h)		;d28b
	sub (hl)			;d28e
	jr nc,sale_escondido_1		;d28f
	neg		;d291
sale_escondido_1:
	cp 004h		;d293   ; a menos de cuatro filas
	ret nc			;d295
	ld a,(iy+003h)		;d296
	ld hl,0e080h		;d299   ; la columna del jugador
	sub (hl)			;d29c
	jr nc,sale_escondido_2		;d29d
	neg		;d29f
sale_escondido_2:
	cp 006h		;d2a1   ; y a mas de seis columnas
	ret c			;d2a3
	call busca_hueco		;d2a4   ; una ficha libre de las siete de los demas, y a la lista
	ret c			;d2a7
	jp ficha_de_sala		;d2a8   ; llena una ficha con los nueve bytes de la sala
g_escondido:		; Sale, dispara y se esconde
	call le_han_dado		;d2ab   ; acarreo si lo toca un arma
	jr nc,g_escondido_1		;d2ae
	ld b,002h		;d2b0   ; 500 puntos
	ld c,002h		;d2b2
	ld hl,0e01ah		;d2b4   ; como esta el jugador
	set 2,(hl)		;d2b7   ; en esta sala no sale mas
	jp pon_puntos		;d2b9   ; tipo 5 con las posturas B y C, y su sonido
g_escondido_1:
	bit 7,(ix+012h)		;d2bc   ; su objeto, o cuenta
	jr nz,g_escondido_2		;d2c0
	dec (ix+012h)		;d2c2   ; espera
	ret			;d2c5
g_escondido_2:
	call sigue_recorrido		;d2c6   ; tramos de pasos y velocidades, en bucle
	ld a,(ix+002h)		;d2c9   ; cuenta o rumbo
	or a			;d2cc
	ret nz			;d2cd
	ld a,(ix+001h)		;d2ce   ; que bordes toca
	or a			;d2d1
	jr nz,g_escondido_3		;d2d2
	set 4,(ix+000h)		;d2d4   ; marca: para borrar
	ret			;d2d8
g_escondido_3:
	cp 003h		;d2d9   ; en el tercer tramo dispara
	ret nz			;d2db
	ld (ix+012h),00fh		;d2dc   ; 15 pasos quieto
	push ix		;d2e0
	call busca_hueco		;d2e2   ; una ficha libre de las siete de los demas, y a la lista
	ld (0e058h),ix		;d2e5   ; guarda para guardar un momento
	pop ix		;d2e9
	ret c			;d2eb
	call lee_sitio		;d2ec   ; DE y HL, la posicion de la ficha
	ld c,07fh		;d2ef   ; hacia la derecha
	ld a,002h		;d2f1
	jr z,g_escondido_4		;d2f3
	ld a,0ffh		;d2f5
	ld c,081h		;d2f7   ; o hacia la izquierda
g_escondido_4:
	inc h			;d2f9
	inc h			;d2fa
	add a,d			;d2fb   ; dos columnas delante
	ld d,a			;d2fc
	ld a,c			;d2fd
	ld b,02eh		;d2fe   ; tipo 46: el tiro
	ld c,000h		;d300
	ld ix,(0e058h)		;d302   ; para guardar un momento
	call ficha_con_datos		;d306   ; el tiro
	ld hl,09b8fh		;d309   ; su sonido
	jp pon_efecto		;d30c   ; efecto en el canal que este libre

; ----------------------------------------------------------------------
; DATOS silencio: Una partitura vacia
;   0xd30f..0xd311  (2 bytes)
DATA_silencio:
	defb 000h,000h	; d30f

; ======================================================================
; CODIGO 0xd311..0xd430  (287 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Musica y marcador  =====
; ----------------------------------------------------------------------
enciende_musica:		; Empieza a tocar en la interrupcion
	di			;d311
	call calla		;d312   ; los tres canales, en silencio
	ld a,080h		;d315   ; hay musica
	ld (0e007h),a		;d317   ; guarda bit 7, hay musica; bit 6, ha pasado un segundo
	res 7,a		;d31a
	ld (0e00bh),a		;d31c   ; guarda se pone y no se lee
	ei			;d31f
	ret			;d320
resto_apaga:		; Resto: apaga la musica. Nadie lo llama
	call calla		;d321   ; los tres canales, en silencio
	di			;d324
	xor a			;d325
	ld (0e007h),a		;d326   ; guarda bit 7, hay musica; bit 6, ha pasado un segundo
	ei			;d329
	ret			;d32a
calla:		; Los tres canales, en silencio
	ld hl,0d30fh		;d32b   ; una partitura vacia
	ld de,0d30fh		;d32e   ; una partitura vacia
	ld bc,0d30fh		;d331
	jp pon_musica		;d334   ; HL, DE y BC, las tres partituras
musica_presentacion:		; La musica de la presentacion, en los tres canales
	ld hl,09d80h		;d337   ; la musica, a tres voces
	ld de,0a40dh		;d33a
	ld bc,0a425h		;d33d
	jp pon_musica		;d340   ; HL, DE y BC, las tres partituras
interrupcion:		; Cuenta segundos y toca; detras queda el gancho de antes
	ld hl,0e007h		;d343   ; bit 7, hay musica; bit 6, ha pasado un segundo
	ld a,(0e001h)		;d346   ; interrupciones que lleva el segundo
	inc a			;d349   ; una interrupcion mas
	ld (0e001h),a		;d34a   ; guarda interrupciones que lleva el segundo
	cp 032h		;d34d   ; 50: un segundo
	jr nz,interrupcion_1		;d34f
	xor a			;d351
	ld (0e001h),a		;d352   ; guarda interrupciones que lleva el segundo
	set 6,(hl)		;d355   ; avisa
interrupcion_1:
	xor a			;d357
	cp (hl)			;d358
	ret z			;d359
	bit 7,(hl)		;d35a
	call nz,toca		;d35c   ; un paso de los tres canales y sus registros del PSG
	nop			;d35f   ; aqui queda el gancho de antes
	nop			;d360
	nop			;d361
	nop			;d362
	nop			;d363
a_decimal:		; HL en cinco cifras, en 0xE232
	or a			;d364
	ld d,0ffh		;d365
	ld bc,02710h		;d367   ; diez mil
a_decimal_1:
	inc d			;d36a
	sbc hl,bc		;d36b
	jr nc,a_decimal_1		;d36d
	add hl,bc			;d36f
	or a			;d370
	ld bc,003e8h		;d371   ; mil
	ld e,0ffh		;d374
a_decimal_2:
	inc e			;d376
	sbc hl,bc		;d377
	jr nc,a_decimal_2		;d379
	add hl,bc			;d37b
	push de			;d37c
	or a			;d37d
	ld de,00064h		;d37e   ; cien
	ld b,0ffh		;d381
a_decimal_3:
	inc b			;d383
	sbc hl,de		;d384
	jr nc,a_decimal_3		;d386
	add hl,de			;d388
	or a			;d389
	ld de,0000ah		;d38a   ; diez
	ld c,0ffh		;d38d
a_decimal_4:
	inc c			;d38f
	sbc hl,de		;d390
	jr nc,a_decimal_4		;d392
	add hl,de			;d394
	pop de			;d395
	ld ix,0e232h		;d396   ; las cifras de un numero
	ld (ix+000h),d		;d39a
	ld (ix+001h),e		;d39d
	ld (ix+002h),b		;d3a0
	ld (ix+003h),c		;d3a3
	ld (ix+004h),l		;d3a6
	ld (ix+005h),0ffh		;d3a9   ; 0xFF: fin de las cifras
	ret			;d3ad
escribe_numero:		; Escribe HL con A cifras
	push ix		;d3ae
	push de			;d3b0
	push bc			;d3b1
	push af			;d3b2
	call a_decimal		;d3b3   ; HL en cinco cifras, en 0xE232
	pop af			;d3b6
	ld e,a			;d3b7
	ld a,005h		;d3b8   ; cinco menos las que se piden
	sub e			;d3ba
	ld e,a			;d3bb
	ld d,000h		;d3bc
	add ix,de		;d3be
	pop bc			;d3c0
escribe_numero_1:
	ld a,(ix+000h)		;d3c1
	bit 7,a		;d3c4
	jr nz,escribe_numero_2		;d3c6
	add a,030h		;d3c8   ; su caracter
	call vuelca_letra		;d3ca   ; la escribe
	inc c			;d3cd
	inc ix		;d3ce
	jr escribe_numero_1		;d3d0
escribe_numero_2:
	pop de			;d3d2
	pop ix		;d3d3
	ret			;d3d5
borra_vida:		; Borra una vida del marcador
	ld a,020h		;d3d6   ; un espacio
	ld (0e058h),a		;d3d8   ; guarda para guardar un momento
	ld a,(0e008h)		;d3db   ; las vidas
	or a			;d3de
	ret z			;d3df
pinta_vida:		; Escribe A en el sitio de la vida
	add a,017h		;d3e0   ; a partir de la columna 23
	ld c,a			;d3e2
	ld b,015h		;d3e3   ; la fila 21
	ld a,(0e058h)		;d3e5   ; para guardar un momento
	jp vuelca_letra		;d3e8   ; un caracter, con su color
gana_vida:		; Una vida mas; siete como mucho
	ld a,(0e008h)		;d3eb   ; las vidas
	cp 007h		;d3ee   ; ya tiene siete
	ret z			;d3f0
	inc a			;d3f1
	ld (0e008h),a		;d3f2   ; guarda las vidas
	ld c,021h		;d3f5   ; el dibujo de una vida
	ld b,021h		;d3f7
	ld (0e058h),bc		;d3f9   ; guarda para guardar un momento
	jr pinta_vida		;d3fd   ; escribe A en el sitio de la vida
fuerza_a_cero:		; La barra de la fuerza, a cero
	xor a			;d3ff
	ld (0e01ch),a		;d400   ; guarda la fuerza del disparo
	jp barra_fuerza		;d403   ; la barra de la fuerza
comida_llena:		; La comida al maximo
	ld a,03ch		;d406
	ld (0e013h),a		;d408   ; sesenta
	jp barra_comida		;d40b   ; la barra de los viveres
bebida_llena:		; La bebida al maximo
	ld a,03ch		;d40e
	ld (0e014h),a		;d410   ; sesenta
	jp barra_bebida		;d413   ; la barra del agua
pinta_marcador:		; El marcador entero
	ld hl,0d430h		;d416   ; el dibujo del marcador, en letras
	call escribe		;d419   ; escribe el texto HL
	call fuerza_a_cero		;d41c   ; la barra de la fuerza, a cero
	call comida_llena		;d41f   ; la comida al maximo
	jp bebida_llena		;d422   ; la bebida al maximo
pinta_puntos:		; Los puntos, en la fila 21
	ld hl,(0e05eh)		;d425   ; los puntos
	ld bc,01513h		;d428   ; fila 21, columna 19
	ld a,005h		;d42b   ; cinco cifras
	jp escribe_numero		;d42d   ; escribe HL con A cifras

; ----------------------------------------------------------------------
; DATOS texto_marcador: El dibujo del marcador, en letras
;   0xd430..0xd4bd  (141 bytes)
DATA_texto_marcador:
	defb 000h,014h,000h,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh	; d430  ...[[[[[[[[[[[[[
	defb 05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh,05bh	; d440  [[[[[[[[[[[[[[[[
	defb 05bh,05bh,05bh,000h,015h,000h,020h,05dh,042h,046h,048h,049h,04ah,04ah,04bh,04ch	; d450  [[[... ]BFHIJJKL
	defb 04eh,04fh,04ah,04ah,050h,051h,04ah,026h,030h,030h,030h,030h,030h,030h,021h,021h	; d460  NOJJPQJ&000000!!
	defb 021h,021h,021h,021h,021h,020h,000h,016h,000h,020h,041h,043h,045h,045h,045h,045h	; d470  !!!!! ... ACEEEE
	defb 045h,045h,045h,045h,045h,045h,045h,045h,045h,045h,041h,020h,020h,027h,028h,020h	; d480  EEEEEEEEEEA  '( 
	defb 02bh,02ch,020h,02fh,03ah,020h,03dh,03eh,020h,000h,017h,000h,020h,05eh,047h,044h	; d490  +, /: => ... ^GD
	defb 052h,053h,054h,055h,057h,052h,056h,058h,059h,05ah,023h,024h,025h,05ch,020h,020h	; d4a0  RSTUWRVXYZ#$%\  
	defb 029h,02ah,020h,02dh,02eh,020h,03bh,03ch,020h,03fh,040h,020h,0ffh	; d4b0  )* -. ;< ?@ .

; ======================================================================
; CODIGO 0xd4bd..0xdc27  (1898 bytes)
; ======================================================================


prepara_pantalla:		; La pantalla y la interrupcion
	call pon_pantalla		;d4bd   ; SCREEN 2 y sprites de 16 x 16
	jp pon_interrupcion		;d4c0   ; guarda el gancho 0xFD9F y pone el del juego
pon_interrupcion:		; Guarda el gancho 0xFD9F y pone el del juego
	di			;d4c3
	ld hl,0fd9fh		;d4c4   ; el gancho de la interrupcion
	ld de,0d35fh		;d4c7
	ld bc,00005h		;d4ca
	ldir		;d4cd
	ld a,0c3h		;d4cf   ; un jp
	ld hl,0d343h		;d4d1   ; la rutina: cuenta segundos y toca
	ld (0fd9fh),a		;d4d4   ; guarda el gancho de la interrupcion
	ld (0fda0h),hl		;d4d7   ; guarda el gancho de la interrupcion
	ret			;d4da
pon_psg:		; Escribe C en el registro A del PSG
	out (0a0h),a		;d4db   ; elige el registro del PSG
	push af			;d4dd
	ld a,c			;d4de
	out (0a1h),a		;d4df   ; su valor
	pop af			;d4e1
	ret			;d4e2
dibuja_fichas:		; Recorre la lista: pone cada ficha en losetas o en sprites
	call esconde_sprites		;d4e3   ; los 32 sprites, fuera de la pantalla
	xor a			;d4e6
	ld (0e033h),a		;d4e7   ; guarda sprites usados en este cuadro
	ld (0e034h),a		;d4ea   ; guarda fichas de losetas en este cuadro
	ld a,0fch		;d4ed   ; los sprites se numeran hacia abajo
	ld (0e02eh),a		;d4ef   ; guarda numero de dibujo del sprite siguiente
	ld hl,0e9afh		;d4f2   ; los dibujos de los sprites
	ld (0e02fh),hl		;d4f5   ; guarda donde va el dibujo del sprite siguiente
	ld hl,0e92fh		;d4f8   ; los atributos de los sprites
	ld (0e031h),hl		;d4fb   ; guarda donde van los atributos del sprite siguiente
	ld ix,0e219h		;d4fe   ; cuantas fichas hay en la lista
	ld a,(ix+000h)		;d502
	ld (0e035h),a		;d505   ; cuantas hay
	inc ix		;d508
dibuja_fichas_1:
	ld (0e036h),ix		;d50a   ; guarda por donde va en la lista
	ld e,(ix+000h)		;d50e
	ld d,(ix+001h)		;d511
	ld ix,00000h		;d514
	add ix,de		;d518
	bit 7,(ix+000h)		;d51a   ; viva?
	jr z,dibuja_fichas_2		;d51e
	call dibuja_una		;d520   ; una ficha de la sala actual
	res 6,(ix+000h)		;d523   ; quita: acaba de entrar
	bit 4,(ix+000h)		;d527   ; para borrar?
	jr z,dibuja_fichas_3		;d52b
dibuja_fichas_2:
	ld (ix+000h),000h		;d52d   ; la quita de la lista
	ld a,(0e219h)		;d531   ; cuantas fichas hay en la lista
	dec a			;d534
	jr z,dibuja_fichas_3		;d535
	ld (0e219h),a		;d537   ; guarda cuantas fichas hay en la lista
	ld de,(0e036h)		;d53a   ; por donde va en la lista
	ld h,d			;d53e
	ld l,e			;d53f
	inc hl			;d540
	inc hl			;d541
	ld bc,(0e035h)		;d542   ; fichas que quedan por dibujar
	dec c			;d546   ; era la ultima
	jr z,dibuja_fichas_3		;d547
	sla c		;d549
	ld b,000h		;d54b
	ldir		;d54d   ; corre las de detras
	ld hl,(0e036h)		;d54f   ; por donde va en la lista
	dec hl			;d552
	dec hl			;d553
	ld (0e036h),hl		;d554   ; guarda por donde va en la lista
dibuja_fichas_3:
	ld ix,(0e036h)		;d557   ; por donde va en la lista
	inc ix		;d55b
	inc ix		;d55d
	ld a,(0e035h)		;d55f   ; fichas que quedan por dibujar
	dec a			;d562
	ld (0e035h),a		;d563   ; guarda fichas que quedan por dibujar
	jr nz,dibuja_fichas_1		;d566
	jp vuelca_sprites		;d568   ; atributos y dibujos de los sprites, a la VRAM
dibuja_una:		; Una ficha de la sala actual
	call prepara_dibujo		;d56b   ; busca el dibujo, borra el anterior y pinta el nuevo
	bit 4,(ix+000h)		;d56e   ; para borrar?
	ret nz			;d572
	bit 1,(ix+000h)		;d573   ; de losetas?
	jr z,dibuja_una_1		;d577
	ld hl,0e034h		;d579   ; fichas de losetas en este cuadro
	inc (hl)			;d57c   ; una de losetas mas
	jr dibuja_una_2		;d57d
dibuja_una_1:
	ld l,(ix+018h)		;d57f   ; sus sprites o su tamano
	ld h,(ix+019h)		;d582   ; sus sprites o su tamano, byte alto
	ld a,(0e033h)		;d585   ; sprites usados en este cuadro
	add a,(hl)			;d588   ; suma sus sprites
	ld (0e033h),a		;d589   ; guarda sprites usados en este cuadro
dibuja_una_2:
	bit 6,(ix+000h)		;d58c   ; acaba de entrar?
	jp z,fija_sitio		;d590   ; la posicion nueva pasa a ser la anterior
	jp vuelve_atras		;d593   ; la posicion anterior vuelve a ser la nueva
prepara_dibujo:		; Busca el dibujo, borra el anterior y pinta el nuevo
	res 2,(ix+000h)		;d596   ; quita: dibujo del reves
	set 1,(ix+000h)		;d59a   ; marca: de losetas
	ld c,(ix+01ch)		;d59e   ; ancho, en losetas
	ld b,(ix+01dh)		;d5a1   ; alto, en puntos
	ld (0e038h),bc		;d5a4   ; guarda ancho y alto que tenia la figura
	ld c,(ix+00fh)		;d5a8   ; su tipo
	ld a,(ix+010h)		;d5ab   ; y su postura
	call busca_dibujo		;d5ae   ; de los cuatro numeros de la figura
	jr z,prepara_dibujo_1		;d5b1
	set 2,(ix+000h)		;d5b3   ; va del reves
prepara_dibujo_1:
	push hl			;d5b7
	push de			;d5b8
	push bc			;d5b9
	bit 1,(ix+000h)		;d5ba   ; de losetas?
	jr nz,prepara_dibujo_2		;d5be
	bit 0,(ix+000h)		;d5c0   ; tiene fondo que reponer?
	call nz,borra_losetas		;d5c4   ; repone el fondo
prepara_dibujo_2:
	pop bc			;d5c7
	pop de			;d5c8
	pop hl			;d5c9
	ld (ix+01ah),l		;d5ca   ; su dibujo
	ld (ix+01bh),h		;d5cd   ; su dibujo, byte alto
	ld (ix+018h),e		;d5d0   ; sus sprites o su tamano
	ld (ix+019h),d		;d5d3   ; sus sprites o su tamano, byte alto
	ld (ix+01ch),c		;d5d6   ; ancho, en losetas
	ld (ix+01dh),b		;d5d9   ; alto, en puntos
	bit 1,(ix+000h)		;d5dc   ; de losetas?
	jp nz,dibuja_losetas		;d5e0   ; monta la figura sobre el fondo y la vuelca
	bit 4,(ix+000h)		;d5e3   ; para borrar?
	ret nz			;d5e7
	call y_en_puntos		;d5e8   ; su sitio en puntos
	call x_en_puntos		;d5eb   ; la X en puntos
	jp pon_sprites		;d5ee   ; las posiciones y los dibujos de los sprites de la ficha
borra_losetas:		; Repone el fondo donde estaba
	call rectangulo		;d5f1   ; las losetas que cogen la posicion vieja y la nueva, copiadas a 0xE52F
	ret c			;d5f4
	call ancho_en_puntos		;d5f5   ; 0xDA7B, el ancho por ocho
	res 0,(ix+000h)		;d5f8   ; quita: tiene fondo que reponer
	jp vuelca		;d5fc   ; lleva a la VRAM lo montado en 0xE28C
ancho_en_puntos:		; 0xDA7B, el ancho por ocho
	ld a,(0e03ah)		;d5ff   ; columnas del rectangulo
	add a,a			;d602   ; x 8
	add a,a			;d603
	add a,a			;d604
	ld (0e03bh),a		;d605   ; guarda columnas del rectangulo, por ocho
	ret			;d608
dibuja_losetas:		; Monta la figura sobre el fondo y la vuelca
	call rectangulo		;d609   ; las losetas que cogen la posicion vieja y la nueva, copiadas a 0xE52F
	ret c			;d60c
	call ancho_en_puntos		;d60d   ; 0xDA7B, el ancho por ocho
	set 0,(ix+000h)		;d610   ; marca: tiene fondo que reponer
	bit 4,(ix+000h)		;d614   ; para borrar?
	jp nz,vuelca		;d618   ; lleva a la VRAM lo montado en 0xE28C
	ld a,(ix+00ch)		;d61b   ; X, en losetas
	sub (ix+016h)		;d61e   ; filas desde el borde del rectangulo
	ex af,af'			;d621
	ld a,(ix+00bh)		;d622   ; X, fraccion
	rlca			;d625   ; los tres bits altos de la fraccion
	rlca			;d626
	rlca			;d627
	and 007h		;d628
	ld (0e03ch),a		;d62a   ; guarda puntos que hay que correr la figura
	ld a,(ix+00eh)		;d62d   ; Y, en losetas
	sub (ix+017h)		;d630   ; fila del rectangulo
	ld de,(0e03bh)		;d633   ; columnas del rectangulo, por ocho
	ld d,000h		;d637
	call multiplica		;d639   ; filas por el ancho
	ex af,af'			;d63c
	add a,a			;d63d   ; x 8 puntos
	add a,a			;d63e
	add a,a			;d63f
	ld d,000h		;d640
	ld e,a			;d642
	add hl,de			;d643
	ld bc,0e52fh		;d644   ; el sitio donde se monta
	add hl,bc			;d647
	ld (0e03dh),hl		;d648   ; guarda donde se estampa
	ld a,(ix+00dh)		;d64b   ; Y, fraccion
	rlca			;d64e   ; los tres bits altos de la fraccion
	rlca			;d64f
	rlca			;d650
	and 007h		;d651
	ld e,a			;d653
	add hl,de			;d654
	ld a,008h		;d655   ; filas que quedan de la loseta
	sub e			;d657
	ld (0e03fh),a		;d658   ; guarda filas hasta la loseta siguiente
	push ix		;d65b
	call estampa		;d65d   ; estampa la figura fila a fila, del derecho o del reves
	pop ix		;d660
	jp vuelca		;d662   ; lleva a la VRAM lo montado en 0xE28C
rectangulo:		; Las losetas que cogen la posicion vieja y la nueva, copiadas a 0xE52F; acarreo si estan fuera
	ld l,(ix+00bh)		;d665   ; X, fraccion
	ld h,(ix+00ch)		;d668   ; X, en losetas
	ld e,(ix+003h)		;d66b   ; X anterior, fraccion
	ld d,(ix+004h)		;d66e   ; X anterior
	call ordena_signo		;d671   ; el menor de los dos
	ld (ix+016h),h		;d674   ; columna del rectangulo
	ld l,(ix+003h)		;d677   ; X anterior, fraccion
	ld h,(ix+004h)		;d67a   ; X anterior
	ld bc,(0e038h)		;d67d   ; ancho y alto que tenia la figura
	ld b,c			;d681   ; BC, el ancho que tenia
	ld c,000h		;d682
	add hl,bc			;d684
	ex de,hl			;d685
	ld l,(ix+00bh)		;d686   ; X, fraccion
	ld h,(ix+00ch)		;d689   ; X, en losetas
	ld b,(ix+01ch)		;d68c   ; ancho, en losetas
	ld c,000h		;d68f
	add hl,bc			;d691   ; X nueva mas el ancho
	call ordena_signo		;d692   ; el mayor de los dos
	ld a,e			;d695
	or a			;d696   ; si pasa de la loseta, una mas
	jr z,rectangulo_1		;d697
	inc d			;d699   ; redondea hacia arriba
rectangulo_1:
	ld a,d			;d69a
	cp 020h		;d69b   ; 32 columnas
	jr c,rectangulo_2		;d69d
	ld a,(ix+016h)		;d69f   ; columna del rectangulo
	cp 020h		;d6a2
	jp nc,rectangulo_9		;d6a4   ; tampoco se ve por la izquierda: fuera
rectangulo_2:
	ld a,d			;d6a7
	ld (0e040h),a		;d6a8   ; guarda columna derecha del rectangulo
	ld l,(ix+00dh)		;d6ab   ; Y, fraccion
	ld h,(ix+00eh)		;d6ae   ; Y, en losetas
	ld e,(ix+005h)		;d6b1   ; Y anterior, fraccion
	ld d,(ix+006h)		;d6b4   ; Y anterior
	call ordena_signo		;d6b7   ; el menor de los dos
	ld (ix+017h),h		;d6ba   ; fila del rectangulo
	ld l,(ix+005h)		;d6bd   ; Y anterior, fraccion
	ld h,(ix+006h)		;d6c0   ; Y anterior
	ld bc,(0e038h)		;d6c3   ; ancho y alto que tenia la figura
	ld c,000h		;d6c7   ; el alto, en losetas
	srl b		;d6c9   ; entre 8: de puntos a losetas
	rr c		;d6cb
	srl b		;d6cd
	rr c		;d6cf
	srl b		;d6d1
	rr c		;d6d3
	add hl,bc			;d6d5   ; Y vieja mas el alto
	ex de,hl			;d6d6
	ld l,(ix+00dh)		;d6d7   ; Y, fraccion
	ld h,(ix+00eh)		;d6da   ; Y, en losetas
	ld b,(ix+01dh)		;d6dd   ; alto, en puntos
	ld c,000h		;d6e0
	srl b		;d6e2   ; entre 8
	rr c		;d6e4
	srl b		;d6e6
	rr c		;d6e8
	srl b		;d6ea
	rr c		;d6ec
	add hl,bc			;d6ee   ; Y nueva mas el alto
	call ordena_signo		;d6ef   ; el mayor de los dos
	ld a,e			;d6f2
	or a			;d6f3
	jr z,rectangulo_3		;d6f4
	inc d			;d6f6   ; redondea hacia arriba
rectangulo_3:
	ld a,d			;d6f7
	cp 014h		;d6f8   ; 20 filas
	jr c,rectangulo_4		;d6fa
	ld a,(ix+017h)		;d6fc   ; fila del rectangulo
	cp 014h		;d6ff
	jp nc,rectangulo_9		;d701   ; no se ve: fuera
rectangulo_4:
	ld a,d			;d704
	ld (0e041h),a		;d705   ; guarda fila de abajo del rectangulo
	ld c,(ix+016h)		;d708   ; columna del rectangulo
	ld a,(0e040h)		;d70b   ; columna derecha del rectangulo
	sub c			;d70e   ; columnas que coge
	ld (0e03ah),a		;d70f   ; guarda columnas del rectangulo
	ld b,(ix+017h)		;d712   ; fila del rectangulo
	ld a,(0e041h)		;d715   ; fila de abajo del rectangulo
	sub b			;d718   ; filas que coge
	ld (0e042h),a		;d719   ; guarda filas del rectangulo
	ld h,000h		;d71c
	ld l,(ix+017h)		;d71e   ; fila del rectangulo
	bit 7,l		;d721   ; por encima de la pantalla
	jr z,rectangulo_5		;d723
	dec h			;d725
rectangulo_5:
	add hl,hl			;d726   ; x 32
	add hl,hl			;d727
	add hl,hl			;d728
	add hl,hl			;d729
	add hl,hl			;d72a
	ld b,000h		;d72b
	ld c,(ix+016h)		;d72d   ; columna del rectangulo
	bit 7,c		;d730   ; por la izquierda de la pantalla
	jr z,rectangulo_6		;d732
	dec b			;d734
rectangulo_6:
	add hl,bc			;d735   ; mas la columna
	ld de,0e2afh		;d736   ; el mapa de la pantalla
	add hl,de			;d739
	ld de,0e52fh		;d73a   ; donde se monta
	ld a,(0e042h)		;d73d   ; filas del rectangulo
	ld b,a			;d740
rectangulo_7:
	push bc			;d741   ; una fila de losetas
	push hl			;d742
	ld a,(0e03ah)		;d743   ; columnas del rectangulo
rectangulo_8:
	push hl			;d746   ; el fondo de una loseta
	ld l,(hl)			;d747   ; que loseta es
	ld h,000h		;d748
	add hl,hl			;d74a   ; x 8
	add hl,hl			;d74b
	add hl,hl			;d74c
	ld bc,07adfh		;d74d   ; su dibujo
	add hl,bc			;d750
	push de			;d751   ; ocho bytes de dibujo
	ldi		;d752
	ldi		;d754
	ldi		;d756
	ldi		;d758
	ldi		;d75a
	ldi		;d75c
	ldi		;d75e
	ldi		;d760
	ld bc,007f8h		;d762   ; y ocho de color
	add hl,bc			;d765
	pop de			;d766   ; los colores, 512 bytes mas alla
	inc d			;d767   ; 512 bytes mas alla
	inc d			;d768
	ldi		;d769
	ldi		;d76b
	ldi		;d76d
	ldi		;d76f
	ldi		;d771
	ldi		;d773
	ldi		;d775
	ldi		;d777
	dec d			;d779
	dec d			;d77a
	pop hl			;d77b
	inc hl			;d77c   ; la loseta de la derecha
	dec a			;d77d
	jr nz,rectangulo_8		;d77e
	pop hl			;d780
	ld bc,00020h		;d781   ; la fila siguiente
	add hl,bc			;d784
	pop bc			;d785
	djnz rectangulo_7		;d786
	or a			;d788   ; sin acarreo: se ve
	ret			;d789
rectangulo_9:
	scf			;d78a   ; con acarreo: no se ve
	ret			;d78b
ordena_signo:		; HL y DE, ordenados con signo
	or a			;d78c
	bit 7,h		;d78d
	jr nz,ordena_signo_1		;d78f   ; HL es negativo
	bit 7,d		;d791
	jr nz,ordena_signo_2		;d793   ; solo DE es negativo: ya estan al reves
	push hl			;d795
	sbc hl,de		;d796
	pop hl			;d798
	ret c			;d799   ; HL era el menor
	ex de,hl			;d79a
	ret			;d79b
ordena_signo_1:
	bit 7,d		;d79c
	ret z			;d79e   ; solo HL es negativo: ya estan en orden
	push hl			;d79f
	sbc hl,de		;d7a0
	pop hl			;d7a2
	ret nc			;d7a3
ordena_signo_2:
	ex de,hl			;d7a4
	ret			;d7a5
estampa:		; Estampa la figura fila a fila, del derecho o del reves
	ld iy,00002h		;d7a6   ; salta los dos bytes del tamano
	ld d,(ix+019h)		;d7aa   ; sus sprites o su tamano, byte alto
	ld e,(ix+018h)		;d7ad   ; sus sprites o su tamano
	add iy,de		;d7b0
	ld d,(ix+01bh)		;d7b2   ; su dibujo, byte alto
	ld e,(ix+01ah)		;d7b5   ; su dibujo
	ld b,(ix+01dh)		;d7b8   ; alto, en puntos
	ld c,(ix+01ch)		;d7bb   ; ancho, en losetas
	ld (0e038h),bc		;d7be   ; guarda ancho y alto que tenia la figura
	bit 2,(ix+000h)		;d7c2   ; dibujo del reves?
	ld ix,fila_reves		;d7c6   ; la rutina: lo mismo, del reves
	jr nz,estampa_1		;d7ca
	ld ix,fila_derecha		;d7cc   ; la rutina: suma al fondo una fila de puntos de la figura, y le pone su color
estampa_1:
	push bc			;d7d0
	push hl			;d7d1
	call salta_ix		;d7d2   ; una fila de puntos
	inc iy		;d7d5
	pop hl			;d7d7
	ld a,(0e03fh)		;d7d8   ; filas que quedan de esta loseta
	dec a			;d7db
	ld (0e03fh),a		;d7dc   ; guarda filas hasta la loseta siguiente
	jr nz,estampa_2		;d7df
	ld hl,(0e03dh)		;d7e1   ; a la loseta de debajo
	ld bc,(0e03bh)		;d7e4   ; columnas del rectangulo, por ocho
	ld b,000h		;d7e8
	add hl,bc			;d7ea
	ld (0e03dh),hl		;d7eb   ; guarda donde se estampa
	ld a,008h		;d7ee
	ld (0e03fh),a		;d7f0   ; guarda filas hasta la loseta siguiente
	jr estampa_3		;d7f3
estampa_2:
	inc hl			;d7f5
estampa_3:
	pop bc			;d7f6
	djnz estampa_1		;d7f7
	ret			;d7f9
salta_ix:		; jp (ix)
	jp (ix)		;d7fa
fila_derecha:		; Suma al fondo una fila de puntos de la figura, y le pone su color
	ld b,c			;d7fc   ; ancho, en losetas
	ld c,008h		;d7fd   ; ocho puntos por loseta
	ld a,(0e03ch)		;d7ff   ; puntos que hay que correrla
	or a			;d802
	jr nz,fila_derecha_3		;d803
fila_derecha_1:
	ld a,(de)			;d805   ; ocho puntos de la figura
	or a			;d806
	jr z,fila_derecha_2		;d807   ; vacios: el fondo se queda
	or (hl)			;d809   ; se suman a lo que hay
	ld (hl),a			;d80a
	inc h			;d80b   ; a los colores
	inc h			;d80c
	ld a,(hl)			;d80d   ; color que habia
	and 00fh		;d80e   ; deja el papel
	or (iy+000h)		;d810   ; y pone la tinta de esta fila
	ld (hl),a			;d813
	dec h			;d814   ; al dibujo
	dec h			;d815
fila_derecha_2:
	ld a,b			;d816   ; guarda la cuenta
	ld b,000h		;d817
	add hl,bc			;d819   ; a la loseta de la derecha
	ld b,a			;d81a
	inc de			;d81b
	djnz fila_derecha_1		;d81c   ; la siguiente
	ret			;d81e
fila_derecha_3:
	exx			;d81f   ; los otros registros
	ld e,000h		;d820   ; lo que sobro de la loseta anterior
	exx			;d822   ; los otros registros
fila_derecha_4:
	ld a,(de)			;d823   ; ocho puntos
	exx			;d824   ; los otros registros
	ld bc,(0e03bh)		;d825   ; B, los puntos que se corre
	ld c,000h		;d829
fila_derecha_5:
	rra			;d82b   ; los corre
	rr c		;d82c   ; lo que sale por la derecha
	djnz fila_derecha_5		;d82e
	or e			;d830   ; con lo que sobro de la anterior
	ld e,c			;d831   ; y guarda lo que sobra
	exx			;d832   ; los otros registros
	or a			;d833   ; nada que pintar
	jr z,fila_derecha_6		;d834
	call fila_derecha_7		;d836   ; lo pone
	dec h			;d839   ; al dibujo
	dec h			;d83a
fila_derecha_6:
	inc de			;d83b   ; la siguiente
	ld a,b			;d83c
	ld b,000h		;d83d
	add hl,bc			;d83f   ; a la loseta de la derecha
	ld b,a			;d840
	djnz fila_derecha_4		;d841
	exx			;d843   ; los otros registros
	ld a,e			;d844   ; lo que sobro de la ultima
	exx			;d845   ; los otros registros
	or a			;d846
	ret z			;d847   ; cabia entera
fila_derecha_7:
	or (hl)			;d848   ; se suma a lo que hay
	ld (hl),a			;d849
	inc h			;d84a   ; a los colores
	inc h			;d84b
	ld a,(hl)			;d84c
	and 00fh		;d84d   ; deja el papel
	or (iy+000h)		;d84f   ; y pone la tinta de esta fila
	ld (hl),a			;d852
	ret			;d853
fila_reves:		; Lo mismo, del reves
	ex de,hl			;d854
	ld b,000h		;d855
	add hl,bc			;d857
	dec hl			;d858   ; al final de la fila
	ex de,hl			;d859
	ld b,c			;d85a   ; ancho, en losetas
	ld a,(0e03ch)		;d85b   ; puntos que hay que correrla
	or a			;d85e
	jr nz,fila_reves_3		;d85f
fila_reves_1:
	ld a,(de)			;d861   ; ocho puntos, del ultimo al primero
	or a			;d862
	jr z,fila_reves_2		;d863   ; vacios
	rlca			;d865   ; el bit 7 pasa a ser el 0, y asi los ocho
	rr c		;d866
	rlca			;d868
	rr c		;d869
	rlca			;d86b
	rr c		;d86c
	rlca			;d86e
	rr c		;d86f
	rlca			;d871
	rr c		;d872
	rlca			;d874
	rr c		;d875
	rlca			;d877
	rr c		;d878
	rlca			;d87a
	rr c		;d87b
	ld a,c			;d87d   ; ya del reves
	or (hl)			;d87e   ; se suman a lo que hay
	ld (hl),a			;d87f
	inc h			;d880   ; a los colores
	inc h			;d881
	ld a,(hl)			;d882
	and 00fh		;d883   ; deja el papel
	or (iy+000h)		;d885   ; y pone la tinta de esta fila
	ld (hl),a			;d888
	dec h			;d889   ; al dibujo
	dec h			;d88a
fila_reves_2:
	ld a,b			;d88b
	ld b,000h		;d88c
	ld c,008h		;d88e
	add hl,bc			;d890   ; a la loseta de la derecha
	ld b,a			;d891
	dec de			;d892   ; y un byte atras en la figura
	djnz fila_reves_1		;d893
	ex de,hl			;d895
	inc hl			;d896   ; a la fila de puntos siguiente
	ld bc,(0e038h)		;d897   ; ancho y alto que tenia la figura
	ld b,000h		;d89b
	add hl,bc			;d89d
	ex de,hl			;d89e
	ret			;d89f
fila_reves_3:
	ld c,008h		;d8a0
	exx			;d8a2   ; los otros registros
	ld e,000h		;d8a3   ; lo que sobro de la loseta anterior
	exx			;d8a5   ; los otros registros
fila_reves_4:
	ld a,(de)			;d8a6   ; ocho puntos
	exx			;d8a7   ; los otros registros
	rlca			;d8a8   ; el bit 7 pasa a ser el 0, y asi los ocho
	rr l		;d8a9
	rlca			;d8ab
	rr l		;d8ac
	rlca			;d8ae
	rr l		;d8af
	rlca			;d8b1
	rr l		;d8b2
	rlca			;d8b4
	rr l		;d8b5
	rlca			;d8b7
	rr l		;d8b8
	rlca			;d8ba
	rr l		;d8bb
	rlca			;d8bd
	rr l		;d8be
	or a			;d8c0
	ld a,l			;d8c1   ; ya del reves
	ld bc,(0e03bh)		;d8c2   ; B, los puntos que se corre
	ld c,000h		;d8c6
fila_reves_5:
	rra			;d8c8   ; los corre
	rr c		;d8c9   ; lo que sale por la derecha
	djnz fila_reves_5		;d8cb
	or e			;d8cd   ; con lo que sobro de la anterior
	ld e,c			;d8ce   ; y guarda lo que sobra
	exx			;d8cf   ; los otros registros
	or a			;d8d0
	jr z,fila_reves_6		;d8d1
	call fila_reves_8		;d8d3   ; lo pone
	dec h			;d8d6
	dec h			;d8d7
fila_reves_6:
	dec de			;d8d8   ; un byte atras en la figura
	ld a,b			;d8d9
	ld b,000h		;d8da
	add hl,bc			;d8dc   ; a la loseta de la derecha
	ld b,a			;d8dd
	djnz fila_reves_4		;d8de
	exx			;d8e0   ; los otros registros
	ld a,e			;d8e1   ; lo que sobro de la ultima
	exx			;d8e2   ; los otros registros
	or a			;d8e3
	jr z,fila_reves_7		;d8e4
	call fila_reves_8		;d8e6
fila_reves_7:
	ex de,hl			;d8e9
	inc hl			;d8ea   ; a la fila de puntos siguiente
	ld bc,(0e038h)		;d8eb   ; ancho y alto que tenia la figura
	ld b,000h		;d8ef
	add hl,bc			;d8f1
	ex de,hl			;d8f2
	ret			;d8f3
fila_reves_8:
	or (hl)			;d8f4   ; se suma a lo que hay
	ld (hl),a			;d8f5
	inc h			;d8f6   ; a los colores
	inc h			;d8f7
	ld a,(hl)			;d8f8
	and 00fh		;d8f9   ; deja el papel
	or (iy+000h)		;d8fb   ; y pone la tinta de esta fila
	ld (hl),a			;d8fe
	ret			;d8ff
y_en_puntos:		; La Y en puntos
	ld l,(ix+00dh)		;d900   ; Y, fraccion
	ld h,(ix+00eh)		;d903   ; Y, en losetas
	rr h		;d906   ; entre 32
	rr l		;d908
	rr h		;d90a
	rr l		;d90c
	rr h		;d90e
	rr l		;d910
	rr h		;d912
	rr l		;d914
	rr h		;d916
	rr l		;d918
	ld a,007h		;d91a   ; hasta 255
	and h			;d91c
	ld h,a			;d91d
	ld (0e043h),hl		;d91e   ; guarda la Y en puntos
	ret			;d921
vuelca:		; Lleva a la VRAM lo montado en 0xE28C
	call recorta		;d922   ; quita lo que se sale de la pantalla
	ld bc,(0e041h)		;d925   ; fila de abajo del rectangulo
vuelca_1:
	push bc			;d929   ; una fila de losetas
	push hl			;d92a
	push hl			;d92b
	di			;d92c   ; sin interrupciones
	ld a,e			;d92d
	out (099h),a		;d92e   ; al VDP: direccion o registro
	ld a,d			;d930
	and 03fh		;d931   ; escribir en la VRAM
	or 040h		;d933   ; escribir en la VRAM
	out (099h),a		;d935   ; al VDP: direccion o registro
	ld a,(0e038h)		;d937   ; ancho y alto que tenia la figura
	ld b,a			;d93a
vuelca_2:
	ld a,(hl)			;d93b   ; los dibujos
	out (098h),a		;d93c   ; a la VRAM
	inc hl			;d93e
	djnz vuelca_2		;d93f
	pop hl			;d941   ; los colores, 512 bytes mas alla
	inc h			;d942
	inc h			;d943
	ld a,e			;d944
	out (099h),a		;d945   ; al VDP: direccion o registro
	ld a,d			;d947   ; y 0x2000 en la VRAM
	set 5,a		;d948
	and 03fh		;d94a
	or 040h		;d94c
	out (099h),a		;d94e   ; al VDP: direccion o registro
	ld a,(0e038h)		;d950   ; ancho y alto que tenia la figura
	ld b,a			;d953
vuelca_3:
	ld a,(hl)			;d954   ; los colores
	out (098h),a		;d955   ; a la VRAM
	inc hl			;d957
	djnz vuelca_3		;d958
	ei			;d95a
	pop hl			;d95b
	ld bc,(0e03bh)		;d95c   ; columnas del rectangulo, por ocho
	ld b,000h		;d960
	add hl,bc			;d962
	inc d			;d963   ; 256 mas: la fila siguiente
	pop bc			;d964
	djnz vuelca_1		;d965
	ret			;d967
recorta:		; Quita lo que se sale de la pantalla
	ld hl,0e52fh		;d968   ; el mapa anterior, y el sitio donde se montan las figuras
	ld a,(0e03bh)		;d96b   ; columnas del rectangulo, por ocho
	ld (0e038h),a		;d96e   ; guarda ancho y alto que tenia la figura
	bit 7,(ix+017h)		;d971   ; fila del rectangulo
	jr z,recorta_1		;d975
	ld a,(0e042h)		;d977   ; filas que se ven
	add a,(ix+017h)		;d97a   ; fila del rectangulo
	ld (0e042h),a		;d97d   ; guarda filas del rectangulo
	ld a,(ix+017h)		;d980   ; fila del rectangulo
	neg		;d983   ; cuantas quedan por encima
	ld de,(0e03bh)		;d985   ; columnas del rectangulo, por ocho
	ld d,000h		;d989
	call multiplica		;d98b   ; filas por el ancho
	ld de,0e52fh		;d98e   ; el mapa anterior, y el sitio donde se montan las figuras
	add hl,de			;d991   ; las salta
	ld b,000h		;d992
	jr recorta_2		;d994
recorta_1:
	ld b,(ix+017h)		;d996   ; fila del rectangulo
	ld a,(0e042h)		;d999   ; filas del rectangulo
	add a,b			;d99c
	sub 015h		;d99d   ; 21 filas
	jr c,recorta_2		;d99f
	inc a			;d9a1
	ld e,a			;d9a2
	ld a,(0e042h)		;d9a3   ; filas del rectangulo
	sub e			;d9a6   ; menos las que pasan por debajo
	ld (0e042h),a		;d9a7   ; guarda filas del rectangulo
recorta_2:
	bit 7,(ix+016h)		;d9aa   ; columna del rectangulo
	jr z,recorta_3		;d9ae
	ld a,(0e03ah)		;d9b0   ; columnas que se ven
	add a,(ix+016h)		;d9b3   ; columna del rectangulo
	add a,a			;d9b6
	add a,a			;d9b7
	add a,a			;d9b8
	ld (0e038h),a		;d9b9   ; guarda ancho y alto que tenia la figura
	ld a,(ix+016h)		;d9bc   ; columna del rectangulo
	neg		;d9bf   ; cuantas quedan a la izquierda
	ld e,a			;d9c1
	sla e		;d9c2
	sla e		;d9c4
	sla e		;d9c6
	ld d,000h		;d9c8
	add hl,de			;d9ca   ; las salta
	ld c,000h		;d9cb
	jr recorta_4		;d9cd
recorta_3:
	ld c,(ix+016h)		;d9cf   ; columna del rectangulo
	ld a,(0e03ah)		;d9d2   ; columnas del rectangulo
	add a,c			;d9d5
	sub 021h		;d9d6   ; 33 columnas
	jr c,recorta_4		;d9d8
	inc a			;d9da
	ld e,a			;d9db
	ld a,(0e03ah)		;d9dc   ; columnas del rectangulo
	sub e			;d9df   ; menos las que pasan por la derecha
	add a,a			;d9e0
	add a,a			;d9e1
	add a,a			;d9e2
	ld (0e038h),a		;d9e3   ; guarda ancho y alto que tenia la figura
recorta_4:
	push hl			;d9e6
	call dir_vram		;d9e7   ; donde va en la VRAM
	ex de,hl			;d9ea
	pop hl			;d9eb
	ret			;d9ec
x_en_puntos:		; La X en puntos
	ld l,(ix+00bh)		;d9ed   ; X, fraccion
	ld h,(ix+00ch)		;d9f0   ; X, en losetas
	rr h		;d9f3   ; entre 32
	rr l		;d9f5
	rr h		;d9f7
	rr l		;d9f9
	rr h		;d9fb
	rr l		;d9fd
	rr h		;d9ff
	rr l		;da01
	rr h		;da03
	rr l		;da05
	ld a,007h		;da07   ; hasta 255
	and h			;da09
	ld h,a			;da0a
	ld (0e045h),hl		;da0b   ; guarda la X en puntos
	ret			;da0e
pon_sprites:		; Las posiciones y los dibujos de los sprites de la ficha
	push iy		;da0f
	push de			;da11
	pop iy		;da12
	ld b,(iy+000h)		;da14   ; Y del sprite en la figura
	ld a,b			;da17
	add a,a			;da18   ; tres bytes por sprite
	add a,b			;da19
	ld d,000h		;da1a
	ld e,a			;da1c
	add iy,de		;da1d
	ld c,b			;da1f   ; cuatro dibujos de 8x8 por sprite
	sla c		;da20
	sla c		;da22
	ld a,(0e02eh)		;da24   ; numero de dibujo del sprite siguiente
	add a,c			;da27
	ld (0e02eh),a		;da28   ; guarda numero de dibujo del sprite siguiente
	push af			;da2b
	push bc			;da2c
	bit 2,(ix+000h)		;da2d   ; dibujo del reves?
	jr nz,pon_sprites_1		;da31
	call sprites_derecha		;da33   ; sprites del derecho
	jr pon_sprites_2		;da36
pon_sprites_1:
	call sprites_reves		;da38   ; sprites del reves
pon_sprites_2:
	pop af			;da3b
	call por_32		;da3c   ; HL = A x 32
	ld de,(0e02fh)		;da3f   ; donde va el dibujo del sprite siguiente
	add hl,de			;da43
	ld (0e02fh),hl		;da44   ; guarda donde va el dibujo del sprite siguiente
	pop af			;da47
	ld (0e02eh),a		;da48   ; guarda numero de dibujo del sprite siguiente
	pop iy		;da4b
	ret			;da4d
sprites_derecha:		; Sprites del derecho
	push bc			;da4e
	ld hl,(0e031h)		;da4f   ; donde van los atributos del sprite siguiente
sprites_derecha_1:
	ld a,(0e043h)		;da52   ; la Y en puntos
	add a,(iy+000h)		;da55   ; la Y
	ld (hl),a			;da58
	inc hl			;da59
	ld a,(0e045h)		;da5a   ; la X en puntos
	add a,(iy+001h)		;da5d   ; la X
	ld (hl),a			;da60
	inc hl			;da61
	ld a,(0e02eh)		;da62   ; numero de dibujo del sprite siguiente
	ld (hl),a			;da65
	sub 004h		;da66   ; del ultimo al primero
	ld (0e02eh),a		;da68   ; guarda numero de dibujo del sprite siguiente
	inc hl			;da6b
	ld a,(iy+002h)		;da6c   ; color del sprite
	ld (hl),a			;da6f
	inc hl			;da70
	dec iy		;da71   ; al sprite anterior
	dec iy		;da73
	dec iy		;da75
	djnz sprites_derecha_1		;da77
	ld (0e031h),hl		;da79   ; guarda donde van los atributos del sprite siguiente
	pop af			;da7c
	call por_32		;da7d   ; HL = A x 32
	ld b,h			;da80
	ld c,l			;da81
	ld h,(ix+01bh)		;da82   ; su dibujo, byte alto
	ld l,(ix+01ah)		;da85   ; su dibujo
	ld de,(0e02fh)		;da88   ; donde va el dibujo del sprite siguiente
	ldir		;da8c
	ret			;da8e
sprites_reves:		; Sprites del reves: le da la vuelta a cada byte y cambia las dos mitades
	push ix		;da8f
	push bc			;da91
	ld h,(ix+019h)		;da92   ; sus sprites o su tamano, byte alto
	ld l,(ix+018h)		;da95   ; sus sprites o su tamano
	inc hl			;da98
	inc hl			;da99
	ld c,(hl)			;da9a   ; su ancho en puntos
	ld hl,(0e031h)		;da9b   ; donde van los atributos del sprite siguiente
sprites_reves_1:
	ld a,(0e043h)		;da9e   ; la Y en puntos
	add a,(iy+000h)		;daa1   ; Y del sprite en la figura
	ld (hl),a			;daa4
	inc hl			;daa5
	ld a,010h		;daa6
	add a,(iy+001h)		;daa8   ; el sitio en el espejo: ancho - 16 - X
	sub c			;daab   ; ancho menos lo demas
	neg		;daac
	ld d,a			;daae
	ld a,(0e045h)		;daaf   ; la X en puntos
	add a,d			;dab2
	ld (hl),a			;dab3
	inc hl			;dab4
	ld a,(0e02eh)		;dab5   ; numero de dibujo del sprite siguiente
	ld (hl),a			;dab8
	sub 004h		;dab9
	ld (0e02eh),a		;dabb   ; guarda numero de dibujo del sprite siguiente
	inc hl			;dabe
	ld a,(iy+002h)		;dabf   ; color del sprite
	ld (hl),a			;dac2   ; el color
	dec iy		;dac3
	dec iy		;dac5
	dec iy		;dac7
	inc hl			;dac9
	djnz sprites_reves_1		;daca
	ld (0e031h),hl		;dacc   ; guarda donde van los atributos del sprite siguiente
	pop bc			;dacf
	ld h,(ix+01bh)		;dad0   ; su dibujo, byte alto
	ld l,(ix+01ah)		;dad3   ; su dibujo
	push hl			;dad6
	pop iy		;dad7
	ld ix,(0e02fh)		;dad9   ; donde van los dibujos
sprites_reves_2:
	push bc			;dadd
	ld b,010h		;dade   ; 16 filas
	push iy		;dae0
	push ix		;dae2
sprites_reves_3:
	ld a,(iy+000h)		;dae4   ; la mitad izquierda, vuelta, va a la derecha
	call da_la_vuelta		;dae7   ; le da la vuelta
	ld (ix+010h),e		;daea
	ld a,(iy+010h)		;daed   ; y la derecha, a la izquierda
	call da_la_vuelta		;daf0   ; le da la vuelta
	ld (ix+000h),e		;daf3
	inc iy		;daf6
	inc ix		;daf8
	djnz sprites_reves_3		;dafa
	pop ix		;dafc
	pop iy		;dafe
	ld de,00020h		;db00   ; al sprite siguiente
	add ix,de		;db03   ; 32 bytes por sprite
	add iy,de		;db05
	pop bc			;db07
	djnz sprites_reves_2		;db08
	pop ix		;db0a
	ret			;db0c
da_la_vuelta:		; E, A con los bits al reves
	rra			;db0d   ; el bit bajo sale y entra por el otro lado
	rl e		;db0e
	rra			;db10
	rl e		;db11
	rra			;db13
	rl e		;db14
	rra			;db16
	rl e		;db17
	rra			;db19
	rl e		;db1a
	rra			;db1c
	rl e		;db1d
	rra			;db1f
	rl e		;db20
	rra			;db22
	rl e		;db23
	ret			;db25
por_32:		; HL = A x 32
	ld h,000h		;db26
	ld l,a			;db28
	add hl,hl			;db29   ; por dos, cinco veces
	add hl,hl			;db2a
	add hl,hl			;db2b
	add hl,hl			;db2c
	add hl,hl			;db2d
	ret			;db2e
busca_dibujo:		; De los cuatro numeros de la figura (+0x0C a +0x0F) al dibujo, por cuatro tablas
	ld hl,098cfh		;db2f   ; las dos tablas de las figuras
	ld b,000h		;db32
	sla c		;db34   ; dos bytes por tipo
	add hl,bc			;db36
	rla			;db37   ; dos bytes por postura
	ld c,a			;db38
	ld a,(hl)			;db39
	inc hl			;db3a
	ld h,(hl)			;db3b
	ld l,a			;db3c
	add hl,bc			;db3d
	ld e,(hl)			;db3e   ; su dibujo
	inc hl			;db3f
	ld d,(hl)			;db40
	bit 7,d		;db41   ; el bit 15: del reves
	ex af,af'			;db43
	res 7,d		;db44
	ex de,hl			;db46
	ld e,(hl)			;db47
	inc hl			;db48
	ld d,(hl)			;db49
	inc hl			;db4a
	ld a,(de)			;db4b
	bit 7,a		;db4c   ; el bit 7: de losetas
	jr nz,busca_dibujo_1		;db4e
	inc de			;db50
	res 1,(ix+000h)		;db51   ; quita: de losetas
	ld a,(de)			;db55   ; el alto
	ld b,a			;db56
	inc de			;db57
	ld a,(de)			;db58   ; el ancho
	ld c,a			;db59
	dec de			;db5a
	dec de			;db5b
	ex af,af'			;db5c   ; el bit del reves, en Z
	ret			;db5d
busca_dibujo_1:
	ld a,(de)			;db5e   ; el alto
	res 7,a		;db5f
	ld b,a			;db61
	inc de			;db62
	ld a,(de)			;db63
	ld c,a			;db64
	dec de			;db65
	ex af,af'			;db66
	ret			;db67   ; el bit del reves, en Z
vuelca_sprites:		; Atributos y dibujos de los sprites, a la VRAM
	ld hl,0e92fh		;db68   ; los atributos de los sprites
	ld de,01b00h		;db6b
	ld bc,00080h		;db6e   ; los 32 sprites
	call 0005ch		;db71   ; BIOS LDIRVM - Block transfers to VRAM from memory | copia a la VRAM
	ld a,(0e033h)		;db74   ; sprites usados en este cuadro
	or a			;db77
	ret z			;db78
	call por_32		;db79   ; 32 bytes cada uno
	ld b,h			;db7c
	ld c,l			;db7d
	ld hl,0e9afh		;db7e   ; los dibujos de los sprites
	ld de,03800h		;db81   ; los dibujos de los sprites
	call 0005ch		;db84   ; BIOS LDIRVM - Block transfers to VRAM from memory | copia a la VRAM
	ret			;db87
esconde_sprites:		; Los 32 sprites, fuera de la pantalla
	ld hl,0e92fh		;db88   ; los atributos de los sprites
	ld (hl),0d1h		;db8b   ; la Y que lo esconde
	ld de,0e930h		;db8d   ; los atributos de los sprites
	ld bc,0007fh		;db90
	ldir		;db93
	ret			;db95
mira_tecla:		; Fila A del teclado, teclas E
	call 00141h		;db96   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | una fila del teclado
	xor 0ffh		;db99   ; 0 es pulsada
	and e			;db9b
	ret			;db9c
lee_numeros:		; Las teclas de las cuatro armas
	ld a,(0e004h)		;db9d   ; 1 se juega, 0 grabacion, 0xFF grabacion acabada
	or a			;dba0
	ret z			;dba1
	ld b,004h		;dba2   ; las cuatro armas
	ld hl,0a4d8h		;dba4   ; teclas 4, 3, 2 y 1
lee_numeros_1:
	push bc			;dba7
	push hl			;dba8
	xor a			;dba9
	ld e,(hl)			;dbaa
	call mira_tecla		;dbab   ; fila A del teclado, teclas E
	pop hl			;dbae
	inc hl			;dbaf
	pop bc			;dbb0
	jr nz,lee_numeros_2		;dbb1
	djnz lee_numeros_1		;dbb3
	ret			;dbb5
lee_numeros_2:
	ld a,b			;dbb6
	ld (0e020h),a		;dbb7   ; guarda la tecla de arma pulsada
	or a			;dbba
	ret			;dbbb
tecla_abandona:		; Fila 7, bit 5: BS
	ld a,007h		;dbbc   ; fila 7, BS
	ld e,020h		;dbbe
	jr mira_tecla		;dbc0   ; fila A del teclado, teclas E
tecla_pausa:		; Fila 7, bit 4: STOP
	ld a,007h		;dbc2   ; fila 7, STOP
	ld e,010h		;dbc4
	jp mira_tecla		;dbc6   ; fila A del teclado, teclas E
tecla_espacio:		; Fila 8, el espacio
	ld a,008h		;dbc9   ; fila 8, el espacio
	ld e,001h		;dbcb
	jp mira_tecla		;dbcd   ; fila A del teclado, teclas E
lee_mando:		; 0xDA64: los dos mandos, el cursor y las seis teclas de 0xCC04
	xor a			;dbd0
	ld (0e000h),a		;dbd1   ; guarda el mando: arriba, abajo, izquierda, derecha y disparo
	ld b,003h		;dbd4   ; el cursor y los dos mandos
lee_mando_1:
	push bc			;dbd6
	ld a,b			;dbd7
	dec a			;dbd8
	call 000d5h		;dbd9   ; BIOS GTSTCK - Returns the joystick status | la palanca del mando A
	or a			;dbdc   ; la palanca esta quieta
	call nz,suma_direccion		;dbdd   ; anade la direccion A del mando
	pop bc			;dbe0
	ld a,b			;dbe1
	dec a			;dbe2
	push bc			;dbe3
	call 000d8h		;dbe4   ; BIOS GTTRIG - Returns current trigger status | el disparo del mando A
	or a			;dbe7   ; sin pulsar
	call nz,suma_disparo		;dbe8   ; anade el disparo
	pop bc			;dbeb
	djnz lee_mando_1		;dbec
	ld hl,0a4c9h		;dbee   ; las cuatro teclas de moverse
	ld c,000h		;dbf1
	ld b,(hl)			;dbf3   ; cuantas son
lee_mando_2:
	inc hl			;dbf4
	ld e,(hl)			;dbf5   ; las teclas
	inc hl			;dbf6
	ld a,(hl)			;dbf7   ; y su fila
	rlc c		;dbf8   ; un bit por tecla
	push bc			;dbfa
	push hl			;dbfb
	call mira_tecla		;dbfc   ; fila A del teclado, teclas E
	pop hl			;dbff
	pop bc			;dc00
	jr z,lee_mando_3		;dc01
	set 0,c		;dc03   ; pulsada
lee_mando_3:
	djnz lee_mando_2		;dc05
	ld a,(0e000h)		;dc07   ; el mando: arriba, abajo, izquierda, derecha y disparo
	or c			;dc0a   ; junta mandos y teclas
	ld (0e000h),a		;dc0b   ; guarda el mando: arriba, abajo, izquierda, derecha y disparo
	ret			;dc0e
suma_direccion:		; Anade la direccion A del mando
	ld hl,ldc26h		;dc0f
	ld b,a			;dc12   ; cuenta hasta la direccion
suma_direccion_1:
	inc hl			;dc13
	djnz suma_direccion_1		;dc14
	ld a,(0e000h)		;dc16   ; el mando: arriba, abajo, izquierda, derecha y disparo
	or (hl)			;dc19   ; sus bits
	ld (0e000h),a		;dc1a   ; guarda el mando: arriba, abajo, izquierda, derecha y disparo
	ret			;dc1d
suma_disparo:		; Anade el disparo
	ld a,(0e000h)		;dc1e   ; el mando: arriba, abajo, izquierda, derecha y disparo
	set 4,a		;dc21   ; bit 4: disparo
	ld (0e000h),a		;dc23   ; guarda el mando: arriba, abajo, izquierda, derecha y disparo
L_DC26:
	ret			;dc26

; ----------------------------------------------------------------------
; DATOS direcciones: De la direccion del mando a sus bits
;   0xdc27..0xdc2f  (8 bytes)
DATA_direcciones:
	defb 001h,009h,008h,00ah,002h,006h,004h,005h	; dc27  ........

; ======================================================================
; CODIGO 0xdc2f..0xdd30  (257 bytes)
; ======================================================================


pon_pantalla:		; SCREEN 2 y sprites de 16 x 16
	ld a,001h		;dc2f   ; borde negro
	ld (0f3ebh),a		;dc31   ; guarda el color del borde
	call 00062h		;dc34   ; BIOS CHGCLR - Changes the screen colors | cambia los colores
	ld a,(0f3e0h)		;dc37   ; la copia del registro 1 del VDP
	or 002h		;dc3a   ; sprites de 16x16
	ld (0f3e0h),a		;dc3c   ; guarda la copia del registro 1 del VDP
	ld a,002h		;dc3f   ; SCREEN 2
	jp 0005fh		;dc41   ; BIOS CHGMOD - Switches to given screen mode | cambia de pantalla
vuelca_letra:		; Un caracter, con su color
	push bc			;dc44
	push hl			;dc45
	push de			;dc46
	call dir_vram		;dc47   ; HL, la direccion de la VRAM de la columna C y la fila B
	push hl			;dc4a
	push hl			;dc4b
	ld l,a			;dc4c
	ld h,000h		;dc4d
	add hl,hl			;dc4f
	add hl,hl			;dc50
	add hl,hl			;dc51
	push hl			;dc52
	ld de,08bd7h		;dc53   ; los colores
	add hl,de			;dc56
	push hl			;dc57
	pop bc			;dc58
	pop hl			;dc59
	ld de,089dfh		;dc5a   ; y el dibujo
	add hl,de			;dc5d
	pop de			;dc5e
	push bc			;dc5f
	ld bc,00008h		;dc60
	call 0005ch		;dc63   ; BIOS LDIRVM - Block transfers to VRAM from memory | copia a la VRAM
	pop hl			;dc66
	pop de			;dc67
	ld a,020h		;dc68
	add a,d			;dc6a
	ld d,a			;dc6b
	ld bc,00008h		;dc6c
	call 0005ch		;dc6f   ; BIOS LDIRVM - Block transfers to VRAM from memory | copia a la VRAM
	pop de			;dc72
	pop hl			;dc73
	pop bc			;dc74
	ret			;dc75
vuelca_loseta:		; Una loseta, con su color
	push bc			;dc76
	call dir_vram		;dc77   ; HL, la direccion de la VRAM de la columna C y la fila B
	ex de,hl			;dc7a
	di			;dc7b
	ld a,e			;dc7c
	out (099h),a		;dc7d   ; al VDP: direccion o registro
	ld a,d			;dc7f
	and 03fh		;dc80
	or 040h		;dc82   ; escribir en la VRAM
	out (099h),a		;dc84   ; al VDP: direccion o registro
	ld b,008h		;dc86
vuelca_loseta_1:
	ld a,(hl)			;dc88   ; un byte de dibujo
	out (098h),a		;dc89   ; a la VRAM
	inc hl			;dc8b
	djnz vuelca_loseta_1		;dc8c
	ld a,0f8h		;dc8e
	add a,l			;dc90
	ld l,a			;dc91
	ld a,007h		;dc92
	adc a,h			;dc94
	ld h,a			;dc95
	ld a,e			;dc96
	out (099h),a		;dc97   ; al VDP: direccion o registro
	ld a,d			;dc99
	set 5,a		;dc9a
	and 03fh		;dc9c
	or 040h		;dc9e
	out (099h),a		;dca0   ; al VDP: direccion o registro
	ld b,008h		;dca2
vuelca_loseta_2:
	ld a,(hl)			;dca4
	out (098h),a		;dca5   ; a la VRAM
	inc hl			;dca7
	djnz vuelca_loseta_2		;dca8
	ei			;dcaa
	pop bc			;dcab
	ret			;dcac
dir_vram:		; HL, la direccion de la VRAM de la columna C y la fila B
	ld l,c			;dcad
	ld h,b			;dcae
	sla l		;dcaf   ; x 8
	sla l		;dcb1
	sla l		;dcb3
	ret			;dcb5
dir_mapa:		; HL, la loseta de la columna C y la fila B
	ld h,000h		;dcb6
	ld l,b			;dcb8
	add hl,hl			;dcb9   ; x 32
	add hl,hl			;dcba
	add hl,hl			;dcbb
	add hl,hl			;dcbc
	add hl,hl			;dcbd
	ld b,000h		;dcbe
	add hl,bc			;dcc0
	ld de,0e2afh		;dcc1   ; el mapa de losetas de la pantalla
	add hl,de			;dcc4
	ret			;dcc5
se_cortan:		; Acarreo si se cortan dos tramos
	ld a,e			;dcc6
	cp h			;dcc7   ; acaba uno antes de que empiece el otro?
	jr c,se_cortan_1		;dcc8
	ld a,l			;dcca
	cp d			;dccb   ; o al reves?
se_cortan_1:
	ccf			;dccc   ; acarreo: se cortan
	ret			;dccd
quita_sprites:		; Quita los sprites y obliga a repintar
	ld b,020h		;dcce
	ld hl,01b00h		;dcd0
	ld a,0d1h		;dcd3   ; la Y que lo esconde
	ld de,00004h		;dcd5
quita_sprites_1:
	call 0004dh		;dcd8   ; BIOS WRTVRM - Writes data in VRAM | escribe un byte en la VRAM
	add hl,de			;dcdb
	djnz quita_sprites_1		;dcdc
	ld ix,0e074h		;dcde   ; la ficha del jugador
quita_sprites_2:
	bit 7,(ix+000h)		;dce2   ; viva?
	call nz,quita_sprites_3		;dce6
	ld de,00023h		;dce9
	add ix,de		;dcec
	ld a,(ix+000h)		;dcee   ; estado
	inc a			;dcf1
	jr nz,quita_sprites_2		;dcf2
	ret			;dcf4
quita_sprites_3:
	bit 1,(ix+000h)		;dcf5   ; de losetas?
	ret z			;dcf9
	ld b,(ix+006h)		;dcfa   ; Y anterior
	ld c,(ix+004h)		;dcfd   ; X anterior
	call dir_mapa		;dd00   ; HL, la loseta de la columna C y la fila B
	ld b,(ix+01ch)		;dd03   ; ancho, en losetas
	inc b			;dd06
	inc b			;dd07
	ld c,(ix+01dh)		;dd08   ; alto, en puntos
	srl c		;dd0b   ; el alto, en losetas
	srl c		;dd0d
	srl c		;dd0f
	inc c			;dd11
	inc c			;dd12
	ld de,00020h		;dd13
	ld a,0ffh		;dd16   ; una loseta que no existe
quita_sprites_4:
	push bc			;dd18
	push hl			;dd19
quita_sprites_5:
	ld (hl),a			;dd1a   ; obliga a pintarla
	inc hl			;dd1b
	djnz quita_sprites_5		;dd1c
	ld bc,0e50fh		;dd1e
	or a			;dd21
	sbc hl,bc		;dd22
	jr nc,quita_sprites_6		;dd24   ; fin del mapa
	pop hl			;dd26
	add hl,de			;dd27   ; a la fila siguiente
	pop bc			;dd28
	dec c			;dd29
	jr nz,quita_sprites_4		;dd2a
	ret			;dd2c
quita_sprites_6:
	pop hl			;dd2d
	pop bc			;dd2e
	ret			;dd2f

; ----------------------------------------------------------------------
; DATOS armas_marcador: Donde esta el dibujo de cada arma en la VRAM
;   0xdd30..0xdd38  (8 bytes)
DATA_armas_marcador:
	defb 0a0h,016h,0b8h,016h,0d0h,016h,0e8h,016h	; dd30  ........

; ======================================================================
; CODIGO 0xdd38..0xdd9e  (102 bytes)
; ======================================================================


rio_de_29:		; Mueve el fondo de la sala 29
	ld a,(0e015h)		;dd38   ; cuenta para mover el rio
	inc a			;dd3b
	ld (0e015h),a		;dd3c   ; guarda cuenta para mover el rio
	cp 00ah		;dd3f   ; cada diez vueltas
	ret nz			;dd41
	xor a			;dd42
	ld (0e015h),a		;dd43   ; guarda cuenta para mover el rio
	ld ix,0e074h		;dd46   ; la ficha del jugador
	ld b,012h		;dd4a
	bit 7,(ix+013h)		;dd4c   ; hacia donde mira el jugador
	jr nz,rio_de_29_1		;dd50
	ld hl,0e4efh		;dd52   ; la fila 18
	ld c,01fh		;dd55
	jp rio_de_29_2		;dd57
rio_de_29_1:
	ld hl,0e50eh		;dd5a
	ld c,000h		;dd5d
	ld a,(hl)			;dd5f
	ld hl,0e50dh		;dd60
	ld de,0e50eh		;dd63
	ld bc,0001fh		;dd66
	lddr		;dd69   ; la corre hacia la derecha
	ld (de),a			;dd6b
	jr rio_de_29_3		;dd6c
rio_de_29_2:
	ld a,(hl)			;dd6e
	ld hl,0e4f0h		;dd6f   ; la primera columna
	ld de,0e4efh		;dd72   ; la fila 18 del mapa
	ld bc,0001fh		;dd75
	ldir		;dd78   ; o hacia la izquierda
	ld (de),a			;dd7a
rio_de_29_3:
	ld b,012h		;dd7b
	ld c,000h		;dd7d
	ld a,020h		;dd7f
	ld ix,0e4efh		;dd81   ; la fila 18 del mapa
rio_de_29_4:
	ex af,af'			;dd85
	ld l,(ix+000h)		;dd86
	ld h,000h		;dd89
	add hl,hl			;dd8b   ; x 8
	add hl,hl			;dd8c
	add hl,hl			;dd8d
	ld de,07adfh		;dd8e   ; el dibujo de las 256 losetas
	add hl,de			;dd91
	ex de,hl			;dd92
	call vuelca_loseta		;dd93   ; una loseta, con su color
	inc ix		;dd96
	inc c			;dd98
	ex af,af'			;dd99
	dec a			;dd9a
	jr nz,rio_de_29_4		;dd9b
	ret			;dd9d

; ----------------------------------------------------------------------
; DATOS cuartos: Cuartos de loseta de las barras
;   0xdd9e..0xdda2  (4 bytes)
DATA_cuartos:
	defb 000h,0c0h,0f0h,0fch	; dd9e

; ======================================================================
; CODIGO 0xdda2..0xdf0d  (363 bytes)
; ======================================================================


barra_fuerza:		; La barra de la fuerza
	push bc			;dda2
	push de			;dda3
	ld hl,0dd9eh		;dda4   ; el dibujo de medio llena
	ld d,000h		;dda7
	ld a,(0e01ch)		;dda9   ; cuanta fuerza
	ld b,a			;ddac
	and 003h		;ddad
	ld e,a			;ddaf
	add hl,de			;ddb0
	ld c,(hl)			;ddb1
	srl b		;ddb2   ; entre 4
	srl b		;ddb4
	ld hl,01610h		;ddb6   ; donde esta la barra en la VRAM
	call pinta_barra		;ddb9   ; una barra horizontal de quince losetas, con B llenas y una mas como diga C
	pop de			;ddbc
	pop bc			;ddbd
	ret			;ddbe
barra_comida:		; La barra de los viveres
	ld hl,0dd9eh		;ddbf   ; cuartos de loseta de las barras
	ld d,000h		;ddc2
	ld a,(0e013h)		;ddc4   ; los viveres
	ld b,a			;ddc7
	and 003h		;ddc8
	ld e,a			;ddca
	add hl,de			;ddcb
	ld c,(hl)			;ddcc
	srl b		;ddcd
	srl b		;ddcf
	ld hl,01613h		;ddd1
	jr pinta_barra		;ddd4   ; una barra horizontal de quince losetas, con B llenas y una mas como diga C
barra_bebida:		; La barra del agua
	ld hl,0dd9eh		;ddd6   ; cuartos de loseta de las barras
	ld d,000h		;ddd9
	ld a,(0e014h)		;dddb   ; el agua
	ld b,a			;ddde
	and 003h		;dddf
	ld e,a			;dde1
	add hl,de			;dde2
	ld c,(hl)			;dde3
	srl b		;dde4
	srl b		;dde6
	ld hl,01616h		;dde8
pinta_barra:		; Una barra horizontal de quince losetas, con B llenas y una mas como diga C
	xor a			;ddeb
	ld de,00007h		;ddec   ; la loseta siguiente
pinta_barra_1:
	push af			;ddef
	cp b			;ddf0   ; llega hasta aqui?
	jr nz,pinta_barra_2		;ddf1
	ld a,c			;ddf3
	jr pinta_barra_3		;ddf4
pinta_barra_2:
	ld a,0ffh		;ddf6   ; llena
	jr c,pinta_barra_3		;ddf8
	inc a			;ddfa   ; o vacia
pinta_barra_3:
	push af			;ddfb
	call 0004dh		;ddfc   ; BIOS WRTVRM - Writes data in VRAM | media barra
	inc hl			;ddff
	pop af			;de00
	call 0004dh		;de01   ; BIOS WRTVRM - Writes data in VRAM | y la otra media
	add hl,de			;de04
	pop af			;de05
	inc a			;de06
	cp 00fh		;de07   ; quince losetas
	jr nz,pinta_barra_1		;de09
	ret			;de0b
pinta_cambios:		; Pinta las losetas que han cambiado
	di			;de0c
	ld ix,0e2aeh		;de0d   ; el mapa de losetas, una antes
	ld iy,0e52eh		;de11   ; el mapa anterior, una antes
	ld de,00000h		;de15
	ld bc,00280h		;de18   ; 640 losetas
pinta_cambios_1:
	push bc			;de1b   ; a la loseta siguiente
	inc iy		;de1c
	inc ix		;de1e
	ld a,(iy+000h)		;de20   ; loseta que hay
	ld l,(ix+000h)		;de23   ; loseta que toca
	cp l			;de26   ; la misma: no se pinta
	jr z,pinta_cambios_4		;de27   ; la misma: no se pinta
	ld h,000h		;de29
	add hl,hl			;de2b
	add hl,hl			;de2c
	add hl,hl			;de2d
	ld bc,07adfh		;de2e   ; su dibujo
	add hl,bc			;de31
	push hl			;de32
	ld a,e			;de33
	out (099h),a		;de34   ; al VDP: direccion o registro
	ld a,d			;de36
	and 03fh		;de37
	or 040h		;de39   ; escribir en la VRAM
	out (099h),a		;de3b   ; al VDP: direccion o registro
	ld b,008h		;de3d
pinta_cambios_2:
	ld a,(hl)			;de3f   ; un byte de dibujo
	out (098h),a		;de40   ; a la VRAM
	inc hl			;de42
	djnz pinta_cambios_2		;de43
	pop hl			;de45
	ld b,008h		;de46
	ld a,b			;de48   ; sus colores, 0x800 mas alla
	add a,h			;de49
	ld h,a			;de4a
	ld a,e			;de4b
	out (099h),a		;de4c   ; al VDP: direccion o registro
	ld a,d			;de4e
	set 5,a		;de4f   ; y 0x2000 en la VRAM
	and 03fh		;de51
	or 040h		;de53
	out (099h),a		;de55   ; al VDP: direccion o registro
pinta_cambios_3:
	ld a,(hl)			;de57
	out (098h),a		;de58   ; a la VRAM
	inc hl			;de5a
	djnz pinta_cambios_3		;de5b
pinta_cambios_4:
	ld a,008h		;de5d   ; ocho bytes por loseta
	add a,e			;de5f
	ld e,a			;de60
	jr nc,pinta_cambios_5		;de61
	inc d			;de63
pinta_cambios_5:
	pop bc			;de64
	dec bc			;de65
	ld a,c			;de66   ; queda mapa?
	or b			;de67
	jr nz,pinta_cambios_1		;de68
	ei			;de6a
	ret			;de6b
marca_arma:		; Pone del reves el dibujo del arma elegida
	ld a,(0e018h)		;de6c   ; el arma elegida; en los bits altos, cuales estan en el aire
	and 00fh		;de6f
	ld e,a			;de71
	ld a,(0e019h)		;de72   ; el arma marcada en el marcador
	and 00fh		;de75
	cp e			;de77   ; no ha cambiado
	ret z			;de78
	or a			;de79
	jr z,marca_arma_1		;de7a
	call dir_arma		;de7c   ; apaga la de antes
	call invierte_arma		;de7f   ; le da la vuelta a los bits de cuatro losetas
marca_arma_1:
	ld a,(0e018h)		;de82   ; el arma elegida; en los bits altos, cuales estan en el aire
	and 00fh		;de85
	jr z,marca_arma_2		;de87
	call dir_arma		;de89   ; enciende la nueva
	call invierte_arma		;de8c   ; le da la vuelta a los bits de cuatro losetas
marca_arma_2:
	ld a,(0e018h)		;de8f   ; el arma elegida; en los bits altos, cuales estan en el aire
	ld (0e019h),a		;de92   ; guarda el arma marcada en el marcador
	ret			;de95
dir_arma:		; Donde esta el dibujo del arma A
	ld d,000h		;de96
	ld hl,0dd30h		;de98   ; donde esta cada dibujo
	dec a			;de9b
	sla a		;de9c
	ld e,a			;de9e
	add hl,de			;de9f
	ld a,(hl)			;dea0
	inc hl			;dea1
	ld h,(hl)			;dea2
	ld l,a			;dea3
	ret			;dea4
invierte_arma:		; Le da la vuelta a los bits de cuatro losetas
	push hl			;dea5
	call invierte_fila		;dea6   ; dos losetas seguidas
	pop hl			;dea9
	inc h			;deaa
invierte_fila:		; Dos losetas seguidas
	ld b,010h		;deab
invierte_fila_1:
	call 0004ah		;dead   ; BIOS RDVRM - Reads the content of VRAM | lee un byte de la VRAM
	xor 0ffh		;deb0   ; los bits al reves
	call 0004dh		;deb2   ; BIOS WRTVRM - Writes data in VRAM | escribe un byte en la VRAM
	inc hl			;deb5
	djnz invierte_fila_1		;deb6
	ret			;deb8
limpia_pantalla:		; Colores a cero, marcador y mapa
	xor a			;deb9
	ld hl,02000h		;deba   ; los colores
	ld bc,01800h		;debd
	call 00056h		;dec0   ; BIOS FILVRM - Fills VRAM with value | llena la VRAM
	call pinta_marcador		;dec3   ; el marcador entero
	jp borra_mapa		;dec6   ; el mapa de losetas a cero
mueve_agua:		; Gira los dibujos de las losetas del agua
	ld a,(0e02dh)		;dec9
	inc a			;decc
	ld (0e02dh),a		;decd
	cp 005h		;ded0   ; en la vuelta 5, un dibujo
	jr z,mueve_agua_1		;ded2
	cp 00fh		;ded4   ; y en la 15, el otro
	ret nz			;ded6
	xor a			;ded7
	ld (0e02dh),a		;ded8
	push de			;dedb
	ld hl,07c0fh		;dedc
	ld bc,00008h		;dedf
	call 0005ch		;dee2   ; BIOS LDIRVM - Block transfers to VRAM from memory | copia a la VRAM
	pop hl			;dee5
	ld de,00020h		;dee6   ; la loseta de al lado
	add hl,de			;dee9
	ex de,hl			;deea
	ld hl,07c1fh		;deeb
	ld bc,00008h		;deee
	jp 0005ch		;def1   ; BIOS LDIRVM - Block transfers to VRAM from memory | copia a la VRAM
mueve_agua_1:
	push de			;def4
	ld hl,0a4dch		;def5
	ld bc,00008h		;def8
	call 0005ch		;defb   ; BIOS LDIRVM - Block transfers to VRAM from memory | copia a la VRAM
	pop hl			;defe
	ld de,00020h		;deff
	add hl,de			;df02
	ex de,hl			;df03
	ld hl,0a4e4h		;df04
	ld bc,00008h		;df07
	jp 0005ch		;df0a   ; BIOS LDIRVM - Block transfers to VRAM from memory | copia a la VRAM

; ----------------------------------------------------------------------
; DATOS resto_bios: Lo que quedaba detras del juego en la memoria
;   0xdf0d..0xe001  (244 bytes)
DATA_resto_bios:
	defb 0feh,003h,079h,0c0h,03ah,041h,0f3h,0a3h,0b8h,079h,0c9h,0cdh,043h,0dfh,05eh,018h	; df0d  ..y.:A...y..C.^.
	defb 005h,0d1h,0cdh,043h,0dfh,073h,078h,018h,02bh,0cdh,03bh,0dfh,0e5h,0c5h,008h,0d9h	; df1d  ...C.sx.+.;.....
	defb 0cdh,098h,0f3h,0d9h,008h,0c1h,0cdh,023h,0dfh,0e1h,070h,008h,0d9h,0c9h,0cdh,043h	; df2d  .......#..p....C
	defb 0dfh,021h,0c5h,0fch,072h,0c9h,00fh,00fh,0e6h,003h,057h,03ah,0ffh,0ffh,02fh,047h	; df3d  .!..r.....W:../G
	defb 0e6h,0fch,0b2h,057h,032h,0ffh,0ffh,07bh,0c9h,018h,006h,0f5h,03ah,042h,0f3h,018h	; df4d  ...W2..{....:B..
	defb 004h,0f5h,03ah,048h,0f3h,0e5h,0d5h,0c5h,026h,040h,0cdh,024h,000h,0c1h,0d1h,0e1h	; df5d  ..:H....&@.$....
	defb 0f1h,0c9h,0f5h,0e5h,0d5h,0c5h,0cdh,02dh,040h,0f5h,026h,040h,03ah,042h,0f3h,0cdh	; df6d  .......-@.&@:B..
	defb 024h,000h,0f1h,0c1h,0d1h,0e1h,0edh,0b0h,0e5h,0d5h,0c5h,0cdh,068h,0f3h,026h,040h	; df7d  $...........h.&@
	defb 0cdh,024h,000h,0c1h,0d1h,0e1h,0f1h,0c9h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; df8d  .$..............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0dfh,0ffh,0efh,0ffh,0dfh	; df9d  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0cfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dfad  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0cfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0ffh,0ffh	; dfbd  ................
	defb 0ffh,0dfh,0ffh,0ffh,0ffh,0ffh,0ffh,0dfh,0ffh,0dfh,0ffh,07fh,0ffh,0ffh,0ffh,0efh	; dfcd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dfdd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dfed  ................
	defb 0ffh,0ffh,0ffh,0f3h	; dffd
