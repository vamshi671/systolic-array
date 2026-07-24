module pe (
    input  wire        clk,
    input  wire        rst_n,

    // weight loading
    input  wire [7:0]  weight_in,
    input  wire        weight_load_en,

    // activation path (left -> right)
    input  wire [7:0]  act_in,
    output reg  [7:0]  act_out,

    // partial sum path (top -> bottom)
    input  wire [17:0] psum_in,
    output reg  [17:0] psum_out
);

    reg [7:0] weight_reg;

    // weight register: loaded once, held for the whole compute phase
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            weight_reg <= 8'd0;
        else if (weight_load_en)
            weight_reg <= weight_in;
    end

    // MAC + pass-through, both registered so data moves one PE per cycle
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            act_out  <= 8'd0;
            psum_out <= 18'd0;
        end else begin
            act_out  <= act_in;
            psum_out <= psum_in + (act_in * weight_reg);
        end
    end

endmodule