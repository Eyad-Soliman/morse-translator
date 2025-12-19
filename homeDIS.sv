module homeDIS ( // Home scereen display
    input   logic       valid,
    input   logic [9:0] across, // 640
    input   logic [9:0] down, //480
    input   logic [1:0] stage_val,
    output  logic [5:0] rgb
);

// Weclome text display
parameter [9:0] welcomeUP = 32;
parameter [9:0] welcomeLOW = 96;

parameter [9:0] welcomeWIDTH = 36;
parameter [9:0] welcomeHEIGHT = 64;
parameter [9:0] welcomeROWS = 1;
parameter [9:0] welcomeCOLS = 17;

logic [4:0] welcomeARRx; // Columns in print
logic       welcomeARRy; // Rows in print
logic [5:0] welcomeHPIX;
logic [6:0] welcomeVPIX;
logic [4:0] welcomeADDR;
logic [7:0] welcomeASCII;
logic [7:0] welcome_ram [0:16];

logic welcomeAREA;
assign welcomeAREA = (down > welcomeUP) && (down < welcomeLOW) ? 1'b1 : 1'b0;

assign welcomeARRx = 5'(across / welcomeWIDTH);
assign welcomeARRy = (down > welcomeUP) && (down < welcomeLOW) ? 1'((down - welcomeUP) / welcomeHEIGHT) : 1'b0;
assign welcomeHPIX = 6'(across % welcomeWIDTH);
assign welcomeVPIX = (down > welcomeUP) && (down < welcomeLOW) ? 7'((down - welcomeUP) % welcomeHEIGHT) : 7'b0000000;
assign welcomeADDR = 5'(welcomeARRy * welcomeCOLS) + 5'(welcomeARRx);
assign welcomeASCII = (welcomeAREA && welcomeADDR < 17) ? welcome_ram[welcomeADDR] : 8'd32; 

// Mode text display
parameter [9:0] modeUP = 112;
parameter [9:0] modeLOW = 240;

parameter [9:0] modeWIDTH = 18;
parameter [9:0] modeHEIGHT = 32;
parameter [9:0] modeROWS = 4;
parameter [9:0] modeCOLS = 34;

logic [5:0] modeARRx; // Columns in print
logic [1:0] modeARRy; // Rows in print
logic [4:0] modeHPIX;
logic [4:0] modeVPIX;
logic [7:0] modeADDR;
logic [7:0] modeASCII;
logic [7:0] mode_ram [0:135];

logic modeAREA;
assign modeAREA = (down > modeUP) && (down < modeLOW) ? 1'b1 : 1'b0;

assign modeARRx = 6'(across / modeWIDTH);
assign modeARRy = (down > modeUP) && (down < modeLOW) ? 2'((down - modeUP) / modeHEIGHT) : 2'b00;
assign modeHPIX = 5'(across % modeWIDTH);
assign modeVPIX = (down > modeUP) && (down < modeLOW) ? 5'((down - modeLOW) % modeHEIGHT) : 5'b00000;
assign modeADDR = 8'(modeARRy * modeCOLS) + 8'(modeARRx);
assign modeASCII = (modeAREA && modeADDR < 136) ? mode_ram[modeADDR] : 8'd32;

// Key text display
parameter [9:0] margin = 10;
parameter [9:0] keyUP = 256;
parameter [9:0] keyLOW = 448;

parameter [9:0] keyWIDTH = 18;
parameter [9:0] keyHEIGHT = 32;
parameter [9:0] keyROWS = 6;
parameter [9:0] keyCOLS = 34;

logic [5:0] keyARRx; // Columns in print
logic [2:0] keyARRy; // Rows in print
logic [4:0] keyHPIX;
logic [4:0] keyVPIX;
logic [7:0] keyADDR;
logic [7:0] keyASCII;
logic [7:0] key_ram [0:203];

logic keyAREA;
assign keyAREA = ((across > margin) && (across < (640 - margin))) && (down > keyUP) && (down < keyLOW) ? 1'b1 : 1'b0;

