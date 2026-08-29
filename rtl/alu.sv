module alu #(parameter N=8) (
  input logic [N-1:0] op1, op2,
  input logic [1:0] alu_op,
  output logic [N-1:0] alu_output,
  output logic zero_flag
);
  always_comb begin
    alu_output = '0;
    case(alu_op)
      2'b00: alu_output = op1 + op2;
      2'b01: alu_output = op1 - op2;
      2'b10: alu_output = op1 & op2;
      2'b11: alu_output = op1 | op2;
    endcase
  end
  
  // 1 if all bits are 0, o.w 0
  assign zero_flag = ~|alu_output;
 
endmodule: alu
