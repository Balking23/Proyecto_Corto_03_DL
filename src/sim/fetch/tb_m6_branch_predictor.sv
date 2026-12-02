
`timescale 1ns/1ps

module tb_m6_branch_predictor;

    // ==========================================
    // 1. SEÑALES
    // ==========================================

    logic        clk;
    logic        rst;

    logic [31:0] fetch_pc;

    logic        update_en;
    logic [31:0] update_pc;
    logic        actual_taken;

    logic        predicted_taken;

    integer pruebas  = 0;
    integer exitos   = 0;
    integer fallidas = 0;

    // ==========================================
    // 2. DUT
    // ==========================================

    m6_branch_predictor #(
        .XLEN(32),
        .ENTRIES(16)
    ) dut (
        .clk(clk),
        .rst(rst),

        .fetch_pc(fetch_pc),

        .update_en(update_en),
        .update_pc(update_pc),
        .actual_taken(actual_taken),

        .predicted_taken(predicted_taken)
    );

    // ==========================================
    // 3. RELOJ
    // Periodo = 10 ns
    // ==========================================

    initial clk = 0;
    always #5 clk = ~clk;

    // ==========================================
    // 4. TAREA DE ACTUALIZACION
    // ==========================================

    task automatic actualizar(
        input logic [31:0] direccion,
        input logic resultado_real
    );

        begin

            @(negedge clk);

            update_en     = 1'b1;
            update_pc     = direccion;
            actual_taken  = resultado_real;

            @(posedge clk);
            #1;

            @(negedge clk);

            update_en    = 1'b0;
            actual_taken = 1'b0;

        end

    endtask

    // ==========================================
    // 5. TAREA DE VERIFICACION
    // ==========================================

    task automatic verificar(
        input integer numero,
        input string descripcion,
        input logic [31:0] direccion,
        input logic esperado
    );

        begin

            fetch_pc = direccion;

            #1;

            pruebas = pruebas + 1;

            if (predicted_taken === esperado) begin

                exitos = exitos + 1;

                $display(
                    "[PASS] Prueba %0d: %s",
                    numero,
                    descripcion
                );

                $display(
                    "       PC=%h | Prediccion esperada=%b | Obtenida=%b",
                    fetch_pc,
                    esperado,
                    predicted_taken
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
                    "       PC=%h | Prediccion esperada=%b | Obtenida=%b",
                    fetch_pc,
                    esperado,
                    predicted_taken
                );

            end

            $display("");

        end

    endtask

    // ==========================================
    // 6. PRUEBAS
    // ==========================================

    initial begin

        $dumpfile("dump_m6_branch_predictor.vcd");
        $dumpvars(0, tb_m6_branch_predictor);

        $display("");
        $display("==============================================");
        $display(" TESTBENCH M6 - BRANCH PREDICTOR");
        $display(" PREDICTOR DINAMICO DE 2 BITS");
        $display("==============================================");
        $display("");

        // Inicializacion de señales

        rst         = 1'b1;
        fetch_pc    = 32'h0000_0000;

        update_en   = 1'b0;
        update_pc   = 32'h0000_0000;
        actual_taken = 1'b0;

        // --------------------------------------
        // RESET
        // --------------------------------------

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 1'b0;

        // ======================================
        // PRUEBA 1
        // Estado inicial: 01
        // Debe predecir NO TOMADO.
        // ======================================

        verificar(
            1,
            "Estado inicial debilmente no tomado",
            32'h0000_0000,
            1'b0
        );

        // ======================================
        // PRUEBA 2
        // update_en = 0.
        // No debe actualizarse la tabla.
        // ======================================

        actual_taken = 1'b1;
        update_en    = 1'b0;

        verificar(
            2,
            "Sin habilitacion no debe actualizarse",
            32'h0000_0000,
            1'b0
        );

        actual_taken = 1'b0;

        // ======================================
        // PRUEBA 3
        // 01 -> 10
        // Un resultado TOMADO.
        // Ahora predice TOMADO.
        // ======================================

        actualizar(32'h0000_0000, 1'b1);

        verificar(
            3,
            "Transicion 01 a 10 despues de un tomado",
            32'h0000_0000,
            1'b1
        );

        // ======================================
        // PRUEBA 4
        // 10 -> 11
        // Segundo resultado TOMADO.
        // ======================================

        actualizar(32'h0000_0000, 1'b1);

        verificar(
            4,
            "Transicion 10 a 11",
            32'h0000_0000,
            1'b1
        );

        // ======================================
        // PRUEBA 5
        // 11 -> 11
        // Saturacion superior.
        // ======================================

        actualizar(32'h0000_0000, 1'b1);

        verificar(
            5,
            "Saturacion en fuertemente tomado",
            32'h0000_0000,
            1'b1
        );

        // ======================================
        // PRUEBA 6
        // 11 -> 10
        // Un resultado NO TOMADO.
        // Todavia predice TOMADO.
        // ======================================

        actualizar(32'h0000_0000, 1'b0);

        verificar(
            6,
            "Transicion 11 a 10",
            32'h0000_0000,
            1'b1
        );

        // ======================================
        // PRUEBA 7
        // 10 -> 01
        // Segundo resultado NO TOMADO.
        // Ahora predice NO TOMADO.
        // ======================================

        actualizar(32'h0000_0000, 1'b0);

        verificar(
            7,
            "Transicion 10 a 01",
            32'h0000_0000,
            1'b0
        );

        // ======================================
        // PRUEBA 8
        // 01 -> 00
        // ======================================

        actualizar(32'h0000_0000, 1'b0);

        verificar(
            8,
            "Transicion 01 a 00",
            32'h0000_0000,
            1'b0
        );

        // ======================================
        // PRUEBA 9
        // 00 -> 00
        // Saturacion inferior.
        // ======================================

        actualizar(32'h0000_0000, 1'b0);

        verificar(
            9,
            "Saturacion en fuertemente no tomado",
            32'h0000_0000,
            1'b0
        );

        // ======================================
        // PRUEBA 10
        // Direccion diferente.
        // Debe conservar su estado inicial 01.
        // ======================================

        verificar(
            10,
            "Independencia de una segunda direccion",
            32'h0000_0004,
            1'b0
        );

        // ======================================
        // PRUEBA 11
        // Entrenar la segunda direccion.
        // 01 -> 10
        // ======================================

        actualizar(32'h0000_0004, 1'b1);

        verificar(
            11,
            "Actualizacion independiente de la segunda direccion",
            32'h0000_0004,
            1'b1
        );

        // ======================================
        // PRUEBA 12
        // La primera direccion debe seguir
        // en estado 00.
        // ======================================

        verificar(
            12,
            "La primera direccion conserva su estado",
            32'h0000_0000,
            1'b0
        );

        // ======================================
        // PRUEBA 13
        // RESET despues de entrenar.
        // Ambas direcciones vuelven a 01.
        // ======================================

        @(negedge clk);
        rst = 1'b1;

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 1'b0;

        verificar(
            13,
            "Reset restaura la primera direccion",
            32'h0000_0000,
            1'b0
        );

        // ======================================
        // PRUEBA 14
        // La segunda direccion tambien
        // debe volver a su estado inicial.
        // ======================================

        verificar(
            14,
            "Reset restaura la segunda direccion",
            32'h0000_0004,
            1'b0
        );

        // ==========================================
        // 7. RESUMEN
        // ==========================================

        $display("==============================================");
        $display(" RESUMEN DE VERIFICACION M6");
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
            $display("Se encontraron errores en el modulo M6.");

        end

        $display("==============================================");
        $display("");

        if (fallidas != 0) begin

            $fatal(
                1,
                "M6 presenta %0d pruebas fallidas.",
                fallidas
            );

        end

        $finish;

    end

endmodule
