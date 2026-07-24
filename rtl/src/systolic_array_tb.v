`timescale 1ns/1ps

module systolic_array_tb;

    reg clk, rst_n;
    reg [7:0] weight_in_0, weight_in_1, weight_in_2, weight_in_3;
    reg weight_load_en;
    reg [1:0] weight_row_sel;
    reg [7:0] act_in_0, act_in_1, act_in_2, act_in_3;
    wire [17:0] result_0, result_1, result_2, result_3;

    systolic_array uut (
        .clk(clk), .rst_n(rst_n),
        .weight_in_0(weight_in_0), .weight_in_1(weight_in_1),
        .weight_in_2(weight_in_2), .weight_in_3(weight_in_3),
        .weight_load_en(weight_load_en),
        .weight_row_sel(weight_row_sel),
        .act_in_0(act_in_0), .act_in_1(act_in_1),
        .act_in_2(act_in_2), .act_in_3(act_in_3),
        .result_0(result_0), .result_1(result_1),
        .result_2(result_2), .result_3(result_3)
    );

    always #5 clk = ~clk;

    task load_weight_row(input [1:0] row, input [7:0] w0, input [7:0] w1,
                          input [7:0] w2, input [7:0] w3);
        begin
            @(negedge clk);
            weight_row_sel = row;
            weight_in_0 = w0; weight_in_1 = w1;
            weight_in_2 = w2; weight_in_3 = w3;
            weight_load_en = 1;
            @(negedge clk);
            weight_load_en = 0;
        end
    endtask

    task check_result(input [17:0] exp0, input [17:0] exp1,
                       input [17:0] exp2, input [17:0] exp3, input [127:0] label);
        begin
            if (result_0 === exp0 && result_1 === exp1 &&
                result_2 === exp2 && result_3 === exp3)
                $display("PASS: %s | r0=%0d r1=%0d r2=%0d r3=%0d",
                          label, result_0, result_1, result_2, result_3);
            else
                $display("FAIL: %s | expected [%0d,%0d,%0d,%0d], got [%0d,%0d,%0d,%0d]",
                          label, exp0, exp1, exp2, exp3, result_0, result_1, result_2, result_3);
        end
    endtask

    initial begin
        $dumpfile("systolic_array_tb.vcd");
        $dumpvars(0, systolic_array_tb);

        clk = 0; rst_n = 0;
        weight_in_0 = 0; weight_in_1 = 0; weight_in_2 = 0; weight_in_3 = 0;
        weight_load_en = 0; weight_row_sel = 0;
        act_in_0 = 0; act_in_1 = 0; act_in_2 = 0; act_in_3 = 0;

        #12 rst_n = 1;

        // ---- Weight matrix W (row = input row, col = output column) ----
        // row0: [1,2,3,4]   row1: [5,6,7,8]
        // row2: [9,1,2,3]   row3: [4,5,6,7]
        load_weight_row(0, 8'd1, 8'd2, 8'd3, 8'd4);
        load_weight_row(1, 8'd5, 8'd6, 8'd7, 8'd8);
        load_weight_row(2, 8'd9, 8'd1, 8'd2, 8'd3);
        load_weight_row(3, 8'd4, 8'd5, 8'd6, 8'd7);

        // ---- Test: act = [1,1,1,1] ----
        // result_c = sum over r of act_r * W[r][c]
        // result_0 = 1*1 + 1*5 + 1*9 + 1*4 = 19
        // result_1 = 1*2 + 1*6 + 1*1 + 1*5 = 14
        // result_2 = 1*3 + 1*7 + 1*2 + 1*6 = 18
        // result_3 = 1*4 + 1*8 + 1*3 + 1*7 = 22
        @(negedge clk);
        act_in_0 = 8'd1; act_in_1 = 8'd1; act_in_2 = 8'd1; act_in_3 = 8'd1;

        repeat (10) @(negedge clk);
        #1 check_result(18'd19, 18'd14, 18'd18, 18'd22, "act=[1,1,1,1]");
        // ---- Test: all-zero weights => result should be 0 regardless of activation ----
        load_weight_row(0, 8'd0, 8'd0, 8'd0, 8'd0);
        load_weight_row(1, 8'd0, 8'd0, 8'd0, 8'd0);
        load_weight_row(2, 8'd0, 8'd0, 8'd0, 8'd0);
        load_weight_row(3, 8'd0, 8'd0, 8'd0, 8'd0);

        @(negedge clk);
        act_in_0 = 8'd255; act_in_1 = 8'd255; act_in_2 = 8'd255; act_in_3 = 8'd255;
        repeat (10) @(negedge clk);
        #1 check_result(18'd0, 18'd0, 18'd0, 18'd0, "all-zero weights, max activations");

        // ---- Test: max INT8 values, single weight column active ----
        // row0=[255,0,0,0] row1=[255,0,0,0] row2=[255,0,0,0] row3=[255,0,0,0]
        // expect result_0 = 255*255*4 = 260100, others = 0
        load_weight_row(0, 8'd255, 8'd0, 8'd0, 8'd0);
        load_weight_row(1, 8'd255, 8'd0, 8'd0, 8'd0);
        load_weight_row(2, 8'd255, 8'd0, 8'd0, 8'd0);
        load_weight_row(3, 8'd255, 8'd0, 8'd0, 8'd0);

        @(negedge clk);
        act_in_0 = 8'd255; act_in_1 = 8'd255; act_in_2 = 8'd255; act_in_3 = 8'd255;
        repeat (10) @(negedge clk);
        #1 check_result(18'd260100, 18'd0, 18'd0, 18'd0, "max INT8 stress test, column 0 only");

        #20;
        $display("All array tests completed.");
        $finish;
    end

endmodule