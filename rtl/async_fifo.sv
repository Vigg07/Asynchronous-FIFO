`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Module Name: async_fifo
// Project Name: Asynchronous FIFO 
//////////////////////////////////////////////////////////////////////////////////

module async_fifo #(
    parameter int DATA_WIDTH = 8,
    parameter int FIFO_DEPTH = 16
    )(
    input logic wr_clk,
    input logic rd_clk,
    input logic wr_rst_n,
    input logic rd_rst_n,
    input logic wr_en,
    input logic rd_en,
    input logic [DATA_WIDTH - 1 : 0] wr_data,
    
    output logic [DATA_WIDTH - 1 : 0] rd_data,
    output logic full,
    output logic empty
    );
    
    logic [$clog2(FIFO_DEPTH) : 0] wr_gray;
    logic [$clog2(FIFO_DEPTH) : 0] rd_gray;
    logic [$clog2(FIFO_DEPTH) : 0] wr_gray_sync;
    logic [$clog2(FIFO_DEPTH) : 0] rd_gray_sync;
    
    logic [$clog2(FIFO_DEPTH) - 1 : 0] rd_addr;
    logic [$clog2(FIFO_DEPTH) - 1 : 0] wr_addr;
    
    logic read;
    logic write;
    
    assign write = wr_en && !full;
    assign read  = rd_en && !empty;
    
    fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
        ) fifo_mem_inst(
            .wr_clk(wr_clk),
            .rd_clk(rd_clk),
            .wr_rst_n(wr_rst_n),
            .rd_rst_n(rd_rst_n),
            .rd_en(read),
            .wr_en(write),
            .wr_addr(wr_addr),
            .rd_addr(rd_addr),
            .wr_data(wr_data),
            .rd_data(rd_data)
            );
            
    write_ptr_full #(
        .FIFO_DEPTH(FIFO_DEPTH)
        ) write_ptr_inst (
            .wr_clk(wr_clk),
            .wr_rst_n(wr_rst_n),
            .wr_en(wr_en),
            .rd_gray_sync(rd_gray_sync),
            .wr_addr(wr_addr),
            .wr_gray(wr_gray),
            .full(full)
            );

    read_ptr_empty #(
        .FIFO_DEPTH(FIFO_DEPTH)
        ) read_ptr_inst (
            .rd_clk(rd_clk),
            .rd_rst_n(rd_rst_n),
            .rd_en(rd_en),
            .wr_gray_sync(wr_gray_sync),
            .rd_addr(rd_addr),
            .rd_gray(rd_gray),
            .empty(empty)
            );
            
    cdc_sync #(
        .FIFO_DEPTH(FIFO_DEPTH)
        ) wr_gray_sync_inst (
            .clk(rd_clk),
            .rst_n(rd_rst_n),
            .gray_in(wr_gray),
            .gray_out(wr_gray_sync)
            );
            
    cdc_sync #(
        .FIFO_DEPTH(FIFO_DEPTH)
        ) rd_gray_sync_inst (
            .clk(wr_clk),
            .rst_n(wr_rst_n),
            .gray_in(rd_gray),
            .gray_out(rd_gray_sync)
            );
            
    
     
    
endmodule
    