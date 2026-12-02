
`timescale 1ns/1ps

module tb_m7_fetch_control;

    // ==========================================
    // 1. SEÑALES DE ENTRADA
    // ==========================================

    logic        rst;
    logic        hazard_stall;
    logic        branch_mispredict;

    logic [31:0] resolved_next_pc;

    // ==========================================
    // 2. SEÑALES DE SALIDA
    // ==========================================

    logic        pc_write;

    logic        pc_redirect;
    logic [31:0] pc_redirect_target;

    logic        if_id_write;
    logic        if_id_flush;

    logic        control_zero;

    // ==========================================
    // 3. CONTADORES
    // ==========================================

    integer pruebas  = 0;
    integer exitos   = 0;
    integer fallidas = 0;

    // ==========================================
    // 4. DUT
    // ==========================================

    m7_fetch_control #(
        .XLEN(32)
    ) dut (

        .rst(rst),

        .hazard_stall(hazard_stall),
        .branch_mispredict(branch_mispredict),
        .resolved_next_pc(resolved_next_pc),

        .pc_write(pc_write),

        .pc_redirect(pc_redirect),
        .pc_redirect_target(pc_redirect_target),

        .if_id_write(if_id_write),
        .if_id_flush(if_id_flush),

        .control_zero(control_zero)

    );

    // ==========================================
    // 5. TAREA DE VERIFICACION
    // ==========================================

    task automatic verificar(

        input integer numero,
        input string descripcion,

        input logic pc_write_esp,
        input logic pc_redirect_esp,
        input logic [31:0] target_esp,

        input logic if_id_write_esp,
        input logic if_id_flush_esp,
        input logic control_zero_esp

    );

        begin

            // M7 es combinacional.
            #1;

            pruebas = pruebas + 1;

            if (
                (pc_write           === pc_write_esp) &&
                (pc_redirect        === pc_redirect_esp) &&
                (pc_redirect_target === target_esp) &&
                (if_id_write        === if_id_write_esp) &&
                (if_id_flush        === if_id_flush_esp) &&
                (control_zero       === control_zero_esp)
            ) begin

                exitos = exitos + 1;

                $display(
                    "[PASS] Prueba %0d: %s",
                    numero,
                    descripcion
                );

                $display(
                    "       ENTRADAS: rst=%b | hazard=%b | mispredict=%b | target=%h",
                    rst,
                    hazard_stall,
                    branch_mispredict,
                    resolved_next_pc
                );

                $display(
                    "       SALIDAS: pc_write=%b | redirect=%b | redirect_target=%h",
                    pc_write,
                    pc_redirect,
                    pc_redirect_target
                );

                $display(
                    "       if_id_write=%b | if_id_flush=%b | control_zero=%b",
                    if_id_write,
                    if_id_flush,
                    control_zero
                );

            end
            else begin

                fallidas = fallidas + 1;

                $display(
                    "[FAIL] Prueba %0d: %s",
                    numero,
                    descripcion
                );

                $display("       ENTRADAS:");

                $display(
                    "       rst=%b | hazard=%b | mispredict=%b | target=%h",
                    rst,
                    hazard_stall,
                    branch_mispredict,
                    resolved_next_pc
                );

                $display("       ESPERADO:");

                $display(
                    "       pc_write=%b | redirect=%b | target=%h",
                    pc_write_esp,
                    pc_redirect_esp,
                    target_esp
                );

                $display(
                    "       if_id_write=%b | if_id_flush=%b | control_zero=%b",
                    if_id_write_esp,
                    if_id_flush_esp,
                    control_zero_esp
                );

                $display("       OBTENIDO:");

                $display(
                    "       pc_write=%b | redirect=%b | target=%h",
                    pc_write,
                    pc_redirect,
                    pc_redirect_target
                );

                $display(
                    "       if_id_write=%b | if_id_flush=%b | control_zero=%b",
                    if_id_write,
                    if_id_flush,
                    control_zero
                );

            end

            $display("");

        end

    endtask

    // ==========================================
    // 6. PRUEBAS
    // ==========================================

    initial begin

        $dumpfile("dump_m7_fetch_control.vcd");
        $dumpvars(0, tb_m7_fetch_control);

        $display("");
        $display("==============================================");
        $display(" TESTBENCH M7 - FETCH CONTROL");
        $display("==============================================");
        $display("");

        // ======================================
        // PRUEBA 1
        // Funcionamiento normal
        // ======================================

        rst = 0;
        hazard_stall = 0;
        branch_mispredict = 0;
        resolved_next_pc = 32'h0000_0100;

        verificar(
            1,
            "Funcionamiento normal del pipeline",
            1'b1,
            1'b0,
            32'h0000_0000,
            1'b1,
            1'b0,
            1'b0
        );

        // ======================================
        // PRUEBA 2
        // Hazard / Stall
        // ======================================

        rst = 0;
        hazard_stall = 1;
        branch_mispredict = 0;
        resolved_next_pc = 32'h0000_0200;

        verificar(
            2,
            "Hazard congela PC e IF/ID",
            1'b0,
            1'b0,
            32'h0000_0000,
            1'b0,
            1'b0,
            1'b1
        );

        // ======================================
        // PRUEBA 3
        // Branch mal predicho
        // ======================================

        rst = 0;
        hazard_stall = 0;
        branch_mispredict = 1;
        resolved_next_pc = 32'h0000_0100;

        verificar(
            3,
            "Branch mal predicho activa redireccion",
            1'b1,
            1'b1,
            32'h0000_0100,
            1'b0,
            1'b1,
            1'b1
        );

        // ======================================
        // PRUEBA 4
        // Verificar direccion de redireccion
        // ======================================

        rst = 0;
        hazard_stall = 0;
        branch_mispredict = 1;
        resolved_next_pc = 32'h0000_ABCD;

        verificar(
            4,
            "Transmision correcta de direccion destino",
            1'b1,
            1'b1,
            32'h0000_ABCD,
            1'b0,
            1'b1,
            1'b1
        );

        // ======================================
        // PRUEBA 5
        // Branch mispredict y hazard simultaneos
        // Branch tiene prioridad sobre stall.
        // ======================================

        rst = 0;
        hazard_stall = 1;
        branch_mispredict = 1;
        resolved_next_pc = 32'h0000_2000;

        verificar(
            5,
            "Branch mal predicho tiene prioridad sobre hazard",
            1'b1,
            1'b1,
            32'h0000_2000,
            1'b0,
            1'b1,
            1'b1
        );

        // ======================================
        // PRUEBA 6
        // Reset
        // ======================================

        rst = 1;
        hazard_stall = 0;
        branch_mispredict = 0;
        resolved_next_pc = 32'h0000_0300;

        verificar(
            6,
            "Reset del sistema",
            1'b0,
            1'b0,
            32'h0000_0000,
            1'b0,
            1'b0,
            1'b1
        );

        // ======================================
        // PRUEBA 7
        // Reset tiene prioridad sobre todo
        // ======================================

        rst = 1;
        hazard_stall = 1;
        branch_mispredict = 1;
        resolved_next_pc = 32'h0000_FFFF;

        verificar(
            7,
            "Reset tiene prioridad sobre branch y hazard",
            1'b0,
            1'b0,
            32'h0000_0000,
            1'b0,
            1'b0,
            1'b1
        );

        // ======================================
        // PRUEBA 8
        // Recuperacion despues del reset
        // ======================================

        rst = 0;
        hazard_stall = 0;
        branch_mispredict = 0;
        resolved_next_pc = 32'h0000_0000;

        verificar(
            8,
            "Recuperacion y funcionamiento normal",
            1'b1,
            1'b0,
            32'h0000_0000,
            1'b1,
            1'b0,
            1'b0
        );

        // ==========================================
        // 7. RESUMEN DE VERIFICACION
        // ==========================================

        $display("==============================================");
        $display(" RESUMEN DE VERIFICACION M7");
        $display("==============================================");

        $display("Total de pruebas : %0d", pruebas);
        $display("Pruebas exitosas : %0d", exitos);
        $display("Pruebas fallidas : %0d", fallidas);

        $display("----------------------------------------------");

        if (fallidas == 0) begin

            $display("RESULTADO FINAL: PASS");
            $display("Todas las pruebas fueron superadas.");

        end
        else begin

            $display("RESULTADO FINAL: FAIL");
            $display("Se encontraron errores en el modulo M7.");

        end

        $display("==============================================");
        $display("");

        if (fallidas != 0) begin

            $fatal(
                1,
                "M7 presenta %0d pruebas fallidas.",
                fallidas
            );

        end

        $finish;

    end

endmodule
