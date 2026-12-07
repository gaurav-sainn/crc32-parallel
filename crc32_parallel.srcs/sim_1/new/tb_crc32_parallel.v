`timescale 1ns / 1ps

module tb_crc32_parallel;

    reg         clk;
    reg         rst_n;
    reg         init;
    reg         data_valid;
    reg  [7:0]  data_in;
    wire [31:0] crc_out;
    wire [31:0] crc_reg;
    wire        crc_valid;

    // Instantiate DUT
    crc32_parallel dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .init       (init),
        .data_valid (data_valid),
        .data_in    (data_in),
        .crc_out    (crc_out),
        .crc_reg    (crc_reg),
        .crc_valid  (crc_valid)
    );

    // 100 MHz Clock (10 ns period)
    always #5 clk = ~clk;

    initial begin
        clk        = 0;
        rst_n      = 0;
        init       = 0;
        data_valid = 0;
        data_in    = 8'h00;

        // Apply Reset
        #20 rst_n = 1;
        #10;

        $display("\n========================================================");
        $display("          Starting CRC-32 Hardware Verification         ");
        $display("========================================================");

        // Feed Byte: 0xC2
        @(posedge clk);
        data_valid <= 1'b1;
        data_in    <= 8'hC2;

        @(posedge clk);
        data_valid <= 1'b0;
        data_in    <= 8'h00;

        // Wait 1ns for registers to update
        #1;

        $display("Input Byte Processed: 0x%02X", 8'hC2);
        $display("  Raw Register (crc_reg) = 0x%08X (Expected: 0x1A001443)", crc_reg);
        $display("  Inverted CRC (crc_out) = 0x%08X (Expected: 0xE5FFEBBC)", crc_out);

        // Verification checks
        if (crc_reg === 32'h1A001443 && crc_out === 32'hE5FFEBBC) begin
            $display("\n>> [PASS] HARDWARE VALUES ARE 100%% EXACT AND CORRECT! <<\n");
        end else begin
            $display("\n>> [FAIL] Values do not match expected! <<\n");
        end

        $finish;
    end

endmodule