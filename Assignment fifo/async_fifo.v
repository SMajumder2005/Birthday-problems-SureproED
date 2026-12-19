`timescale 1ns/1ps

module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 6
)(
    input                   clkA,
    input                   clkB,
    input                   wr_rst,
    input                   rd_rst,

    input  [DATA_WIDTH-1:0] wr_data,
    input                   wr_en,
    output                  full,

    output [DATA_WIDTH-1:0] rd_data,
    input                   rd_en,
    output                  empty
);

    localparam DEPTH = 1 << ADDR_WIDTH;

    reg [DATA_WIDTH-1:0] memory [0:DEPTH-1];

    reg [ADDR_WIDTH:0] wr_bin, rd_bin;
    reg [ADDR_WIDTH:0] wr_gray, rd_gray;

    reg [ADDR_WIDTH:0] rd_gray_sync1, rd_gray_sync2;
    reg [ADDR_WIDTH:0] wr_gray_sync1, wr_gray_sync2;

    wire [ADDR_WIDTH:0] wr_bin_next;
    wire [ADDR_WIDTH:0] rd_bin_next;
    wire [ADDR_WIDTH:0] wr_gray_next;
    wire [ADDR_WIDTH:0] rd_gray_next;

    reg full_reg;
    reg empty_reg;

    assign full  = full_reg;
    assign empty = empty_reg;

    assign wr_bin_next = wr_bin + (wr_en && !full);
    assign rd_bin_next = rd_bin + (rd_en && !empty);

    assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;
    assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;

    wire full_next;
    wire empty_next;

    assign full_next  = (wr_gray_next == {~rd_gray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],
                                           rd_gray_sync2[ADDR_WIDTH-2:0]});
    assign empty_next = (rd_gray_next == wr_gray_sync2);

    always @(posedge clkA or posedge wr_rst) begin
        if (wr_rst) begin
            wr_bin        <= 0;
            wr_gray       <= 0;
            rd_gray_sync1 <= 0;
            rd_gray_sync2 <= 0;
            full_reg      <= 1'b0;
        end
        else begin
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;
            wr_bin        <= wr_bin_next;
            wr_gray       <= wr_gray_next;
            full_reg      <= full_next;
        end
    end

    always @(posedge clkB or posedge rd_rst) begin
        if (rd_rst) begin
            rd_bin        <= 0;
            rd_gray       <= 0;
            wr_gray_sync1 <= 0;
            wr_gray_sync2 <= 0;
            empty_reg     <= 1'b1;
        end
        else begin
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
            rd_bin        <= rd_bin_next;
            rd_gray       <= rd_gray_next;
            empty_reg     <= empty_next;
        end
    end

    always @(posedge clkA) begin
        if (!wr_rst && wr_en && !full)
            memory[wr_bin[ADDR_WIDTH-1:0]] <= wr_data;
    end

    assign rd_data = memory[rd_bin[ADDR_WIDTH-1:0]];

endmodule
