; ==========================================================================
; LIVINGSTONE SUPONGO - MSX (Opera Soft) - el lector de la cinta
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0e045


; ======================================================================
; CODIGO 0xe045..0xe0ba  (117 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El lector: el juego, de la cinta a la memoria, del final al principio  =====
; ----------------------------------------------------------------------
lector:		; Lee los 40.961 bytes de 0xE000 hacia abajo y arranca el juego
	di			;e045
	call enciende_motor		;e046   ; arranca el motor de la cinta
	ld sp,0f000h		;e049
	call espera_principio		;e04c   ; 200 bytes de guia y luego hasta el primer 0
	ld ix,0e000h		;e04f
	ld de,0a001h		;e053   ; el ultimo byte del juego
lee_byte:		; Un byte de la cinta, a su sitio
	push ix		;e056   ; 40.961 bytes
	push de			;e058
	call 000e4h		;e059   ; BIOS TAPIN - Reads data from the tape | lee un byte de la cinta
	pop de			;e05c
	pop ix		;e05d
	ld (ix+000h),a		;e05f   ; donde toca
	bit 0,e		;e062   ; los bytes pares y los impares, de dos colores
	ld a,006h		;e064   ; rojo oscuro
	jr nz,pinta_borde		;e066   ; cambia el color del borde
	ld a,00fh		;e068   ; blanco
pinta_borde:		; Cambia el color del borde
	call pon_borde		;e06a   ; escribe A en el registro 7 del VDP
	dec ix		;e06d   ; hacia abajo
	dec de			;e06f   ; uno menos
	ld a,e			;e070
	or d			;e071
	jr nz,lee_byte		;e072   ; un byte de la cinta, a su sitio
	call para_motor		;e074   ; para el motor de la cinta
	call mira_opera		;e077   ; si en la pantalla pone OPERA, pone el truco
	ld hl,(04002h)		;e07a
	jp (hl)			;e07d   ; la direccion de arranque del juego, 0x4012
espera_principio:		; 200 bytes de guia y luego hasta el primer 0
	ld b,0c8h		;e07e   ; 200 bytes
guia:		; Los 200 bytes
	push bc			;e080
	call 000e4h		;e081   ; BIOS TAPIN - Reads data from the tape | lee un byte de la cinta
	pop bc			;e084
	djnz guia		;e085
busca_cero:		; Hasta el primer 0
	call 000e4h		;e087   ; BIOS TAPIN - Reads data from the tape | lee un byte de la cinta
	or a			;e08a   ; es la marca?
	jr nz,busca_cero		;e08b   ; hasta el primer 0
	ret			;e08d
enciende_motor:		; Arranca el motor de la cinta
	ld a,008h		;e08e   ; bit 4 del puerto C a 0
	out (0abh),a		;e090   ; el motor de la cinta
	ret			;e092
para_motor:		; Para el motor de la cinta
	ld a,009h		;e093   ; bit 4 del puerto C a 1
	out (0abh),a		;e095   ; el motor de la cinta
	ret			;e097
pon_borde:		; Escribe A en el registro 7 del VDP: el color del borde
	out (099h),a		;e098   ; el color
	ld a,087h		;e09a   ; registro 7
	out (099h),a		;e09c   ; al VDP: direccion o registro
	ret			;e09e
mira_opera:		; Si en la pantalla pone OPERA, pone el truco
	ld b,005h		;e09f   ; cinco letras
	ld ix,0e0bah		;e0a1   ; OPERA
	ld hl,01802h		;e0a5   ; en SCREEN 1, la primera fila, desde la columna 2
otra_letra:		; Las cinco letras
	call 0004ah		;e0a8   ; BIOS RDVRM - Reads the content of VRAM | lo que hay en la pantalla
	cp (ix+000h)		;e0ab   ; la misma?
	ret nz			;e0ae   ; no: sin truco
	inc hl			;e0af
	inc ix		;e0b0
	djnz otra_letra		;e0b2
	ld hl,0b4ffh		;e0b4   ; 0xB4FF, en el juego
	ld (hl),000h		;e0b7   ; un 0: las vidas no se acaban
	ret			;e0b9

; ----------------------------------------------------------------------
; DATOS opera: Lo que tiene que poner en la pantalla
;   0xe0ba..0xe0c0  (6 bytes)
DATA_opera:
	defb 04fh,050h,045h,052h,041h,000h	; e0ba
