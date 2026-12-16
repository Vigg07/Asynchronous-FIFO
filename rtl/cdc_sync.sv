`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: cdc_sync
// Project Name: Asynchronous FIFO 
//////////////////////////////////////////////////////////////////////////////////

module cdc_sync #(
        parameter int FIFO_DEPTH
        )(
        input logic clk,
        input logic rst_n,
        input logic [$clog2(FIFO_DEPTH) : 0] gray_in,
        output logic [$clog2(FIFO_DEPTH) : 0] gray_out
        );
        
        logic [$clog2(FIFO_DEPTH) : 0] sync_stage1;
        
        always_ff @(posedge clk) begin
            if(!rst_n) begin
                sync_stage1 <= '0;
                gray_out <= '0;
            end
            else begin
                sync_stage1 <= gray_in;
                gray_out <= sync_stage1;
            end
        end
endmodule
