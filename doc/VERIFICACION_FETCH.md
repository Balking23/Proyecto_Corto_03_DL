# VERIFICACIÓN Y RESULTADOS — PERSONA 1

## 1. Estrategia

La verificación se realizó de forma incremental:

```text
módulo -> testbench -> simulación -> VCD -> integración
```

Herramientas:

```text
Icarus Verilog
vvp
GTKWave
VS Code
PowerShell
```

## 2. Resultados unitarios

| Módulo | Testbench | Resultado |
|---|---|---:|
| M1 PC | `tb_m1_pc.sv` | 8/8 PASS |
| M2 PC Next | `tb_m2_pc_next.sv` | Integrado correctamente |
| M3 Instruction Memory | `tb_m3_instruction_memory.sv` | 8/8 PASS |
| M4 IF/ID | `tb_m4_if_id.sv` | 8/8 PASS |
| M5 Hazard Detection | `tb_m5_hazard_detection.sv` | 8/8 PASS |
| M6 Branch Predictor | `tb_m6_branch_predictor.sv` | 14/14 PASS |
| M7 Fetch Control | `tb_m7_fetch_control.sv` | 8/8 PASS |

## 3. Integración

Archivo:

```text
fetch_top.sv
```

Testbench:

```text
tb_fetch_top.sv
```

Resultado:

```text
12/12 PASS
```

Se verificó:

- Reset.
- Avance secuencial.
- Instruction Memory.
- IF/ID.
- Stall.
- Predictor.
- Misprediction.
- Redirect.
- Flush.
- Prioridad de señales.
- Recuperación.

## 4. Branch real

Programa:

```text
programs/prog_branch.hex
```

Secuencia principal:

```assembly
addi x1, x0, 5
addi x2, x0, 3
bne  x1, x2, +16
```

PC del branch:

```text
0x00000008
```

Destino:

```text
0x00000018
```

Resultados observados:

```text
Predicción guardada : 0
Resultado real      : 1
Misprediction       : 1
Redirect            : 1
Flush               : 1
```

Resultado de `tb_fetch_branch.sv`:

```text
6/6 PASS
```

## 5. Flujo demostrado

```text
PC = 0x08
   |
   v
BNE x1,x2,+16
   |
   v
Predicción = NO TOMADO
   |
   v
5 != 3
   |
   v
Resultado = TOMADO
   |
   v
Mispredict = 1
   |
   v
Redirect = 1
Flush = 1
   |
   v
PC = 0x18
```

## 6. Trazabilidad

| Requisito | Módulo | Evidencia |
|---|---|---|
| Mantener PC | M1 | `tb_m1_pc.sv` |
| PC+4 / branch | M2 | `tb_m2_pc_next.sv`, `tb_fetch_top.sv` |
| Leer instrucciones | M3 | `tb_m3_instruction_memory.sv` |
| IF/ID | M4 | `tb_m4_if_id.sv` |
| Load-use hazard | M5 | `tb_m5_hazard_detection.sv` |
| Predicción 2 bits | M6 | `tb_m6_branch_predictor.sv` |
| Stall / flush / redirect | M7 | `tb_m7_fetch_control.sv` |
| Integración | Fetch Top | `tb_fetch_top.sv` |
| Branch real | M1–M7 | `tb_fetch_branch.sv` |

## 7. Observaciones

Icarus Verilog mostró una advertencia en M6 sobre selecciones constantes dentro de `always_comb`. La simulación funcional no se vio afectada.

Una alternativa equivalente para eliminar el aviso es utilizar una asignación continua para `predicted_taken`.

## 8. Limitación de la prueba de branch

`tb_fetch_branch.sv` modela externamente la resolución de Execute:

```text
x1 = 5
x2 = 3
```

Por tanto, valida la reacción de Fetch ante el resultado de un branch, pero no sustituye la simulación del procesador completo con Decode, Register File y Execute reales.

## 9. Pendientes

- Integración con Decode.
- Integración con Execute.
- Forwarding.
- Transporte de la predicción por el pipeline.
- Fuente definitiva del destino predicho.
- Simulación de programas completos.
