// =============================================================================
// aes128_tb.sv  —  verifies the core against the official NIST FIPS-197 vectors
//   iverilog -g2012 -o sim.out rtl/aes128.sv tb/aes128_tb.sv && vvp sim.out
// =============================================================================
`timescale 1ns/1ps
`default_nettype none

module aes128_tb;
    logic          clk = 1'b0, rst_n, start;
    logic [127:0]  plaintext, key, ciphertext;
    logic          done;
    int errors = 0, checks = 0;

    aes128 dut (.clk, .rst_n, .start, .plaintext, .key, .ciphertext, .done);
    always #5 clk = ~clk;

    task automatic run_test(input [127:0] pt, input [127:0] k,
                            input [127:0] exp, input string name);
        checks++;
        @(posedge clk); plaintext <= pt; key <= k; start <= 1'b1;
        @(posedge clk); start <= 1'b0;
        wait (done == 1'b1); #1;
        if (ciphertext === exp)
            $display("[ pass] %-12s -> %032h", name, ciphertext);
        else begin
            errors++;
            $display("[FAIL ] %-12s -> %032h  (expected %032h)", name, ciphertext, exp);
        end
        @(posedge clk);
    endtask

    initial begin
        $dumpfile("aes128.vcd"); $dumpvars(0, aes128_tb);
        start = 0; plaintext = 0; key = 0; rst_n = 0;
        repeat (3) @(posedge clk); rst_n = 1; @(posedge clk);

        // FIPS-197 Appendix C.1
        run_test(128'h00112233445566778899aabbccddeeff,
                 128'h000102030405060708090a0b0c0d0e0f,
                 128'h69c4e0d86a7b0430d8cdb78070b4c55a, "NIST C.1");
        // FIPS-197 Appendix B
        run_test(128'h3243f6a8885a308d313198a2e0370734,
                 128'h2b7e151628aed2a6abf7158809cf4f3c,
                 128'h3925841d02dc09fbdc118597196a0b32, "FIPS-197 B");

        $display("\n==== %0d checks, %0d failure(s) ====", checks, errors);
        if (errors == 0) $display(">>> ALL TESTS PASSED <<<");
        else             $display(">>> %0d TEST(S) FAILED <<<", errors);
        $finish;
    end
endmodule

`default_nettype wire
