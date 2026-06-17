`include "ctrl_encode_def.v"

module alu(A, B, ALUOp, C, Zero);
   input  signed [31:0] A, B;
   input         [4:0]  ALUOp;
   output signed [31:0] C;
   output Zero;  //condition flag: set if condition is true for B-type instruction
   
   reg [31:0] C;
   integer    i;
       
   always @( * ) begin
      case ( ALUOp )
        `ALUOp_lui:    C = B;                    // LUI指令：直接赋值立即数
        `ALUOp_add:    C = A + B;                // ADD/ADDI/LW/SW：加法
        `ALUOp_sub:    C = A - B;                // SUB/BEQ：减法（BEQ通过Zero判断相等）
        `ALUOp_xor:    C = A ^ B;                // XOR：异或
        `ALUOp_or:     C = A | B;                // OR：或
        `ALUOp_and:    C = A & B;                // AND：与
        `ALUOp_sll:    C = A << B[4:0];          // 修复：SLL仅取B的低5位（RISC-V规范）
        `ALUOp_srl:    C = A >> B[4:0];          // 优化：SRL仅取B的低5位
        `ALUOp_sra:    C = A >>> B[4:0];         // 优化：SRA仅取B的低5位
        default:       C = 32'h0;                // 优化：默认值改为0，避免未知值
      endcase
   end 
   
   // Zero信号：ALU结果为0时置1（BEQ指令核心判断条件）
   assign Zero = (C == 32'b0);  

endmodule