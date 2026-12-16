`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Module Name: read_ptr_empty
// Project Name: Asynchronous FIFO 
//////////////////////////////////////////////////////////////////////////////////

module read_ptr_empty #(
        parameter int FIFO_DEPTH 
        )(
        input logic rd_clk,
        input logic rd_rst_n,
        input logic rd_en,
        input logic [$clog2(FIFO_DEPTH) : 0] wr_gray_sync,
        
        output logic [$clog2(FIFO_DEPTH)-1 : 0] rd_addr,
        output logic [$clog2(FIFO_DEPTH) : 0] rd_gray,
        output logic empty
    );
    
    logic [$clog2(FIFO_DEPTH) : 0] rd_bin;
    logic [$clog2(FIFO_DEPTH) : 0] rd_bin_next;
    logic [$clog2(FIFO_DEPTH) : 0] rd_gray_next;
    logic empty_next;
    
    assign rd_bin_next = rd_bin + (rd_en && !empty);
    assign rd_gray_next = rd_bin_next ^ (rd_bin_next >> 1);
    assign rd_addr = rd_bin[$clog2(FIFO_DEPTH)-1 : 0];
    
    assign empty_next = (rd_gray_next == wr_gray_sync);
    
    always_ff @(posedge rd_clk) begin
        if(!rd_rst_n) begin
            rd_bin <= '0;
            rd_gray <= '0;
            empty <= 1'b1;
        end
        else begin
            rd_bin <= rd_bin_next;
            rd_gray <= rd_gray_next;
            empty <= empty_next;
        end
    end
    
    
endmodule
