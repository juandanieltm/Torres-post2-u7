; post2d.asm - Mini editor: INT 16h + B800h
; Autor: Torres
; Descripcion: Integra INT 16h para lectura de teclado con escritura directa
;              en B800h, simulando un editor de texto basico. Cada caracter
;              tipeado aparece en la fila 12 con el cursor avanzando.
;              Presionar Enter termina el programa.
;
; Arquitectura:
;   - INT 16h/AH=00h lee tecla: AL=ASCII, AH=scan code
;   - Se ignoran teclas extendidas (AL=0)
;   - Offset en B800h = (fila * 80 + columna) * 2
;   - Se guarda AL inmediatamente tras INT 16h para evitar doble lectura
;
; Compilacion: nasm -f bin post2d.asm -o post2d.com
; Ejecucion:   post2d.com (en DOSBox)

; ---- Constantes ----
SEG_VIDEO   equ 0B800h          ; Segmento de video texto
COLS        equ 80              ; Columnas por fila
FILA_EDIT   equ 12              ; Fila fija de edicion
COL_INICIO  equ 0               ; Columna inicial
ATTR_EDIT   equ 0Fh             ; Blanco brillante sobre negro
ENTER_KEY   equ 0Dh             ; Codigo ASCII de Enter

ORG 100h

section .text
start:
  ; Apuntar ES al segmento de video
  mov ax, SEG_VIDEO
  mov es, ax

  ; Columna actual en DL
  mov dl, COL_INICIO

.leer:
  mov ah, 00h
  int 16h                       ; AH = scan code, AL = ASCII

  ; Guardar caracter inmediatamente
  mov cl, al                    ; CL = caracter ASCII leido

  ; ¿Es Enter? -> terminar
  cmp cl, ENTER_KEY
  je .fin

  ; ¿Es tecla extendida? (AL = 0) -> ignorar
  or cl, cl
  jz .leer

  ; Calcular offset = (FILA_EDIT * 80 + columna) * 2
  movzx bx, dl                  ; BX = columna actual (zero-extend)
  mov ax, FILA_EDIT
  imul ax, COLS                  ; AX = FILA_EDIT * 80
  add ax, bx                    ; AX = FILA_EDIT * 80 + columna
  shl ax, 1                     ; AX = offset * 2 (cada celda = 2 bytes)
  mov di, ax                    ; DI = offset final en B800h

  ; Escribir caracter y atributo en la posicion calculada
  mov byte [es:di],   cl        ; Caracter ASCII
  mov byte [es:di+1], ATTR_EDIT ; Atributo de color

  ; Avanzar columna
  inc dl
  cmp dl, COLS                   ; ¿Llego al borde derecho?
  jl .leer
  mov dl, COL_INICIO             ; Volver al inicio de la fila
  jmp .leer

.fin:
  mov ah, 4Ch
  xor al, al
  int 21h
