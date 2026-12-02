
`timescale 1ns/1ps

module fetch_top #(
    parameter int MEM_DEPTH = 256,
    parameter MEM_FILE = "programs/prog.hex"
)(
    // ==========================================
    // RELOJ Y RESET
    // ==========================================

    input logic clk_i,
    input logic rst_i,

    // ==========================================
    // ENTRADAS DESDE ID/EX
    // ==========================================

    input logic       id_ex_mem_read_i,
    input logic [4:0] id_ex_rd_i,

    // ==========================================
    // ENTRADAS DE BRANCH
    // ==========================================

    input logic [31:0] predicted_branch_target_i,

    input logic        branch_mispredict_i,
    input logic [31:0] resolved_next_pc_i,

    // ==========================================
    // ACTUALIZACION DEL PREDICTOR
    // ==========================================

    input logic        branch_update_en_i,
    input logic [31:0] branch_update_pc_i,
    input logic        branch_actual_taken_i,

    // ==========================================
    // SALIDAS DE FETCH
    // ==========================================

    output logic [31:0] pc_current_o,
    output logic [31:0] pc_next_o,

    output logic [31:0] instruction_fetch_o,

    // ==========================================
    // SALIDAS DEL REGISTRO IF/ID
    // ==========================================

    output logic [31:0] if_id_pc_o,
    output logic [31:0] if_id_instruction_o,

    // ==========================================
    // SALIDAS DE CONTROL
    // ==========================================

    output logic predicted_taken_o,
    output logic hazard_stall_o,

    output logic pc_write_o,

    output logic pc_redirect_o,
    output logic [31:0] pc_redirect_target_o,

    output logic if_id_write_o,
    output logic if_id_flush_o,

    output logic control_zero_o

);

    // ==========================================
    // 1. SEÑALES INTERNAS
    // ==========================================

    logic [4:0] if_id_rs1;
    logic [4:0] if_id_rs2;

    logic branch_taken_for_pc;
    logic [31:0] branch_target_for_pc;

    // ==========================================
    // 2. EXTRACCION DE REGISTROS FUENTE
    // ==========================================

    assign if_id_rs1 = if_id_instruction_o[19:15];
    assign if_id_rs2 = if_id_instruction_o[24:20];

    // ==========================================
    // 3. SELECCION DE DIRECCION PARA M2
    // ==========================================

    // Si existe una redireccion por misprediction,
    // tiene prioridad sobre el destino predicho.

    assign branch_taken_for_pc =
        predicted_taken_o | pc_redirect_o;

    assign branch_target_for_pc =
        pc_redirect_o
        ? pc_redirect_target_o
        : predicted_branch_target_i;

    // ==========================================
    // 4. M1 - PROGRAM COUNTER
    // ==========================================

    m1_pc u_m1_pc (

        .clk(clk_i),
        .rst(rst_i),

        .pc_write(pc_write_o),
        .pc_next(pc_next_o),

        .pc_out(pc_current_o)

    );

    // ==========================================
    // 5. M2 - PC NEXT
    // ==========================================

    m2_pc_next u_m2_pc_next (

        .pc_current(pc_current_o),

        .branch_target(branch_target_for_pc),
        .branch_taken(branch_taken_for_pc),

        .pc_next(pc_next_o)

    );

    // ==========================================
    // 6. M3 - INSTRUCTION MEMORY
    // ==========================================

    m3_instruction_memory #(

        .XLEN(32),
        .MEM_DEPTH(MEM_DEPTH),
        .MEM_FILE(MEM_FILE)

    ) u_m3_instruction_memory (

        .pc_address(pc_current_o),

        .instruction(instruction_fetch_o)

    );

    // ==========================================
    // 7. M4 - IF/ID
    // ==========================================

    m4_if_id u_m4_if_id (

        .clk(clk_i),
        .rst(rst_i),

        .if_id_write(if_id_write_o),
        .if_id_flush(if_id_flush_o),

        .pc_in(pc_current_o),
        .instruction_in(instruction_fetch_o),

        .pc_out(if_id_pc_o),
        .instruction_out(if_id_instruction_o)

    );

    // ==========================================
    // 8. M5 - HAZARD DETECTION
    // ==========================================

    // M5 detecta el hazard.
    // Sus salidas de control duplicadas no se
    // utilizan: M7 centraliza el control final.

    m5_hazard_detection u_m5_hazard_detection (

        .id_ex_mem_read(id_ex_mem_read_i),
        .id_ex_rd(id_ex_rd_i),

        .if_id_rs1(if_id_rs1),
        .if_id_rs2(if_id_rs2),

        .stall(hazard_stall_o),

        .pc_write(),
        .if_id_write(),
        .control_zero()

    );

    // ==========================================
    // 9. M6 - BRANCH PREDICTOR
    // ==========================================

    m6_branch_predictor u_m6_branch_predictor (

        .clk(clk_i),
        .rst(rst_i),

        .fetch_pc(pc_current_o),

        .update_en(branch_update_en_i),
        .update_pc(branch_update_pc_i),
        .actual_taken(branch_actual_taken_i),

        .predicted_taken(predicted_taken_o)

    );

    // ==========================================
    // 10. M7 - FETCH CONTROL
    // ==========================================

    m7_fetch_control u_m7_fetch_control (

        .rst(rst_i),

        .hazard_stall(hazard_stall_o),

        .branch_mispredict(branch_mispredict_i),
        .resolved_next_pc(resolved_next_pc_i),

        .pc_write(pc_write_o),

        .pc_redirect(pc_redirect_o),
        .pc_redirect_target(pc_redirect_target_o),

        .if_id_write(if_id_write_o),
        .if_id_flush(if_id_flush_o),

        .control_zero(control_zero_o)

    );

endmodule
