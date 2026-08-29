module instruction_memory #(parameter MEM_ADDR_WIDTH = 7) (
  input logic [MEM_ADDR_WIDTH-1:0] address,
  output logic [15:0] instruction
);
  
  // 2^(MEM_ADDR_WIDTH) entries where each entry is 8 bits
  // If MEM_ADDR_WIDTH is 7, there are 128 total slots in memory, each 1 byte wide
  logic [7:0] memory [0:(1 << MEM_ADDR_WIDTH)-1];
  
  initial begin
    $readmemb("program.mem", memory);
  end
  
  always_comb begin
    instruction = {memory[address], memory[address + 1'b1]};
  end
  
endmodule: instruction_memory