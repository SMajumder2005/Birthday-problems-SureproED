

module birthday_receiver #(
    parameter [3:0] MONTH = 4'd7,  // Example: July
    parameter [4:0] DATE  = 5'd10  // Example: 10th day
) (
    input  wire        i_clk,
    input  wire        i_rst,
    input  wire        i_rx_serial,

    output reg  [13:0] o_hit_count,
    output reg  [13:0] o_display_count,
    output reg         o_hit_count_valid
);

    reg [8:0] rx_shift;
    reg [13:0] second_counter;

    wire [8:0] birthday_pattern;
    wire [8:0] reversed_pattern;
    wire [8:0] next_window;
    wire       hit_now;

    integer k;

    // The required pattern is Month[3:0] followed by Date[4:0].
    assign birthday_pattern = {MONTH, DATE};

    // The transmitter sends LSB first. The receiver's shift direction
    // therefore requires the birthday bits in reverse order for comparison.
    assign reversed_pattern = {
        birthday_pattern[0],
        birthday_pattern[1],
        birthday_pattern[2],
        birthday_pattern[3],
        birthday_pattern[4],
        birthday_pattern[5],
        birthday_pattern[6],
        birthday_pattern[7],
        birthday_pattern[8]
    };

    // Include the bit arriving now, not just the old shift-register contents.
    assign next_window = {rx_shift[7:0], i_rx_serial};
    assign hit_now = (next_window == reversed_pattern);

    always @(posedge i_clk) begin
        if (i_rst) begin
            rx_shift          <= 9'd0;
            second_counter    <= 14'd0;
            o_hit_count       <= 14'd0;
            o_display_count   <= 14'd0;
            o_hit_count_valid <= 1'b0;
        end
        else begin
            // Keep a continuous sliding window of the most recent 9 bits.
            rx_shift <= next_window;

            // Valid is normally low and pulses for one clock at each update.
            o_hit_count_valid <= 1'b0;

            if (second_counter == 14'd9999) begin
                second_counter <= 14'd0;

                // Include a match occurring on this exact boundary clock.
                o_display_count <= o_hit_count +
                                   (hit_now ? 14'd1 : 14'd0);

                // Begin a fresh one-second measurement interval.
                o_hit_count <= 14'd0;
                o_hit_count_valid <= 1'b1;
            end
            else begin
                second_counter <= second_counter + 14'd1;

                if (hit_now)
                    o_hit_count <= o_hit_count + 14'd1;
            end
        end
    end

endmodule
