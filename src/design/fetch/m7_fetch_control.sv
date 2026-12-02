
`timescale 1ns/1ps

module m7_fetch_control #(
    parameter int XLEN = 32
)(
    // ==========================================
    // 1. ENTRADAS DE CONTROL
    // ==========================================

    input logic rst,

    // Solicitud de detencion proveniente de M5
    input logic hazard_stall,

    // Indica que el procesador detecto
    // una prediccion incorrecta de branch
    input logic branch_mispredict,

    // Direccion correcta despues de resolver
    // el salto
    input logic [XLEN-1:0] resolved_next_pc,

    // ==========================================
    // 2. SALIDAS PARA M1 - PROGRAM COUNTER
    // ==========================================

    output logic pc_write,

    // ==========================================
    // 3. SALIDAS PARA M2 - PC NEXT
    // ==========================================

    output logic pc_redirect,

    output logic [XLEN-1:0] pc_redirect_target,

    // ==========================================
    // 4. SALIDAS PARA M4 - IF/ID
    // ==========================================

    output logic if_id_write,
    output logic if_id_flush,

    // ==========================================
    // 5. SALIDA PARA ID/EX
    // ==========================================

    output logic control_zero

);

    // ==========================================
    // CONTROL CENTRALIZADO DEL PIPELINE
    // ==========================================

    always_comb begin

        // --------------------------------------
        // VALORES POR DEFECTO
        // Funcionamiento normal
        // --------------------------------------

        pc_write           = 1'b1;

        pc_redirect        = 1'b0;
        pc_redirect_target = '0;

        if_id_write        = 1'b1;
        if_id_flush        = 1'b0;

        control_zero       = 1'b0;

        // --------------------------------------
        // PRIORIDAD 1: RESET
        // --------------------------------------

        if (rst) begin

            pc_write     = 1'b0;

            if_id_write  = 1'b0;
            if_id_flush  = 1'b0;

            control_zero = 1'b1;

        end

        // --------------------------------------
        // PRIORIDAD 2: BRANCH MAL PREDICHO
        // --------------------------------------

        else if (branch_mispredict) begin

            // Permitir redireccionar el PC
            pc_write = 1'b1;

            // Activar seleccion de nueva direccion
            // en el modulo M2
            pc_redirect = 1'b1;

            pc_redirect_target = resolved_next_pc;

            // Eliminar instruccion incorrecta
            // almacenada en IF/ID
            if_id_flush = 1'b1;

            // No permitir escritura normal
            if_id_write = 1'b0;

            // Insertar burbuja en ID/EX
            control_zero = 1'b1;

        end

        // --------------------------------------
        // PRIORIDAD 3: HAZARD / STALL
        // --------------------------------------

        else if (hazard_stall) begin

            // Congelar PC
            pc_write = 1'b0;

            // Congelar IF/ID
            if_id_write = 1'b0;

            // No realizar flush
            if_id_flush = 1'b0;

            // Insertar burbuja en ID/EX
            control_zero = 1'b1;

        end

        // --------------------------------------
        // PRIORIDAD 4: FUNCIONAMIENTO NORMAL
        // --------------------------------------

        else begin

            pc_write           = 1'b1;

            pc_redirect        = 1'b0;
            pc_redirect_target = '0;

            if_id_write        = 1'b1;
            if_id_flush        = 1'b0;

            control_zero       = 1'b0;

        end

    end

endmodule
