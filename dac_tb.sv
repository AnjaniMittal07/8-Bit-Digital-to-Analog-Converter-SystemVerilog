//=====================================================================
// dac_tb.sv - Self-checking testbench for the 8-bit DAC
// Compatible with ModelSim PE/Starter (No covergroups)
//=====================================================================

`timescale 1ns/1ps

module dac_tb;

    localparam int  WIDTH = 8;
    localparam real VREF  = 5.0;
    localparam real TOL   = 1e-6;

    logic               clk;
    logic               rst_n;
    logic [WIDTH-1:0]   digital_in;
    real                analog_out;

    int pass_count = 0;
    int fail_count = 0;

    // Coverage tracking (ModelSim-compatible)
    bit visited[256];

    //-----------------------------------------------------------
    // DUT Instantiation
    //-----------------------------------------------------------
    dac #(
        .WIDTH(WIDTH),
        .VREF(VREF)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .digital_in(digital_in),
        .analog_out(analog_out)
    );

    //-----------------------------------------------------------
    // Clock Generation (10 ns period)
    //-----------------------------------------------------------
    initial
        clk = 0;

    always #5 clk = ~clk;

    //-----------------------------------------------------------
    // Scoreboard
    //-----------------------------------------------------------
    task automatic check_output(input logic [WIDTH-1:0] code);

        real expected;
        real diff;

        expected = (real'(code) * VREF) / real'((2**WIDTH)-1);
        diff = expected - analog_out;

        if (diff < 0)
            diff = -diff;

        if (diff <= TOL) begin
            pass_count++;
        end
        else begin
            fail_count++;
            $display("FAIL: Code=%0d Expected=%0.6f Got=%0.6f",
                      code, expected, analog_out);
        end

    endtask

    //-----------------------------------------------------------
    // Apply Input and Check Output
    //-----------------------------------------------------------
    task automatic drive_and_check(input logic [WIDTH-1:0] code);

        digital_in = code;
        visited[code] = 1;

        @(posedge clk);
        #1;

        check_output(code);

    endtask

    //-----------------------------------------------------------
    // Test Sequence
    //-----------------------------------------------------------
    initial begin

        int coverage;

        rst_n      = 0;
        digital_in = 0;

        // Initialize coverage array
        for (int i = 0; i < 256; i++)
            visited[i] = 0;

        // Reset
        repeat (2) @(posedge clk);
        rst_n = 1;

        // Corner Cases
        drive_and_check(8'h00);
        drive_and_check(8'hFF);
        drive_and_check(8'h80);

        // Test all possible input codes
        for (int i = 0; i < 256; i++)
            drive_and_check(i);

        // Calculate coverage
        coverage = 0;

        for (int i = 0; i < 256; i++)
            if (visited[i])
                coverage++;

        //-------------------------------------------------------
        // Summary
        //-------------------------------------------------------
        $display("\n==============================================");
        $display("        DAC VERIFICATION SUMMARY");
        $display("==============================================");
        $display("Total Checks   : %0d", pass_count + fail_count);
        $display("PASS           : %0d", pass_count);
        $display("FAIL           : %0d", fail_count);
        $display("Coverage       : %0d/256 Input Codes", coverage);

        if (fail_count == 0)
            $display("RESULT         : TEST PASSED");
        else
            $display("RESULT         : TEST FAILED");

        $display("==============================================");

        $stop;

    end

endmodule