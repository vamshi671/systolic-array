`timescale 1ns/1ps

module pe_tb;

    reg clk;
    reg rst_n;
    reg [7:0] weight_in;
    reg weight_load_en;
    reg [7:0] act_in;
    reg [17:0] psum_in;

    wire [7:0] act_out;
    wire [17:0] psum_out;

    // instantiate the PE (device under test)
    pe uut (
        .clk(clk),
        .rst_n(rst_n),
        .weight_in(weight_in),
        .weight_load_en(weight_load_en),
        .act_in(act_in),
        .act_out(act_out),
        .psum_in(psum_in),
        .psum_out(psum_out)
    );

    // clock generation: 10ns period (100MHz)
    always #5 clk = ~clk;

    // expected value checker
    task check_result(input [17:0] expected, input [127:0] label);
        begin
            if (psum_out === expected)
                $display("PASS: %s | psum_out = %0d (expected %0d)", label, psum_out, expected);
            else
                $display("FAIL: %s | psum_out = %0d (expected %0d)", label, psum_out, expected);
        end
    endtask

    initial begin
        // dump waveforms for GTKWave
        $dumpfile("pe_tb.vcd");
        $dumpvars(0, pe_tb);

        // init
        clk = 0;
        rst_n = 0;
        weight_in = 0;
        weight_load_en = 0;
        act_in = 0;
        psum_in = 0;

        // reset pulse
        #12 rst_n = 1;

        // ---- Test 1: load weight = 5 ----
        @(negedge clk);
        weight_in = 8'd5;
        weight_load_en = 1;
        @(negedge clk);
        weight_load_en = 0;

        // ---- Test 2: act_in = 3, psum_in = 0  =>  expect psum_out = 15 ----
        act_in = 8'd3;
        psum_in = 18'd0;
        @(negedge clk); // one cycle for registers to update
        #1 check_result(18'd15, "weight=5, act=3, psum_in=0");

        // ---- Test 3: act_in = 10, psum_in = 15  =>  expect psum_out = 65 ----
        act_in = 8'd10;
        psum_in = 18'd15;
        @(negedge clk);
        #1 check_result(18'd65, "weight=5, act=10, psum_in=15");

        // ---- Test 4: act_in = 0  =>  expect psum_out = psum_in unchanged ----
        act_in = 8'd0;
        psum_in = 18'd200;
        @(negedge clk);
        #1 check_result(18'd200, "act=0 passthrough of psum_in");

        // ---- Test 5: reload weight = 8, act_in = 4, psum_in = 0 => expect 32 ----
        weight_in = 8'd8;
        weight_load_en = 1;
        @(negedge clk);
        weight_load_en = 0;
        act_in = 8'd4;
        psum_in = 18'd0;
        @(negedge clk);
        #1 check_result(18'd32, "weight reload=8, act=4, psum_in=0");

        #20;
        $display("All tests completed.");
        $finish;
    end

endmodule