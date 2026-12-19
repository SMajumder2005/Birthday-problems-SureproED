`timescale 1ns/1ps

module write_controller (
    input        clkA,
    input        reset,
    input        full,
    output       wr_en,
    output [7:0] wr_data
);

    localparam IDLE  = 2'b00;
    localparam WRITE = 2'b01;
    localparam HOLD  = 2'b10;

    reg [1:0] state;
    reg [1:0] count;

    always @(posedge clkA or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            count <= 2'b00;
        end
        else begin
            case (state)
                IDLE: begin
                    state <= WRITE;
                end

                WRITE: begin
                    if (full)
                        state <= HOLD;
                    else
                        count <= count + 1'b1;
                end

                HOLD: begin
                    if (!full)
                        state <= WRITE;
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

    assign wr_en   = (state == WRITE) && !full;
    assign wr_data = {6'b000000, count};

endmodule
