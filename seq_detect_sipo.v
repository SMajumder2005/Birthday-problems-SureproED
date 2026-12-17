module seqsipo(input wire clk,reset,din,detect);
reg [8:0] sipo;
 always @(posedge clk) begin
        if (rst) begin
            sipo <= 9'b111111111;
        end else begin
          sipo <= {sipo[7:0],din};
        end
    end
  assign detect=(sipo==0001000010);
endmodule
