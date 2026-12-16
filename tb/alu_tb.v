`timescale 1ns/1ps
`default_nettype none

// Self-checking testbench for the 8-bit ALU.
// Prints PASS or FAIL per vector, then ALL TESTS PASSED or a failure count.
// Exits non-zero when any vector fails.

module alu_tb;
    reg  [7:0] a;
    reg  [7:0] b;
    reg  [2:0] op;
    wire [7:0] result;
    wire       zero;
    wire       carry;

    integer errors;

    alu dut (
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .zero(zero),
        .carry(carry)
    );

    task check;
        input [7:0] exp_result;
        input       exp_carry;
        begin
            #1;
            if (result !== exp_result || carry !== exp_carry ||
                zero !== (exp_result == 8'h00)) begin
                $display("FAIL op=%b a=%02h b=%02h -> result=%02h carry=%b zero=%b (expected result=%02h carry=%b)",
                         op, a, b, result, carry, zero, exp_result, exp_carry);
                errors = errors + 1;
            end else begin
                $display("PASS op=%b a=%02h b=%02h -> result=%02h carry=%b zero=%b",
                         op, a, b, result, carry, zero);
            end
        end
    endtask

    initial begin
        errors = 0;

        // ADD
        op = 3'b000; a = 8'h01; b = 8'h01; check(8'h02, 1'b0);
        op = 3'b000; a = 8'hFF; b = 8'h01; check(8'h00, 1'b1);
        op = 3'b000; a = 8'h10; b = 8'h20; check(8'h30, 1'b0);

        // SUB (carry flag is the borrow)
        op = 3'b001; a = 8'h05; b = 8'h03; check(8'h02, 1'b0);
        op = 3'b001; a = 8'h01; b = 8'h02; check(8'hFF, 1'b1);
        op = 3'b001; a = 8'h00; b = 8'h00; check(8'h00, 1'b0);

        // AND
        op = 3'b010; a = 8'hF0; b = 8'h0F; check(8'h00, 1'b0);
        op = 3'b010; a = 8'hFF; b = 8'h0F; check(8'h0F, 1'b0);

        // OR
        op = 3'b011; a = 8'hF0; b = 8'h0F; check(8'hFF, 1'b0);
        op = 3'b011; a = 8'h00; b = 8'h00; check(8'h00, 1'b0);

        // Reserved opcode: result and carry stay at zero.
        op = 3'b111; a = 8'hAA; b = 8'h55; check(8'h00, 1'b0);

        // <xor-tests>
        // </xor-tests>

        // SHL (opcode 3'b100) and SHR (opcode 3'b101), added on feature/add-shift.
        // b is ignored. carry is the bit that shifts out.
        op = 3'b100; a = 8'h01; b = 8'h00; check(8'h02, 1'b0);
        op = 3'b100; a = 8'h80; b = 8'h00; check(8'h00, 1'b1);
        op = 3'b101; a = 8'h02; b = 8'h00; check(8'h01, 1'b0);
        op = 3'b101; a = 8'h01; b = 8'h00; check(8'h00, 1'b1);

        if (errors == 0) begin
            $display("ALL TESTS PASSED");
            $finish;
        end else begin
            $display("%0d TEST(S) FAILED", errors);
            $fatal(1);
        end
    end
endmodule

`default_nettype wire
