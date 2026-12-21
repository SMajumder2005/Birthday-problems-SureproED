`timescale 1ns/1ps
module fifo_system (
input clkA,
input clkB,
input reset,
output full,
output empty,
output [7:0] received_data,
output [7:0] expected_data,
output error,
output [31:0] error_count,
output [31:0] read_count
);
wire wr_en;
wire [7:0] wr_data;
wire rd_en;
wire [7:0] rd_data;
// Write controller
write_controller WC (
.clkA(clkA),
.reset(reset),
.full(full),
.wr_en(wr_en),
.wr_data(wr_data)
);
