
`timescale 1ns / 1ps

module crc32_parallel #(
    parameter [31:0] POLYNOMIAL     = 32'h04C11DB7, // Generator polynomial
    parameter [31:0] INIT_VALUE     = 32'hFFFFFFFF, // Standard initial preset
    parameter [31:0] MAGIC_RESIDUAL = 32'hC704DD7B  // Expected receiver residue
)(
    input  wire        clk,
    input  wire        rst_n,      // Asynchronous active-low reset
    input  wire        init,       // Synchronous packet reset (re-seeds to 0xFFFFFFFF)
    input  wire        data_valid, // High when incoming byte is valid
    input  wire [7:0]  data_in,    // 8-bit incoming data byte (MSB first)
    output wire [31:0] crc_out,    // Transmit Checksum: Inverted with 0xFFFFFFFF
    output reg  [31:0] crc_reg,    // Raw internal register state (uninverted)
    output wire        crc_valid   // Receiver Check: Goes HIGH if packet is clean
);

    // -------------------------------------------------------------------------
    // Combinatorial XOR Tree: Unrolls the 8 shifts for 1 clock cycle execution
    // -------------------------------------------------------------------------
    function [31:0] next_crc32;
        input [31:0] current_crc;
        input [7:0]  byte_in;
        reg   [31:0] c;
        reg          fb;
        integer      i;
        begin
            c = current_crc;
            // Process bits 7 down to 0
            for (i = 7; i >= 0; i = i - 1) begin
                fb = c[31] ^ byte_in[i];
                c  = {c[30:0], 1'b0} ^ (fb ? POLYNOMIAL : 32'h00000000);
            end
            next_crc32 = c;
        end
    endfunction

    // -------------------------------------------------------------------------
    // Sequential Process: 32 D-Type Flip-Flops
    // -------------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            crc_reg <= INIT_VALUE;
        end else if (init) begin
            crc_reg <= INIT_VALUE;
        end else if (data_valid) begin
            crc_reg <= next_crc32(crc_reg, data_in);
        end
    end

    // -------------------------------------------------------------------------
    // Outputs
    // -------------------------------------------------------------------------
    // 1. Transmit Checksum: Inverts the raw register (0x1A001443 -> 0xE5FFEBBC)
    assign crc_out = crc_reg ^ 32'hFFFFFFFF;

    // 2. Receiver Flag: High when the frame and CRC pass without bit errors
    assign crc_valid = (crc_reg == MAGIC_RESIDUAL);

endmodule