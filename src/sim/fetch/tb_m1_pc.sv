`timescale 1ns/1ps

module tb_m1_pc;

    logic clk;
    logic rst;
    logic pc_write;

    logic [31:0] pc_next;
    logic [31:0] pc_out;

    integer pruebas = 0;

    m1_pc dut (
        .clk(clk),
        .rst(rst),
        .pc_write(pc_write),
        .pc_next(pc_next),
        .pc_out(pc_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task automatic verificar(
        input logic [31:0] esperado
    );
        begin

            if (pc_out !== esperado) begin
                $fatal(
                    1,
                    "ERROR: esperado=%h obtenido=%h",
                    esperado,
                    pc_out
                );
            end

            pruebas = pruebas + 1;

        end
    endtask

    initial begin

        $dumpfile("dump_m1_pc.vcd");
        $dumpvars(0, tb_m1_pc);

        rst      = 1;
        pc_write = 0;
        pc_next  = 32'd0;

        // Reset
        @(posedge clk);
        #1;
        verificar(32'd0);

        // PC = 4
        @(negedge clk);
        rst      = 0;
        pc_write = 1;
        pc_next  = 32'd4;

        @(posedge clk);
        #1;
        verificar(32'd4);

        // PC = 8
        @(negedge clk);
        pc_next = 32'd8;

        @(posedge clk);
        #1;
        verificar(32'd8);

        // Stall: debe conservar 8
        @(negedge clk);
        pc_write = 0;
        pc_next  = 32'd12;

        @(posedge clk);
        #1;
        verificar(32'd8);

        // Otro ciclo detenido
        @(posedge clk);
        #1;
        verificar(32'd8);

        // Liberar stall
        @(negedge clk);
        pc_write = 1;
        pc_next  = 32'd12;

        @(posedge clk);
        #1;
        verificar(32'd12);

        // Dirección más grande
        @(negedge clk);
        pc_next = 32'h0000_1000;

        @(posedge clk);
        #1;
        verificar(32'h0000_1000);

        // Reset tiene prioridad
        @(negedge clk);
        rst      = 1;
        pc_write = 1;
        pc_next  = 32'hFFFF_FFFF;

        @(posedge clk);
        #1;
        verificar(32'd0);

        $display(
            "PASS: Todas las %0d pruebas de M1 PC superadas.",
            pruebas
        );

        $finish;

    end

endmodule