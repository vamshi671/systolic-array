module controller (
    input  wire clk,
    input  wire rst_n,
    input  wire start,

    output reg        weight_load_en,
    output reg [1:0]  weight_row_sel,
    output reg        act_valid,
    output reg        result_valid,
    output reg        done
);

    localparam IDLE       = 3'd0;
    localparam LOAD_W     = 3'd1;
    localparam STREAM_ACT = 3'd2;
    localparam COMPUTE    = 3'd3;
    localparam DRAIN      = 3'd4;
    localparam DONE       = 3'd5;

    reg [2:0] state, next_state;
    reg [2:0] cycle_cnt;

    localparam ARRAY_LATENCY = 6;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= IDLE;
        else
            state <= next_state;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cycle_cnt <= 3'd0;
        else if (state != next_state)
            cycle_cnt <= 3'd0;
        else
            cycle_cnt <= cycle_cnt + 3'd1;
    end

    always @(*) begin
        next_state = state;
        case (state)
            IDLE:       if (start) next_state = LOAD_W;
            LOAD_W:     if (cycle_cnt == 3'd3) next_state = STREAM_ACT;
            STREAM_ACT: if (cycle_cnt == 3'd3) next_state = COMPUTE;
            COMPUTE:    if (cycle_cnt == ARRAY_LATENCY) next_state = DRAIN;
            DRAIN:      next_state = DONE;
            DONE:       next_state = IDLE;
            default:    next_state = IDLE;
        endcase
    end

    always @(*) begin
        weight_load_en  = (state == LOAD_W);
        weight_row_sel  = cycle_cnt[1:0];
        act_valid       = (state == STREAM_ACT);
        result_valid    = (state == DRAIN);
        done            = (state == DONE);
    end

endmodule