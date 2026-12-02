
`timescale 1ns/1ps

module tb_m3_instruction_memory;

    import rv32i_pkg::*;

    // ==========================================
    // 1. SEÑALES
    // ==========================================

    logic [31:0] pc_address;
    logic [31:0] instruction;

    integer pruebas  = 0;
    integer exitos   = 0;
    integer fallidas = 0;

    // ==========================================
    // 2. DUT
    // ==========================================

    m3_instruction_memory #(
        .XLEN(32),
        .MEM_DEPTH(16),
        .MEM_FILE("programs/prog.hex")
    ) dut (
        .pc_address(pc_address),
        .instruction(instruction)
    );

    // ==========================================
    // 3. TAREA DE VERIFICACION
    // ==========================================

    task automatic verificar(
        input integer numero,
        input string descripcion,
        input logic [31:0] esperado
    );

        begin

            #1;

            pruebas = pruebas + 1;

            if (instruction === esperado) begin

                exitos = exitos + 1;

                $display(
                    "[PASS] Prueba %0d: %s | PC=%h | Resultado=%h",
                    numero,
                    descripcion,
                    pc_address,
                    instruction
                );

            end
            else begin

                fallidas = fallidas + 1;

                $display(
                    "[FAIL] Prueba %0d: %s | PC=%h | Esperado=%h | Obtenido=%h",
                    numero,
                    descripcion,
                    pc_address,
                    esperado,
                    instruction
                );

            end

        end

    endtask

    // ==========================================
    // 4. PRUEBAS
    // ==========================================

    initial begin

        $dumpfile("dump_m3_instruction_memory.vcd");
        $dumpvars(0, tb_m3_instruction_memory);

        $display("");
        $display("==============================================");
        $display(" TESTBENCH M3 - INSTRUCTION MEMORY");
        $display("==============================================");
        $display("");

        // PRUEBA 1
        pc_address = 32'h0000_0000;
        verificar(
            1,
            "Lectura de la primera instruccion",
            32'h0050_0093
        );

        // PRUEBA 2
        pc_address = 32'h0000_0004;
        verificar(
            2,
            "Lectura de la segunda instruccion",
            32'h0030_0113
        );

        // PRUEBA 3
        pc_address = 32'h0000_0008;
        verificar(
            3,
            "Lectura de la tercera instruccion",
            32'h0020_81B3
        );

        // PRUEBA 4
        pc_address = 32'h0000_000C;
        verificar(
            4,
            "Lectura de la cuarta instruccion",
            32'h0000_0013
        );

        // PRUEBA 5
        pc_address = 32'h0000_0010;
        verificar(
            5,
            "Lectura de la quinta instruccion",
            32'h0010_0213
        );

        // PRUEBA 6
        pc_address = 32'h0000_0014;
        verificar(
            6,
            "Lectura de posicion no cargada",
            NOP_INSTRUCTION
        );

        // PRUEBA 7
        pc_address = 32'h0000_0020;
        verificar(
            7,
            "Lectura de otra posicion no cargada",
            NOP_INSTRUCTION
        );

        // PRUEBA 8
        pc_address = 32'h0000_1000;
        verificar(
            8,
            "Acceso fuera de los limites de memoria",
            NOP_INSTRUCTION
        );

        // ==========================================
        // 5. RESUMEN
        // ==========================================

        $display("");
        $display("==============================================");
        $display(" RESUMEN DE VERIFICACION M3");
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
            $display("Se encontraron errores en el modulo M3.");

        end

        $display("==============================================");
        $display("");

        if (fallidas != 0)
            $fatal(1, "M3 presenta %0d pruebas fallidas.", fallidas);

        $finish;

    end

endmodule
