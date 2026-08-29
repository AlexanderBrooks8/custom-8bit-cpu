module cpu_top #(parameter DATA_WIDTH=8,
                parameter MEM_WIDTH=7) (
  input logic clk,
  input logic reset,
  
  output logic [DATA_WIDTH-1:0] debug_r0,
  output logic [DATA_WIDTH-1:0] debug_r1,
  output logic [DATA_WIDTH-1:0] debug_r2,
  output logic [DATA_WIDTH-1:0] debug_r3,
  output logic [DATA_WIDTH-1:0] debug_r4,
  output logic [DATA_WIDTH-1:0] debug_r5,
  output logic [DATA_WIDTH-1:0] debug_r6,
  output logic [DATA_WIDTH-1:0] debug_r7
);
  
  // Values returned from register file
  logic [DATA_WIDTH-1:0] data1, data2;
  // Values to be passed into register file
  logic [2:0] read_addr1, read_addr2, write_addr;
  
  // Values returned from decoder
  logic [5:0] imm;
  logic [11:0] branch_offset;
  logic [1:0] alu_op;
  
  logic use_imm, write_enable, beq, bne, b, halt;
  
  // Values returned from ALU
  logic [DATA_WIDTH-1:0] alu_output;
  logic zero_flag;
  
  // Value returned from instruction memory
  logic [15:0] instruction;
  
  // Values for PC
  logic pc_enable;
  
  logic [MEM_WIDTH-1:0] address;
  logic [MEM_WIDTH-1:0] next_pc;
  
  // Module Connection Variables
  logic [DATA_WIDTH-1:0] alu_op2;
  logic z_flag;
  logic is_branch;
  logic [MEM_WIDTH-1:0] branch_target;
  logic signed [MEM_WIDTH:0] signed_branch_offset;
  logic [DATA_WIDTH-1:0] extended_imm;
  
  
  register_file #(.N(DATA_WIDTH)) register_file_instance (
    .clk(clk),
    .reset(reset),
    
    .read_addr1(read_addr1),
    .read_addr2(read_addr2),
    
    .data1(data1),
    .data2(data2),
    
    .write_enable(write_enable),
    .write_addr(write_addr),
    .write_data(alu_output),
    
    .debug_r0(debug_r0),
    .debug_r1(debug_r1),
    .debug_r2(debug_r2),
    .debug_r3(debug_r3),
    .debug_r4(debug_r4),
    .debug_r5(debug_r5),
    .debug_r6(debug_r6),
    .debug_r7(debug_r7)
  );
  
  decoder decoder_instance (
    .instruction(instruction),
    
    .read_addr1(read_addr1),
    .read_addr2(read_addr2),
    
    .write_addr(write_addr),
    
    .imm(imm),
    .branch_offset(branch_offset),
    
    .alu_op(alu_op),
    
    .use_imm(use_imm),
    .write_enable(write_enable),
    .beq(beq),
    .bne(bne),
    .b(b),
    .halt(halt)
    
  );
  
  alu #(.N(DATA_WIDTH)) alu_instance (
    .op1(data1),
    .op2(alu_op2),
    .alu_op(alu_op),
    .alu_output(alu_output),
    .zero_flag(zero_flag)
  );
  
  instruction_memory #(.MEM_ADDR_WIDTH(MEM_WIDTH)) instruction_memory_instance (
    .address(address),
    .instruction(instruction)
  );
  
  pc #(.N(MEM_WIDTH)) pc_instance (
    .clk(clk),
    .reset(reset),
    
    .pc_enable(pc_enable),
    .next_pc(next_pc),
    .pc_value(address)
  );
  
  
  // Connection Logic
  
  // Immediates are 6 bits, so they need to be extended to 8
  
  always_comb begin
    if (use_imm && alu_op[1] == 1'b1) begin
      // ANDI,ORI are zero extended
      extended_imm = {{(DATA_WIDTH-6){1'b0}}, imm};
    end else begin
      // ADDI,SUBI are sign extended
      extended_imm = {{(DATA_WIDTH-6){imm[5]}}, imm};
    end
  end
  
  // Need to pass a second operand to alu, depending on if use_imm is true or false
  assign alu_op2 = use_imm ? extended_imm : data2;
  
  // Branching logic
  
  always_ff @(posedge clk) begin
    if (reset) begin
      z_flag <= 1'b0;
    end else if (write_enable) begin
      z_flag <= zero_flag;
    end
  end
  
  assign is_branch = b || (beq && z_flag) || (bne && !z_flag);
  // Each instruction is 2 bytes, so multiply by 2
  assign signed_branch_offset = $signed(branch_offset[MEM_WIDTH-1:0]) <<< 1;
  assign branch_target = address + 2 + signed_branch_offset[MEM_WIDTH-1:0];
  
  // Program Counter Logic
  // If halt isn't enabled, we continue the program
  assign pc_enable = !halt;
  // Each instruction is 2 bytes
  assign next_pc = is_branch ? branch_target : address + 2;
  
  
  
endmodule: cpu_top
