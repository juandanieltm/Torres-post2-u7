# Torres-post2-u7

## Arquitectura de Computadores — Unidad 7: Manejo de Pantalla y Teclado (Post-Contenido 2)

**Autor:** Torres  
**Materia:** Arquitectura de Computadores  
**Carrera:** Ingeniería de Sistemas  
**Año:** 2026

---

## Descripción del Laboratorio

Este laboratorio implementa programas en ensamblador x86 (NASM) que demuestran el manejo directo de pantalla y teclado en modo real:

- **Lectura de teclado** mediante `INT 16h`, distinguiendo scan codes y caracteres ASCII.
- **Escritura directa en el segmento de video `B800h`** para controlar texto y color en pantalla sin usar interrupciones del BIOS (`INT 10h`).
- **Uso de `REP STOSW`** para rellenar regiones de memoria de video de forma eficiente.
- **Integración de teclado y video** en un mini editor de texto básico.

Todos los programas se compilan como archivos `.COM` y se ejecutan en **DOSBox** con **NASM**.

---

## Arquitectura de la Solución

### Modelo de Memoria de Video

En modo texto 80×25, el adaptador VGA mapea los caracteres visibles en el segmento de memoria `B800h`. Cada posición de pantalla ocupa **2 bytes consecutivos**:

| Byte | Contenido | Descripción |
|------|-----------|-------------|
| Par (offset + 0) | Carácter ASCII | El carácter visible en pantalla |
| Impar (offset + 1) | Byte de atributo | Color de texto y fondo |

### Fórmula de Cálculo de Offset

```
offset = (fila × 80 + columna) × 2
```

**Ejemplo:** fila=5, columna=10 → (5×80 + 10)×2 = **420**
- Byte carácter en `B800h:01A4`
- Byte atributo en `B800h:01A5`

### Byte de Atributo de Color

```
Bit:  7    6 5 4    3    2 1 0
     [Bk] [Fondo ] [Int] [Texto]
```

| Atributo | Hex | Descripción |
|----------|-----|-------------|
| `0Fh` | `0000 1111` | Blanco brillante sobre negro |
| `0Eh` | `0000 1110` | Amarillo sobre negro |
| `0Ah` | `0000 1010` | Verde claro sobre negro |
| `0Ch` | `0000 1100` | Rojo claro sobre negro |
| `17h` | `0001 0111` | Blanco sobre azul oscuro |
| `1Fh` | `0001 1111` | Blanco brillante sobre azul |

---

## Estructura del Repositorio

```
Torres-post2-u7/
├── post2a.asm          # Paso 1: Lectura de teclado con INT 16h
├── post2b.asm          # Paso 2: Escritura directa en B800h
├── post2c.asm          # Paso 3: Limpiar pantalla con REP STOSW
├── post2d.asm          # Paso 4: Mini editor INT 16h + B800h
├── capturas/           # Capturas de pantalla de ejecución en DOSBox
│   ├── checkpoint1_compilacion.png
│   ├── checkpoint1_ejecucion.png
│   ├── checkpoint2_compilacion.png
│   ├── checkpoint2_ejecucion.png
│   ├── checkpoint3_compilacion.png
│   ├── checkpoint3_ejecucion.png
│   ├── checkpoint4_compilacion.png
│   └── checkpoint4_ejecucion.png
├── .gitignore
└── README.md
```

---

## Compilación y Ejecución

### Requisitos

- DOSBox 0.74 o superior
- NASM (instalado dentro de DOSBox)

### Comandos de Compilación

```bash
nasm -f bin post2a.asm -o post2a.com
nasm -f bin post2b.asm -o post2b.com
nasm -f bin post2c.asm -o post2c.com
nasm -f bin post2d.asm -o post2d.com
```

### Ejecución en DOSBox

```bash
# Montar directorio de trabajo
mount C: C:\ruta\al\proyecto
C:

# Ejecutar cada programa
post2a.com
post2b.com
post2c.com
post2d.com
```

---

## Checkpoints

### Checkpoint 1 — Lectura de Teclado con INT 16h (`post2a.asm`)

