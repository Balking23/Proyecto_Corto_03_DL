`timescale 1ns/1ps

module m3_instruction_memory #(
    parameter int XLEN      = 32,
    parameter int MEM_DEPTH = 256,
    parameter     MEM_FILE  = "programs/prog.hex"
)(
    input  logic [XLEN-1:0] pc_address,
    output logic [31:0]     instruction
);

    // =========================================================
    // PAQUETE GENERAL DEL PROCESADOR
    // =========================================================

    import rv32i_pkg::*;

    // =========================================================
    // MEMORIA DE INSTRUCCIONES
    // =========================================================
    //
    // Cada posición almacena una instrucción RV32I de 32 bits.
    //
    // memoria[0] -> PC = 0
    // memoria[1] -> PC = 4
    // memoria[2] -> PC = 8
    // memoria[3] -> PC = 12
    // ...

    logic [31:0] memoria [0:MEM_DEPTH-1];

    integer i;

    // =========================================================
    // INICIALIZACIÓN
    // =========================================================

    initial begin

        // Inicializar toda la memoria con instrucciones NOP.
        //
        // NOP RV32I:
        // addi x0, x0, 0
        //
        // Código hexadecimal:
        // 00000013

        for (i = 0; i < MEM_DEPTH; i = i + 1) begin
            memoria[i] = NOP_INSTRUCTION;
        end

        // Cargar el programa desde archivo hexadecimal.
        if (MEM_FILE != "") begin
            $readmemh(MEM_FILE, memoria);
        end

    end

    // =========================================================
    // LECTURA DE INSTRUCCIÓN
    // =========================================================

    always_comb begin

        // El PC contiene una dirección en bytes.
        //
        // Como cada instrucción ocupa 4 bytes,
        // se eliminan los dos bits menos significativos:
        //
        // PC = 0  -> índice 0
        // PC = 4  -> índice 1
        // PC = 8  -> índice 2
        // PC = 12 -> índice 3

        if ((pc_address >> 2) < MEM_DEPTH) begin
            instruction = memoria[pc_address >> 2];
        end
        else begin

            // Si el PC apunta fuera de la memoria,
            // devolver un NOP en lugar de un valor desconocido.

            instruction = NOP_INSTRUCTION;

        end

    end

endmodule