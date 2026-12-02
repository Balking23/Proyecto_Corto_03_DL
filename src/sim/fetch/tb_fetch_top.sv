
`timescale 1ns/1ps

module tb_fetch_top;

    // ==========================================
    // 1. ENTRADAS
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
    // 2. SALIDAS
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

    // NOP de RISC-V
    localparam logic [31:0] NOP = 32'h00000013;

    // ==========================================
    // 3. CONTADORES
    // ==========================================

    integer pruebas  = 0;
    integer exitos   = 0;
    integer fallidas = 0;

    // ==========================================
    // 4. DUT - FETCH TOP
    // ==========================================

    fetch_top #(
        .MEM_DEPTH(16),
        .MEM_FILE("programs/prog.hex")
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
    // 5. RELOJ
    // Periodo = 10 ns
    // ==========================================

    initial clk_i = 0;
    always #5 clk_i = ~clk_i;

    // ==========================================
    // 6. TAREA DE VERIFICACION
    // ==========================================

    task automatic verificar(

        input integer numero,
        input string descripcion,

        input logic [31:0] pc_esperado,
        input logic [31:0] pc_next_esperado,

        input logic [31:0] if_pc_esperado,
        input logic [31:0] if_inst_esperada,

        input logic [31:0] redirect_target_esperado,

        input logic pred_esperada,
        input logic hazard_esperado,

        input logic pc_write_esperado,
        input logic redirect_esperado,

        input logic if_write_esperado,
        input logic flush_esperado,

        input logic control_zero_esperado

    );

        begin

            #1;

            pruebas = pruebas + 1;

            if (

                (pc_current_o === pc_esperado) &&
                (pc_next_o === pc_next_esperado) &&

                (if_id_pc_o === if_pc_esperado) &&
                (if_id_instruction_o === if_inst_esperada) &&

                (pc_redirect_target_o === redirect_target_esperado) &&

                (predicted_taken_o === pred_esperada) &&
                (hazard_stall_o === hazard_esperado) &&

                (pc_write_o === pc_write_esperado) &&
                (pc_redirect_o === redirect_esperado) &&

                (if_id_write_o === if_write_esperado) &&
                (if_id_flush_o === flush_esperado) &&

                (control_zero_o === control_zero_esperado)

            ) begin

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

            $display("       ESTADO DEL PC:");

            $display(
                "       PC=%h | PC_next=%h",
                pc_current_o,
                pc_next_o
            );

            $display("       INSTRUCCION:");

            $display(
                "       IF/ID PC=%h | INST=%h",
                if_id_pc_o,
                if_id_instruction_o
            );

            $display("       CONTROL:");

            $display(
                "       predicted=%b | hazard=%b | pc_write=%b",
                predicted_taken_o,
                hazard_stall_o,
                pc_write_o
            );

            $display(
                "       redirect=%b | redirect_target=%h",
                pc_redirect_o,
                pc_redirect_target_o
            );

            $display(
                "       if_id_write=%b | flush=%b | control_zero=%b",
                if_id_write_o,
                if_id_flush_o,
                control_zero_o
            );

            if (

                (pc_current_o !== pc_esperado) ||
                (pc_next_o !== pc_next_esperado) ||

                (if_id_pc_o !== if_pc_esperado) ||
                (if_id_instruction_o !== if_inst_esperada) ||

                (pc_redirect_target_o !== redirect_target_esperado) ||

                (predicted_taken_o !== pred_esperada) ||
                (hazard_stall_o !== hazard_esperado) ||

                (pc_write_o !== pc_write_esperado) ||
                (pc_redirect_o !== redirect_esperado) ||

                (if_id_write_o !== if_write_esperado) ||
                (if_id_flush_o !== flush_esperado) ||

                (control_zero_o !== control_zero_esperado)

            ) begin

                $display("       VALORES ESPERADOS:");

                $display(
                    "       PC=%h | PC_next=%h",
                    pc_esperado,
                    pc_next_esperado
                );

                $display(
                    "       IF/ID PC=%h | INST=%h",
                    if_pc_esperado,
                    if_inst_esperada
                );

                $display(
                    "       redirect_target=%h | predicted=%b | hazard=%b",
                    redirect_target_esperado,
                    pred_esperada,
                    hazard_esperado
                );

                $display(
                    "       pc_write=%b | redirect=%b | if_write=%b",
                    pc_write_esperado,
                    redirect_esperado,
                    if_write_esperado
                );

                $display(
                    "       flush=%b | control_zero=%b",
                    flush_esperado,
                    control_zero_esperado
                );

            end

            $display("");

        end

    endtask

    // ==========================================
    // 7. SECUENCIA DE PRUEBAS
    // ==========================================

    initial begin

        $dumpfile("dump_fetch_top.vcd");
        $dumpvars(0, tb_fetch_top);

        // --------------------------------------
        // INICIALIZACION
        // --------------------------------------

        rst_i = 1'b1;

        id_ex_mem_read_i = 1'b0;
        id_ex_rd_i = 5'd0;

        predicted_branch_target_i = 32'h0000_0008;

        branch_mispredict_i = 1'b0;
        resolved_next_pc_i = 32'h0000_0080;

        branch_update_en_i = 1'b0;
        branch_update_pc_i = 32'd0;
        branch_actual_taken_i = 1'b0;

        $display("");
        $display("==============================================");
        $display(" TESTBENCH FETCH TOP - RISC-V RV32I");
        $display(" INTEGRACION DE M1 A M7");
        $display("==============================================");
        $display("");

        // ======================================
        // PRUEBA 1
        // RESET GENERAL
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            1,
            "Reset general de Fetch",

            32'h0000_0000,
            32'h0000_0004,

            32'h0000_0000,
            NOP,

            32'h0000_0000,

            1'b0,
            1'b0,

            1'b0,
            1'b0,

            1'b0,
            1'b0,

            1'b1
        );

        // ======================================
        // LIBERAR RESET
        // ======================================

        @(negedge clk_i);
        rst_i = 1'b0;

        // ======================================
        // PRUEBA 2
        // PRIMERA INSTRUCCION
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            2,
            "Fetch de la primera instruccion",

            32'h0000_0004,
            32'h0000_0008,

            32'h0000_0000,
            32'h0050_0093,

            32'h0000_0000,

            1'b0,
            1'b0,

            1'b1,
            1'b0,

            1'b1,
            1'b0,

            1'b0
        );

        // ======================================
        // PRUEBA 3
        // SEGUNDA INSTRUCCION
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            3,
            "Avance secuencial a la segunda instruccion",

            32'h0000_0008,
            32'h0000_000C,

            32'h0000_0004,
            32'h0030_0113,

            32'h0000_0000,

            1'b0,
            1'b0,

            1'b1,
            1'b0,

            1'b1,
            1'b0,

            1'b0
        );

        // ======================================
        // PRUEBA 4
        // TERCERA INSTRUCCION
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            4,
            "Fetch de instruccion tipo R",

            32'h0000_000C,
            32'h0000_0010,

            32'h0000_0008,
            32'h0020_81B3,

            32'h0000_0000,

            1'b0,
            1'b0,

            1'b1,
            1'b0,

            1'b1,
            1'b0,

            1'b0
        );

        // ======================================
        // PRUEBA 5
        // HAZARD / STALL
        // ======================================

        id_ex_mem_read_i = 1'b1;
        id_ex_rd_i = 5'd1;

        verificar(
            5,
            "M5 detecta hazard y congela el pipeline",

            32'h0000_000C,
            32'h0000_0010,

            32'h0000_0008,
            32'h0020_81B3,

            32'h0000_0000,

            1'b0,
            1'b1,

            1'b0,
            1'b0,

            1'b0,
            1'b0,

            1'b1
        );

        // ======================================
        // PRUEBA 6
        // ENTRENAMIENTO DEL PREDICTOR
        // DURANTE UN STALL
        // ======================================

        branch_update_en_i = 1'b1;
        branch_update_pc_i = 32'h0000_000C;
        branch_actual_taken_i = 1'b1;

        @(posedge clk_i);
        #1;

        verificar(
            6,
            "M6 aprende branch tomado mientras PC permanece detenido",

            32'h0000_000C,
            32'h0000_0008,

            32'h0000_0008,
            32'h0020_81B3,

            32'h0000_0000,

            1'b1,
            1'b1,

            1'b0,
            1'b0,

            1'b0,
            1'b0,

            1'b1
        );

        // ======================================
        // LIBERAR STALL
        // ======================================

        @(negedge clk_i);

        id_ex_mem_read_i = 1'b0;
        branch_update_en_i = 1'b0;

        // ======================================
        // PRUEBA 7
        // PREDICCION TOMADA
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            7,
            "M6 predice tomado y M2 redirige el PC al destino predicho",

            32'h0000_0008,
            32'h0000_000C,

            32'h0000_000C,
            NOP,

            32'h0000_0000,

            1'b0,
            1'b0,

            1'b1,
            1'b0,

            1'b1,
            1'b0,

            1'b0
        );

        // ======================================
        // PRUEBA 8
        // RECUPERACION DEL FLUJO
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            8,
            "Fetch correcto despues del salto predicho",

            32'h0000_000C,
            32'h0000_0008,

            32'h0000_0008,
            32'h0020_81B3,

            32'h0000_0000,

            1'b1,
            1'b0,

            1'b1,
            1'b0,

            1'b1,
            1'b0,

            1'b0
        );

        // ======================================
        // PRUEBA 9
        // BRANCH MISPREDICT + HAZARD
        // ======================================

        id_ex_mem_read_i = 1'b1;
        id_ex_rd_i = 5'd1;

        branch_mispredict_i = 1'b1;
        resolved_next_pc_i = 32'h0000_0080;

        verificar(
            9,
            "Branch mispredict tiene prioridad sobre hazard",

            32'h0000_000C,
            32'h0000_0080,

            32'h0000_0008,
            32'h0020_81B3,

            32'h0000_0080,

            1'b1,
            1'b1,

            1'b1,
            1'b1,

            1'b0,
            1'b1,

            1'b1
        );

        // ======================================
        // PRUEBA 10
        // EJECUTAR REDIRECCION Y FLUSH
        // ======================================

        @(posedge clk_i);
        #1;

        verificar(
            10,
            "PC recibe direccion correcta e IF/ID elimina instruccion incorrecta",

            32'h0000_0080,
            32'h0000_0080,

            32'h0000_0000,
            NOP,

            32'h0000_0080,

            1'b0,
            1'b0,

            1'b1,
            1'b1,

            1'b0,
            1'b1,

            1'b1
        );

        // ======================================
        // PRUEBA 11
        // RESET DURANTE MISPREDICTION
        // ======================================

        @(negedge clk_i);

        rst_i = 1'b1;
        id_ex_mem_read_i = 1'b0;

        @(posedge clk_i);
        #1;

        verificar(
            11,
            "Reset tiene prioridad sobre branch mispredict",

            32'h0000_0000,
            32'h0000_0004,

            32'h0000_0000,
            NOP,

            32'h0000_0000,

            1'b0,
            1'b0,

            1'b0,
            1'b0,

            1'b0,
            1'b0,

            1'b1
        );

        // ======================================
        // PRUEBA 12
        // RECUPERACION DESPUES DEL RESET
        // ======================================

        @(negedge clk_i);

        rst_i = 1'b0;
        branch_mispredict_i = 1'b0;

        @(posedge clk_i);
        #1;

        verificar(
            12,
            "Recuperacion completa del sistema Fetch",

            32'h0000_0004,
            32'h0000_0008,

            32'h0000_0000,
            32'h0050_0093,

            32'h0000_0000,

            1'b0,
            1'b0,

            1'b1,
            1'b0,

            1'b1,
            1'b0,

            1'b0
        );

        // ======================================
        // 8. RESUMEN FINAL
        // ======================================

        $display("");
        $display("==============================================");
        $display(" RESUMEN DE INTEGRACION FETCH TOP");
        $display("==============================================");

        $display("Total de pruebas : %0d", pruebas);
        $display("Pruebas exitosas : %0d", exitos);
        $display("Pruebas fallidas : %0d", fallidas);

        $display("----------------------------------------------");

        if (fallidas == 0) begin

            $display("RESULTADO FINAL: PASS");
            $display("Integracion Fetch supero todas las pruebas.");

        end
        else begin

            $display("RESULTADO FINAL: FAIL");
            $display("La integracion Fetch presenta errores.");

        end

        $display("==============================================");
        $display("");

        if (fallidas != 0) begin

            $fatal(
                1,
                "FETCH TOP presenta %0d pruebas fallidas.",
                fallidas
            );

        end

        $finish;

    end

endmodule
