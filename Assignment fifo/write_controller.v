
module write_controller (
    input clkA,
    input reset,
    input full,

    output reg wr_en,
    output reg [7:0] wr_data
);

    parameter IDLE  = 2'b00;
    parameter CHECK = 2'b01;
    parameter WRITE = 2'b10;

    reg [1:0] state;
  reg [1:0] next_state;
    always @(*) begin

        wr_en = 0;
        next_state = state;

        case (state)

            IDLE:
                next_state = CHECK;

            CHECK: begin
                if (!full)
                    next_state = WRITE;
            end

            WRITE: begin
                if (!full)
                    wr_en = 1;

                next_state = CHECK;
            end

            default:
                next_state = IDLE;

        endcase
    end

    // Sequential logic
    always @(posedge clkA or posedge reset) begin

        if (reset) begin
            state <= IDLE;
            wr_data <= 8'h00;
        end

        else begin

            state <= next_state;

            // Change data only after an accepted write
            if (wr_en) begin

                if (wr_data == 8'h03)
                    wr_data <= 8'h00;

                else
                    wr_data <= wr_data + 1'b1;

            end

        end
    end

endmodule
