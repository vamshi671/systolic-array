module systolic_array (
    input  wire        clk,
    input  wire        rst_n,

    // weight loading: one row at a time, 4 independent weights per row
    input  wire [7:0]  weight_in_0,   // weight for column 0
    input  wire [7:0]  weight_in_1,   // weight for column 1
    input  wire [7:0]  weight_in_2,   // weight for column 2
    input  wire [7:0]  weight_in_3,   // weight for column 3
    input  wire        weight_load_en,
    input  wire [1:0]  weight_row_sel,

    // activation inputs, one per row (left edge of the array)
    input  wire [7:0]  act_in_0,
    input  wire [7:0]  act_in_1,
    input  wire [7:0]  act_in_2,
    input  wire [7:0]  act_in_3,

    // result outputs, one per column (bottom edge of the array)
    output wire [17:0] result_0,
    output wire [17:0] result_1,
    output wire [17:0] result_2,
    output wire [17:0] result_3
);

    localparam N = 4;

    wire [7:0]  act_wire  [0:N-1][0:N];
    wire [17:0] psum_wire [0:N][0:N-1];

    // bundle the 4 column weight inputs so we can index by column in the generate loop
    wire [7:0] weight_col [0:N-1];
    assign weight_col[0] = weight_in_0;
    assign weight_col[1] = weight_in_1;
    assign weight_col[2] = weight_in_2;
    assign weight_col[3] = weight_in_3;

    wire [N-1:0] row_load_en;

    genvar r, c;
    generate
        for (r = 0; r < N; r = r + 1) begin : row_gen
            assign row_load_en[r] = weight_load_en && (weight_row_sel == r);
        end
    endgenerate

    assign act_wire[0][0] = act_in_0;
    assign act_wire[1][0] = act_in_1;
    assign act_wire[2][0] = act_in_2;
    assign act_wire[3][0] = act_in_3;

    generate
        for (c = 0; c < N; c = c + 1) begin : psum_top
            assign psum_wire[0][c] = 18'd0;
        end
    endgenerate

    generate
        for (r = 0; r < N; r = r + 1) begin : row
            for (c = 0; c < N; c = c + 1) begin : col
                pe pe_inst (
                    .clk            (clk),
                    .rst_n          (rst_n),
                    .weight_in      (weight_col[c]),   // each column gets its own weight
                    .weight_load_en (row_load_en[r]),  // still one row loads per cycle
                    .act_in         (act_wire[r][c]),
                    .act_out        (act_wire[r][c+1]),
                    .psum_in        (psum_wire[r][c]),
                    .psum_out       (psum_wire[r+1][c])
                );
            end
        end
    endgenerate

    assign result_0 = psum_wire[N][0];
    assign result_1 = psum_wire[N][1];
    assign result_2 = psum_wire[N][2];
    assign result_3 = psum_wire[N][3];

endmodule