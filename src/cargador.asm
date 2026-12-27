; ==========================================================================
; LIVINGSTONE SUPONGO - MSX (Opera Soft) - el cargador
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09000


; ----------------------------------------------------------------------
; DATOS copia_al_reves: Un copiador que hace lo contrario, de 0xE000 a 0x9010;
;   no se ejecuta
;   0x9000..0x9010  (16 bytes)
DATA_copia_al_reves:
	defb 0f3h,021h,000h,0e0h,011h,010h,090h,001h,000h,001h,0edh,0b0h,000h,001h,0c6h,002h	; 9000  .!..............

; ======================================================================
; CODIGO 0x9010..0x9055  (69 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El cargador: lo que arranca BLOAD"CAS:",R  =====
; ----------------------------------------------------------------------
cargador:		; Busca que ranura tiene RAM en 0x4000 y sube el lector a 0xE000
	di			;9010
	ld b,004h		;9011   ; cuatro ranuras
otra_ranura:		; Las cuatro ranuras, de la 3 a la 0
	push bc			;9013
	ld c,b			;9014   ; la ranura, de 3 a 0
	dec c			;9015
	ld a,080h		;9016   ; bit 7: con subranura
	or c			;9018
	ld b,004h		;9019   ; cuatro subranuras
otra_subranura:		; Y sus cuatro subranuras, de la 3 a la 0
	push bc			;901b
	push af			;901c
	ld c,b			;901d   ; la subranura
	and 0f3h		;901e   ; quita la anterior
	dec c			;9020
	sla c		;9021   ; a los bits 2 y 3
	sla c		;9023
	or c			;9025
	ld hl,04000h		;9026   ; la pagina 1
	call 00024h		;9029   ; BIOS ENASLT - Switches to specified slot and page definitively | la pone
	ld hl,04000h		;902c   ; prueba la primera direccion
	ld a,0aah		;902f   ; 10101010
	ld (hl),a			;9031   ; lo escribe
	sla a		;9032   ; lo dobla en A
	sla (hl)		;9034   ; y en la memoria
	cp (hl)			;9036   ; iguales: es RAM
	jr z,hay_ram		;9037   ; la ranura vale
	pop af			;9039
	pop bc			;903a
	djnz otra_subranura		;903b
	pop bc			;903d
	djnz otra_ranura		;903e
	jp 00000h		;9040   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT] | sin RAM en ninguna: reinicia
hay_ram:		; La ranura vale: a copiar el lector
	pop hl			;9043   ; tira los tres datos guardados
	pop hl			;9044
	pop hl			;9045
	di			;9046
	ld hl,cargador		;9047   ; desde el propio cargador
	ld de,0e000h		;904a   ; a 0xE000
	ld bc,000c0h		;904d   ; 192 bytes
	ldir		;9050
	jp 0e045h		;9052   ; sigue en el lector
