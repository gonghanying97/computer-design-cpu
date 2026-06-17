`include "ctrl_encode_def.v"

module NPC(PC, NPCOp, IMM, NPC);
   input  [31:0] PC;
   input  [4:0]  NPCOp;
   input  [31:0] IMM;
   output reg [31:0] NPC;
   
   wire [31:0] PCPLUS4;
   assign PCPLUS4 = PC + 4;
   
   always @(*) begin
        case (NPCOp)
            `NPC_PLUS4:  NPC = PCPLUS4;
            `NPC_BRANCH: NPC = PC + IMM;  // 立即数已经扩展，直接加
            `NPC_JUMP:   NPC = PC + IMM;
            `NPC_JALR:   NPC = (PC + IMM) & ~32'h1;
            default:     NPC = PCPLUS4;
        endcase
    end
endmodule