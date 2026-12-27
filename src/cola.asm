; ==========================================================================
; LIVINGSTONE SUPONGO - MSX (Opera Soft) - lo que sobra del cargador
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x090d0


; ----------------------------------------------------------------------
; DATOS resto_del_bin: Lo que sobra del BIN: bytes 0xFF y 0x00 sin uso
;   0x90d0..0x9101  (49 bytes)
DATA_resto_del_bin:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 90d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 90e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 90f0  ................
	defb 000h	; 9100
