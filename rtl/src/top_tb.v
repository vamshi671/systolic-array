`timescale 1ns/1ps

module top_tb;

    reg clk, rst_n, start;
    reg [7:0] weight_in_0, weight_in_1, weight_in_2, weight_in_3;
    reg [7:0] act_in_0, act_in_1, act_in_2, act_in_3;
    wire [17:0] result_0, result_1, result_2, result_3;
    wire result_valid, done;

    top uut (
        .clk(clk), .rst_n(rst_n), .start(start),
        .weight_in_0(weight_in_0), .weight_in_1(weight_in_1),
        .weight_in_2(weight_in_2), .weight_in_3(weight_in_3),
        .act_in_0(act_in_0), .act_in_1(act_in_1),
        .act_in_2(act_in_2), .act_in_3(act_in_3),
        .result_0(result_0), .result_1(result_1),
        .result_2(result_2), .result_3(result_3),
        .result_valid(result_valid), .done(done)
    );

    always #5 clk = ~clk;

    // weight matrix, same as before:
    // row0=[1,2,3,4] row1=[5,6,7,8] row2=[9,1,2,3] row3=[4,5,6,7]
    reg [7:0] w_row0 [0:3];
    reg [7:0] w_row1 [0:3];
    reg [7:0] w_row2 [0:3];
    reg [7:0] w_row3 [0:3];

    integer row_idx;

    initial begin
        w_row0[0]=1; w_row0[1]=2; w_row0[2]=3; w_row0[3]=4;
        w_row1[0]=5; w_row1[1]=6; w_row1[2]=7; w_row1[3]=8;
        w_row2[0]=9; w_row2[1]=1; w_row2[2]=2; w_row2[3]=3;
        w_row3[0]=4; w_row3[1]=5; w_row3[2]=6; w_row3[3]=7;
    end

    // continuously present the correct row's weights based on controller's row_sel
    // (mimics a weight memory/register file responding to weight_row_sel)
    always @(*) begin
        case (uut.weight_row_sel)
            2'd0: begin weight_in_0=w_row0[0]; weight_in_1=w_row0[1]; weight_in_2=w_row0[2]; weight_in_3=w_row0[3]; end
            2'd1: begin weight_in_0=w_row1[0]; weight_in_1=w_row1[1]; weight_in_2=w_row1[2]; weight_in_3=w_row1[3]; end
            2'd2: begin weight_in_0=w_row2[0]; weight_in_1=w_row2[1]; weight_in_2=w_row2[2]; weight_in_3=w_row2[3]; end
            2'd3: begin weight_in_0=w_row3[0]; weight_in_1=w_row3[1]; weight_in_2=w_row3[2]; weight_in_3=w_row3[3]; end
        endcase
    end

    initial begin
        $dumpfile("top_tb.vcd");
        $dumpvars(0, top_tb);

        clk = 0; rst_n = 0; start = 0;
        act_in_0 = 0; act_in_1 = 0; act_in_2 = 0; act_in_3 = 0;

        #12 rst_n = 1;
        #10;

        start = 1;
        @(negedge clk);
        start = 0;

        // drive activations = [1,1,1,1] during STREAM_ACT (FSM asserts act_valid then)
        wait (uut.act_valid == 1);
        act_in_0 = 8'd1; act_in_1 = 8'd1; act_in_2 = 8'd1; act_in_3 = 8'd1;

        // wait for result_valid, then check
        wait (result_valid == 1);
        #1;
        if (result_0 === 18'd19 && result_1 === 18'd14 &&
            result_2 === 18'd18 && result_3 === 18'd22)
            $display("PASS: full FSM flow | r0=%0d r1=%0d r2=%0d r3=%0d",
                      result_0, result_1, result_2, result_3);
        else
            $display("FAIL: full FSM flow | expected [19,14,18,22], got [%0d,%0d,%0d,%0d]",
                      result_0, result_1, result_2, result_3);

        wait (done == 1);
        $display("done signal asserted correctly.");

        #30;
        $display("Top-level test completed.");
        $finish;
    end

endmodule