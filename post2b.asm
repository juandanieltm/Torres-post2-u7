; post2b.asm - Escritura directa en segmento de video B800h
; Autor: Torres
; Descripcion: Muestra las letras H, O, L, A en cuatro filas consecutivas
;              centradas en pantalla, cada una con diferente color, escritas
;              directamente en el segmento B800h sin usar INT 10h.
;
; Arquitectura de video en modo texto 80x25:
;   - Segmento B800h contiene 80*25 = 2000 celdas
;   - Cada celda ocupa 2 bytes: [caracter ASCII][byte atributo]
;   - Byte atributo: [Blink(1)][Fondo(3)][Intensidad(1)][Texto(3)]
;   - Formula offset: (fila * 80 + columna) * 2
;
; Compilacion: nasm -f bin post2b.asm -o post2b.com
; Ejecucion:   post2b.com (en DOSBox)

; ---- Constantes ----
SEG_VIDEO   equ 0B800h          ; Segmento de video en modo texto
COLS        equ 80              ; Columnas por fila
COL_CENTRO  equ 35              ; Columna para centrar las letras

; Atributos de color (fondo negro = 0)
ATTR_BLANCO equ 0Fh             ; Blanco brillante sobre negro
ATTR_AMARILLO equ 0Eh           ; Amarillo sobre negro
ATTR_VERDE  equ 0Ah             ; Verde claro sobre negro
ATTR_ROJO   equ 0Ch             ; Rojo claro sobre negro

ORG 100h

section .text
start:
  ; Apuntar ES al segmento de video
  mov ax, SEG_VIDEO
  mov es, ax

  ; --- Letra 'H' en fila 10, col 35 ---
  ; offset = (10 * 80 + 35) * 2 = (800 + 35) * 2 = 1670
  mov di, 1670
  mov byte [es:di],   'H'           ; caracter ASCII 'H' (48h)
  mov byte [es:di+1], ATTR_BLANCO   ; blanco brillante sobre negro

  ; --- Letra 'O' en fila 11, col 35 ---
  ; offset = (11 * 80 + 35) * 2 = (880 + 35) * 2 = 1830
  mov di, 1830
  mov byte [es:di],   'O'           ; caracter ASCII 'O' (4Fh)
  mov byte [es:di+1], ATTR_AMARILLO ; amarillo sobre negro

  ; --- Letra 'L' en fila 12, col 35 ---
  ; offset = (12 * 80 + 35) * 2 = (960 + 35) * 2 = 1990
  mov di, 1990
  mov byte [es:di],   'L'           ; caracter ASCII 'L' (4Ch)
  mov byte [es:di+1], ATTR_VERDE    ; verde claro sobre negro

  ; --- Letra 'A' en fila 13, col 35 ---
  ; offset = (13 * 80 + 35) * 2 = (1040 + 35) * 2 = 2150
  mov di, 2150
  mov byte [es:di],   'A'           ; caracter ASCII 'A' (41h)
  mov byte [es:di+1], ATTR_ROJO     ; rojo claro sobre negro

  ; Esperar tecla y salir
  mov ah, 07h
  int 21h

  mov ah, 4Ch
  xor al, al
  int 21h
