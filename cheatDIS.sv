module cheatDIS ( //Cheat sheet display
    // input   logic       clk,
    input   logic       valid,
    input   logic [9:0] across, // 640
    input   logic [9:0] down, //480
    output  logic [5:0] rgb,
    input logic [1:0] stage_val
);

parameter [9:0] margin = 14;
parameter [9:0] lower = 270;

parameter [9:0] charWIDTH = 18;
parameter [9:0] charHEIGHT = 32;
parameter [9:0] numROWS = 6;
parameter [9:0] numCOLS = 34;

logic [5:0] cheatARRx; // Columns in print
logic [2:0] cheatARRy; // Rows in print
logic [4:0] charHPIX;
logic [4:0] charVPIX;
logic [7:0] textADDR;
logic [7:0] charASCII;
logic [7:0] text_ram [0:203];

logic cheatAREA;
assign cheatAREA = ((across > margin) && (across < (640 - margin))) && (down > lower) ? 1'b1 : 1'b0;

assign cheatARRx = ((across > margin)) ? 6'((across - margin) / charWIDTH) : 6'b000000;
assign cheatARRy = ((down > lower)) ? 3'((down - lower) / charHEIGHT) : 3'b000;
assign charHPIX = ((across > margin)) ? 5'((across - margin) % charWIDTH) : 5'b00000;
assign charVPIX = ((down > lower)) ? 5'((down - lower) % charHEIGHT) : 5'b00000;
assign textADDR = 8'(cheatARRy * numCOLS) + 8'(cheatARRx);
assign charASCII = (cheatAREA && textADDR < 204) ? text_ram[textADDR] : 8'd32; 

logic [5:0] charID;
findcharID LUT (
    .charASCII(charASCII),
    .charID(charID)
); 

logic pixelON;
char_rom rom (
    .charID(charID),
    .row(charVPIX[4:1]),
    .col(charHPIX[4:1]),
    .pixel(pixelON)
);

