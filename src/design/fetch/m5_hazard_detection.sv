`timescale 1ns/1ps

module m5_hazard_detection (

    // ==========================================
    // INFORMACION DE LA INSTRUCCION EN ID/EX
    // ==========================================

    input logic       id_ex_mem_read,
    input logic [4:0] id_ex_rd,

    // ==========================================
    // REGISTROS FUENTE DE LA INSTRUCCION IF/ID
    // ==========================================

    input logic [4:0] if_id_rs1,
    input logic [4:0] if_id_rs2,

    // ==========================================
    // SALIDAS DE CONTROL
    // ==========================================

    output logic stall,
    output logic pc_write,
    output logic if_id_write,
    output logic control_zero

);

    // ==========================================
    // DETECCION DE LOAD-USE HAZARD
    // ==========================================

    always_comb begin

        // Valores normales:
        // el pipeline puede avanzar.

        stall        = 1'b0;
        pc_write     = 1'b1;
        if_id_write  = 1'b1;
        control_zero = 1'b0;

        // --------------------------------------
        // LOAD-USE HAZARD
        // --------------------------------------
        //
        // Si la instruccion en EX es un load
        // y su registro destino es requerido
        // por la instruccion actualmente en ID,
        // debemos detener IF e ID.
        //
        // rd = 0 se ignora porque x0 siempre
        // contiene cero en RISC-V.
        // --------------------------------------

        if (
            id_ex_mem_read &&
            (id_ex_rd != 5'd0) &&
            (
                (id_ex_rd == if_id_rs1) ||
                (id_ex_rd == if_id_rs2)
            )
        ) begin

            stall        = 1'b1;

            // Congelar PC
            pc_write     = 1'b0;

            // Congelar IF/ID
            if_id_write  = 1'b0;

            // Insertar una burbuja hacia ID/EX
            control_zero = 1'b1;

        end

    end

endmodule