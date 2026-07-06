//=====================================================================
// dac.sv - Behavioral model of an N-bit DAC (default 8-bit)
//=====================================================================
module dac #(
    parameter int WIDTH = 8,
    parameter real VREF  = 5.0        // reference voltage
)(
    input  logic               clk,
    input  logic               rst_n,
    input  logic [WIDTH-1:0]   digital_in,
    output real                analog_out
);

    // analog_out = (digital_in / (2^WIDTH - 1)) * VREF
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            analog_out <= 0.0;
        else
            analog_out <= (real'(digital_in) * VREF) / real'((2**WIDTH) - 1);
    end

endmodule
