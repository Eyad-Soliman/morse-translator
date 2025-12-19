module top (
    input logic  ref_clk, //  12MHz clk from FPGA
    input logic ps2_clk, //clock from keyboard
    input logic ps2_data, //data from keyboard
    output logic hsync, // Horizontal sync signal for FPGA
    output logic vsync, // Vertical synce signal for FGPA
    output logic [5:0] rgb,
    output logic press // true when space is pressed
);


logic clk;

// HSOSC component -> On chip oscillator
SB_HFOSC #(
    .CLKHF_DIV("0b10")
) osc (
    .CLKHFPU(1'b1), // Power up
    .CLKHFEN(1'b1), // Enable
    .CLKHF(clk), // Clock output
    .TRIM0(1'b0), .TRIM1(1'b0), .TRIM2(1'b0), .TRIM3(1'b0), .TRIM4(1'b0),
    .TRIM5(1'b0), .TRIM6(1'b0), .TRIM7(1'b0), .TRIM8(1'b0), .TRIM9(1'b0)
);

logic back_pressed, r_pressed, enter_pressed, esc_pressed, one_pressed, two_pressed;
logic [1:0] stage_val; // 0 for welcome, 1 for beginner, 2 for expert



space_pressed pressed(
        .ps2_clk(ps2_clk),
        .ps2_data(ps2_data),
        .out(press),
        .back_pressed(back_pressed),
        .r_pressed(r_pressed),
        .enter_pressed(enter_pressed),
        .esc_pressed(esc_pressed),
        .clk(clk),
        .one_pressed(one_pressed),
        .two_pressed(two_pressed)
);

stage stage_inst(
    .clk(clk),
    .one_pressed(one_pressed),
    .two_pressed(two_pressed),
    .esc_pressed(esc_pressed),
    .stage(stage_val)
);



logic letter_done, word_done, dot_or_dash, dosh_done;
logic [7:0] morse_letter;
logic [31:0] pause_counter;     // counts how long button held
logic [31:0] press_counter;     // counts pause after release

morse morse_inst (
    .clk(clk),
    .reset(r_pressed),
    .btn(press),
    .dot_or_dash(dot_or_dash),
    .dosh_done(dosh_done),
    .letter_done(letter_done),
    .word_done(word_done),
    .morse_letter(morse_letter),
    .enter_pressed(enter_pressed),
    .pause_counter(pause_counter),
    .press_counter(press_counter),
    .stage(stage_val)
);

logic [7:0] charASCII;

dot_to_ascii dot_to_ascii_inst (
    .morse(morse_letter),
    .ascii(charASCII)
);

logic pll_clk; // 25MHz clk
mypll mypll_inst(
    .ref_clk_i(ref_clk),
    .rst_n_i(1'b1),
    .outglobal_o(pll_clk)
);

logic valid;
logic [9:0] across; // column count
logic [9:0] down; // row count

vga vgadis(
    .clk(pll_clk), // input and uses 25MHz for the "loading" of the display
    .hsync(hsync),
    .vsync(vsync),
    .valid(valid),
    .across(across),
    .down(down)
);

logic [5:0] homergb;
logic [5:0] transrgb;

homeDIS home( //Homescreen display
    .valid(valid),
    .across(across),
    .down(down),
    .stage_val(stage_val),
    .rgb(homergb)
);

transDIS display( //Screen for the translate
    .press(press),
    .clk(clk),
    .pll_clk(pll_clk),
    .valid(valid),
    .across(across),
    .down(down),
    .rgb(transrgb),
    .dot_or_dash(dot_or_dash),
    .letter_done(letter_done),
    .word_done(word_done),
    .charASCII(charASCII),
    .reset_pressed(r_pressed),
    .delete_pressed(back_pressed),
    .pause_counter(pause_counter),
    .press_counter(press_counter),
    .stage_val(stage_val),
    .dosh_done(dosh_done)

);

assign rgb = (stage_val == 2'b00) ? homergb : transrgb;

endmodule