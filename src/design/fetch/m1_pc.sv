`timescale 1ns/1ps

module m1_pc #(
    parameter int XLEN = 32,
    parameter logic [XLEN-1:0] RESET_PC = '0
)(
    input  logic            clk,
    input  logic            rst,
    input  logic            pc_write,
    input  logic [XLEN-1:0] pc_next,
    output logic [XLEN-1:0] pc_out
);

    always_ff @(posedge clk) begin

        if (rst) begin
            pc_out <= RESET_PC;
        end
        else if (pc_write) begin
            pc_out <= pc_next;
        end

    end

endmodule