assign keyARRx = ((across > margin)) ? 6'((across - margin) / keyWIDTH) : 6'b000000;
assign keyARRy = (down > keyUP) && (down < keyLOW) ? 3'((down - keyUP) / keyHEIGHT) : 3'b00;
assign keyHPIX = ((across > margin)) ? 5'((across - margin) % keyWIDTH) : 5'b00000;
assign keyVPIX = (down > keyUP) && (down < keyLOW) ? 5'((down - keyLOW) % keyHEIGHT) : 5'b00000;
assign keyADDR = 8'(keyARRy * keyCOLS) + 8'(keyARRx);
assign keyASCII = (keyAREA && keyADDR < 204) ? key_ram[keyADDR] : 8'd32; 

logic [5:0] welcomecharID;
findcharID welcomeLUT (
    .charASCII(welcomeASCII),
    .charID(welcomecharID)
); 

logic [5:0] modecharID;
findcharID modeLUT (
    .charASCII(modeASCII),
    .charID(modecharID)
);

logic [5:0] keycharID;
findcharID LUT (
    .charASCII(keyASCII),
    .charID(keycharID)
);

logic pixelON, wpixelON, mpixelON, kpixelON;
char_rom welcome_rom (
    .charID(welcomecharID),
    .row(welcomeVPIX[5:2]),
    .col(welcomeHPIX[5:2]),
    .pixel(wpixelON)
);

char_rom mode_rom (
    .charID(modecharID),
    .row(modeVPIX[4:1]),
    .col(modeHPIX[4:1]),
    .pixel(mpixelON)
);

char_rom key_rom (
    .charID(keycharID),
    .row(keyVPIX[4:1]),
    .col(keyHPIX[4:1]),
    .pixel(kpixelON)
);

assign pixelON = wpixelON || mpixelON || kpixelON;

