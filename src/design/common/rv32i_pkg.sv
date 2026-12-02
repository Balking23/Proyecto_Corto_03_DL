`timescale 1ns/1ps

package rv32i_pkg;

    parameter int XLEN = 32;

    parameter logic [XLEN-1:0] RESET_PC =
        32'h0000_0000;

    parameter logic [XLEN-1:0] PC_INCREMENT =
        32'd4;

    parameter logic [31:0] NOP_INSTRUCTION =
        32'h0000_0013;

endpackage