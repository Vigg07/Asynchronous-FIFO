`timescale 1ns / 1ps

module async_fifo_tb;

    parameter int DATA_WIDTH = 8;
    parameter int FIFO_DEPTH = 16;

    parameter int WR_HALF_PERIOD = 8;
    parameter int RD_HALF_PERIOD = 5;

    logic wr_clk;
    logic rd_clk;

    logic wr_rst_n;
    logic rd_rst_n;

    logic wr_en;
    logic rd_en;

    logic [DATA_WIDTH-1:0] wr_data;
    logic [DATA_WIDTH-1:0] rd_data;

    logic full;
    logic empty;

    logic [DATA_WIDTH-1:0] last_rd_data;

    // DUT instantiation

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) DUT (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .wr_rst_n(wr_rst_n),
        .rd_rst_n(rd_rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .wr_data(wr_data),
        .rd_data(rd_data),
        .full(full),
        .empty(empty)
    );

    // Write clock generation

    initial begin
        wr_clk = 0;
        forever #(WR_HALF_PERIOD) wr_clk = ~wr_clk;
    end

    // Read clock generation

    initial begin
        rd_clk = 0;
        forever #(RD_HALF_PERIOD) rd_clk = ~rd_clk;
    end

    // Reset task

    task automatic reset_fifo();

        wr_rst_n = 0;
        rd_rst_n = 0;

        wr_en = 0;
        rd_en = 0;
        wr_data = '0;

        repeat (4) @(posedge wr_clk);
        repeat (4) @(posedge rd_clk);

        #1;

        if (full !== 1'b0 || empty !== 1'b1)
            $fatal(1, "Reset flag verification failed");

        if (rd_data !== '0)
            $fatal(1, "Read data reset failed");

        if (DUT.wr_gray !== '0 || DUT.rd_gray !== '0)
            $fatal(1, "Pointer reset failed");

        @(negedge wr_clk);
        wr_rst_n = 1;

        @(negedge rd_clk);
        rd_rst_n = 1;

        repeat (4) @(posedge wr_clk);
        repeat (4) @(posedge rd_clk);

        #1;

        $display("[%0t] Reset verification PASSED", $time);

    endtask

    // Write task

    task automatic write_data(
        input logic [DATA_WIDTH-1:0] data
    );

        @(negedge wr_clk);

        // Wait until writing is permitted

        while (full !== 1'b0)
            @(negedge wr_clk);

        wr_en = 1;
        wr_data = data;

        @(posedge wr_clk);

        @(negedge wr_clk);
        wr_en = 0;

    endtask

    // Read and compare task

    task automatic read_data(
        input logic [DATA_WIDTH-1:0] expected_data
    );

        @(negedge rd_clk);

        // Wait until reading is permitted

        while (empty !== 1'b0)
            @(negedge rd_clk);

        rd_en = 1;

        @(posedge rd_clk);

        // Wait for registered read output

        #1;

        if (rd_data !== expected_data) begin
            $fatal(1,
                "[%0t] Data mismatch: Expected=%h Actual=%h",
                $time, expected_data, rd_data);
        end

        @(negedge rd_clk);
        rd_en = 0;

    endtask

    // Main verification sequence

    initial begin

        $timeformat(-9, 0, " ns", 10);

        $display("========================================");
        $display("ASYNCHRONOUS FIFO VERIFICATION");
        $display("========================================");

        // TEST 1: Initial reset

        $display("\nTEST 1: Initial reset");

        reset_fifo();

        // TEST 2: Basic data transfer

        $display("\nTEST 2: Basic data transfer");

        write_data(8'hA5);
        write_data(8'hB6);
        write_data(8'hC7);

        read_data(8'hA5);
        read_data(8'hB6);
        read_data(8'hC7);

        if (empty !== 1'b1)
            $fatal(1, "Empty flag assertion failed");

        $display("Basic data transfer PASSED");

        // TEST 3: Fill the FIFO

        $display("\nTEST 3: Full condition");

        reset_fifo();

        for (int i = 0; i < FIFO_DEPTH; i++)
            write_data(DATA_WIDTH'(i));

        if (full !== 1'b1)
            $fatal(1, "Full flag assertion failed");

        $display("Full condition PASSED");

        // TEST 4: Overflow protection

        $display("\nTEST 4: Overflow protection");

        @(negedge wr_clk);

        wr_en = 1;
        wr_data = 8'hFF;

        repeat (4) @(posedge wr_clk);

        @(negedge wr_clk);

        wr_en = 0;

        if (full !== 1'b1)
            $fatal(1, "Full flag unexpectedly deasserted");

        if (DUT.wr_gray !==
            ($clog2(FIFO_DEPTH)+1)'(
                FIFO_DEPTH ^ (FIFO_DEPTH >> 1)))
            $fatal(1, "Write pointer changed during overflow");

        $display("Overflow protection PASSED");

        // TEST 5: Drain FIFO and verify ordering

        $display("\nTEST 5: Empty condition and FIFO ordering");

        for (int i = 0; i < FIFO_DEPTH; i++)
            read_data(DATA_WIDTH'(i));

        if (empty !== 1'b1)
            $fatal(1, "Empty flag assertion failed");

        // Allow read pointer synchronization

        repeat (4) @(posedge wr_clk);
        #1;

        if (full !== 1'b0)
            $fatal(1, "Full flag deassertion failed");

        $display("Empty condition and FIFO ordering PASSED");

        // TEST 6: Underflow protection

        $display("\nTEST 6: Underflow protection");

        last_rd_data = rd_data;

        @(negedge rd_clk);
        rd_en = 1;

        repeat (4) @(posedge rd_clk);

        @(negedge rd_clk);
        rd_en = 0;

        if (rd_data !== last_rd_data)
            $fatal(1, "Read data changed during underflow");

        if (empty !== 1'b1)
            $fatal(1, "Empty flag unexpectedly deasserted");

        if (DUT.rd_gray !==
            ($clog2(FIFO_DEPTH)+1)'(
                FIFO_DEPTH ^ (FIFO_DEPTH >> 1)))
            $fatal(1, "Read pointer changed during underflow");

        $display("Underflow protection PASSED");

        // TEST 7: Pointer wraparound

        $display("\nTEST 7: Pointer wraparound");

        for (int round = 0; round < 3; round++) begin

            for (int i = 0; i < FIFO_DEPTH; i++)
                write_data(DATA_WIDTH'(round * FIFO_DEPTH + i));

            if (full !== 1'b1)
                $fatal(1, "Full flag failed during wraparound");

            for (int i = 0; i < FIFO_DEPTH; i++)
                read_data(DATA_WIDTH'(round * FIFO_DEPTH + i));

            if (empty !== 1'b1)
                $fatal(1, "Empty flag failed during wraparound");

            repeat (4) @(posedge wr_clk);

        end

        $display("Pointer wraparound PASSED");

        // TEST 8: Concurrent read and write operations

        $display("\nTEST 8: Concurrent read and write");

        reset_fifo();

        fork

            begin : producer

                for (int i = 0; i < 100; i++)
                    write_data(DATA_WIDTH'(i));

            end

            begin : consumer

                for (int i = 0; i < 100; i++)
                    read_data(DATA_WIDTH'(i));

            end

        join

        if (empty !== 1'b1)
            $fatal(1, "FIFO not empty after concurrent transfer");

        $display("Concurrent read and write PASSED");

        // TEST 9: CDC flag behaviour

        $display("\nTEST 9: CDC flag behaviour");

        reset_fifo();

        write_data(8'hAB);

        repeat (4) @(posedge rd_clk);
        #1;

        if (empty !== 1'b0)
            $fatal(1, "Empty flag deassertion failed");

        read_data(8'hAB);

        if (empty !== 1'b1)
            $fatal(1, "Empty flag reassertion failed");

        $display("CDC flag behaviour PASSED");

        // TEST 10: Reset while FIFO contains data

        $display("\nTEST 10: Mid-operation reset");

        write_data(8'h11);
        write_data(8'h22);
        write_data(8'h33);

        reset_fifo();

        write_data(8'h55);
        read_data(8'h55);

        if (empty !== 1'b1)
            $fatal(1, "Post-reset operation failed");

        $display("Mid-operation reset PASSED");

        // Verification completed

        $display("\n========================================");
        $display("ALL ASYNCHRONOUS FIFO TESTS PASSED");
        $display("========================================");

        $finish;

    end

    // Simulation timeout

    initial begin

        #1000000;

        $fatal(1, "Simulation timeout: Possible FIFO deadlock");

    end

endmodule