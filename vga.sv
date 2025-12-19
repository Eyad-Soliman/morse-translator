module vga (
    input logic clk,
    output logic hsync,
    output logic vsync,
    output logic valid,
    output logic [9:0] across, // column count
    output logic [9:0] down // row count
);

// Parameters for each syncs
parameter H_VA = 640;
parameter H_FP = 16;
parameter H_S = 96;
parameter H_BP = 48;
parameter H_TOT = 800;

parameter V_VA = 480;
parameter V_FP = 10;
parameter V_S = 2;
parameter V_BP = 33;
parameter V_TOT = 525;

always_ff @(posedge clk) begin
    if (across == H_TOT - 1) begin
        down <= down + 1;
        across <= 0;
    end else if (down == V_TOT - 1) begin
        across <= 0;
        down <= 0;
    end else begin
        across <= across + 1;
    end
end

assign hsync = ((across < (H_VA + H_FP)) | (across >= (H_VA + H_FP + H_S))) ? 1'b1 : 1'b0;
assign vsync = ((down < (V_VA + V_FP)) | (down >= (V_VA + V_FP + V_S))) ? 1'b1 : 1'b0;

assign valid = ((across < H_VA) && (down < V_VA)) ? 1'b1 : 1'b0;


endmodule