
`timescale 1ns/1ps

module tb_pulse_generator;

    reg clk;
    reg rst_n;

    wire pulse1;
    wire pulse2;
    wire pulse3;

    // Case 1: HIGH = 3, PERIOD = 8
    pulse_generator #(
        .PULSE_DURATION(3),
        .PULSE_PERIOD(8)
    ) dut1 (
        .clk(clk),
        .rst_n(rst_n),
        .pulse(pulse1)
    );

    // Case 2: HIGH = 2, PERIOD = 5
    pulse_generator #(
        .PULSE_DURATION(2),
        .PULSE_PERIOD(5)
    ) dut2 (
        .clk(clk),
        .rst_n(rst_n),
        .pulse(pulse2)
    );

    // Case 3: HIGH = 5, PERIOD = 7
    pulse_generator #(
        .PULSE_DURATION(5),
        .PULSE_PERIOD(7)
    ) dut3 (
        .clk(clk),
        .rst_n(rst_n),
        .pulse(pulse3)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;

        // Keep reset active initially
        #20;
        rst_n = 1;

        // Run simulation
        #200;

        $finish;

    end

    // Display outputs
    initial begin
        $monitor("Time=%0t | Reset=%b | P1=%b | P2=%b | P3=%b",
                  $time, rst_n, pulse1, pulse2, pulse3);
    end

    // Generate waveform file
    initial begin
        $dumpfile("pulse_generator.vcd");
        $dumpvars(0, tb_pulse_generator);
    end

endmodule
