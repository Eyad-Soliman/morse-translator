module dot_to_ascii (
    input  logic [7:0] morse,   // Morse pattern: [7:5] length, [4:0] elements
    output logic [7:0] ascii   // ASCII output
);

always_comb begin
    case (morse) // dots is morse_letter byte {len[2:0], pattern[4:0]}
        // A–Z
        8'b01000010: ascii = 8'h41; // A: .-
        8'b10000001: ascii = 8'h42; // B: -...
        8'b10000101: ascii = 8'h43; // C: -.-.
        8'b01100001: ascii = 8'h44; // D: -..
        8'b00100000: ascii = 8'h45; // E: .
        8'b10000100: ascii = 8'h46; // F: ..-.
        8'b01100011: ascii = 8'h47; // G: --.
        8'b10000000: ascii = 8'h48; // H: ....
        8'b01000000: ascii = 8'h49; // I: ..
        8'b10001110: ascii = 8'h4A; // J: .---
        8'b01100101: ascii = 8'h4B; // K: -.-
        8'b10000010: ascii = 8'h4C; // L: .-..
        8'b01000011: ascii = 8'h4D; // M: --
        8'b01000001: ascii = 8'h4E; // N: -.
        8'b01100111: ascii = 8'h4F; // O: ---
        8'b10000110: ascii = 8'h50; // P: .--.
        8'b10001011: ascii = 8'h51; // Q: --.-
        8'b01100010: ascii = 8'h52; // R: .-.
        8'b01100000: ascii = 8'h53; // S: ...
        8'b00100001: ascii = 8'h54; // T: -
        8'b01100100: ascii = 8'h55; // U: ..-
        8'b10001000: ascii = 8'h56; // V: ...-
        8'b01100110: ascii = 8'h57; // W: .--
        8'b10001001: ascii = 8'h58; // X: -..-
        8'b10001101: ascii = 8'h59; // Y: -.--
        8'b10000011: ascii = 8'h5A; // Z: --..

        // 0–9 (length = 5 -> bits 7:5 = 101)
        8'b10111111: ascii = 8'h30; // 0: -----
        8'b10111110: ascii = 8'h31; // 1: .----
        8'b10111100: ascii = 8'h32; // 2: ..---
        8'b10111000: ascii = 8'h33; // 3: ...--
        8'b10110000: ascii = 8'h34; // 4: ....-
        8'b10100000: ascii = 8'h35; // 5: .....
        8'b10100001: ascii = 8'h36; // 6: -....
        8'b10100011: ascii = 8'h37; // 7: --...
        8'b10100111: ascii = 8'h38; // 8: ---..
        8'b10101111: ascii = 8'h39; // 9: ----.

        default: ascii = 8'h00; // return 0 (no-char) for unknown instead of space
    endcase
end

endmodule