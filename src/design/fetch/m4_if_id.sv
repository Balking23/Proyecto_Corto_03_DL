
`timescale 1ns/1ps

module m4_if_id #(
    parameter int XLEN = 32
)(
    input  logic            clk,
    input  logic            rst,

    // Control del registro
    input  logic            if_id_write,
    input  logic            if_id_flush,

    // Datos provenientes de Fetch
    input  logic [XLEN-1:0] pc_in,
    input  logic [31:0]     instruction_in,

    // Datos entregados a Decode
    output logic [XLEN-1:0] pc_out,
    output logic [31:0]     instruction_out
);

    import rv32i_pkg::*;

    // ==========================================
    // REGISTRO IF/ID
    // ==========================================

    always_ff @(posedge clk) begin

        // 1. Reinicio
        if (rst) begin

            pc_out          <= '0;
            instruction_out <= NOP_INSTRUCTION;

        end

        // 2. Flush: insertar NOP
        else if (if_id_flush) begin

            pc_out          <= '0;
            instruction_out <= NOP_INSTRUCTION;

        end

        // 3. Actualizacion normal
        else if (if_id_write) begin

            pc_out          <= pc_in;
            instruction_out <= instruction_in;

        end

        // 4. Stall:
        // Si if_id_write = 0, conserva
        // automaticamente los valores anteriores.

    end

endmodule
