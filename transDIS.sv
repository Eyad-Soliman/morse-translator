module transDIS (
    input   logic       press,
    input   logic       clk,
    input   logic       pll_clk,
    input   logic       valid,
    input   logic [9:0] across,
    input   logic [9:0] down, 
    output  logic [5:0] rgb,

    input logic dot_or_dash,
    input logic letter_done,
    input logic word_done,
    input logic [7:0] charASCII,

    input logic reset_pressed,
    input logic delete_pressed,

    input logic [31:0] pause_counter,
    input logic [31:0] press_counter,
    input logic [1:0] stage_val,
    input logic dosh_done

);

logic [5:0] dirRGB; // Directions RGB display
logic [5:0] cheatRGB; // Cheatsheet RGB display
logic [5:0] barRGB; // Bar RGB display
logic [5:0] ddRGB; // Dot-dash RGB display from input
logic [5:0] lettersRGB; // Translated letters from RGB

// Synchronize counters from 12 MHz to 25 MHz clock domain to avoid metastability
logic [31:0] pause_counter_sync;
logic [31:0] press_counter_sync;

always_ff @(posedge pll_clk) begin
    pause_counter_sync <= pause_counter;
    press_counter_sync <= press_counter;
end

cheatDIS cheatsheet(
    .valid(valid),
    .across(across),
    .down(down),
    .rgb(cheatRGB),
    .stage_val(stage_val)
);

dirDIS directions(
    .clk(clk),
    .valid(valid),
    .across(across),
    .down(down),
    .rgb(dirRGB),
    .stage_val(stage_val)
);

barDIS barbounds(
    .press(press),
    .clk(clk),
    .valid(valid),
    .across(across),
    .down(down),
    .rgb(barRGB),
    .pause_counter(pause_counter_sync),
    .press_counter(press_counter_sync),
    .stage_val(stage_val)

);

ddDIS dotdashes(
    .clk(clk),
    .valid(valid),
    .across(across),
    .down(down),
    .rgb(ddRGB),
    .dot_or_dash(dot_or_dash),
    .press(press),
    .reset(reset_pressed),
    .delete(delete_pressed),
    .stage_val(stage_val),
    .dosh_done(dosh_done)
);

// convert morse word_done into a space insertion for lettersDIS
logic [7:0] letters_charASCII;
assign letters_charASCII = word_done ? 8'd32 : charASCII;

lettersDIS letters(
    .clk(pll_clk),
    .reg_clk(clk),
    .valid(valid),
    .across(across),
    .down(down),
    .rgb(lettersRGB),
    .letter_done(letter_done),
    .charASCII(letters_charASCII),
    .delete(delete_pressed),
    .reset(reset_pressed),
    .word_done(word_done),
    .stage_val(stage_val)
);

always_comb begin
    // Priority: letters > dd > bar > directions > cheatsheet
    if (lettersRGB != 6'b000000) begin
        rgb = lettersRGB;
    end else if (ddRGB != 6'b000000) begin
        rgb = ddRGB;
    end else if (barRGB != 6'b000000) begin
        rgb = barRGB;
    end else if (dirRGB != 6'b000000) begin
        rgb = dirRGB;
    end else begin
        rgb = cheatRGB;
    end
end

endmodule