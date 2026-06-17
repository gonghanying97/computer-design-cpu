`timescale 1ns/1ps

// NPC control signal
`define NPC_PLUS4   5'b00000
`define NPC_BRANCH  5'b00001  // BEQ分支跳转使用该NPC控制信号
`define NPC_JUMP    5'b00010
`define NPC_JALR    5'b00100
`define NPC_SEPC    5'b01000
`define NPC_SEPC_PLUS4 5'b10000

// ALU control signal（原有基础ALU操作，保留）
`define ALU_NOP   3'b000 
`define ALU_ADD   3'b001
`define ALU_SUB   3'b010 
`define ALU_AND   3'b011
`define ALU_OR    3'b100

//EXT CTRL itype, stype, btype, utype, jtype
`define EXT_CTRL_ITYPE_SHAMT 6'b100000
`define EXT_CTRL_ITYPE	    6'b010000
`define EXT_CTRL_STYPE	    6'b001000
`define EXT_CTRL_BTYPE	    6'b000100  // BEQ指令的立即数扩展类型
`define EXT_CTRL_UTYPE	    6'b000010
`define EXT_CTRL_JTYPE	    6'b000001

`define WDSel_FromALU 2'b00
`define WDSel_FromMEM 2'b01
`define WDSel_FromPC 2'b10

// ALUOp 扩展（核心新增/补充）
`define ALUOp_nop     5'b00000
`define ALUOp_lui     5'b00001
`define ALUOp_auipc   5'b00010
`define ALUOp_add     5'b00011
`define ALUOp_sub     5'b00100
`define ALUOp_beq     5'b00111  // 新增：BEQ指令的ALUOp编码（替换原ALUOp_bge，避免冲突）
`define ALUOp_bne     5'b00101
`define ALUOp_blt     5'b00110
`define ALUOp_bge     5'b01000  // 原有编码后移，避免冲突
`define ALUOp_bltu    5'b01001
`define ALUOp_bgeu    5'b01010
`define ALUOp_slt     5'b01011
`define ALUOp_sltu    5'b01100
`define ALUOp_xor     5'b01101
`define ALUOp_or      5'b01110
`define ALUOp_and     5'b01111
`define ALUOp_sll     5'b10000  // 新增：SLL指令的ALUOp编码
`define ALUOp_srl     5'b10001  // 原有编码后移
`define ALUOp_sra     5'b10010  // 原有编码后移

// 新增：指令opcode和funct3宏定义（BEQ/SLL专用）
`define OPCODE_R_TYPE  7'b0110011  // R-type指令（SLL属于此类）
`define OPCODE_B_TYPE  7'b1100011  // B-type分支指令（BEQ属于此类）
`define FUNCT3_BEQ     3'b000      // BEQ指令的funct3编码
`define FUNCT3_SLL     3'b001      // SLL指令的funct3编码
`define FUNCT7_SLL     7'b0000000  // SLL指令的funct7编码（R-type固定）

`define dm_word 3'b000
`define dm_halfword 3'b001
`define dm_halfword_unsigned 3'b010
`define dm_byte 3'b011
`define dm_byte_unsigned 3'b100