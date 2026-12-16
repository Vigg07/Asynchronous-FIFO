`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: fifo_mem
// Project Name: Asynchronous FIFO 
//////////////////////////////////////////////////////////////////////////////////

module fifo_mem #(
        parameter int DATA_WIDTH,
        parameter int FIFO_DEPTH
        )(
        input logic wr_clk,
        input logic rd_clk,
        input logic wr_rst_n,
        input logic rd_rst_n,
        input logic wr_en,
        input logic rd_en,
        input logic [$clog2(FIFO_DEPTH)-1:0] wr_addr,
        input logic [$clog2(FIFO_DEPTH)-1:0] rd_addr,
        input logic [DATA_WIDTH - 1 : 0] wr_data,
        output logic [DATA_WIDTH - 1 : 0] rd_data
        );
        
        logic [DATA_WIDTH-1 : 0] mem [0 : FIFO_DEPTH - 1];
        
        always_ff @(posedge wr_clk) begin
            if(wr_en && wr_rst_n)
                mem[wr_addr] <= wr_data;
        end
        
        always_ff @(posedge rd_clk) begin
            if(!rd_rst_n)
                rd_data <= '0;
            else if(rd_en)
                rd_data <= mem[rd_addr];
        end
                
                
endmodule
