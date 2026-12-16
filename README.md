# Asynchronous FIFO

## Overview

This project implements a parameterized Asynchronous FIFO in SystemVerilog for data transfer between two independent clock domains. The design uses Gray-coded pointers and two-stage synchronizers to handle Clock Domain Crossing (CDC).

## Features

- Parameterized data width and FIFO depth.
- Independent read and write clocks.
- Dual-clock memory architecture.
- Gray-coded pointers for CDC.
- Two-stage flip-flop synchronizers.
- Full and empty flag generation.
- Overflow and underflow protection.
- Automatic pointer wraparound.
- Active-low synchronous resets.

## Design Specifications

| Parameter | Specification |
|---|---|
| HDL | SystemVerilog |
| Default Data Width | 8 bits |
| Default FIFO Depth | 16 |
| CDC Technique | Gray Code and Two-Stage Synchronizers |
| Design Tool | Vivado 2025.2 |

## RTL Architecture

### Block Diagram

```mermaid
flowchart TD

    subgraph WR["Write Clock Domain"]
        WP["Write Pointer & Full Detection"]
        RS["Read Pointer Synchronizer<br/>2-Stage Flip-Flops"]
    end

    subgraph RD["Read Clock Domain"]
        RP["Read Pointer & Empty Detection"]
        WS["Write Pointer Synchronizer<br/>2-Stage Flip-Flops"]
    end

    MEM["Dual-Clock FIFO Memory"]

    WDATA["wr_data"] --> MEM
    MEM --> RDATA["rd_data"]

    WEN["wr_en"] --> WP
    REN["rd_en"] --> RP

    WP -->|wr_addr| MEM
    RP -->|rd_addr| MEM

    WP -->|wr_gray| WS
    WS -->|wr_gray_sync| RP

    RP -->|rd_gray| RS
    RS -->|rd_gray_sync| WP

    WP --> FULL["full"]
    RP --> EMPTY["empty"]

    WCLK["wr_clk"] --> WP
    WCLK --> RS
    WCLK --> MEM

    RCLK["rd_clk"] --> RP
    RCLK --> WS
    RCLK --> MEM
```

| Module | Description |
|---|---|
| `async_fifo.sv` | Top-level module integrating all submodules |
| `fifo_mem.sv` | Dual-clock FIFO memory |
| `cdc_sync.sv` | Two-stage Gray pointer synchronizer |
| `write_ptr_full.sv` | Write pointer generation and full detection |
| `read_ptr_empty.sv` | Read pointer generation and empty detection |

## Working Principle

Binary pointers are used for memory addressing, with an additional wraparound bit to distinguish between full and empty conditions.

The binary pointers are converted into Gray code and transferred across clock domains through two-stage synchronizers.

- **Full Condition:** The two most significant bits of the next Gray write pointer and synchronized Gray read pointer differ, while the remaining bits match.
- **Empty Condition:** The next Gray read pointer matches the synchronized Gray write pointer.

Write operations are restricted when the FIFO is full, and read operations are restricted when the FIFO is empty.

## Design Constraints

- FIFO depth must be a power of two and at least 4.
- Read and write resets must be coordinated.
- Appropriate CDC timing constraints are required for physical implementation.
