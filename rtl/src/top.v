module top (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start,

    input  wire [7:0]  weight_in_0,
    input  wire [7:0]  weight_in_1,
    input  wire [7:0]  weight_in_2,
    input  wire [7:0]  weight_in_3,

    input  wire [7:0]  act_in_0,
    input  wire [7:0]  act_in_1,
    input  wire [7:0]  act_in_2,
    input  wire [7:0]  act_in_3,

    output wire [17:0] result_0,
    output wire [17:0] result_1,
    output wire [17:0] result_2,
    output wire [17:0] result_3,

    output wire        result_valid,
    output wire        done
);

    wire weight_load_en;
    wire [1:0] weight_row_sel;
    wire act_valid;

    controller ctrl_inst (
        .clk            (clk),
        .rst_n          (rst_n),
        .start          (start),
        .weight_load_en (weight_load_en),
        .weight_row_sel (weight_row_sel),
        .act_valid      (act_valid),
        .result_valid   (result_valid),
        .done           (done)
    );

    systolic_array array_inst (
        .clk            (clk),
        .rst_n          (rst_n),
        .weight_in_0    (weight_in_0),
        .weight_in_1    (weight_in_1),
        .weight_in_2    (weight_in_2),
        .weight_in_3    (weight_in_3),
        .weight_load_en (weight_load_en),
        .weight_row_sel (weight_row_sel),
        .act_in_0       (act_in_0),
        .act_in_1       (act_in_1),
        .act_in_2       (act_in_2),
        .act_in_3       (act_in_3),
        .result_0       (result_0),
        .result_1       (result_1),
        .result_2       (result_2),
        .result_3       (result_3)
    );

endmodule