`timescale 1ns/1ps

module tb_m2_pc_next;

    // ==========================================
    // 1. SEÑALES
    // ==========================================

    logic [31:0] pc_current;
    logic [31:0] branch_target;
    logic        branch_taken;

    logic [31:0] pc_next;

    integer pruebas = 0;

    // ==========================================
    // 2. DUT
    // ==========================================

    m2_pc_next dut (
        .pc_current(pc_current),
        .branch_target(branch_target),
        .branch_taken(branch_taken),
        .pc_next(pc_next)
    );

    // ==========================================
    // 3. TAREA DE VERIFICACION
    // ==========================================

    task automatic verificar(
        input logic [31:0] esperado
    );
        begin

            #1;

            if (pc_next !== esperado) begin

                $fatal(
                    1,
                    "ERROR M2: esperado=%h obtenido=%h",
                    esperado,
                    pc_next
                );

            end

            pruebas = pruebas + 1;

        end
    endtask

    // ==========================================
    // 4. PRUEBAS
    // ==========================================

    initial begin

        $dumpfile("dump_m2_pc_next.vcd");
        $dumpvars(0, tb_m2_pc_next);

        // --------------------------------------
        // PRUEBA 1
        // PC = 0
        // Flujo normal
        // --------------------------------------

        pc_current   = 32'd0;
        branch_target = 32'd100;
        branch_taken = 0;

        verificar(32'd4);

        // --------------------------------------
        // PRUEBA 2
        // PC = 4
        // Flujo normal
        // --------------------------------------

        pc_current   = 32'd4;
        branch_target = 32'd100;
        branch_taken = 0;

        verificar(32'd8);

        // --------------------------------------
        // PRUEBA 3
        // PC = 8
        // Flujo normal
        // --------------------------------------

        pc_current   = 32'd8;
        branch_target = 32'd200;
        branch_taken = 0;

        verificar(32'd12);

        // --------------------------------------
        // PRUEBA 4
        // Branch tomado
        // --------------------------------------

        pc_current    = 32'd8;
        branch_target = 32'd100;
        branch_taken  = 1;

        verificar(32'd100);

        // --------------------------------------
        // PRUEBA 5
        // Branch tomado a direccion grande
        // --------------------------------------

        pc_current    = 32'h0000_0010;
        branch_target = 32'h0000_1000;
        branch_taken  = 1;

        verificar(32'h0000_1000);

        // --------------------------------------
        // PRUEBA 6
        // Branch no tomado
        // target debe ignorarse
        // --------------------------------------

        pc_current    = 32'h0000_0020;
        branch_target = 32'hFFFF_FFFF;
        branch_taken  = 0;

        verificar(32'h0000_0024);

        // --------------------------------------
        // PRUEBA 7
        // PC alto
        // --------------------------------------

        pc_current    = 32'h0000_1000;
        branch_target = 32'h0000_2000;
        branch_taken  = 0;

        verificar(32'h0000_1004);

        // --------------------------------------
        // PRUEBA 8
        // Branch hacia direccion 0
        // --------------------------------------

        pc_current    = 32'h0000_1000;
        branch_target = 32'h0000_0000;
        branch_taken  = 1;

        verificar(32'h0000_0000);

        // ======================================
        // RESULTADO
        // ======================================

        $display(
            "PASS: Todas las %0d pruebas de M2 PC Next superadas.",
            pruebas
        );

        $finish;

    end

endmodule