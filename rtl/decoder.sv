module decoder (
  input logic [15:0] instruction,
  
  output logic [2:0] read_addr1, read_addr2,
  output logic [2:0] write_addr,
  
  output logic [5:0] imm,
  output logic [11:0] branch_offset,
  
  output logic [1:0] alu_op,
  
  output logic use_imm, write_enable, beq, bne, b, halt 
);
  
  // Possible assembly commands and their opcodes
  localparam ADD = 4'b0000;
  localparam SUB = 4'b0001;
  localparam AND = 4'b0010;
  localparam OR = 4'b0011;
  
  localparam ADDI = 4'b1000;
  localparam SUBI = 4'b1001;
  localparam ANDI = 4'b1010;
  localparam ORI = 4'b1011;
  
  localparam BEQ = 4'b0100;
  localparam BNE = 4'b0101;
  localparam B = 4'b0110;
  localparam HALT = 4'b0111;
  
  // All formats begin with 4-bit opcode
  logic [3:0] opcode;
  assign opcode = instruction[15:12];
  
  always_comb begin
    read_addr1 = '0;
    read_addr2 = '0;
    write_addr = '0;
    
    imm = '0;
    branch_offset = '0;
    
    alu_op = '0;
    
    use_imm = 1'b0;
    write_enable = 1'b0;
    beq = 1'b0;
    bne = 1'b0;
    b = 1'b0;
    halt = 1'b0;
    
    case(opcode)
      ADDI, SUBI, ANDI, ORI: begin
        
        write_addr = instruction[11:9];
        read_addr1 = instruction[8:6];
        imm = instruction[5:0];
        
        alu_op = opcode[1:0];
        
        use_imm = 1'b1;
        write_enable = 1'b1;
      end
      
      ADD, SUB, AND, OR: begin
        write_addr = instruction[11:9];
        read_addr1 = instruction[8:6];
        read_addr2 = instruction[5:3];
        
        alu_op = opcode[1:0];
        
        write_enable = 1'b1;
      end
      
      BEQ: begin
        beq = 1'b1;
        branch_offset = instruction[11:0];
      end
      
      BNE: begin
        bne = 1'b1;
        branch_offset = instruction[11:0];
      end
      
      B: begin
        b = 1'b1;
        branch_offset = instruction[11:0];
      end
      
      HALT: begin
        halt = 1'b1;
      end
      default: begin
        halt = 1'b1;
      end
      
    endcase
  end
  
endmodule: decoder
