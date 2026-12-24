
module pulse_generator #(
    parameter PULSE_DURATION = 3,
    parameter PULSE_PERIOD   = 8
)(
    input  wire clk,
    input  wire rst_n,
    output reg  pulse
);

    reg [31:0] count;

    always @(posedge clk) begin
        if (!rst_n) begin
            count <= 0;
            pulse <= 0;
        end
        else begin

            // Generate HIGH and LOW durations
            if (count < PULSE_DURATION)
                pulse <= 1'b1;
            else
                pulse <= 1'b0;

            // Reset counter after one complete period
            if (count == PULSE_PERIOD - 1)
                count <= 0;
            else
                count <= count + 1;

        end
    end

endmodule