initial begin
    integer i;
    for (i = 0; i < 204; i = i + 1) begin
        text_ram[i] = 8'd32;
    end

    text_ram[0] = 8'd32;   // space
    text_ram[1] = 8'd65;    // A
    text_ram[2] = 8'd46;    // .
    text_ram[3] = 8'd45;    // -
    text_ram[4] = 8'd32;    // space
    text_ram[5] = 8'd32;    // space
    text_ram[6] = 8'd71;    // G
    text_ram[7] = 8'd45;    // -
    text_ram[8] = 8'd45;    // -
    text_ram[9] = 8'd46;    // .
    text_ram[10] = 8'd32;    // space
    text_ram[11] = 8'd77;   // M
    text_ram[12] = 8'd45;   // -
    text_ram[13] = 8'd45;   // -
    text_ram[14] = 8'd32;   // space
    text_ram[15] = 8'd32;   // space
    text_ram[16] = 8'd83;   // S
    text_ram[17] = 8'd46;   // .
    text_ram[18] = 8'd46;   // .
    text_ram[19] = 8'd46;   // .
    text_ram[20] = 8'd32;   // space
    text_ram[21] = 8'd89;   // Y
    text_ram[22] = 8'd45;   // -
    text_ram[23] = 8'd46;   // .
    text_ram[24] = 8'd45;   // -
    text_ram[25] = 8'd45;   // -
    text_ram[26] = 8'd32;   // space
    text_ram[27] = 8'd52;   // 4
    text_ram[28] = 8'd46;   // .
    text_ram[29] = 8'd46;   // .
    text_ram[30] = 8'd46;   // .
    text_ram[31] = 8'd46;   // .
    text_ram[32] = 8'd45;   // -
    text_ram[33] = 8'd32;   // space
    
    text_ram[34] = 8'd32; // space  
    text_ram[35] = 8'd66; // B
    text_ram[36] = 8'd45; // -
    text_ram[37] = 8'd46; // .
    text_ram[38] = 8'd46; // .
    text_ram[39] = 8'd46; // .
    text_ram[40] = 8'd72; // H
    text_ram[41] = 8'd46; // .
    text_ram[42] = 8'd46; // .
    text_ram[43] = 8'd46; // .
    text_ram[44] = 8'd46; // .
    text_ram[45] = 8'd78; // N
    text_ram[46] = 8'd45; // -
    text_ram[47] = 8'd46; // .
    text_ram[48] = 8'd32; // space
    text_ram[49] = 8'd32; // space
    text_ram[50] = 8'd84; // T
    text_ram[51] = 8'd45; // -
    text_ram[52] = 8'd32; // space
    text_ram[53] = 8'd32; // space
    text_ram[54] = 8'd32; // space
    text_ram[55] = 8'd90; // Z
    text_ram[56] = 8'd45; // -
    text_ram[57] = 8'd45; // -
    text_ram[58] = 8'd46; // .
    text_ram[59] = 8'd46; // .
    text_ram[60] = 8'd32; // space
    text_ram[61] = 8'd53; // 5
    text_ram[62] = 8'd46; // .
    text_ram[63] = 8'd46; // .
    text_ram[64] = 8'd46; // .
    text_ram[65] = 8'd46; // .
    text_ram[66] = 8'd46; // .
    text_ram[67] = 8'd32; // space

    text_ram[68] = 8'd32;  // space
    text_ram[69] = 8'd67;   // C
    text_ram[70] = 8'd45;   // -
    text_ram[71] = 8'd46;   // .
    text_ram[72] = 8'd45;   // -
    text_ram[73] = 8'd46;   // .
    text_ram[74] = 8'd73;   // I
    text_ram[75] = 8'd46;   // .
    text_ram[76] = 8'd46;   // .
    text_ram[77] = 8'd32;   // space
    text_ram[78] = 8'd32;   // space
    text_ram[79] = 8'd79;   // O
    text_ram[80] = 8'd45;   // -
    text_ram[81] = 8'd45;   // -
    text_ram[82] = 8'd45;   // -
    text_ram[83] = 8'd32;   // space
    text_ram[84] = 8'd85;   // U
    text_ram[85] = 8'd46;   // .
    text_ram[86] = 8'd46;   // .
    text_ram[87] = 8'd45;   // -
    text_ram[88] = 8'd32;   // space
    text_ram[89] = 8'd48;   // 0
    text_ram[90] = 8'd45;   // -
    text_ram[91] = 8'd45;   // -
    text_ram[92] = 8'd45;   // -
    text_ram[93] = 8'd45;   // -
    text_ram[94] = 8'd45;   // -
    text_ram[95] = 8'd54;   // 6
    text_ram[96] = 8'd45;   // -
    text_ram[97] = 8'd46;   // .
    text_ram[98] = 8'd46;   // .
    text_ram[99] = 8'd46;   // .
    text_ram[100] = 8'd46;   // .
    text_ram[101] = 8'd32;  // space

    text_ram[102] = 8'd32; // space
    text_ram[103] = 8'd68; // D
    text_ram[104] = 8'd45; // -
    text_ram[105] = 8'd46; // .
    text_ram[106] = 8'd46; // .
    text_ram[107] = 8'd32; // space
    text_ram[108] = 8'd74; // J
    text_ram[109] = 8'd46; // .
    text_ram[110] = 8'd45; // -
    text_ram[111] = 8'd45; // -
    text_ram[112] = 8'd45; // -
    text_ram[113] = 8'd80; // P
    text_ram[114] = 8'd46; // .
    text_ram[115] = 8'd45; // -
    text_ram[116] = 8'd45; // -
    text_ram[117] = 8'd46; // .
    text_ram[118] = 8'd86; // V
    text_ram[119] = 8'd46; // .
    text_ram[120] = 8'd46; // .
    text_ram[121] = 8'd46; // .
    text_ram[122] = 8'd45; // -
    text_ram[123] = 8'd49; // 1
    text_ram[124] = 8'd46; // .
    text_ram[125] = 8'd45; // -
    text_ram[126] = 8'd45; // -
    text_ram[127] = 8'd45; // -
    text_ram[128] = 8'd45; // -
    text_ram[129] = 8'd55; // 7
    text_ram[130] = 8'd45; // -
    text_ram[131] = 8'd45; // -
    text_ram[132] = 8'd46; // .
    text_ram[133] = 8'd46; // .
    text_ram[134] = 8'd46; // .
    text_ram[135] = 8'd32; // space

    text_ram[136] = 8'd32; // space
    text_ram[137] = 8'd69; // E
    text_ram[138] = 8'd46; // .
    text_ram[139] = 8'd32; // space
    text_ram[140] = 8'd32; // space
    text_ram[141] = 8'd32; // space
    text_ram[142] = 8'd75; // K
    text_ram[143] = 8'd45; // -
    text_ram[144] = 8'd46; // .
    text_ram[145] = 8'd45; // -
    text_ram[146] = 8'd32; // space
    text_ram[147] = 8'd81; // Q
    text_ram[148] = 8'd45; // -
    text_ram[149] = 8'd45; // -
    text_ram[150] = 8'd46; // .
    text_ram[151] = 8'd45; // -
    text_ram[152] = 8'd87; // W
    text_ram[153] = 8'd46; // .
    text_ram[154] = 8'd45; // -
    text_ram[155] = 8'd45; // -
    text_ram[156] = 8'd32; // space
    text_ram[157] = 8'd50; // 2
    text_ram[158] = 8'd46; // .
    text_ram[159] = 8'd46; // .
    text_ram[160] = 8'd45; // -
    text_ram[161] = 8'd45; // -
    text_ram[162] = 8'd45; // -
    text_ram[163] = 8'd56; // 8
    text_ram[164] = 8'd45; // -
    text_ram[165] = 8'd45; // -
    text_ram[166] = 8'd45; // -
    text_ram[167] = 8'd46; // .
    text_ram[168] = 8'd46; // .
    text_ram[169] = 8'd32; // space

    text_ram[170] = 8'd32;  // space
    text_ram[171] = 8'd70;  // F
    text_ram[172] = 8'd46;  // .
    text_ram[173] = 8'd46;  // .
    text_ram[174] = 8'd45;  // -
    text_ram[175] = 8'd46;  // .
    text_ram[176] = 8'd76;  // L
    text_ram[177] = 8'd46;  // .
    text_ram[178] = 8'd45;  // -
    text_ram[179] = 8'd46;  // .
    text_ram[180] = 8'd46;  // .
    text_ram[181] = 8'd82;  // R
    text_ram[182] = 8'd46;  // .
    text_ram[183] = 8'd45;  // -
    text_ram[184] = 8'd46;  // .
    text_ram[185] = 8'd32;  // space
    text_ram[186] = 8'd88;  // X
    text_ram[187] = 8'd45;  // -
    text_ram[188] = 8'd46;  // .
    text_ram[189] = 8'd46;  // .
    text_ram[190] = 8'd45;  // -
    text_ram[191] = 8'd51;  // 3
    text_ram[192] = 8'd46;  // .
    text_ram[193] = 8'd46;  // .
    text_ram[194] = 8'd46;  // .
    text_ram[195] = 8'd45;  // -
    text_ram[196] = 8'd45;  // -
    text_ram[197] = 8'd57;  // 9
    text_ram[198] = 8'd45;  // -
    text_ram[199] = 8'd45;  // -
    text_ram[200] = 8'd45;  // -
    text_ram[201] = 8'd45;  // -
    text_ram[202] = 8'd46;  // .
    text_ram[203] = 8'd32;  // space
end

always_comb begin
    if (valid == 1'b0) begin
        rgb = 6'b000000;
    end else if (stage_val != 2'b0) begin
        if (valid && cheatAREA && pixelON) begin
            rgb = 6'b111111;
            if (charID == 36) begin
                rgb = 6'b001100;
            end else if (charID == 37) begin
                rgb = 6'b111000;
            end else begin
                rgb = 6'b111111;
            end
        end else begin 
            rgb = 6'b000000;
        end
    end
    else rgb = 6'b000000;
end

endmodule