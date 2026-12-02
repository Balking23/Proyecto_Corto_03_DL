# ESPECIFICACIÓN FUNCIONAL — PERSONA 1
## Instruction Fetch, control de riesgos y predicción de saltos

**Proyecto:** Proyecto Corto 03 — Procesador RV32I con pipeline  
**Área:** Persona 1  
**Lenguaje:** SystemVerilog  
**Arquitectura base:** Capítulo 4 del libro del curso

## 1. Objetivo

Diseñar e implementar la etapa inicial de un procesador RV32I con pipeline, encargada de mantener y actualizar el Program Counter, leer instrucciones, transferir PC e instrucción hacia Decode, detectar riesgos `load-use`, detener el pipeline mediante `stall`, insertar burbujas, predecir saltos y corregir el flujo mediante `redirect` y `flush`.

## 2. Alcance

Módulos implementados:

1. `m1_pc.sv`
2. `m2_pc_next.sv`
3. `m3_instruction_memory.sv`
4. `m4_if_id.sv`
5. `m5_hazard_detection.sv`
6. `m6_branch_predictor.sv`
7. `m7_fetch_control.sv`
8. `fetch_top.sv`

## 3. Requisitos funcionales

### RF-01 — Program Counter
El PC debe ser de 32 bits, iniciar en `0x00000000`, actualizarse cuando `pc_write=1` y conservarse cuando `pc_write=0`.

### RF-02 — Avance secuencial
En operación normal:

```text
pc_next = pc_current + 4
```

### RF-03 — Redirección
Cuando exista una corrección de branch, `pc_next` debe seleccionar la dirección correcta en lugar de `PC+4`.

### RF-04 — Memoria de instrucciones
La memoria debe recibir una dirección de 32 bits, entregar una instrucción de 32 bits y cargar programas con `$readmemh`. El índice se obtiene mediante `PC >> 2`.

Las posiciones no utilizadas deben entregar:

```text
NOP = 0x00000013
```

### RF-05 — Registro IF/ID
Debe almacenar:

```text
PC
Instruction
```

y soportar:

```text
reset
flush
write
hold
```

Prioridad:

```text
reset > flush > write > hold
```

### RF-06 — Load-use hazard
Debe generarse `stall` cuando:

```text
ID/EX.MemRead = 1
AND ID/EX.rd != 0
AND (
    ID/EX.rd == IF/ID.rs1
    OR
    ID/EX.rd == IF/ID.rs2
)
```

Respuesta:

```text
stall        = 1
pc_write     = 0
if_id_write  = 0
control_zero = 1
```

### RF-07 — Predictor dinámico
Se implementará un predictor de 2 bits:

```text
00 — Fuertemente no tomado
01 — Débilmente no tomado
10 — Débilmente tomado
11 — Fuertemente tomado
```

Después de reset, cada entrada inicia en `01`.

### RF-08 — Fetch Control
Debe controlar:

```text
pc_write
pc_redirect
pc_redirect_target
if_id_write
if_id_flush
control_zero
```

Prioridad:

```text
reset > branch_mispredict > hazard_stall > normal
```

### RF-09 — Misprediction
Ante predicción incorrecta:

```text
pc_write     = 1
pc_redirect  = 1
if_id_flush  = 1
if_id_write  = 0
control_zero = 1
```

### RF-10 — Verificación modular
Cada módulo debe tener testbench independiente, generar VCD y mostrar pruebas `PASS/FAIL`.

### RF-11 — Verificación integrada
La integración debe comprobar reset, avance secuencial, lectura de instrucciones, stall, predicción, misprediction, redirect, flush y recuperación.

### RF-12 — Branch real
Se debe comprobar un escenario con:

```assembly
addi x1, x0, 5
addi x2, x0, 3
bne  x1, x2, +16
```

Como `5 != 3`, el branch debe resolverse como tomado. La prueba debe demostrar:

```text
predicción = no tomado
resultado  = tomado
mispredict = 1
redirect   = 1
flush      = 1
```

## 4. Exclusiones de Persona 1

No forman parte de esta sección:

- Banco de registros.
- ALU.
- Forwarding.
- Memoria de datos.
- Write Back.
- Resolución definitiva del branch dentro de Execute.

## 5. Pendientes de integración

- Fuente definitiva de `branch_mispredict`.
- Fuente definitiva de `resolved_next_pc`.
- Transporte de la predicción junto con la instrucción.
- Mecanismo definitivo para el destino predicho.
- Integración con forwarding.
