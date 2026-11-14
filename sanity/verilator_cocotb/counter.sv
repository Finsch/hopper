// purpose: simple counter for testing Verilator and cocotb

module counter #(
    parameter int WIDTH = 8
) (
    input logic              clk,
    input logic              rst, // synchronous, active-high reset
    input logic              en, // count only when en = 1

    output logic [WIDTH-1:0] count
);

    always_ff @(posedge clk) begin
        if (rst) count <= '0;
        else if (en) count <= count + 1;
    end
endmodule