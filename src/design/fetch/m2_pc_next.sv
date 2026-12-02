`timescale 1ns/1ps

module m2_pc_next #(
    parameter int XLEN = 32
)(
    input  logic [XLEN-1:0] pc_current,
    input  logic [XLEN-1:0] branch_target,
    input  logic            branch_taken,

    output logic [XLEN-1:0] pc_next
);

    always_comb begin

        if (branch_taken) begin
            pc_next = branch_target;
        end
        else begin
            pc_next = pc_current + 32'd4;
        end

    end

endmodule