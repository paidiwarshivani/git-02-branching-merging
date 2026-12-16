`timescale 1ns/1ps
`default_nettype none

// 8-bit combinational ALU.
//
// Opcode map (v0.1):
//   3'b000 ADD    result = a + b, carry = carry out
//   3'b001 SUB    result = a - b, carry = borrow
//   3'b010 AND    result = a & b, carry = 0
//   3'b011 OR     result = a | b, carry = 0
//   3'b100 SHL    result = a shifted left 1,  carry = bit shifted out
//   3'b101 SHR    result = a shifted right 1, carry = bit shifted out
//   any other     result = 0,                 carry = 0
//
// zero is 1 when result is 0.
// Opcodes 3'b110 and 3'b111 are reserved.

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
            3'b010: begin // AND
                result = a & b;
                carry = 1'b0;
            end
            3'b011: begin // OR
                result = a | b;
                carry = 1'b0;
            end
            3'b100: begin // SHL, logical shift left by 1. b is ignored.
                result = {a[6:0], 1'b0};
                carry = a[7];
            end
            3'b101: begin // SHR, logical shift right by 1. b is ignored.
                result = {1'b0, a[7:1]};
                carry = a[0];
            end
            // reserved: 3'b110, 3'b111
            default: begin
                result = 8'h00;
                carry = 1'b0;
            end
        endcase
        zero = (result == 8'h00);
    end
endmodule

`default_nettype wire
