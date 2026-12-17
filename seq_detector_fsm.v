module seq_detector_000100010 (
    input  wire clk,
    input  wire rst,   
    input  wire din,     
    output reg  dout    
);

    
    localparam S0 = 4'd0, 
               S1 = 4'd1, 
               S2 = 4'd2, 
               S3 = 4'd3, 
               S4 = 4'd4, 
               S5 = 4'd5,
               S6 = 4'd6, 
               S7 = 4'd7, 
               S8 = 4'd8; 

    reg [3:0] current_state, next_state;

   
  always @(posedge clk or posedge rst) begin
        if (rst)
            current_state <= S0;
        else
            current_state <= next_state;
    end

   
    always @(*) begin
        next_state = S0;
        dout       = 1'b0;

        case (current_state)
            S0: begin
                next_state = (din == 1'b0) ? S1 : S0;
            end

            S1: begin 
                next_state = (din == 1'b0) ? S2 : S0;
            end

            S2: begin 
                next_state = (din == 1'b0) ? S3 : S0;
            end

            S3: begin 

                next_state = (din == 1'b0) ? S3 : S4;
            end

            S4: begin 
                next_state = (din == 1'b0) ? S5 : S0;
            end

            S5: begin
                next_state = (din == 1'b0) ? S6 : S0;
            end

            S6: begin 
                next_state = (din == 1'b0) ? S7 : S0;
            end

            S7: begin 
                next_state = (din == 1'b0) ? S3 : S8;
            end

            S8: begin 
                if (din == 1'b0) begin
                    dout       = 1'b1; 
                    next_state = S5;  
                end else begin
                    next_state = S0;
                end
            end

            default: begin
                next_state = S0;
                dout       = 1'b0;
            end
        endcase
    end

endmodule
