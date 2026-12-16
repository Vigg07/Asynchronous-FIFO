`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: write_ptr_full
// Project Name: Asynchronous FIFO
//////////////////////////////////////////////////////////////////////////////////
module write_ptr_full #(
        parameter int FIFO_DEPTH
        )(
        input logic wr_clk,
        input logic wr_rst_n,
        input logic wr_en,
        input logic [$clog2(FIFO_DEPTH) : 0] rd_gray_sync,
        output logic [$clog2(FIFO_DEPTH) - 1 : 0] wr_addr,
        output logic [$clog2(FIFO_DEPTH) : 0] wr_gray,
        output logic full
    );
    
    logic [$clog2(FIFO_DEPTH) : 0] wr_bin;
    logic [$clog2(FIFO_DEPTH) : 0] wr_bin_next;
    logic [$clog2(FIFO_DEPTH) : 0] wr_gray_next;
    logic full_next;
    
    localparam int ADDR_WIDTH = $clog2(FIFO_DEPTH);
    
    assign wr_bin_next = wr_bin + (wr_en && !full);
    assign wr_addr = wr_bin[$clog2(FIFO_DEPTH) - 1 : 0];
    assign wr_gray_next = wr_bin_next ^ (wr_bin_next >> 1);
    
    assign full_next =
    (wr_gray_next[ADDR_WIDTH] != rd_gray_sync[ADDR_WIDTH]) &&
    (wr_gray_next[ADDR_WIDTH-1] != rd_gray_sync[ADDR_WIDTH-1]) &&
    (wr_gray_next[ADDR_WIDTH-2:0] == rd_gray_sync[ADDR_WIDTH-2:0]);
    
    always_ff @(posedge wr_clk) begin
        if(!wr_rst_n) begin
            wr_bin <= '0;
            wr_gray <= '0;
            full <= 1'b0;
        end
        else begin
            wr_bin <= wr_bin_next;
            wr_gray <= wr_gray_next;
            full <= full_next;
        end
    end
endmodule
