`timescale 1ns/1ps

module fifo_system (
    input         clkA,
    input         clkB,
    input         reset,

    output        full,
    output        empty,

    output [7:0]  received_data,
    output [7:0]  expected_data,

    output        error,
    output [31:0] error_count,
    output [31:0] read_count
);

    wire        rstA;
    wire        rstB;

    wire        wr_en;
    wire [7:0]  wr_data;

    wire        rd_en;
    wire [7:0]  rd_data;

    reset_sync RST_A (
        .clk    (clkA),
        .arst   (reset),
        .rst_out(rstA)
    );

    reset_sync RST_B (
        .clk    (clkB),
        .arst   (reset),
        .rst_out(rstB)
    );

    write_controller WC (
        .clkA   (clkA),
        .reset  (rstA),
        .full   (full),
        .wr_en  (wr_en),
        .wr_data(wr_data)
    );

    async_fifo FIFO (
        .clkA   (clkA),
        .clkB   (clkB),
        .wr_rst (rstA),
        .rd_rst (rstB),
        .wr_data(wr_data),
        .wr_en  (wr_en),
        .full   (full),
        .rd_data(rd_data),
        .rd_en  (rd_en),
        .empty  (empty)
    );

    read_controller RC (
        .clkB         (clkB),
        .reset        (rstB),
        .empty        (empty),
        .rd_data      (rd_data),
        .rd_en        (rd_en),
        .received_data(received_data),
        .expected_data(expected_data),
        .error        (error),
        .error_count  (error_count),
        .read_count   (read_count)
    );

endmodule
