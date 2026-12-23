
module serial_transmitter (
    input  wire       i_clk,
    input  wire       i_rst,
    input  wire       i_tx_ena_n,       output wire       o_tx_serial,
    output reg        o_tx_done
);

    reg [9:0] data_counter;
    reg [9:0] shift_reg;
    reg [3:0] bit_count;
    reg       busy;


    assign o_tx_serial = busy ? shift_reg[0] : 1'b0;

    always @(posedge i_clk) begin
        if (i_rst) begin
            data_counter <= 10'd0;
            shift_reg    <= 10'd0;
            bit_count    <= 4'd0;
            busy         <= 1'b0;
            o_tx_done    <= 1'b0;
        end
        else begin
            o_tx_done <= 1'b0;

            if (!busy) begin
                               if (!i_tx_ena_n) begin
                    shift_reg <= data_counter;
                    bit_count <= 4'd0;
                    busy      <= 1'b1;
                end
            end
            else begin
                if (bit_count == 4'd9) begin
                    
                    o_tx_done    <= 1'b1;
                    data_counter <= data_counter + 10'd1;

                                       if (!i_tx_ena_n) begin
                        shift_reg <= data_counter + 10'd1;
                        bit_count <= 4'd0;
                        busy      <= 1'b1;
                    end
                    else begin
                        busy      <= 1'b0;
                        bit_count <= 4'd0;
                    end
                end
                else begin
                    
                    shift_reg <= {1'b0, shift_reg[9:1]};
                    bit_count <= bit_count + 4'd1;
                end
            end
        end
    end

endmodule
