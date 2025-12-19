module barDIS (
    input   logic       press,
    input   logic       clk,
    input   logic       valid,
    input   logic [9:0] across, // 640
    input   logic [9:0] down, //480
    input   logic [31:0] pause_counter,
    input   logic [31:0] press_counter,
    output  logic [5:0] rgb,
    input   logic [1:0] stage_val
);

parameter fieldWIDTH = 604;
parameter fieldHIEGHT = 64;
parameter bar_unit_length = 122;
parameter time_unit_length = 120; // in ms
//360 ms threshhold

logic [9:0] press_length;
logic [9:0] pause_length;
logic topBAR, bottomBAR, leftBAR, rightBAR, pressingBAR, dashBAR, splitBAR, pausingBAR, dash1BAR;
assign topBAR = (down > 64) && (down < 66) && (across > 18) && (across < fieldWIDTH) ? 1'b1 : 1'b0;
assign bottomBAR = (down > 98) && (down < 100) && (across > 18) && (across < fieldWIDTH) ? 1'b1 : 1'b0;
assign leftBAR = (across > 18) && (across < 20) && (down > 64) && (down < 100) ? 1'b1 : 1'b0;
assign rightBAR = (across > 604 - 2) && (across < fieldWIDTH) && (down > 64) && (down < 100) ? 1'b1 : 1'b0;
assign dashBAR = (across > bar_unit_length + 5) && (across < bar_unit_length + 7) && (down > 64) && (down < 82) ? 1'b1 : 1'b0;
assign dash1BAR = (across > 2*bar_unit_length-31) && (across < 2*bar_unit_length-29) && (down > 82) && (down < 100) ? 1'b1 : 1'b0;
assign splitBAR = (down > 80) && (down < 82) && (across > 18) && (across < fieldWIDTH) ? 1'b1 : 1'b0;

// Divide press_counter down to 10-bit value
assign press_length = press_counter[25:16];
assign pause_length = pause_counter[25:16];

