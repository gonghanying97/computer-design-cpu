`include "ctrl_encode_def.v"

module EXT( 
    input	[11:0]			iimm, //instr[31:20], 12 bits (I-type)
    input	[11:0]			simm, //instr[31:25, 11:7], 12 bits (S-type)
    input	[19:0]			uimm, // U-type
    input	[5:0]			EXTOp,
    output	reg [31:0] 	    immout
    );

// B-type立即数：通过simm重构（因为B-type使用相同位域但重新排列）
wire [11:0] bimm;
assign bimm = {simm[11],          // imm[12]
               simm[10:5],        // imm[10:5]  
               simm[4:1],         // imm[4:1]
               simm[0]};          // imm[11] ← 修正：添加这一位

// 更准确的做法：需要完整的instr[31:0]
// 如果无法增加instr端口，建议在顶层EXT实例化时传入组合好的bimm

always @(*)
    case (EXTOp)
        `EXT_CTRL_ITYPE:    immout <= {{20{iimm[11]}}, iimm[11:0]};
        `EXT_CTRL_STYPE:    immout <= {{20{simm[11]}}, simm[11:0]};
        `EXT_CTRL_BTYPE:    immout <= {{20{bimm[11]}}, bimm[11:0]};
        `EXT_CTRL_UTYPE:    immout <= {uimm[19:0], 12'b0};
        `EXT_CTRL_JTYPE:    immout <= 32'b0;
        default:            immout <= 32'b0;
    endcase

endmodule