module register_file #(parameter N=8) (
  input logic clk,
  input logic reset,
  
  // Allows for selection of two registers for ALU operations
  input logic [2:0] read_addr1, read_addr2,
  output logic [N-1:0] data1, data2,
  
  // Allows for writing to 1 register
  input logic write_enable,
  input logic [2:0] write_addr,
  input logic [N-1:0] write_data,
  
  // For simulation
  output logic [N-1:0] debug_r0,
  output logic [N-1:0] debug_r1,
  output logic [N-1:0] debug_r2,
  output logic [N-1:0] debug_r3,
  output logic [N-1:0] debug_r4,
  output logic [N-1:0] debug_r5,
  output logic [N-1:0] debug_r6,
  output logic [N-1:0] debug_r7
);
  
  // Generates 8 N-bit registers
  logic [N-1:0] registers [7:0];
  
  always_ff @(posedge clk) begin
    if (reset) begin
      for (integer i=0; i<8; i++) begin
        registers[i] <= '0;
      end
      // Register XZR Doesn't allow writes
    end else if ((write_enable) && (write_addr != 3'b000)) begin
      registers[write_addr] <= write_data;
    end
  end
  
  // Output 0 if XZR is selected, otherwise output stored value in each selected register
  assign data1 = (read_addr1 == 3'b000) ? '0 : registers[read_addr1];
  assign data2 = (read_addr2 == 3'b000) ? '0 : registers[read_addr2];
  
  assign debug_r0 = '0;
  assign debug_r1 = registers[1];
  assign debug_r2 = registers[2];
  assign debug_r3 = registers[3];
  assign debug_r4 = registers[4];
  assign debug_r5 = registers[5];
  assign debug_r6 = registers[6];
  assign debug_r7 = registers[7];
  
  
endmodule: register_file
