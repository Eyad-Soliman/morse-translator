/**
 * PLL configuration
 *
 * This Verilog module was generated automatically
 * using the icepll tool from the IceStorm project.
 * Use at your own risk.
 *
 * Given input frequency:        12.000 MHz
 * Requested output frequency:   25.175 MHz
 * Achieved output frequency:    25.175 MHz
 */

module mypll (
	input ref_clk_i, // 12 MHz clock from Upduino pin
	input rst_n_i, // active-low reset
	output outglobal_o // global clock (preferred)
);

wire lock;

SB_PLL40_CORE #(
	.DIVR(4'd0),
	.DIVF(7'd83),
	.DIVQ(3'd5),
	.FILTER_RANGE(3'b001),
	.FEEDBACK_PATH("SIMPLE")
) pll_inst (
	.REFERENCECLK(ref_clk_i), // take clock from fabric
	.PLLOUTGLOBAL(outglobal_o),
	.RESETB(rst_n_i),
	.BYPASS(1'b0),
	.LOCK(lock)
);

endmodule
