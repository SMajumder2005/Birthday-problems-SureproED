`timescale 1ns/1ps

module read_controller (
    input             clkB,
    input             reset,
    input             empty,
    input      [7:0]  rd_data,
    output            rd_en,
    output reg [7:0]  expected_data,
    output reg [7:0]  received_data,
    output reg        error,
    output reg [31:0] error_count,
    output reg [31:0] read_count
);

    localparam IDLE = 2'b00;
    localparam READ = 2'b01;
    localparam WAIT = 2'b10;

    reg [1:0] state;

    always @(posedge clkB or posedge reset) begin
        if (reset) begin
            state         <= IDLE;
            expected_data <= 8'h00;
            received_data <= 8'h00;
            error         <= 1'b0;
            error_count   <= 32'd0;
            read_count    <= 32'd0;
        end
        else begin
            error <= 1'b0;

            case (state)
                IDLE: begin
                    state <= READ;
                end

                READ: begin
                    if (empty) begin
                        state <= WAIT;
                    end
                    else begin
                        received_data <= rd_data;
                        read_count    <= read_count + 1'b1;

                        if (rd_data != expected_data) begin
                            error       <= 1'b1;
                            error_count <= error_count + 1'b1;
                        end

                        if (expected_data == 8'd3)
                            expected_data <= 8'h00;
                        else
                            expected_data <= expected_data + 1'b1;
                    end
                end

                WAIT: begin
                    if (!empty)
                        state <= READ;
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

    assign rd_en = (state == READ) && !empty;

endmodule
