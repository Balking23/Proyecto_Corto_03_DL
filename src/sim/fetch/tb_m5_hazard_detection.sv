`timescale 1ns/1ps

module tb_m5_hazard_detection;

    // ==========================================
    // 1. SEÑALES
    // ==========================================

    logic       id_ex_mem_read;
    logic [4:0] id_ex_rd;

    logic [4:0] if_id_rs1;
    logic [4:0] if_id_rs2;

    logic       stall;
    logic       pc_write;
    logic       if_id_write;
    logic       control_zero;

    integer pruebas  = 0;
    integer exitos   = 0;
    integer fallidas = 0;

    // ==========================================
    // 2. DUT
    // ==========================================

    m5_hazard_detection dut (
        .id_ex_mem_read(id_ex_mem_read),
        .id_ex_rd(id_ex_rd),

        .if_id_rs1(if_id_rs1),
        .if_id_rs2(if_id_rs2),

        .stall(stall),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .control_zero(control_zero)
    );

    // ==========================================
    // 3. TAREA DE VERIFICACION
    // ==========================================

    task automatic verificar(
        input integer numero,
        input string descripcion,

        input logic stall_esperado,
        input logic pc_write_esperado,
        input logic if_id_write_esperado,
        input logic control_zero_esperado
    );

        begin

            // M5 es combinacional.
            #1;

            pruebas = pruebas + 1;

            if (
                (stall        === stall_esperado) &&
                (pc_write     === pc_write_esperado) &&
                (if_id_write  === if_id_write_esperado) &&
                (control_zero === control_zero_esperado)
            ) begin

                exitos = exitos + 1;

                $display(
                    "[PASS] Prueba %0d: %s",
                    numero,
                    descripcion
                );

                $display(
                    "       MemRead=%b | rd=x%0d | rs1=x%0d | rs2=x%0d",
                    id_ex_mem_read,
                    id_ex_rd,
                    if_id_rs1,
                    if_id_rs2
                );

                $display(
                    "       stall=%b | pc_write=%b | if_id_write=%b | control_zero=%b",
                    stall,
                    pc_write,
                    if_id_write,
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

                $display(
                    "       ENTRADAS:"
                );

                $display(
                    "       MemRead=%b | rd=x%0d | rs1=x%0d | rs2=x%0d",
                    id_ex_mem_read,
                    id_ex_rd,
                    if_id_rs1,
                    if_id_rs2
                );

                $display(
                    "       ESPERADO:"
                );

                $display(
                    "       stall=%b | pc_write=%b | if_id_write=%b | control_zero=%b",
                    stall_esperado,
                    pc_write_esperado,
                    if_id_write_esperado,
                    control_zero_esperado
                );

                $display(
                    "       OBTENIDO:"
                );

                $display(
                    "       stall=%b | pc_write=%b | if_id_write=%b | control_zero=%b",
                    stall,
                    pc_write,
                    if_id_write,
                    control_zero
                );

            end

            $display("");

        end

    endtask

    // ==========================================
    // 4. PRUEBAS
    // ==========================================

    initial begin

        $dumpfile("dump_m5_hazard_detection.vcd");
        $dumpvars(0, tb_m5_hazard_detection);

        $display("");
        $display("==============================================");
        $display(" TESTBENCH M5 - HAZARD DETECTION UNIT");
        $display("==============================================");
        $display("");

        // ======================================
        // PRUEBA 1
        //
        // No hay load.
        // Aunque rd coincida con rs1,
        // NO debe existir stall.
        // ======================================

        id_ex_mem_read = 1'b0;

        id_ex_rd = 5'd5;

        if_id_rs1 = 5'd5;
        if_id_rs2 = 5'd2;

        verificar(
            1,
            "MemRead=0: no debe existir hazard",
            1'b0,
            1'b1,
            1'b1,
            1'b0
        );

        // ======================================
        // PRUEBA 2
        //
        // Load-use hazard por rs1.
        //
        // lw  x5, ...
        // add x6, x5, x2
        // ======================================

        id_ex_mem_read = 1'b1;

        id_ex_rd = 5'd5;

        if_id_rs1 = 5'd5;
        if_id_rs2 = 5'd2;

        verificar(
            2,
            "Load-use hazard por coincidencia con rs1",
            1'b1,
            1'b0,
            1'b0,
            1'b1
        );

        // ======================================
        // PRUEBA 3
        //
        // Load-use hazard por rs2.
        //
        // lw  x5, ...
        // add x6, x2, x5
        // ======================================

        id_ex_mem_read = 1'b1;

        id_ex_rd = 5'd5;

        if_id_rs1 = 5'd2;
        if_id_rs2 = 5'd5;

        verificar(
            3,
            "Load-use hazard por coincidencia con rs2",
            1'b1,
            1'b0,
            1'b0,
            1'b1
        );

        // ======================================
        // PRUEBA 4
        //
        // Load pero sin dependencia.
        // ======================================

        id_ex_mem_read = 1'b1;

        id_ex_rd = 5'd5;

        if_id_rs1 = 5'd2;
        if_id_rs2 = 5'd3;

        verificar(
            4,
            "Load sin dependencia de registros",
            1'b0,
            1'b1,
            1'b1,
            1'b0
        );

        // ======================================
        // PRUEBA 5
        //
        // rd coincide simultaneamente
        // con rs1 y rs2.
        // ======================================

        id_ex_mem_read = 1'b1;

        id_ex_rd = 5'd10;

        if_id_rs1 = 5'd10;
        if_id_rs2 = 5'd10;

        verificar(
            5,
            "Hazard simultaneo con rs1 y rs2",
            1'b1,
            1'b0,
            1'b0,
            1'b1
        );

        // ======================================
        // PRUEBA 6
        //
        // rd = x0.
        //
        // Aunque exista coincidencia, x0
        // siempre contiene cero y no debe
        // provocar un stall.
        // ======================================

        id_ex_mem_read = 1'b1;

        id_ex_rd = 5'd0;

        if_id_rs1 = 5'd0;
        if_id_rs2 = 5'd3;

        verificar(
            6,
            "rd=x0 no debe provocar hazard",
            1'b0,
            1'b1,
            1'b1,
            1'b0
        );

        // ======================================
        // PRUEBA 7
        //
        // Comprobar registros altos.
        //
        // rd = x31
        // rs2 = x31
        // ======================================

        id_ex_mem_read = 1'b1;

        id_ex_rd = 5'd31;

        if_id_rs1 = 5'd12;
        if_id_rs2 = 5'd31;

        verificar(
            7,
            "Hazard utilizando registro x31",
            1'b1,
            1'b0,
            1'b0,
            1'b1
        );

        // ======================================
        // PRUEBA 8
        //
        // Regreso a funcionamiento normal
        // despues de un hazard.
        // ======================================

        id_ex_mem_read = 1'b0;

        id_ex_rd = 5'd31;

        if_id_rs1 = 5'd12;
        if_id_rs2 = 5'd31;

        verificar(
            8,
            "Liberacion del pipeline despues del hazard",
            1'b0,
            1'b1,
            1'b1,
            1'b0
        );

        // ==========================================
        // 5. RESUMEN
        // ==========================================

        $display("==============================================");
        $display(" RESUMEN DE VERIFICACION M5");
        $display("==============================================");

        $display(
            "Total de pruebas : %0d",
            pruebas
        );

        $display(
            "Pruebas exitosas : %0d",
            exitos
        );

        $display(
            "Pruebas fallidas : %0d",
            fallidas
        );

        $display("----------------------------------------------");

        if (fallidas == 0) begin

            $display("RESULTADO FINAL: PASS");
            $display("Todas las pruebas fueron superadas.");

        end
        else begin

            $display("RESULTADO FINAL: FAIL");

            $display(
                "Se encontraron errores en el modulo M5."
            );

        end

        $display("==============================================");
        $display("");

        if (fallidas != 0) begin

            $fatal(
                1,
                "M5 presenta %0d pruebas fallidas.",
                fallidas
            );

        end

        $finish;

    end

endmodule