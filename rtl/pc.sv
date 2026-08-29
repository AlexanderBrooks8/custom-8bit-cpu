module pc #(parameter N=8) (
  input logic clk,
  input logic reset,
  
  input logic pc_enable,
  input logic [N-1:0] next_pc,
  
  output logic [N-1:0] pc_value
);
  
  always_ff @(posedge clk) begin
    if (reset) begin
      pc_value <= '0;
    end else if (pc_enable) begin
      pc_value <= next_pc;
    end
  end
  
endmodule: pc
