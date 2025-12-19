module space_pressed (
    input  logic ps2_clk,     // PS/2 clock pin from keyboard
    input  logic ps2_data,    // PS/2 data pin from keyboard
    input logic clk,
    output logic out, // space
    output logic back_pressed,
    output logic r_pressed,
    output logic enter_pressed,
    output logic esc_pressed,
    output logic one_pressed,
    output logic two_pressed
);

    // ---------------------------------
    // Internal oscillator (SB_HFOSC)
    // ---------------------------------
    // logic clk;

    // SB_HFOSC #(
    //     .CLKHF_DIV("0b10")   // Divide by 4 → ~12 MHz
    // ) osc (
    //     .CLKHFPU(1'b1),      // Power up
    //     .CLKHFEN(1'b1),      // Enable
    //     .CLKHF(clk),         // Clock output
    //     .TRIM0(1'b0), .TRIM1(1'b0), .TRIM2(1'b0), .TRIM3(1'b0), .TRIM4(1'b0),
    //     .TRIM5(1'b0), .TRIM6(1'b0), .TRIM7(1'b0), .TRIM8(1'b0), .TRIM9(1'b0)
    // );

    // ---------------------------------
    // Internal signals
    // ---------------------------------
    logic [7:0] ps2_byte;
    logic       ps2_data_ready;

    // State tracking
    logic break_pending;
    logic space_pressed;

    // ---------------------------------
    // Instantiate PS/2 Receiver
    // ---------------------------------
    ps2_receiver u_receiver (
        .clk(clk),
        .ps2_clk(ps2_clk),
        .ps2_data(ps2_data),
        .ps2_byte(ps2_byte),
        .ps2_data_ready(ps2_data_ready)
    );

    // ---------------------------------
    // LED control logic (spacebar pressed → all LEDs on; released → off)
    // ---------------------------------
    always_ff @(posedge clk) begin

        back_pressed  <= 1'b0;
        r_pressed     <= 1'b0;
        enter_pressed <= 1'b0;
        esc_pressed   <= 1'b0;
        one_pressed   <= 1'b0;
        two_pressed   <= 1'b0;

        // default: hold previous state unless a new byte arrives
        if (ps2_data_ready) begin
            if (ps2_byte == 8'hF0) begin
                break_pending <= 1'b1;

            end else if (break_pending) begin
                break_pending <= 1'b0;
                if (ps2_byte == 8'h29) begin
                    space_pressed <= 1'b0; // spacebar released
                end

            end else begin
                case (ps2_byte)
                    8'h29: space_pressed <= 1'b1; // spacebar pressed (for buzzer)
                    8'h66: back_pressed  <= 1'b1; // backspace pulse
                    8'h2D: r_pressed     <= 1'b1; // 'R' pulse
                    8'h5A: enter_pressed <= 1'b1; // enter pulse
                    8'h76: esc_pressed   <= 1'b1; // escape pulse
                    8'h16: begin
                        one_pressed   <= 1'b1; // '1' pulse
                        r_pressed     <= 1'b1;
                    end
                    8'h1E: begin
                        two_pressed   <= 1'b1; // '2' pulse
                        r_pressed     <= 1'b1;
                    end
                    default: ; // do nothing for other keys
                endcase
            end
        end
        out <= space_pressed; // lowk not sure if needed
    end
endmodule