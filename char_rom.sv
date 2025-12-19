module char_rom (
    input  logic [5:0] charID,
    input  logic [3:0] row,    // 624
    input  logic [3:0] col,    // 9
    output logic pixel
);
    logic [8:0] rom [0:623]; 
    
    initial begin
        $readmemb("allchar.mem", rom);
    end

    logic [9:0] rowADDR;
    assign rowADDR = charID * 16 + 10'(row);
    
    assign pixel = rom[rowADDR][8 - col];
endmodule