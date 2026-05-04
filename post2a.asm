; post2a.asm - INT 16h: leer scan codes y codigos ASCII
; Autor: Torres
; Descripcion: Lee teclas en bucle y muestra el scan code y codigo ASCII
;              en formato hexadecimal hasta que el usuario pulse Escape (01h).
;              Las teclas especiales (F1-F12, cursores) muestran ASCII=00.
;
; Compilacion: nasm -f bin post2a.asm -o post2a.com
; Ejecucion:   post2a.com (en DOSBox)

ORG 100h

section .data
  prompt   db "Pulse una tecla (ESC para salir): $"
  msgScan  db "  Scan: $"
  msgAscii db "  ASCII: $"
  crlf     db 0Dh, 0Ah, "$"

section .text
start:
  mov ah, 09h
  mov dx, prompt
  int 21h

.leer:
  mov ah, 00h          ; AH=00h -> esperar tecla
  int 16h              ; AL = ASCII, AH = scan code

  mov bl, ah           ; guardar scan code en BL
  mov bh, al           ; guardar ASCII en BH

  ; Verificar si se pulso Escape (scan code = 01h)
  cmp bl, 01h
  je  .fin

  ; Mostrar "  Scan: "
  mov ah, 09h
  mov dx, msgScan
  int 21h

  ; Imprimir scan code (BL) como 2 digitos hex
  mov al, bl
  call impHex

  ; Mostrar "  ASCII: "
  mov ah, 09h
  mov dx, msgAscii
  int 21h

  ; Imprimir codigo ASCII (BH) como 2 digitos hex
  mov al, bh
  call impHex

  ; Salto de linea
  mov ah, 09h
  mov dx, crlf
  int 21h

  jmp .leer

.fin:
  mov ah, 4Ch
  xor al, al
  int 21h

; ---- Subrutina: imprime AL como 2 digitos hexadecimales ----
impHex:
  push ax
  mov ah, al
  shr al, 4            ; nibble alto (4 bits superiores)
  call nibbleToChar
  mov dl, al
  mov ah, 02h          ; INT 21h/AH=02h: imprimir caracter en DL
  int 21h
  pop ax
  and al, 0Fh          ; nibble bajo (4 bits inferiores)
  call nibbleToChar
  mov dl, al
  mov ah, 02h
  int 21h
  ret

; ---- Subrutina: convierte nibble (0-F) en caracter ASCII ----
nibbleToChar:
  cmp al, 9
  jle .digit
  add al, 37h          ; A-F: 0Ah+37h = 41h = 'A'
  ret
.digit:
  add al, 30h          ; 0-9: 00h+30h = 30h = '0'
  ret
