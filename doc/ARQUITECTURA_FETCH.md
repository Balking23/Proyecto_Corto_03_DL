# ARQUITECTURA — PERSONA 1
## Instruction Fetch, Hazard Detection y Branch Prediction

## 1. Vista general

```text
PC -> PC Next -> Instruction Memory -> IF/ID -> Decode
```

Control paralelo:

```text
Hazard Detection -> Fetch Control -> PC / IF-ID / control_zero
Branch Predictor ----------------> PC Next
Branch result -------------------> Fetch Control
```

## 2. M1 — Program Counter

Entradas:

```text
clk
rst
pc_write
pc_next[31:0]
```

Salida:

```text
pc_out[31:0]
```

Comportamiento:

```text
reset      -> PC = 0
pc_write=1 -> PC = pc_next
pc_write=0 -> conservar PC
```

## 3. M2 — PC Next

Selecciona entre:

```text
PC + 4
branch_target
```

La redirección por `mispredict` tiene prioridad sobre el camino predicho.

## 4. M3 — Instruction Memory

Organización:

```systemverilog
logic [31:0] memoria [0:MEM_DEPTH-1];
```

Conversión:

```text
indice = PC >> 2
```

Carga:

```systemverilog
$readmemh(MEM_FILE, memoria);
```

## 5. M4 — IF/ID

Almacena:

```text
PC
Instruction
```

Prioridad:

```text
reset > flush > write > hold
```

El `flush` inserta:

```text
0x00000013
```

## 6. M5 — Hazard Detection

Condición:

```text
id_ex_mem_read
AND id_ex_rd != 0
AND (
    id_ex_rd == if_id_rs1
    OR
    id_ex_rd == if_id_rs2
)
```

Durante hazard:

```text
stall        = 1
pc_write     = 0
if_id_write  = 0
control_zero = 1
```

## 7. M6 — Branch Predictor

Predictor dinámico con contador saturado de 2 bits:

```text
00 <-> 01 <-> 10 <-> 11
```

Predicción:

```text
predicted_taken = state[1]
```

Taken desplaza hacia `11`.  
Not Taken desplaza hacia `00`.

## 8. M7 — Fetch Control

Entradas principales:

```text
rst
hazard_stall
branch_mispredict
resolved_next_pc
```

Salidas:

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
reset
  >
mispredict
  >
stall
  >
normal
```

## 9. Fetch Top

Integra M1–M7.

Flujo normal:

```text
PC
 |
 v
PC Next
 |
 v
Instruction Memory
 |
 v
IF/ID
 |
 v
Decode
```

Flujo de hazard:

```text
ID/EX -> Hazard Detection -> Fetch Control
                                |
                                +-> PC write
                                +-> IF/ID write
                                +-> control_zero
```

Flujo de branch:

```text
PC -> Branch Predictor -> PC Next

Resultado real -> mispredict -> Fetch Control
                              -> redirect
                              -> flush
```

## 10. Interfaces externas

Desde ID/EX:

```text
id_ex_mem_read
id_ex_rd
```

Desde la resolución de branch:

```text
branch_mispredict
resolved_next_pc
branch_update_en
branch_update_pc
branch_actual_taken
```

Hacia Decode:

```text
if_id_pc
if_id_instruction
control_zero
```

## 11. Decisiones arquitectónicas

- M7 es el controlador final de Fetch.
- M5 funciona como detector.
- NOP = `0x00000013`.
- M6 predice Taken/Not Taken.
- El destino predicho se recibe actualmente desde una interfaz externa.
- La resolución real del branch pertenece a etapas posteriores.

## 12. Limitaciones actuales

- La predicción todavía no viaja almacenada por el pipeline.
- El destino predicho aún no se obtiene de un BTB interno.
- La resolución definitiva del branch depende de Execute.
- Forwarding pertenece a otra sección del proyecto.
