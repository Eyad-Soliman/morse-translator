module ddDIS (
    input   logic       clk,
    input   logic       valid,
    input   logic [9:0] across, // 640
    input   logic [9:0] down, //480
    output  logic [5:0] rgb, 
    input   logic dot_or_dash, // low = dot, high = dash
    input   logic press,
    input   logic reset, // enter pressed
    input   logic delete, // backspace pressed
    input   logic [1:0] stage_val,
    input   logic dosh_done
);

parameter [9:0] upper = 102;
parameter [9:0] lower = 167; 
parameter [9:0] margin = 32; 

parameter [9:0] charWIDTH = 18;
parameter [9:0] charHEIGHT = 32;
parameter [9:0] numROWS = 2;
parameter [9:0] numCOLS = 34;

logic [5:0] ARRx; // Columns in print
logic [1:0] ARRy; // Rows in print
logic [4:0] charHPIX;
logic [4:0] charVPIX;
logic [6:0] textADDR;
logic [6:0] writeADDR;
logic [7:0] charASCII;
logic [7:0] text_ram [0:67];

logic ddAREA;
assign ddAREA = (down > upper) && (down < lower) && (across < (640 - margin)) ? 1'b1 : 1'b0;
assign ARRx = 6'(across / charWIDTH);
assign ARRy = (down > upper) && (down < lower) ? 2'((down - upper) / charHEIGHT) : 2'b00;
assign charHPIX = 5'(across % charWIDTH);
assign charVPIX = (down > upper) && (down < lower) ? 5'((down - upper) % charHEIGHT) : 5'b00000;
assign textADDR = 7'(ARRy * numCOLS) + 7'(ARRx);
assign charASCII = dot_or_dash ? 8'd45 : 8'd46; 

logic [7:0] displayChar;
assign displayChar = (ddAREA && textADDR < 68) ? text_ram[textADDR] : 8'd32;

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
    for (i = 0; i < 68; i = i + 1) begin
        text_ram[i] = 8'd32;
    end 
    writeADDR = 1;
end

logic press_prev;
logic press_rising;
logic press_falling;
logic press_rising_prev;
logic press_rising_prev_rising;

logic reset_prev;
logic reset_rising;

logic delete_prev;
logic delete_rising;

always_ff @(posedge clk) begin
    press_prev <= press;
    press_rising <= press && ~press_prev; // triggers 1 cycle
    press_falling <= ~press && press_prev;
    
    press_rising_prev <= press_rising;
    press_rising_prev_rising <= press_rising & ~press_rising_prev;

    reset_prev   <= reset;
    reset_rising <= reset & ~reset_prev;

    delete_prev <= delete;
    delete_rising <= delete & ~delete_prev;
end

always_ff @(posedge clk) begin
    // reset and populate with empty spaces
    integer i;
    if (reset) begin
        for (i = 0; i < 68; i = i + 1) text_ram[i] <= 8'd32;
        writeADDR <= 1;
    end

    if (writeADDR == 34) writeADDR <= 35;
    if (writeADDR == 69) begin
        for (i = 0; i < 68; i = i + 1) text_ram[i] <= 8'd32;
        writeADDR <= 1;
        text_ram[1] <= charASCII;
    end

    if (dosh_done && writeADDR <= 68) begin
        // only write real characters; ignore 0 == "no character" // change this to 999 or some shit
        if (charASCII != 8'd0) begin
            text_ram[writeADDR] <= charASCII;
            writeADDR <= (writeADDR + 1);
        end
    end

    if (delete_rising && writeADDR > 0) begin
        logic [6:0] del_idx;
        if (writeADDR == 1) begin
            del_idx = 1;
        end else if (writeADDR == 36) begin
            del_idx = 33;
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
    end else if (stage_val != 2'b0) begin
        if (valid && ddAREA && pixelON) begin
            rgb = 6'b111111;
        end else begin 
            rgb = 6'b000000;
        end
    end
    else rgb = 6'b000000;
end

endmodule