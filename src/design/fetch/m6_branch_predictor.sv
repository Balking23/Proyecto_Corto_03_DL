`timescale 1ns/1ps

module m6_branch_predictor #(
    parameter int XLEN    = 32,
    parameter int ENTRIES = 16
)(
    input  logic            clk,
    input  logic            rst,

    // PC del branch que estamos consultando
    input  logic [XLEN-1:0] fetch_pc,

    // Actualizacion cuando el resultado real
    // del branch ya es conocido
    input  logic            update_en,
    input  logic [XLEN-1:0] update_pc,
    input  logic            actual_taken,

    // Prediccion
    output logic            predicted_taken
);

    // ==========================================
    // PARAMETROS
    // ==========================================

    localparam int INDEX_BITS = $clog2(ENTRIES);

    // Estados del predictor de 2 bits
    localparam logic [1:0] STRONGLY_NOT_TAKEN = 2'b00;
    localparam logic [1:0] WEAKLY_NOT_TAKEN   = 2'b01;
    localparam logic [1:0] WEAKLY_TAKEN       = 2'b10;
    localparam logic [1:0] STRONGLY_TAKEN     = 2'b11;

    // ==========================================
    // TABLA DE PREDICCION
    // ==========================================

    logic [1:0] predictor_table [0:ENTRIES-1];

    logic [INDEX_BITS-1:0] fetch_index;
    logic [INDEX_BITS-1:0] update_index;

    integer i;

    // ==========================================
    // INDICES
    // ==========================================

    // Se ignoran los bits [1:0] porque las
    // instrucciones RV32I están alineadas
    // a palabras de 4 bytes.

    assign fetch_index =
        fetch_pc[INDEX_BITS+1:2];

    assign update_index =
        update_pc[INDEX_BITS+1:2];

    // ==========================================
    // PREDICCION
    // ==========================================

    // MSB = 0 -> predecir NO tomado
    // MSB = 1 -> predecir tomado

    always_comb begin
        predicted_taken = predictor_table[fetch_index][1];
    end

    // ==========================================
    // ACTUALIZACION DEL PREDICTOR
    // ==========================================

    always_ff @(posedge clk) begin

        if (rst) begin

            // Inicialmente todos los branches
            // se consideran débilmente no tomados.

            for (i = 0; i < ENTRIES; i = i + 1) begin
                predictor_table[i] <= WEAKLY_NOT_TAKEN;
            end

        end
        else if (update_en) begin

            if (actual_taken) begin

                // Saturar hacia 11

                case (predictor_table[update_index])

                    STRONGLY_NOT_TAKEN:
                        predictor_table[update_index]
                            <= WEAKLY_NOT_TAKEN;

                    WEAKLY_NOT_TAKEN:
                        predictor_table[update_index]
                            <= WEAKLY_TAKEN;

                    WEAKLY_TAKEN:
                        predictor_table[update_index]
                            <= STRONGLY_TAKEN;

                    STRONGLY_TAKEN:
                        predictor_table[update_index]
                            <= STRONGLY_TAKEN;

                    default:
                        predictor_table[update_index]
                            <= WEAKLY_NOT_TAKEN;

                endcase

            end
            else begin

                // Saturar hacia 00

                case (predictor_table[update_index])

                    STRONGLY_TAKEN:
                        predictor_table[update_index]
                            <= WEAKLY_TAKEN;

                    WEAKLY_TAKEN:
                        predictor_table[update_index]
                            <= WEAKLY_NOT_TAKEN;

                    WEAKLY_NOT_TAKEN:
                        predictor_table[update_index]
                            <= STRONGLY_NOT_TAKEN;

                    STRONGLY_NOT_TAKEN:
                        predictor_table[update_index]
                            <= STRONGLY_NOT_TAKEN;

                    default:
                        predictor_table[update_index]
                            <= WEAKLY_NOT_TAKEN;

                endcase

            end

        end

    end

endmodule