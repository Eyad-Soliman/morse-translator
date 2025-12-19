module ps2_receiver (
    input  logic       clk,             // system clock (e.g., ~12 MHz)
    input  logic       ps2_clk,         // raw PS/2 clock from keyboard
    input  logic       ps2_data,        // raw PS/2 data from keyboard
    output logic [7:0] ps2_byte,        // received data byte
    output logic       ps2_data_ready   // 1-cycle pulse when ps2_byte is valid
);
    // Shift register for 11 PS/2 bits: [stop][parity][data7..data0][start]
    logic [10:0] shift_reg = '0;
    logic [3:0]  bit_count = '0;

    // Synchronizers for async inputs into clk domain
    logic ps2_clk_sync,  ps2_clk_prev;
    logic ps2_data_sync; // synchronize data as well to avoid metastability

    // Synchronize ps2_clk and ps2_data to system clock
    always_ff @(posedge clk) begin
        ps2_clk_sync  <= ps2_clk;
        ps2_clk_prev  <= ps2_clk_sync;
        ps2_data_sync <= ps2_data;
    end

    // Detect falling edge of ps2_clk (data valid on falling edge)
    wire clk_falling = (ps2_clk_prev == 1'b1) && (ps2_clk_sync == 1'b0);

    // Shift and assemble frame
    always_ff @(posedge clk) begin
        // Default: data_ready low unless we finish a frame
        ps2_data_ready <= 1'b0;

        if (clk_falling) begin
            // Shift in one bit: newest sampled bit goes to MSB
            shift_reg <= {ps2_data_sync, shift_reg[10:1]};
            bit_count <= bit_count + 4'd1;

            // After 11 bits (start + 8 data + parity + stop), present byte
            if (bit_count == 4'd10) begin
                // Bits [9:2] hold the 8 data bits when shifting MSB-first like above
                ps2_byte       <= shift_reg[9:2];
                ps2_data_ready <= 1'b1;
                bit_count      <= 4'd0;
            end
        end
    end

endmodule