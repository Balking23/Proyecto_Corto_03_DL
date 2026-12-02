`timescale 1ns/1ps

module tb_m4_if_id;

    import rv32i_pkg::*;

    // ==========================================
    // 1. SEÑALES
    // ==========================================

    logic        clk;
    logic        rst;

    logic        if_id_write;
    logic        if_id_flush;

    logic [31:0] pc_in;
    logic [31:0] instruction_in;

    logic [31:0] pc_out;
    logic [31:0] instruction_out;

    integer pruebas  = 0;
    integer exitos   = 0;
    integer fallidas = 0;

    // ==========================================
    // 2. DUT
    // ==========================================

    m4_if_id dut (
        .clk(clk),
        .rst(rst),

        .if_id_write(if_id_write),
        .if_id_flush(if_id_flush),

        .pc_in(pc_in),
        .instruction_in(instruction_in),

        .pc_out(pc_out),
        .instruction_out(instruction_out)
    );

    // ==========================================
    // 3. RELOJ
    // Periodo = 10 ns
    // ==========================================

    initial clk = 0;
    always #5 clk = ~clk;

    // ==========================================
    // 4. TAREA DE VERIFICACION
    // ==========================================

    task automatic verificar(
        input integer numero,
        input string descripcion,
        input logic [31:0] pc_esperado,
        input logic [31:0] instruccion_esperada
    );

        begin

            #1;

            pruebas = pruebas + 1;

            if (
                (pc_out === pc_esperado) &&
                (instruction_out === instruccion_esperada)
            ) begin

                exitos = exitos + 1;

                $display(
                    "[PASS] Prueba %0d: %s | PC=%h | INST=%h",
                    numero,
                    descripcion,
                    pc_out,
                    instruction_out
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
                    "       PC esperado=%h | PC obtenido=%h",
                    pc_esperado,
                    pc_out
                );

                $display(
                    "       INST esperada=%h | INST obtenida=%h",
                    instruccion_esperada,
                    instruction_out
                );

            end

        end

    endtask

    // ==========================================
    // 5. PRUEBAS
    // ==========================================

    initial begin

        $dumpfile("dump_m4_if_id.vcd");
        $dumpvars(0, tb_m4_if_id);

        $display("");
        $display("==============================================");
        $display(" TESTBENCH M4 - REGISTRO IF/ID");
        $display("==============================================");
        $display("");

        // Estado inicial
        rst            = 1;
        if_id_write    = 0;
        if_id_flush    = 0;
        pc_in          = 32'd0;
        instruction_in = NOP_INSTRUCTION;

        // ======================================
        // PRUEBA 1
        // Reset
        // ======================================

        @(posedge clk);

        verificar(
            1,
            "Reset del registro IF/ID",
            32'd0,
            NOP_INSTRUCTION
        );

        // ======================================
        // PRUEBA 2
        // Cargar primera instruccion
        // ======================================

        @(negedge clk);

        rst            = 0;
        if_id_write    = 1;
        if_id_flush    = 0;

        pc_in          = 32'h0000_0000;
        instruction_in = 32'h0050_0093;

        @(posedge clk);

        verificar(
            2,
            "Captura de primera instruccion",
            32'h0000_0000,
            32'h0050_0093
        );

        // ======================================
        // PRUEBA 3
        // Cargar segunda instruccion
        // ======================================

        @(negedge clk);

        pc_in          = 32'h0000_0004;
        instruction_in = 32'h0030_0113;

        @(posedge clk);

        verificar(
            3,
            "Captura de segunda instruccion",
            32'h0000_0004,
            32'h0030_0113
        );

        // ======================================
        // PRUEBA 4
        // Stall
        // Debe conservar datos anteriores
        // ======================================

        @(negedge clk);

        if_id_write    = 0;

        pc_in          = 32'h0000_0008;
        instruction_in = 32'h0020_81B3;

        @(posedge clk);

        verificar(
            4,
            "Stall conserva el contenido anterior",
            32'h0000_0004,
            32'h0030_0113
        );

        // ======================================
        // PRUEBA 5
        // Segundo ciclo de stall
        // ======================================

        @(negedge clk);

        pc_in          = 32'h0000_000C;
        instruction_in = 32'h0010_0213;

        @(posedge clk);

        verificar(
            5,
            "Segundo ciclo de stall",
            32'h0000_0004,
            32'h0030_0113
        );

        // ======================================
        // PRUEBA 6
        // Flush
        // ======================================

        @(negedge clk);

        if_id_write = 1;
        if_id_flush = 1;

        pc_in          = 32'h0000_0008;
        instruction_in = 32'h0020_81B3;

        @(posedge clk);

        verificar(
            6,
            "Flush inserta NOP",
            32'd0,
            NOP_INSTRUCTION
        );

        // ======================================
        // PRUEBA 7
        // Flush tiene prioridad sobre write
        // ======================================

        @(negedge clk);

        if_id_write = 1;
        if_id_flush = 1;

        pc_in          = 32'h0000_0100;
        instruction_in = 32'hFFFF_FFFF;

        @(posedge clk);

        verificar(
            7,
            "Flush tiene prioridad sobre escritura",
            32'd0,
            NOP_INSTRUCTION
        );

        // ======================================
        // PRUEBA 8
        // Recuperacion despues del flush
        // ======================================

        @(negedge clk);

        if_id_flush = 0;
        if_id_write = 1;

        pc_in          = 32'h0000_0008;
        instruction_in = 32'h0020_81B3;

        @(posedge clk);

        verificar(
            8,
            "Captura normal despues del flush",
            32'h0000_0008,
            32'h0020_81B3
        );

        // ==========================================
        // 6. RESUMEN
        // ==========================================

        $display("");
        $display("==============================================");
        $display(" RESUMEN DE VERIFICACION M4");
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
            $display("Se encontraron errores en el modulo M4.");

        end

        $display("==============================================");
        $display("");

        if (fallidas != 0) begin
            $fatal(
                1,
                "M4 presenta %0d pruebas fallidas.",
                fallidas
            );
        end

        $finish;

    end

endmodule