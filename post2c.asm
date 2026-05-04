; post2c.asm - Limpiar pantalla con REP STOSW en B800h
; Autor: Torres
; Descripcion: Rellena toda la pantalla con fondo azul usando REP STOSW,
;              luego muestra el mensaje "HOLA DESDE B800h" en blanco brillante
;              sobre azul centrado en la fila 12.
;
; Instrucciones clave:
;   - STOSW: almacena AX en ES:DI, luego DI += 2
;   - REP:   repite STOSW CX veces (CX se decrementa cada iteracion)
;   - CLD:   limpia Direction Flag (DF=0) para avance hacia adelante
;   - LODSB: carga byte de DS:SI en AL, luego SI += 1
;
; Formato de AX para STOSW:
;   AH = byte de atributo (color)
;   AL = caracter ASCII
;
; Compilacion: nasm -f bin post2c.asm -o post2c.com
; Ejecucion:   post2c.com (en DOSBox)

; ---- Constantes ----
SEG_VIDEO   equ 0B800h
TOTAL_CELDAS equ 2000           ; 80 columnas x 25 filas
ATTR_FONDO  equ 17h             ; 0001 0111b: fondo azul oscuro, texto blanco
ATTR_TITULO equ 1Fh             ; 0001 1111b: fondo azul, blanco brillante
CHAR_ESPACIO equ 20h            ; Espacio ASCII

ORG 100h

section .text
start:
  ; Apuntar ES al segmento de video
  mov ax, SEG_VIDEO
  mov es, ax

  ; Preparar AX = [atributo][espacio] para rellenar pantalla
  ; AH = 17h (azul fondo, blanco texto), AL = 20h (espacio)
  mov ax, (ATTR_FONDO << 8) | CHAR_ESPACIO  ; AX = 1720h

  xor di, di                    ; DI = 0 (inicio de la pantalla)
  mov cx, TOTAL_CELDAS          ; CX = 2000 celdas a rellenar
  cld                           ; DF = 0, direccion hacia adelante
  rep stosw                     ; Rellenar: ES:[DI] = AX, DI+=2, CX--

  ; Escribir mensaje centrado en fila 12, col 30
  ; offset = (12 * 80 + 30) * 2 = (960 + 30) * 2 = 1980
  mov di, 1980
  mov si, titulo

.bucle:
  lodsb                         ; AL = [DS:SI], SI++
  or al, al                     ; ¿fin de cadena nula?
  jz .fin
  mov ah, ATTR_TITULO           ; atributo blanco brillante sobre azul
  stosw                         ; ES:[DI] = AX (char+attr), DI += 2
  jmp .bucle

.fin:
  ; Esperar tecla antes de salir
  mov ah, 07h
  int 21h

  mov ah, 4Ch
  xor al, al
  int 21h

titulo: db "HOLA DESDE B800h", 0
