
`timescale 1ns/1ps

module tb_fetch_branch;

    // ==========================================
    // 1. CONSTANTES
    // ==========================================

    localparam logic [31:0] NOP = 32'h00000013;

    // ==========================================
    // 2. ENTRADAS
    // ==========================================

    logic clk_i;
    logic rst_i;

    logic id_ex_mem_read_i;
    logic [4:0] id_ex_rd_i;

    logic [31:0] predicted_branch_target_i;

    logic branch_mispredict_i;
    logic [31:0] resolved_next_pc_i;

    logic branch_update_en_i;
    logic [31:0] branch_update_pc_i;
    logic branch_actual_taken_i;

    // ==========================================
    // 3. SALIDAS
    // ==========================================

    logic [31:0] pc_current_o;
    logic [31:0] pc_next_o;

    logic [31:0] instruction_fetch_o;

    logic [31:0] if_id_pc_o;
    logic [31:0] if_id_instruction_o;

    logic predicted_taken_o;
    logic hazard_stall_o;

    logic pc_write_o;

    logic pc_redirect_o;
    logic [31:0] pc_redirect_target_o;

    logic if_id_write_o;
    logic if_id_flush_o;

    logic control_zero_o;

    // ==========================================
    // 4. MODELO DE EXECUTE
    // ==========================================

    logic [31:0] execute_rs1_value;
    logic [31:0] execute_rs2_value;

    logic branch_prediction_saved;
    logic branch_resolve_valid;

    logic [31:0] branch_pc_saved;
    logic [31:0] branch_target_saved;

    // ==========================================
    // 5. CONTADORES
    // ==========================================

    integer pruebas = 0;
    integer exitos = 0;
    integer fallidas = 0;

    // ==========================================
    // 6. MODELO DE EXECUTE
    // ==========================================

    // Simulamos la comparacion de BNE.
    // La resolucion se habilita cuando el branch
    // llega a la etapa Execute.

    always_comb begin

        branch_actual_taken_i =
            (execute_rs1_value != execute_rs2_value);

        branch_mispredict_i =
            branch_resolve_valid &&
            (branch_prediction_saved != branch_actual_taken_i);

        branch_update_en_i = branch_resolve_valid;

        branch_update_pc_i = branch_pc_saved;

        resolved_next_pc_i = branch_target_saved;

    end

    // ==========================================
    // 7. DUT - FETCH TOP
    // ==========================================

    fetch_top #(

        .MEM_DEPTH(16),
        .MEM_FILE("programs/prog_branch.hex")

    ) dut (

        .clk_i(clk_i),
        .rst_i(rst_i),

        .id_ex_mem_read_i(id_ex_mem_read_i),
        .id_ex_rd_i(id_ex_rd_i),

        .predicted_branch_target_i(
            predicted_branch_target_i
        ),

        .branch_mispredict_i(branch_mispredict_i),
        .resolved_next_pc_i(resolved_next_pc_i),

        .branch_update_en_i(branch_update_en_i),
        .branch_update_pc_i(branch_update_pc_i),
        .branch_actual_taken_i(branch_actual_taken_i),

        .pc_current_o(pc_current_o),
        .pc_next_o(pc_next_o),

        .instruction_fetch_o(instruction_fetch_o),

        .if_id_pc_o(if_id_pc_o),
        .if_id_instruction_o(if_id_instruction_o),

        .predicted_taken_o(predicted_taken_o),
        .hazard_stall_o(hazard_stall_o),

        .pc_write_o(pc_write_o),

        .pc_redirect_o(pc_redirect_o),
        .pc_redirect_target_o(pc_redirect_target_o),

        .if_id_write_o(if_id_write_o),
        .if_id_flush_o(if_id_flush_o),

        .control_zero_o(control_zero_o)

    );

    // ==========================================
    // 8. RELOJ
    // ==========================================

    initial clk_i = 0;

    always #5 clk_i = ~clk_i;

    // ==========================================
    // 9. TAREA DE VERIFICACION
    // ==========================================

    task automatic verificar(

        input integer numero,
        input string descripcion,

        input logic [31:0] pc_esperado,
        input logic [31:0] pc_next_esperado,

        input logic [31:0] fetch_esperado,

        input logic [31:0] if_pc_esperado,
        input logic [31:0] if_inst_esperada,

        input logic pred_esperada,
        input logic hazard_esperado,

        input logic pc_write_esperado,
        input logic redirect_esperado,

        input logic [31:0] redirect_target_esperado,

        input logic if_write_esperado,
        input logic flush_esperado,
        input logic control_zero_esperado,

        input logic branch_taken_esperado,
        input logic mispredict_esperado,
        input logic update_esperado

    );

        logic correcto;

        begin

            #1;

            correcto = 1'b1;

            // Estado del PC

            if (pc_current_o !== pc_esperado)
                correcto = 1'b0;

            if (pc_next_o !== pc_next_esperado)
                correcto = 1'b0;

            // Memoria de instrucciones

            if (instruction_fetch_o !== fetch_esperado)
                correcto = 1'b0;

            // Registro IF/ID

            if (if_id_pc_o !== if_pc_esperado)
                correcto = 1'b0;

            if (if_id_instruction_o !== if_inst_esperada)
                correcto = 1'b0;

            // Predictor

            if (pred_esperada !== 1'bx &&
                predicted_taken_o !== pred_esperada)
                correcto = 1'b0;

            // Hazard

            if (hazard_stall_o !== hazard_esperado)
                correcto = 1'b0;

            // Control

            if (pc_write_o !== pc_write_esperado)
                correcto = 1'b0;

            if (pc_redirect_o !== redirect_esperado)
                correcto = 1'b0;

            if (pc_redirect_target_o !== redirect_target_esperado)
                correcto = 1'b0;

            if (if_id_write_o !== if_write_esperado)
                correcto = 1'b0;

            if (if_id_flush_o !== flush_esperado)
                correcto = 1'b0;

            if (control_zero_o !== control_zero_esperado)
                correcto = 1'b0;

            // Modelo de Execute

            if (branch_actual_taken_i !== branch_taken_esperado)
                correcto = 1'b0;

            if (branch_mispredict_i !== mispredict_esperado)
                correcto = 1'b0;

            if (branch_update_en_i !== update_esperado)
                correcto = 1'b0;

            // Verificar direcciones de actualizacion

            if (update_esperado) begin

                if (branch_update_pc_i !== branch_pc_saved)
                    correcto = 1'b0;

                if (resolved_next_pc_i !== branch_target_saved)
                    correcto = 1'b0;

            end

            pruebas = pruebas + 1;

            if (correcto) begin

                exitos = exitos + 1;

                $display(
                    "[PASS] Prueba %0d: %s",
                    numero,
                    descripcion
                );

            end
            else begin

                fallidas = fallidas + 1;

                $display(
                    "[FAIL] Prueba %0d: %s",
                    numero,
                    descripcion
                );

            end

            $display(
                "       PC=%h | NEXT=%h | FETCH=%h",
                pc_current_o,
                pc_next_o,
                instruction_fetch_o
            );

            $display(
                "       IF/ID PC=%h | INST=%h",
                if_id_pc_o,
                if_id_instruction_o
            );

            $display(
                "       PRED=%b | ACTUAL=%b | MISPREDICT=%b",
                predicted_taken_o,
                branch_actual_taken_i,
                branch_mispredict_i
            );

            $display(
                "       REDIRECT=%b | TARGET=%h",
                pc_redirect_o,
                pc_redirect_target_o
            );

            $display(
                "       IF_WRITE=%b | FLUSH=%b | ZERO=%b",
                if_id_write_o,
                if_id_flush_o,
                control_zero_o
            );

            $display("");

        end

    endtask

    // ==========================================
    // 10. SECUENCIA PRINCIPAL
    // ==========================================

    initial begin

        $dumpfile("dump_fetch_branch.vcd");
        $dumpvars(0, tb_fetch_branch);

        // --------------------------------------
        // INICIALIZACION
        // --------------------------------------

        rst_i = 1'b1;

        id_ex_mem_read_i = 1'b0;
        id_ex_rd_i = 5'd0;

        predicted_branch_target_i = 32'h00000018;

        execute_rs1_value = 32'd0;
        execute_rs2_value = 32'd0;

        branch_prediction_saved = 1'b0;
        branch_resolve_valid = 1'b0;

        branch_pc_saved = 32'h00000000;
        branch_target_saved = 32'h00000000;

        $display("");
        $display("==============================================");
        $display(" FETCH V2 - VALIDACION DE BRANCH REAL");
        $display(" RISC-V RV32I - BNE");
        $display("==============================================");
        $display("");

        // ======================================
        // PRUEBA 1: RESET
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            1,
            "Reset inicial",

            32'h00000000,
            32'h00000004,

            32'h00500093,

            32'h00000000,
            NOP,

            1'b0,
            1'b0,

            1'b0,
            1'b0,
            32'h00000000,

            1'b0,
            1'b0,
            1'b1,

            1'b0,
            1'b0,
            1'b0
        );

        // ======================================
        // LIBERAR RESET
        // ======================================

        @(negedge clk_i);

        rst_i = 1'b0;

        // ======================================
        // PRUEBA 2: PRIMER ADDI
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            2,
            "Fetch de ADDI x1, x0, 5",

            32'h00000004,
            32'h00000008,

            32'h00300113,

            32'h00000000,
            32'h00500093,

            1'b0,
            1'b0,

            1'b1,
            1'b0,
            32'h00000000,

            1'b1,
            1'b0,
            1'b0,

            1'b0,
            1'b0,
            1'b0
        );

        // ======================================
        // PRUEBA 3: SEGUNDO ADDI
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            3,
            "Fetch de ADDI x2, x0, 3 y localizacion del BNE",

            32'h00000008,
            32'h0000000C,

            32'h00209863,

            32'h00000004,
            32'h00300113,

            1'b0,
            1'b0,

            1'b1,
            1'b0,
            32'h00000000,

            1'b1,
            1'b0,
            1'b0,

            1'b0,
            1'b0,
            1'b0
        );

        // ======================================
        // GUARDAR PREDICCION DEL BNE
        // ======================================

        @(negedge clk_i);

        branch_prediction_saved = predicted_taken_o;

        branch_pc_saved = pc_current_o;

        branch_target_saved =
            pc_current_o + 32'd16;

        // Modelo de registros de Execute

        execute_rs1_value = 32'd5;
        execute_rs2_value = 32'd3;

        $display("");
        $display("==============================================");
        $display(" CAPTURA DEL BRANCH");
        $display("==============================================");

        $display("PC del branch       : %h", branch_pc_saved);
        $display("Instruccion         : %h", instruction_fetch_o);
        $display("Prediccion de M6    : %b", branch_prediction_saved);
        $display("Destino calculado   : %h", branch_target_saved);

        $display("");

        // ======================================
        // PRUEBA 4: BNE EN IF/ID
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            4,
            "BNE capturado correctamente en IF/ID",

            32'h0000000C,
            32'h00000010,

            32'h06300293,

            32'h00000008,
            32'h00209863,

            1'b0,
            1'b0,

            1'b1,
            1'b0,
            32'h00000000,

            1'b1,
            1'b0,
            1'b0,

            1'b1,
            1'b0,
            1'b0
        );

        // ======================================
        // ACTIVAR RESOLUCION EN EXECUTE
        // ======================================

        @(negedge clk_i);

        branch_resolve_valid = 1'b1;

        #1;

        $display("");
        $display("==============================================");
        $display(" RESOLUCION DEL BRANCH - EXECUTE");
        $display("==============================================");

        $display("Valor de x1          : %0d", execute_rs1_value);
        $display("Valor de x2          : %0d", execute_rs2_value);

        $display("Resultado real       : %b", branch_actual_taken_i);
        $display("Prediccion guardada  : %b", branch_prediction_saved);

        $display("Misprediction        : %b", branch_mispredict_i);

        $display("Destino correcto     : %h", resolved_next_pc_i);

        $display("");

        // ======================================
        // PRUEBA 5: DETECCION DE MISPREDICTION
        // ======================================

        verificar(
            5,
            "BNE detecta prediccion incorrecta y activa redirect",

            32'h0000000C,
            32'h00000018,

            32'h06300293,

            32'h00000008,
            32'h00209863,

            1'b0,
            1'b0,

            1'b1,
            1'b1,
            32'h00000018,

            1'b0,
            1'b1,
            1'b1,

            1'b1,
            1'b1,
            1'b1
        );

        // ======================================
        // PRUEBA 6: REDIRECCION Y FLUSH
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            6,
            "PC redirigido a 0x18 e IF/ID limpiado",

            32'h00000018,
            32'h00000018,

            32'h00900393,

            32'h00000000,
            NOP,

            1'bx,
            1'b0,

            1'b1,
            1'b1,
            32'h00000018,

            1'b0,
            1'b1,
            1'b1,

            1'b1,
            1'b1,
            1'b1
        );

        // ======================================
        // 11. RESUMEN FINAL
        // ======================================

        @(negedge clk_i);

        branch_resolve_valid = 1'b0;

        $display("");
        $display("==============================================");
        $display(" RESUMEN FETCH V2 - BRANCH");
        $display("==============================================");

        $display("Total de pruebas : %0d", pruebas);
        $display("Pruebas exitosas : %0d", exitos);
        $display("Pruebas fallidas : %0d", fallidas);

        $display("----------------------------------------------");

        if (fallidas == 0) begin

            $display("RESULTADO FINAL: PASS");

            $display(
                "El flujo de branch fue validado correctamente."
            );

        end
        else begin

            $display("RESULTADO FINAL: FAIL");

            $fatal(
                1,
                "FETCH V2 presenta %0d errores.",
                fallidas
            );

        end

        $display("==============================================");
        $display("");

        $finish;

    end

endmodule
