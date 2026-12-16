#!/usr/bin/env bash
# Simulate the 8-bit ALU with Icarus Verilog.
# Works in Git Bash on Windows and in a Linux shell.
# Requires iverilog and vvp on PATH.
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p build
iverilog -g2012 -o build/alu_tb.vvp tb/alu_tb.v rtl/alu.v
vvp build/alu_tb.vvp
