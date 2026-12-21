
`timescale 1ns/1ps

module async_fifo (
    input clkA,
    input clkB,
    input reset,

    input [7:0] wr_data,
    input wr_en,
    output full,

    output [7:0] rd_data,
    input rd_en,
    output empty
);

    // FIFO memory: 64 locations, 8 bits each
    reg [7:0] memory [0:63];

    
    reg [6:0] wr_bin;
    reg [6:0] rd_bin;

    // Gray-code pointers
    reg [6:0] wr_gray;
    reg [6:0] rd_gray;


    reg [6:0] rd_gray_sync1, rd_gray_sync2;
    reg [6:0] wr_gray_sync1, wr_gray_sync2;

    
    wire [6:0] wr_bin_next;
    wire [6:0] rd_bin_next;

    wire [6:0] wr_gray_next;
    wire [6:0] rd_gray_next;

    reg full_reg;
    reg empty_reg;

    wire full_next;
    wire empty_next;

    assign full  = full_reg;
    assign empty = empty_reg;


    assign wr_bin_next = wr_bin + (wr_en && !full_reg);
    assign rd_bin_next = rd_bin + (rd_en && !empty_reg);

    // Binary-to-Gray conversion
    assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;
    assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;

    
        (wr_gray_next ==
        {~rd_gray_sync2[6:5], rd_gray_sync2[4:0]});


    assign empty_next = (rd_gray_next == wr_gray_sync2);

    
    always @(posedge clkA or posedge reset) begin
        if (reset) begin
            wr_bin        <= 7'b0;
            wr_gray       <= 7'b0;
            rd_gray_sync1 <= 7'b0;
            rd_gray_sync2 <= 7'b0;
            full_reg      <= 1'b0;
        end
        else begin
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;

            wr_bin   <= wr_bin_next;
            wr_gray  <= wr_gray_next;
            full_reg <= full_next;
        end
    end


    always @(posedge clkB or posedge reset) begin
        if (reset) begin
            rd_bin        <= 7'b0;
            rd_gray       <= 7'b0;
            wr_gray_sync1 <= 7'b0;
            wr_gray_sync2 <= 7'b0;
            empty_reg     <= 1'b1;
        end
        else begin
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;

            rd_bin   <= rd_bin_next;
            rd_gray  <= rd_gray_next;
            empty_reg <= empty_next;
        end
    end

    
    always @(posedge clkA) begin
        if (!reset && wr_en && !full_reg)
            memory[wr_bin[5:0]] <= wr_data;
    end


    assign rd_data = memory[rd_bin[5:0]];

endmodule
