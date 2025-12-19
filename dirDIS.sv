module dirDIS (
    input   logic       clk,
    input   logic       valid,
    input   logic [9:0] across, // 640
    input   logic [9:0] down, //480
    output  logic [5:0] rgb,
    input logic [1:0] stage_val
);

parameter [9:0] upper = 32;
parameter [9:0] lower = 64;

parameter [9:0] charWIDTH = 18;
parameter [9:0] charHEIGHT = 32;
parameter [9:0] numROWS = 1;
parameter [9:0] numCOLS = 34;

logic [5:0] ARRx; // Columns in print
logic       ARRy; // Rows in print
logic [4:0] charHPIX;
logic [4:0] charVPIX;
logic [5:0] textADDR;
logic [7:0] charASCII;
logic [7:0] text_ram [0:33];

logic dirAREA;
assign dirAREA = (down > upper) && (down < lower) ? 1'b1 : 1'b0;
assign ARRx = 6'(across / charWIDTH);
assign ARRy = (down > upper) && (down < lower) ? 1'((down - upper) / charHEIGHT) : 1'b0;
assign charHPIX = 5'(across % charWIDTH);
assign charVPIX = (down > upper) && (down < lower) ? 5'((down - upper) % charHEIGHT) : 5'b00000;

assign textADDR = 6'(ARRy * numCOLS) + 6'(ARRx);
assign charASCII = (dirAREA && textADDR < 34) ? text_ram[textADDR] : 8'd32; 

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

always_comb begin
    // default case to all spaces
    integer i;
    for (i = 0; i < 34; i = i + 1) begin
        text_ram[i] = 8'd32;
    end

    if (stage_val == 2'b01) begin
        text_ram[0] = 8'd32; // space
        text_ram[1] = 8'd67; // C   
        text_ram[2] = 8'd85; // U
        text_ram[3] = 8'd82; // R  
        text_ram[4] = 8'd82; // R  
        text_ram[5] = 8'd69; // E
        text_ram[6] = 8'd78; // N
        text_ram[7] = 8'd84; // T 
        text_ram[8] = 8'd76; // L 
        text_ram[9] = 8'd89; // Y
        text_ram[10] = 8'd32; // space
        text_ram[11] = 8'd73; // I
        text_ram[12] = 8'd78; // N
        text_ram[13] = 8'd32; // space
        text_ram[14] = 8'd77; // M
        text_ram[15] = 8'd79; // O
        text_ram[16] = 8'd68; // D
        text_ram[17] = 8'd69; // E
        text_ram[18] = 8'd32; // space
        text_ram[19] = 8'd49; // 1
        text_ram[20] = 8'd32; // space
        text_ram[21] = 8'd66; // B
        text_ram[22] = 8'd69; // E
        text_ram[23] = 8'd71; // G
        text_ram[24] = 8'd73; // I
        text_ram[25] = 8'd78; // N
        text_ram[26] = 8'd78; // N
        text_ram[27] = 8'd69; // E
        text_ram[28] = 8'd82; // R
        text_ram[29] = 8'd32; // space
        text_ram[30] = 8'd32; // space
        text_ram[31] = 8'd32; // space
        text_ram[32] = 8'd32; // space
        text_ram[33] = 8'd32; // space
    end else if (stage_val == 2'b10) begin
        text_ram[0] = 8'd32; // space
        text_ram[1] = 8'd67; // C   
        text_ram[2] = 8'd85;  // U
        text_ram[3] = 8'd82; // R  
        text_ram[4] = 8'd82; // R  
        text_ram[5] = 8'd69; // E
        text_ram[6] = 8'd78; // N
        text_ram[7] = 8'd84; // T 
        text_ram[8] = 8'd76; // L 
        text_ram[9] = 8'd89; // Y
        text_ram[10] = 8'd32; // space
        text_ram[11] = 8'd73; // I
        text_ram[12] = 8'd78; // N
        text_ram[13] = 8'd32; // space
        text_ram[14] = 8'd77; // M
        text_ram[15] = 8'd79; // O
        text_ram[16] = 8'd68; // D
        text_ram[17] = 8'd69; // E
        text_ram[18] = 8'd32; // space
        text_ram[19] = 8'd50; // 2
        text_ram[20] = 8'd32; // space
        text_ram[21] = 8'd69; // E
        text_ram[22] = 8'd88; // X
        text_ram[23] = 8'd80; // P
        text_ram[24] = 8'd69; // E
        text_ram[25] = 8'd82; // R
        text_ram[26] = 8'd84; // T
        text_ram[27] = 8'd32; // space
        text_ram[28] = 8'd32; // space
        text_ram[29] = 8'd32; // space
        text_ram[30] = 8'd32; // space
        text_ram[31] = 8'd32; // space
        text_ram[32] = 8'd32; // space
        text_ram[33] = 8'd32; // space
    end
end


always_comb begin
    if (valid == 1'b0) begin
        rgb = 6'b000000;
    end else if (stage_val != 2'b00) begin
        if (valid && dirAREA && pixelON) begin
            rgb = 6'b111111;
        end else begin 
            rgb = 6'b000000;
        end
    end
    else rgb = 6'b000000;
end

endmodule