El programa `post2a.com` muestra el scan code y código ASCII de cada tecla pulsada en formato hexadecimal. Al presionar **Escape** (scan code `01h`) el programa termina. Las teclas especiales (cursores, F1–F12) muestran `ASCII=00`.

**Compilación:**

![Checkpoint 1 - Compilación](capturas/checkpoint1_compilacion.png)

**Ejecución mostrando scan codes:**

![Checkpoint 1 - Ejecución](capturas/checkpoint1_ejecucion.png)

---

### Checkpoint 2 — Escritura Directa en B800h (`post2b.asm`)

El programa `post2b.com` muestra las letras **H, O, L, A** en cuatro filas consecutivas centradas en la pantalla, cada una con diferente color, escritas directamente en el segmento `B800h` sin usar `INT 10h`.

| Letra | Fila | Offset | Atributo | Color |
|-------|------|--------|----------|-------|
| H | 10 | 1670 | `0Fh` | Blanco brillante |
| O | 11 | 1830 | `0Eh` | Amarillo |
| L | 12 | 1990 | `0Ah` | Verde claro |
| A | 13 | 2150 | `0Ch` | Rojo claro |

**Compilación y ejecución:**

![Checkpoint 2 - Compilación](capturas/checkpoint2_compilacion.png)

**Resultado con letras en colores:**

![Checkpoint 2 - Ejecución](capturas/checkpoint2_ejecucion.png)

---

### Checkpoint 3 — Rellenar Pantalla con REP STOSW (`post2c.asm`)

El programa `post2c.com` rellena toda la pantalla con fondo azul usando `REP STOSW`, luego muestra el mensaje **"HOLA DESDE B800h"** en blanco brillante sobre azul centrado en la fila 12. La pantalla completa cambia de color sin parpadeo visible.

**Instrucciones clave utilizadas:**
- `STOSW` — almacena AX en ES:DI, incrementa DI en 2
- `REP` — repite STOSW CX veces
- `CLD` — limpia Direction Flag para avance hacia adelante
- `LODSB` — carga byte de DS:SI en AL

**Pantalla con fondo azul (compilación):**

![Checkpoint 3 - Compilación](capturas/checkpoint3_compilacion.png)

**Mensaje centrado sobre fondo azul:**

![Checkpoint 3 - Ejecución](capturas/checkpoint3_ejecucion.png)

---

### Checkpoint 4 — Mini Editor: INT 16h + B800h (`post2d.asm`)

El mini editor permite al usuario tipear texto que aparece directamente en la **fila 12** de pantalla usando `B800h`, sin pasar por `INT 10h`. Presionar **Enter** termina el programa.

**Características:**
- Lectura de teclado con `INT 16h` (AH=00h)
- Ignorar teclas extendidas (AL=0)
- Cálculo dinámico de offset según la columna actual
- Avance automático del cursor
- Retorno al inicio de la fila al llegar a la columna 80

**Compilación y texto tipeado:**

![Checkpoint 4 - Compilación](capturas/checkpoint4_compilacion.png)

**Editor en funcionamiento:**

![Checkpoint 4 - Ejecución](capturas/checkpoint4_ejecucion.png)

---

## Conceptos Técnicos

### INT 16h — Servicios de Teclado del BIOS

| Función (AH) | Descripción | Retorno |
|---------------|-------------|---------|
| `00h` | Leer tecla (esperar) | AH = scan code, AL = ASCII |
| `01h` | Verificar tecla disponible | ZF=1 si no hay; ZF=0 si hay |
| `02h` | Leer flags del teclado | AL = byte de estado |

### Scan Codes Comunes

| Tecla | Scan Code | Tecla | Scan Code |
|-------|-----------|-------|-----------|
| Esc | `01h` | F1 | `3Bh` |
| Enter | `1Ch` | F2 | `3Ch` |
| ↑ | `48h` | F10 | `44h` |
| ↓ | `50h` | ← | `4Bh` |
| → | `4Dh` | Insert | `52h` |
| Delete | `53h` | Home | `47h` |

---

## Herramientas Utilizadas

- **NASM** — Netwide Assembler para compilación de código x86
- **DOSBox 0.74-3** — Emulador DOS para ejecución de programas .COM
- **Formato .COM** — Programas binarios planos con `ORG 100h`
