`timescale 1ns/1ps
`default_nettype none

// 8-bit combinational ALU.
//
// Opcode map in this revision:
//   3'b000 ADD    result = a + b, carry = carry out
//   3'b001 SUB    result = a - b, carry = borrow
//   any other     result = 0,     carry = 0
//
// zero is 1 when result is 0.

module alu (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] op,
    output reg  [7:0] result,
    output reg        zero,
    output reg        carry
);
    reg [8:0] wide;

    always @(*) begin
        wide = 9'd0;
        case (op)
            3'b000: begin // ADD
                wide = {1'b0, a} + {1'b0, b};
                result = wide[7:0];
                carry = wide[8];
            end
            3'b001: begin // SUB
                wide = {1'b0, a} - {1'b0, b};
                result = wide[7:0];
                carry = wide[8];
            end
            default: begin
                result = 8'h00;
                carry = 1'b0;
            end
        endcase
        zero = (result == 8'h00);
    end
endmodule

`default_nettype wire