initial begin
    integer i;
    for (i = 0; i < 17; i = i + 1) begin
        welcome_ram[i] = 8'd32;
    end

    for (i = 0; i < 136; i = i + 1) begin
        mode_ram[i] = 8'd32;
    end

    for (i = 0; i < 204; i = i + 1) begin
        key_ram[i] = 8'd32;
    end

    // Welcome text display
    welcome_ram[0] = 8'd32;    // space
    welcome_ram[1] = 8'd32;    // space
    welcome_ram[2] = 8'd32;    // space
    welcome_ram[3] = 8'd32;    // space
    welcome_ram[4] = 8'd32;    // space
    welcome_ram[5] = 8'd87;    // W
    welcome_ram[6] = 8'd69;    // E
    welcome_ram[7] = 8'd76;    // L
    welcome_ram[8] = 8'd67;    // C
    welcome_ram[9] = 8'd79;    // O
    welcome_ram[10] = 8'd77;   // M
    welcome_ram[11] = 8'd69;   // E
    welcome_ram[12] = 8'd32;   // space
    welcome_ram[13] = 8'd32;   // space
    welcome_ram[14] = 8'd32;   // space
    welcome_ram[15] = 8'd32;   // space
    welcome_ram[16] = 8'd32;   // space

    // Mode text display
    mode_ram[0] = 8'd32;    // space
    mode_ram[1] = 8'd32;    // space
    mode_ram[2] = 8'd32;    // space
    mode_ram[3] = 8'd32;    // space
    mode_ram[4] = 8'd80;    // P
    mode_ram[5] = 8'd82;    // R
    mode_ram[6] = 8'd69;    // E
    mode_ram[7] = 8'd83;    // S
    mode_ram[8] = 8'd83;    // S
    mode_ram[9] = 8'd32;    // space
    mode_ram[10] = 8'd49;   // 1
    mode_ram[11] = 8'd32;   // space
    mode_ram[12] = 8'd70;   // F
    mode_ram[13] = 8'd79;   // O
    mode_ram[14] = 8'd82;   // R
    mode_ram[15] = 8'd32;   // space
    mode_ram[16] = 8'd66;   // B
    mode_ram[17] = 8'd69;   // E
    mode_ram[18] = 8'd71;   // G
    mode_ram[19] = 8'd73;   // I
    mode_ram[20] = 8'd78;   // N
    mode_ram[21] = 8'd78;   // N
    mode_ram[22] = 8'd69;   // E
    mode_ram[23] = 8'd82;   // R
    mode_ram[24] = 8'd32;   // space
    mode_ram[25] = 8'd77;   // M
    mode_ram[26] = 8'd79;   // O
    mode_ram[27] = 8'd68;   // D
    mode_ram[28] = 8'd69;   // E
    mode_ram[29] = 8'd32;   // space
    mode_ram[30] = 8'd32;   // space
    mode_ram[31] = 8'd32;   // space
    mode_ram[32] = 8'd32;   // space
    mode_ram[33] = 8'd32;   // space
    
    mode_ram[34] = 8'd32; // space  
    mode_ram[35] = 8'd32; // space
    mode_ram[36] = 8'd32; // space
    mode_ram[37] = 8'd32; // space
    mode_ram[38] = 8'd32; // space
    mode_ram[39] = 8'd32; // space
    mode_ram[40] = 8'd32; // space
    mode_ram[41] = 8'd32; // space
    mode_ram[42] = 8'd32; // space
    mode_ram[43] = 8'd32; // space
    mode_ram[44] = 8'd77; // M
    mode_ram[45] = 8'd65; // A
    mode_ram[46] = 8'd78; // N
    mode_ram[47] = 8'd85; // U
    mode_ram[48] = 8'd65; // A
    mode_ram[49] = 8'd76; // L
    mode_ram[50] = 8'd32; // space
    mode_ram[51] = 8'd83; // S
    mode_ram[52] = 8'd80; // P
    mode_ram[53] = 8'd65; // A
    mode_ram[54] = 8'd67; // C
    mode_ram[55] = 8'd73; // I
    mode_ram[56] = 8'd78; // N
    mode_ram[57] = 8'd71; // G
    mode_ram[58] = 8'd32; // space
    mode_ram[59] = 8'd32; // space
    mode_ram[60] = 8'd32; // space
    mode_ram[61] = 8'd32; // space
    mode_ram[62] = 8'd32; // space
    mode_ram[63] = 8'd32; // space
    mode_ram[64] = 8'd32; // space
    mode_ram[65] = 8'd32; // space
    mode_ram[66] = 8'd32; // space
    mode_ram[67] = 8'd32; // space

    mode_ram[68] = 8'd32;   // space
    mode_ram[69] = 8'd32;   // space
    mode_ram[70] = 8'd32;   // space
    mode_ram[71] = 8'd32;   // space
    mode_ram[72] = 8'd32;   // space
    mode_ram[73] = 8'd80;   // P
    mode_ram[74] = 8'd82;   // R
    mode_ram[75] = 8'd69;   // E
    mode_ram[76] = 8'd83;   // S
    mode_ram[77] = 8'd83;   // S
    mode_ram[78] = 8'd32;   // space
    mode_ram[79] = 8'd50;   // 2
    mode_ram[80] = 8'd32;   // space
    mode_ram[81] = 8'd70;   // F
    mode_ram[82] = 8'd79;   // O
    mode_ram[83] = 8'd82;   // R
    mode_ram[84] = 8'd32;   // space
    mode_ram[85] = 8'd69;   // E
    mode_ram[86] = 8'd88;   // X
    mode_ram[87] = 8'd80;   // P
    mode_ram[88] = 8'd69;   // E
    mode_ram[89] = 8'd82;   // R
    mode_ram[90] = 8'd84;   // T
    mode_ram[91] = 8'd32;   // space
    mode_ram[92] = 8'd77;   // M
    mode_ram[93] = 8'd79;   // O
    mode_ram[94] = 8'd68;   // D
    mode_ram[95] = 8'd69;   // E
    mode_ram[96] = 8'd32;   // space
    mode_ram[97] = 8'd32;   // space
    mode_ram[98] = 8'd32;   // space
    mode_ram[99] = 8'd32;   // space
    mode_ram[100] = 8'd32;  // space
    mode_ram[101] = 8'd32;  // space

    mode_ram[102] = 8'd32; // space
    mode_ram[103] = 8'd32; // space
    mode_ram[104] = 8'd32; // space
    mode_ram[105] = 8'd32; // space
    mode_ram[106] = 8'd32; // space
    mode_ram[107] = 8'd32; // space
    mode_ram[108] = 8'd32; // space
    mode_ram[109] = 8'd32; // space
    mode_ram[110] = 8'd65; // A
    mode_ram[111] = 8'd85; // U
    mode_ram[112] = 8'd84; // T
    mode_ram[113] = 8'd79; // O
    mode_ram[114] = 8'd77; // M
    mode_ram[115] = 8'd65; // A
    mode_ram[116] = 8'd84; // T
    mode_ram[117] = 8'd73; // I
    mode_ram[118] = 8'd67; // C
    mode_ram[119] = 8'd32; // space
    mode_ram[120] = 8'd83; // S
    mode_ram[121] = 8'd80; // P
    mode_ram[122] = 8'd65; // A
    mode_ram[123] = 8'd67; // C
    mode_ram[124] = 8'd73; // I
    mode_ram[125] = 8'd78; // N
    mode_ram[126] = 8'd71; // G
    mode_ram[127] = 8'd32; // space
    mode_ram[128] = 8'd32; // space
    mode_ram[129] = 8'd32; // space
    mode_ram[130] = 8'd32; // space
    mode_ram[131] = 8'd32; // space
    mode_ram[132] = 8'd32; // space
    mode_ram[133] = 8'd32; // space
    mode_ram[134] = 8'd32; // space
    mode_ram[135] = 8'd32; // space

    // Key text bind
    key_ram[0] = 8'd32;    // space
    key_ram[1] = 8'd32;    // space
    key_ram[2] = 8'd32;    // space
    key_ram[3] = 8'd32;    // space
    key_ram[4] = 8'd32;    // space
    key_ram[5] = 8'd32;    // space
    key_ram[6] = 8'd32;    // space
    key_ram[7] = 8'd32;    // space
    key_ram[8] = 8'd32;    // space
    key_ram[9] = 8'd32;    // space
    key_ram[10] = 8'd32;   // space
    key_ram[11] = 8'd32;   // space
    key_ram[12] = 8'd32;   // space
    key_ram[13] = 8'd75;   // K
    key_ram[14] = 8'd69;   // E
    key_ram[15] = 8'd89;   // Y
    key_ram[16] = 8'd66;   // B
    key_ram[17] = 8'd73;   // I
    key_ram[18] = 8'd78;   // N
    key_ram[19] = 8'd68;   // D
    key_ram[20] = 8'd83;   // S
    key_ram[21] = 8'd32;   // space
    key_ram[22] = 8'd32;   // space
    key_ram[23] = 8'd32;   // space
    key_ram[24] = 8'd32;   // space
    key_ram[25] = 8'd32;   // space
    key_ram[26] = 8'd32;   // space
    key_ram[27] = 8'd32;   // space
    key_ram[28] = 8'd32;   // space
    key_ram[29] = 8'd32;   // space
    key_ram[30] = 8'd32;   // space
    key_ram[31] = 8'd32;   // space
    key_ram[32] = 8'd32;   // space
    key_ram[33] = 8'd32;   // space
    
    key_ram[34] = 8'd32; // space  
    key_ram[35] = 8'd83; // S
    key_ram[36] = 8'd80; // P
    key_ram[37] = 8'd65; // A
    key_ram[38] = 8'd67; // C
    key_ram[39] = 8'd69; // E
    key_ram[40] = 8'd66; // B
    key_ram[41] = 8'd65; // A
    key_ram[42] = 8'd82; // R
    key_ram[43] = 8'd32; // space
    key_ram[44] = 8'd32; // space
    key_ram[45] = 8'd32; // space
    key_ram[46] = 8'd32; // space
    key_ram[47] = 8'd32; // space
    key_ram[48] = 8'd32; // space
    key_ram[49] = 8'd32; // space
    key_ram[50] = 8'd32; // space
    key_ram[51] = 8'd32; // space
    key_ram[52] = 8'd32; // space
    key_ram[53] = 8'd32; // space
    key_ram[54] = 8'd32; // space
    key_ram[55] = 8'd69; // E
    key_ram[56] = 8'd78; // N
    key_ram[57] = 8'd84; // T
    key_ram[58] = 8'd69; // E
    key_ram[59] = 8'd82; // R
    key_ram[60] = 8'd83; // S
    key_ram[61] = 8'd32; // space
    key_ram[62] = 8'd77; // M
    key_ram[63] = 8'd79; // O
    key_ram[64] = 8'd82; // R
    key_ram[65] = 8'd83; // S
    key_ram[66] = 8'd69; // E
    key_ram[67] = 8'd32; // space

    key_ram[68] = 8'd32;   // space
    key_ram[69] = 8'd69;   // E
    key_ram[70] = 8'd78;   // N
    key_ram[71] = 8'd84;   // T
    key_ram[72] = 8'd69;   // E
    key_ram[73] = 8'd82;   // R
    key_ram[74] = 8'd32;   // space
    key_ram[75] = 8'd32;   // space
    key_ram[76] = 8'd32;   // space
    key_ram[77] = 8'd32;   // space
    key_ram[78] = 8'd32;   // space
    key_ram[79] = 8'd32;   // space
    key_ram[80] = 8'd32;   // space
    key_ram[81] = 8'd32;   // space
    key_ram[82] = 8'd32;   // space
    key_ram[83] = 8'd32;   // space
    key_ram[84] = 8'd83;   // S
    key_ram[85] = 8'd80;   // P
    key_ram[86] = 8'd65;   // A
    key_ram[87] = 8'd67;   // C
    key_ram[88] = 8'd69;   // E
    key_ram[89] = 8'd32;   // space
    key_ram[90] = 8'd79;   // O
    key_ram[91] = 8'd78;   // N
    key_ram[92] = 8'd32;   // space
    key_ram[93] = 8'd66;   // B
    key_ram[94] = 8'd69;   // E
    key_ram[95] = 8'd71;   // G
    key_ram[96] = 8'd73;   // I
    key_ram[97] = 8'd78;   // N
    key_ram[98] = 8'd78;   // N
    key_ram[99] = 8'd69;   // E
    key_ram[100] = 8'd82;   // R
    key_ram[101] = 8'd32;  // space

    key_ram[102] = 8'd32; // space
    key_ram[103] = 8'd82; // R
    key_ram[104] = 8'd32; // space
    key_ram[105] = 8'd32; // space
    key_ram[106] = 8'd32; // space
    key_ram[107] = 8'd32; // space
    key_ram[108] = 8'd32; // space
    key_ram[109] = 8'd32; // space
    key_ram[110] = 8'd32; // space
    key_ram[111] = 8'd32; // space
    key_ram[112] = 8'd32; // space
    key_ram[113] = 8'd32; // space
    key_ram[114] = 8'd32; // space
    key_ram[115] = 8'd32; // space
    key_ram[116] = 8'd32; // space
    key_ram[117] = 8'd32; // space
    key_ram[118] = 8'd32; // space
    key_ram[119] = 8'd32; // space
    key_ram[120] = 8'd32; // space
    key_ram[121] = 8'd32; // space
    key_ram[122] = 8'd32; // space
    key_ram[123] = 8'd32; // space
    key_ram[124] = 8'd82; // R
    key_ram[125] = 8'd69; // E
    key_ram[126] = 8'd83; // S
    key_ram[127] = 8'd69; // E
    key_ram[128] = 8'd84; // T
    key_ram[129] = 8'd83; // S
    key_ram[130] = 8'd32; // space
    key_ram[131] = 8'd76; // L
    key_ram[132] = 8'd73; // I
    key_ram[133] = 8'd78; // N
    key_ram[134] = 8'd69; // E
    key_ram[135] = 8'd32; // space

    key_ram[136] = 8'd32; // space
    key_ram[137] = 8'd66; // B
    key_ram[138] = 8'd65; // A
    key_ram[139] = 8'd67; // C
    key_ram[140] = 8'd75; // K
    key_ram[141] = 8'd83; // S
    key_ram[142] = 8'd80; // P
    key_ram[143] = 8'd65; // A
    key_ram[144] = 8'd67; // C
    key_ram[145] = 8'd69; // E
    key_ram[146] = 8'd32; // space
    key_ram[147] = 8'd32; // space
    key_ram[148] = 8'd32; // space
    key_ram[149] = 8'd32; // space
    key_ram[150] = 8'd32; // space
    key_ram[151] = 8'd32; // space
    key_ram[152] = 8'd32; // space
    key_ram[153] = 8'd68; // D
    key_ram[154] = 8'd69; // E
    key_ram[155] = 8'd76; // L
    key_ram[156] = 8'd69; // E
    key_ram[157] = 8'd84; // T
    key_ram[158] = 8'd69; // E
    key_ram[159] = 8'd83; // S
    key_ram[160] = 8'd32; // space
    key_ram[161] = 8'd65; // A
    key_ram[162] = 8'd32; // space
    key_ram[163] = 8'd76; // L
    key_ram[164] = 8'd69; // E
    key_ram[165] = 8'd84; // T
    key_ram[166] = 8'd84; // T
    key_ram[167] = 8'd69; // E
    key_ram[168] = 8'd82; // R
    key_ram[169] = 8'd32; // space

    key_ram[170] = 8'd32;  // space
    key_ram[171] = 8'd69;  // E
    key_ram[172] = 8'd83;  // S
    key_ram[173] = 8'd67;  // C
    key_ram[174] = 8'd65;  // A
    key_ram[175] = 8'd80;  // P
    key_ram[176] = 8'd69;  // E
    key_ram[177] = 8'd32;  // space
    key_ram[178] = 8'd32;  // space
    key_ram[179] = 8'd32;  // space
    key_ram[180] = 8'd32;  // space
    key_ram[181] = 8'd32;  // space
    key_ram[182] = 8'd32;  // space
    key_ram[183] = 8'd32;  // space
    key_ram[184] = 8'd32;  // space
    key_ram[185] = 8'd32;  // space
    key_ram[186] = 8'd32;  // space
    key_ram[187] = 8'd32;  // space
    key_ram[188] = 8'd32;  // space
    key_ram[189] = 8'd32;  // space
    key_ram[190] = 8'd32;  // space
    key_ram[191] = 8'd82;  // R
    key_ram[192] = 8'd69;  // E
    key_ram[193] = 8'd84;  // T
    key_ram[194] = 8'd85;  // U
    key_ram[195] = 8'd82;  // R
    key_ram[196] = 8'd78;  // N
    key_ram[197] = 8'd83;  // S
    key_ram[198] = 8'd32;  // space
    key_ram[199] = 8'd72;  // H
    key_ram[200] = 8'd79;  // O
    key_ram[201] = 8'd77;  // M
    key_ram[202] = 8'd69;  // E
    key_ram[203] = 8'd32;  // space
end

logic isHOME = (stage_val == 2'b00) ? 1'b1 : 1'b0; 

always_comb begin
    if (valid == 1'b0) begin
        rgb = 6'b000000;
    end else if (valid && (welcomeAREA || modeAREA || keyAREA) && pixelON && isHOME) begin
        rgb = 6'b111111;
    end else begin 
        rgb = 6'b000000;
    end
end




endmodule
