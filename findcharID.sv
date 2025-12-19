module findcharID (
    input   logic [7:0] charASCII,
    output  logic [5:0] charID
);

always_comb begin
    case (charASCII) 
        8'd65: charID = 0; // A
        8'd66: charID = 1; // B
        8'd67: charID = 2; // C
        8'd68: charID = 3; // D
        8'd69: charID = 4; // E
        8'd70: charID = 5; // F
        8'd71: charID = 6; // G
        8'd72: charID = 7; // H
        8'd73: charID = 8; // I
        8'd74: charID = 9; // J
        8'd75: charID = 10; // K
        8'd76: charID = 11; // L
        8'd77: charID = 12; // M
        8'd78: charID = 13; // N
        8'd79: charID = 14; // O
        8'd80: charID = 15; // P
        8'd81: charID = 16; // Q
        8'd82: charID = 17; // R
        8'd83: charID = 18; // S
        8'd84: charID = 19; // T
        8'd85: charID = 20; // U
        8'd86: charID = 21; // V
        8'd87: charID = 22; // W
        8'd88: charID = 23; // X
        8'd89: charID = 24; // Y
        8'd90: charID = 25; // Z
        8'd48: charID = 26; // 0
        8'd49: charID = 27; // 1
        8'd50: charID = 28; // 2
        8'd51: charID = 29; // 3
        8'd52: charID = 30; // 4
        8'd53: charID = 31; // 5
        8'd54: charID = 32; // 6
        8'd55: charID = 33; // 7
        8'd56: charID = 34; // 8
        8'd57: charID = 35; // 9
        8'd46: charID = 36; // dot
        8'd45: charID = 37; // dash
        8'd32: charID = 38; // space
        default: charID = 38;
    endcase
end

endmodule
