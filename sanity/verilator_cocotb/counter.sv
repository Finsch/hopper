// purpose: simple counter for testing Verilator and cocotb

module counter #(
    parameter int WIDTH = 8
) (
    input logic              clk,
    input logic              reset, // synchronous, active-high reset
    input logic              enable, // count only when enable = 1

    output logic [WIDTH-1:0] count
);

    always_ff @(posedge clk) begin
        if (reset) count <= '0;
        else if (enable) count <= count + 1;
    end
endmodule