always_comb begin    
    if (valid == 1'b0) begin
        rgb = 6'b000000;
    end else if (stage_val != 2'b0) begin
        if (topBAR || bottomBAR || leftBAR || rightBAR || splitBAR || pressingBAR || dashBAR || pausingBAR || dash1BAR) begin
            rgb = 6'b111111;
            if (pressingBAR) begin
                if(press_length < bar_unit_length + 5) begin
                    rgb = 6'b001100; // green
                end else begin
                    rgb = 6'b111000; // orange
                end
            end
            if (dashBAR) begin
                rgb = 6'b111000;
            end
        end else rgb = 6'b000000;

        if (miniAREA && pixelON) begin
            rgb = 6'b111111;
        end
    end else rgb = 6'b000000;
    
end

assign pressingBAR = (down > 66) && (down < 80) && (across > 18) && (across < press_length) && (across < fieldWIDTH) ? 1'b1 : 1'b0;
assign pausingBAR = (down > 82) && (down < 98) && (across > 18) && (across < pause_length) && (across < fieldWIDTH) ? 1'b1 : 1'b0;

parameter [9:0] upper = 65;
parameter [9:0] lower = 81;
parameter [9:0] margin = 64;

parameter [9:0] charWIDTH = 9;
parameter [9:0] charHEIGHT = 16;
parameter [9:0] numROWS = 1;
parameter [9:0] numCOLS = 71;

logic [6:0] ARRx; // Columns in print
logic       ARRy; // Rows in print
logic [3:0] charHPIX;
logic [3:0] charVPIX;
logic [6:0] textADDR;
logic [7:0] charASCII;
logic [7:0] text_ram [0:70];

logic miniAREA;
assign miniAREA = (down > upper) && (down < lower) && (across < (640 - margin)) ? 1'b1 : 1'b0;

assign ARRx = 7'(across / charWIDTH);
assign ARRy = (down > upper) && (down < lower) ? 1'((down - upper) / charHEIGHT) : 1'b0;
assign charHPIX = 4'(across % charWIDTH);
assign charVPIX = (down > upper) && (down < lower) ? 4'((down - upper) % charHEIGHT) : 4'b0000;
assign textADDR = 7'(ARRy * numCOLS) + 7'(ARRx);
assign charASCII = (miniAREA && textADDR < 71) ? text_ram[textADDR] : 8'd32; 

logic [5:0] charID;
findcharID LUT (
    .charASCII(charASCII),
    .charID(charID)
); 

logic pixelON;
char_rom rom (
    .charID(charID),
    .row(charVPIX[3:0]),
    .col(charHPIX[3:0]),
    .pixel(pixelON)
);

initial begin
    integer i;
    for (i = 0; i < 204; i = i + 1) begin
        text_ram[i] = 8'd32;
    end

    text_ram[0] = 8'd32;    // space
    text_ram[1] = 8'd32;    // space
    text_ram[2] = 8'd32;    // space
    text_ram[3] = 8'd68;    // D
    text_ram[4] = 8'd79;    // O
    text_ram[5] = 8'd84;    // T
    text_ram[6] = 8'd32;    // space
    text_ram[7] = 8'd32;     
    text_ram[8] = 8'd32;     
    text_ram[9] = 8'd32;     
    text_ram[10] = 8'd32;    
    text_ram[11] = 8'd32;   
    text_ram[12] = 8'd32;    
    text_ram[13] = 8'd32;    
    text_ram[14] = 8'd32;    
    text_ram[15] = 8'd32;   
    text_ram[16] = 8'd68;   // D
    text_ram[17] = 8'd65;   // A
    text_ram[18] = 8'd83;   // S
    text_ram[19] = 8'd72;   // H
    text_ram[20] = 8'd32;   
    text_ram[21] = 8'd32;  
    text_ram[22] = 8'd32;    
    text_ram[23] = 8'd32;    
    text_ram[24] = 8'd32;    
    text_ram[25] = 8'd32;    
    text_ram[26] = 8'd32;   
    text_ram[27] = 8'd32;  
    text_ram[28] = 8'd32;    
    text_ram[29] = 8'd32;    
    text_ram[30] = 8'd32;    
    text_ram[31] = 8'd32;    
    text_ram[32] = 8'd32;    
    text_ram[33] = 8'd32;   
    text_ram[34] = 8'd32;   
    text_ram[35] = 8'd32; 
    text_ram[36] = 8'd32;  
    text_ram[37] = 8'd32;  
    text_ram[38] = 8'd32;  
    text_ram[39] = 8'd32;  
    text_ram[40] = 8'd32; 
    text_ram[41] = 8'd32;  
    text_ram[42] = 8'd32;  
    text_ram[43] = 8'd32;  
    text_ram[44] = 8'd32;  
    text_ram[32] = 8'd32; 
    text_ram[32] = 8'd32;  
    text_ram[47] = 8'd32;  
    text_ram[48] = 8'd32; 
    text_ram[49] = 8'd32; 
    text_ram[50] = 8'd32; 
    text_ram[51] = 8'd32;  
    text_ram[52] = 8'd32; 
    text_ram[53] = 8'd32; 
    text_ram[54] = 8'd32; 
    text_ram[55] = 8'd32; 
    text_ram[56] = 8'd32;  
    text_ram[57] = 8'd32;  
    text_ram[58] = 8'd32;  
    text_ram[59] = 8'd32;  
    text_ram[60] = 8'd32; 
    text_ram[61] = 8'd32; 
    text_ram[62] = 8'd32;  
    text_ram[63] = 8'd32;  
    text_ram[64] = 8'd32;  
    text_ram[65] = 8'd32;  
    text_ram[66] = 8'd32;  
    text_ram[67] = 8'd32; 
    text_ram[68] = 8'd32;  
    text_ram[69] = 8'd32;   
    text_ram[70] = 8'd32;   
end 

endmodule