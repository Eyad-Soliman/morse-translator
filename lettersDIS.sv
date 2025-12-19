module lettersDIS (
    input   logic       clk,
    input   logic       reg_clk,
    input   logic       valid,
    input   logic [9:0] across, // 640
    input   logic [9:0] down, //480
    output  logic [5:0] rgb,

    input   logic       reset, // enter pressed
    input   logic       letter_done, // new character all
    input   logic       word_done,
    input   logic       delete, // backspace pressed
    input   logic [7:0] charASCII,
    input   logic [1:0] stage_val
);


parameter [9:0] upper = 169;
parameter [9:0] lower = 203;

parameter [9:0] charWIDTH = 18;
parameter [9:0] charHEIGHT = 32;
parameter [9:0] numROWS = 1;
parameter [9:0] numCOLS = 34;

logic [5:0] ARRx; // Columns in print
logic       ARRy; // Rows in print
logic [4:0] charHPIX;
logic [4:0] charVPIX;
logic [7:0] text_ram [0:33];
logic [5:0] textADDR; // Screen position address
logic [5:0] writeADDR; // Write address - where in "array"

logic ltAREA;
assign ltAREA = (down > upper) && (down < lower) ? 1'b1 : 1'b0;
assign ARRx = 6'(across / charWIDTH);
assign ARRy = (down > upper) && (down < lower) ? 1'((down - upper) / charHEIGHT) : 1'b0;
assign charHPIX = 5'(across % charWIDTH);
assign charVPIX = (down > upper) && (down < lower) ? 5'((down - upper) % charHEIGHT) : 5'b00000;
assign textADDR = 6'(ARRy * numCOLS) + 6'(ARRx);

logic [7:0] charFromRAM;
assign charFromRAM = (ltAREA && textADDR < 34) ? 
                     (text_ram[textADDR] == 8'd0 ? 8'd32 : text_ram[textADDR]) 
                     : 8'd32;

logic [7:0] displayChar;

// The VGA module is not clocked by the same clock as lettersDIS.
// We need a separate clock for rendering. For now, we'll use a simple registered approach
// to avoid read-write conflicts with text_ram during updates.
// This is a temporary workaround - ideally the VGA would drive a separate rendering pipeline.

assign displayChar = charFromRAM;

logic [5:0] charID;
findcharID LUT (
    .charASCII(displayChar),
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
    for (i = 0; i < 34; i = i + 1) begin
        text_ram[i] = 8'd32;
    end 
    writeADDR = 1;
end

logic letter_done_prev;
logic letter_done_rising;

logic reset_prev;
logic reset_rising;

logic delete_prev;
logic delete_rising;

logic word_done_prev;
logic word_done_rising;

// Edge detection in 12 MHz clock domain (reg_clk)
always_ff @(posedge reg_clk) begin
    letter_done_prev <= letter_done;
    letter_done_rising <= letter_done & ~letter_done_prev; // triggers 1 cycle

    // reset_prev   <= reset;
    // reset_rising <= reset & ~reset_prev;

    delete_prev <= delete;
    delete_rising <= delete & ~delete_prev;

    word_done_prev <= word_done;
    word_done_rising <= word_done & ~word_done_prev; // 1 clock cycle
end

// Text RAM writes in 12 MHz clock domain (reg_clk)
always_ff @(posedge reg_clk) begin
    // reset and populate with empty spaces
    integer i;
    if (reset) begin
        for (i = 0; i < 34; i = i + 1) text_ram[i] <= 8'd32;
        writeADDR <= 1;
    end

    if (letter_done_rising && writeADDR <= 34) begin
        // only write real characters; ignore 0 == "no character" // change this to 999 or some shit
        if (charASCII != 8'd0) begin
            text_ram[writeADDR] <= charASCII;
            writeADDR <= (writeADDR + 1);
        end
    end

    if (writeADDR == 35) begin
        for (i = 0; i < 34; i = i + 1) text_ram[i] <= 8'd32;
        writeADDR <= 1;
        text_ram[1] <= charASCII;
    end

    if (word_done_rising && writeADDR <= 34) begin
        text_ram[writeADDR] <= 8'd32; // space character
        writeADDR <= (writeADDR + 1);
    end

    if (delete_rising && writeADDR > 0) begin
        logic [5:0] del_idx;
        if (writeADDR == 1) begin
            del_idx = 1;
        end else begin
            del_idx = writeADDR - 1;
        end
        text_ram[del_idx] <= 8'd32;
        writeADDR <= del_idx;
    end

end

always_comb begin
    if (valid == 1'b0) begin
        rgb = 6'b000000;
    end else if(stage_val != 2'b0) begin
        if(valid && ltAREA && pixelON) begin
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
    end else rgb = 6'b000000;
end

endmodule