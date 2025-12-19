module stage(
    input logic clk,
    input logic one_pressed,
    input logic two_pressed,
    input logic esc_pressed,
    output logic [1:0] stage // 0 for welcome, 1 for beginner, 2 for expert
);
    always_ff @(posedge clk) begin

        if (one_pressed) begin
            stage <= 2'b01; // beginner
        end else if (two_pressed) begin
            stage <= 2'b10; // expert
        end else if (esc_pressed) begin
            stage <= 2'b00; // welcome
        end
    end
endmodule