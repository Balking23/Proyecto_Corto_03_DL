# INFORME TÉCNICO — PERSONA 1
## Instruction Fetch, riesgos y predicción de saltos

## 1. Introducción

El Proyecto Corto 03 solicita implementar un procesador RV32I con pipeline, incluyendo detección de riesgos, adelantamiento y predicción de saltos. La sección desarrollada por Persona 1 corresponde a Instruction Fetch y a los mecanismos de control asociados a hazards y branches.

La solución se desarrolló de manera modular e incremental para facilitar verificación, depuración e integración.

## 2. Objetivo

Implementar una unidad Fetch que:

- gestione el PC,
- obtenga instrucciones,
- transfiera PC e instrucción a Decode,
- detecte load-use hazards,
- detenga el pipeline,
- inserte burbujas,
- prediga branches,
- corrija mispredictions.

## 3. Metodología

```text
Especificación
     ↓
Arquitectura
     ↓
Implementación modular
     ↓
Testbench independiente
     ↓
Simulación
     ↓
Integración
     ↓
Validación funcional
```

## 4. Módulos

```text
M1 Program Counter
M2 PC Next
M3 Instruction Memory
M4 IF/ID
M5 Hazard Detection
M6 Branch Predictor
M7 Fetch Control
```

Integración:

```text
fetch_top.sv
```

## 5. Funcionamiento general

```text
PC -> PC Next -> Instruction Memory -> IF/ID -> Decode
```

Los módulos M5–M7 controlan stalls, predicción y recuperación.

## 6. Detección de hazards

El caso implementado es `load-use`:

```text
ID/EX.MemRead
AND ID/EX.rd != 0
AND (
    ID/EX.rd == IF/ID.rs1
    OR
    ID/EX.rd == IF/ID.rs2
)
```

Durante el stall:

```text
pc_write     = 0
if_id_write  = 0
control_zero = 1
```

## 7. Predictor

M6 usa cuatro estados:

```text
00 fuerte no tomado
01 débil no tomado
10 débil tomado
11 fuerte tomado
```

La predicción se obtiene del bit más significativo del contador.

## 8. Control de Fetch

Prioridad:

```text
reset > misprediction > stall > normal
```

Ante misprediction:

```text
redirect = 1
flush = 1
control_zero = 1
```

## 9. Resultados

```text
M1       8/8 PASS
M3       8/8 PASS
M4       8/8 PASS
M5       8/8 PASS
M6      14/14 PASS
M7       8/8 PASS
FetchTop 12/12 PASS
Branch    6/6 PASS
```

M2 fue ejercitado correctamente dentro de las pruebas de integración.

## 10. Branch real

Secuencia:

```assembly
addi x1, x0, 5
addi x2, x0, 3
bne  x1, x2, +16
```

Como:

```text
5 != 3
```

el branch se resuelve como tomado.

La predicción inicial fue no tomada, por lo que se detectó:

```text
mispredict = 1
```

M7 activó:

```text
redirect = 1
flush = 1
```

y el PC fue redirigido a:

```text
0x00000018
```

## 11. Discusión

Las pruebas muestran que los bloques responden correctamente de forma individual y en integración. La validación con BNE demuestra específicamente la recuperación de Fetch después de una predicción incorrecta.

El testbench de branch utiliza un modelo de Execute para producir el resultado real de la comparación, por lo que la validación definitiva deberá repetirse con la etapa Execute real del procesador completo.

## 12. Pendientes

- Conectar Decode real.
- Conectar Execute real.
- Integrar forwarding.
- Transportar la información de predicción.
- Definir el destino predicho definitivo.
- Ejecutar programas completos.

## 13. Conclusiones

La etapa Instruction Fetch fue implementada mediante una arquitectura modular en SystemVerilog. Se verificaron correctamente el Program Counter, la memoria de instrucciones, el registro IF/ID, la detección de hazards, el predictor dinámico y el controlador de Fetch.

Las pruebas integradas comprobaron avance secuencial, stalls, redirecciones y flushes. Una prueba adicional con un BNE real permitió demostrar el flujo de recuperación ante una predicción incorrecta.

La unidad se encuentra preparada para integrarse con las etapas restantes del procesador, sujeto a la definición final de las interfaces de branch y forwarding.

## 14. Referencias

- Enunciado del Proyecto Corto 03.
- Patterson, D. A. y Hennessy, J. L. *Computer Organization and Design RISC-V Edition*, capítulo 4.
- Material y videos de clase del procesador.
