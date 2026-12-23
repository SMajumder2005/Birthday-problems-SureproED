
module happy_birthday_top #(
    parameter [3:0] MONTH = 4'd1,      parameter [4:0] DATE  = 5'd2  
) (
    input  wire        i_clk,
    input  wire        i_rst,
    input  wire        i_tx_ena_n,


    output wire [34:0] o_hit_count,
    output wire        o_hit_count_valid
);

    wire        tx_serial;
    wire        tx_done_unused;
    wire [13:0] hit_count_unused;
    wire [13:0] display_count;
    serial_transmitter u_transmitter (
        .i_clk       (i_clk),
        .i_rst       (i_rst),
        .i_tx_ena_n  (i_tx_ena_n),
        .o_tx_serial (tx_serial),
        .o_tx_done   (tx_done_unused)
    );

        birthday_receiver #(
        .MONTH (MONTH),
        .DATE  (DATE)
    ) u_receiver (
        .i_clk             (i_clk),
        .i_rst             (i_rst),
        .i_rx_serial       (tx_serial),
        .o_hit_count       (hit_count_unused),
        .o_display_count   (display_count),
        .o_hit_count_valid (o_hit_count_valid)
    );

    

    wire [3:0] digit0;
    wire [3:0] digit1;
    wire [3:0] digit2;
    wire [3:0] digit3;
    wire [3:0] digit4;

    assign digit0 = display_count % 14'd10;
    assign digit1 = (display_count / 14'd10) % 14'd10;
    assign digit2 = (display_count / 14'd100) % 14'd10;
    assign digit3 = (display_count / 14'd1000) % 14'd10;
    assign digit4 = (display_count / 14'd10000) % 14'd10;

           input [3:0] digit;
        begin
            case (digit)
                4'd0: seven_segment = 7'b1111110;
                4'd1: seven_segment = 7'b0110000;
                4'd2: seven_segment = 7'b1101101;
                4'd3: seven_segment = 7'b1111001;
                4'd4: seven_segment = 7'b0110011;
                4'd5: seven_segment = 7'b1011011;
                4'd6: seven_segment = 7'b1011111;
                4'd7: seven_segment = 7'b1110000;
                4'd8: seven_segment = 7'b1111111;
                4'd9: seven_segment = 7'b1111011;
                default: seven_segment = 7'b0000000;
            endcase
        end
    endfunction

    assign o_hit_count[6:0]   = seven_segment(digit0);
    assign o_hit_count[13:7]  = seven_segment(digit1);
    assign o_hit_count[20:14] = seven_segment(digit2);
    assign o_hit_count[27:21] = seven_segment(digit3);
    assign o_hit_count[34:28] = seven_segment(digit4);

endmodule
