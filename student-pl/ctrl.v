`include "ctrl_encode_def.v"

module ctrl(Op, Funct7, Funct3, Zero, 
            RegWrite, MemWrite, MemRead,
            EXTOp, ALUOp, NPCOp, 
            ALUSrc, WDSel
            );
            
   input  [6:0] Op;       // opcode
   input  [6:0] Funct7;    // funct7
   input  [2:0] Funct3;    // funct3
   input        Zero;
   
   output       RegWrite; // control signal for register write
   output       MemWrite; // control signal for memory write
   output       MemRead;  // control signal for memory read
   output [5:0] EXTOp;    // control signal to signed extension
   output [4:0] ALUOp;    // ALU opertion
   output [4:0] NPCOp;    // next pc operation
   output       ALUSrc;   // ALU source for B
   output [1:0] WDSel;    // (register) write data selection
   
   //LUI
   wire LUI = ~Op[6]&Op[5]&Op[4]&~Op[3]&Op[2]&Op[1]&Op[0];

  // r format 0110011
    wire rtype  = ~Op[6]&Op[5]&Op[4]&~Op[3]&~Op[2]&Op[1]&Op[0]; //0110011
    wire i_add  = rtype& ~Funct7[6]&~Funct7[5]&~Funct7[4]&~Funct7[3]&~Funct7[2]&~Funct7[1]&~Funct7[0]&~Funct3[2]&~Funct3[1]&~Funct3[0]; // add 0000000 000
    wire i_sub  = rtype& ~Funct7[6]& Funct7[5]&~Funct7[4]&~Funct7[3]&~Funct7[2]&~Funct7[1]&~Funct7[0]&~Funct3[2]&~Funct3[1]&~Funct3[0]; // sub 0100000 000
    wire i_or   = rtype& ~Funct7[6]&~Funct7[5]&~Funct7[4]&~Funct7[3]&~Funct7[2]&~Funct7[1]&~Funct7[0]& Funct3[2]& Funct3[1]&~Funct3[0]; // or 0000000 110
    wire i_and  = rtype& ~Funct7[6]&~Funct7[5]&~Funct7[4]&~Funct7[3]&~Funct7[2]&~Funct7[1]&~Funct7[0]& Funct3[2]& Funct3[1]& Funct3[0]; // and 0000000 111
    wire i_xor  = rtype& ~Funct7[6]&~Funct7[5]&~Funct7[4]&~Funct7[3]&~Funct7[2]&~Funct7[1]&~Funct7[0]& Funct3[2]&~Funct3[1]&~Funct3[0]; // xor 0000000 100
    wire i_sll  = rtype& ~Funct7[6]&~Funct7[5]&~Funct7[4]&~Funct7[3]&~Funct7[2]&~Funct7[1]&~Funct7[0]&~Funct3[2]&~Funct3[1]& Funct3[0]; // sll 0000000 001
    wire i_srl  = rtype& ~Funct7[6]&~Funct7[5]&~Funct7[4]&~Funct7[3]&~Funct7[2]&~Funct7[1]&~Funct7[0]& Funct3[2]&~Funct3[1]& Funct3[0]; // srl 0000000 101
    wire i_sra  = rtype& ~Funct7[6]& Funct7[5]&~Funct7[4]&~Funct7[3]&~Funct7[2]&~Funct7[1]&~Funct7[0]& Funct3[2]&~Funct3[1]& Funct3[0]; // sra 0100000 101

  // i format load 0000011
    wire itype_l  = ~Op[6]&~Op[5]&~Op[4]&~Op[3]&~Op[2]&Op[1]&Op[0]; //0000011
    wire i_lw = itype_l&~Funct3[2]& Funct3[1]&~Funct3[0];//lw 010   
    
  // i format 0010011
    wire itype_r  = ~Op[6]&~Op[5]&Op[4]&~Op[3]&~Op[2]&Op[1]&Op[0]; //0010011
    wire i_addi  =  itype_r& ~Funct3[2]& ~Funct3[1]& ~Funct3[0]; // addi 000

  // s format 0100011
    wire stype  = ~Op[6]&Op[5]&~Op[4]&~Op[3]&~Op[2]&Op[1]&Op[0];//0100011
    wire i_sw   =  stype& ~Funct3[2]& Funct3[1]&~Funct3[0]; // sw 010

  // 新增：B-type 分支指令（BEQ）0110011 → 修正为 1100011（RISC-V标准B-type opcode）
    wire btype  = Op[6]&Op[5]&~Op[4]&~Op[3]&~Op[2]&Op[1]&Op[0]; //1100011（BEQ所属opcode）
    wire i_beq  = btype&~Funct3[2]&~Funct3[1]&~Funct3[0];       // BEQ的funct3=000
    
  // generate control signals
  // 修改：RegWrite 排除分支指令（BEQ不写寄存器）
  assign RegWrite   = rtype | itype_r | LUI | itype_l; // 分支指令btype不在此列，自然不写寄存器
  assign MemWrite   = stype;                // memory write
  assign MemRead    = itype_l;              // memory read
  // 修改：ALUSrc 排除分支指令（BEQ的ALU源是寄存器，不是立即数）
  assign ALUSrc     = itype_r | stype | LUI | itype_l;   // ALU B is from instruction immediate

  // signed extension
  // EXT_CTRL_ITYPE_SHAMT 6'b100000
  // EXT_CTRL_ITYPE	      6'b010000
  // EXT_CTRL_STYPE	      6'b001000
  // EXT_CTRL_BTYPE	      6'b000100
  // EXT_CTRL_UTYPE	      6'b000010
  // EXT_CTRL_JTYPE	      6'b000001
  assign EXTOp[5]    = 0;
  assign EXTOp[4]    = i_addi | itype_l;
  assign EXTOp[3]    = stype; 
  assign EXTOp[2]    = btype; // 新增：BEQ指令使用B-type立即数扩展
  assign EXTOp[1]    = LUI;
  assign EXTOp[0]    = 0;         
    
  // WDSel_FromALU 2'b00
  // WDSel_FromMEM 2'b01
  // WDSel_FromPC  2'b10 
    assign WDSel[1] = 0;
    assign WDSel[0] = itype_l;

// NPC_PLUS4      5'b00000
// NPC_BRANCH     5'b00001
// NPC_JUMP       5'b00010
// NPC_JALR       5'b00100
  // 修改：NPCOp 支持BEQ分支跳转（Zero为1时触发NPC_BRANCH）
wire branch_taken = i_beq & Zero;
assign NPCOp[4] = 0;
assign NPCOp[3] = 0;
assign NPCOp[2] = 0;
assign NPCOp[1] = 0;
assign NPCOp[0] = branch_taken; // 分支条件满足时跳转

// ALUOp_nop 5'b00000
// ALUOp_lui 5'b00001
// ALUOp_add 5'b00011
// ALUOp_sub 5'b00100
// ALUOp_xor 5'b01100
// ALUOp_or 5'b01101
// ALUOp_and 5'b01110
// ALUOp_sll 5'b01111
// ALUOp_srl 5'b10000
// ALUOp_sra 5'b10001
// ALUOp_beq 5'b00111（新增）
  // 修改：ALUOp 映射 SLL 和 BEQ 指令
  //  assign ALUOp[4] = i_srl | i_sra;
  //  assign ALUOp[3] = i_and | i_or | i_sll | i_xor | i_beq; // 新增i_beq
  //  assign ALUOp[2] = i_and | i_or | i_sub | i_sll | i_xor | i_beq; // 新增i_beq
  //  assign ALUOp[1] = i_addi | i_add | i_and | i_sll | itype_l | stype | i_beq; // 新增i_beq
  //  assign ALUOp[0] = i_addi | i_add | i_or | LUI | i_sll | i_sra | itype_l | stype | i_beq; // 新增i_beq

  // 补充：单独定义ALUOp的默认值和分支指令的ALUOp（SUB，用于比较相等）
  // 覆盖原有ALUOp位赋值的歧义，确保BEQ使用ALUOp_sub（减法）
  wire [4:0] alu_op_temp;
  assign alu_op_temp = LUI ? `ALUOp_lui :
                       i_add | i_addi | itype_l | stype ? `ALUOp_add :
                       i_sub ? `ALUOp_sub :
                       i_beq ? `ALUOp_sub : // BEQ使用SUB
                       i_and ? `ALUOp_and :
                       i_or ? `ALUOp_or :
                       i_xor ? `ALUOp_xor :
                       i_sll ? `ALUOp_sll :
                       i_srl ? `ALUOp_srl :
                       i_sra ? `ALUOp_sra :
                       `ALUOp_nop;
  assign ALUOp = alu_op_temp; // 替换原有逐位赋值，避免冲突

endmodule