`timescale 1ns / 1ns
//////////////////////////////////////////////////////////////////////////////////
// Module Name: tps_edges
// Description: Three-Phase Shift (TPS) edge generator without dynamic corrections
//              Generates 8 output signals (Q1-Q8) with precise timing control
//////////////////////////////////////////////////////////////////////////////////

module tps_edges(
    input sys_clk_p,
    input sys_clk_n,
    input rst_n,
    input [9:0] D0,
    input [9:0] D1,
    input [9:0] D2,
    output reg Q1,
    output reg Q2,
    output reg Q3,
    output reg Q4,
    output reg Q5,
    output reg Q6,
    output reg Q7,
    output reg Q8
);

// Parameters - Timing Configuration
parameter CYCLE_PERIOD = 32'd10000;  // T in clock cycles

// Internal signals
wire sys_clk;
reg [31:0] cycle_counter;
reg [9:0] D0_last_state;
reg [9:0] D1_last_state;
reg [9:0] D2_last_state;

// Phase shift in clock cycles
wire [31:0] D0_cycles;
wire [31:0] D1_cycles;
wire [31:0] D2_cycles;

//Correction in clock cycles
wire [31:0] C0_cycles;
wire [31:0] C1_cycles;
wire [31:0] C2_cycles;

// Conversion: cycles = (PERIOD * percentage) / 100000
// Using 64-bit intermediate to prevent overflow
assign D0_cycles = ((64'd0 + CYCLE_PERIOD) * D0) / 64'd1000;
assign D1_cycles = ((64'd0 + CYCLE_PERIOD) * D1) / 64'd1000;
assign D2_cycles = ((64'd0 + CYCLE_PERIOD) * D2) / 64'd1000;

wire [31:0] D0_last_cycles = ((64'd0 + CYCLE_PERIOD) * D0_last_sate) / 64'd1000;
wire [31:0] D1_last_cycles = ((64'd0 + CYCLE_PERIOD) * D1_last_sate) / 64'd1000;
wire [31:0] D2_last_cycles = ((64'd0 + CYCLE_PERIOD) * D2_last_sate) / 64'd1000;
// Corrections: c_i = ΔD_i/4 = (D_i - D_i_prev)/4
assign C0_cycles = (D0_cycles - D0_last_cycles) >> 2;
assign C1_cycles = (D1_cycles - D1_last_cycles) >> 2;
assign C2_cycles = (D2_cycles - D2_last_cycles) >> 2;
// Store previous values at end of each cycle
always @(posedge sys_clk) begin
    if (!rst_n) begin
        D0_last_state <= 10'd0;
        D1_last_state <= 10'd0;
        D2_last_state <= 10'd0;
    end
    else if (cycle_counter == CYCLE_PERIOD - 1) begin
        D0_last_state <= D0;
        D1_last_state <= D1;
        D2_last_state <= D2;
    end
end

// Key frame thresholds (in clock cycles)
wire [31:0] t1_threshold;
wire [31:0] t2_threshold;
wire [31:0] t3_threshold;
wire [31:0] t4_threshold;
wire [31:0] t5_threshold;
wire [31:0] t6_threshold;
wire [31:0] t7_threshold;
wire [31:0] t8_threshold;

// Calculate normalized thresholds (without dynamic corrections c0=c1=c2=0)
// t*₁ = 0.25 - D₀/2 - D₁/2
assign t1_threshold = 
    (CYCLE_PERIOD >> 2) - (D0_cycles >> 1) - (D1_cycles >> 1) 
    + (C0_cycles - C1_cycles);

// t*₂ = 0.25 - D₀/2 + D₁/2
assign t2_threshold = 
    (CYCLE_PERIOD >> 2) - (D0_cycles >> 1) + (D1_cycles >> 1) 
    + (C0_cycles + C1_cycles);

// t*₃ = 0.25 + D₀/2 - D₂/2
assign t3_threshold = 
    (CYCLE_PERIOD >> 2) + (D0_cycles >> 1) - (D2_cycles >> 1)
    + (-C0_cycles-C2_cycles);

// t*₄ = 0.25 + D₀/2 + D₂/2
assign t4_threshold = 
    (CYCLE_PERIOD >> 2) + (D0_cycles >> 1) + (D2_cycles >> 1)
    + (-C0_cycles+C2_cycles);

// t*₅ = 0.75 - D₀/2 - D₁/2
assign t5_threshold = (3 * CYCLE_PERIOD >> 2) - (D0_cycles >> 1) - (D1_cycles >> 1);

// t*₆ = 0.75 - D₀/2 + D₁/2
assign t6_threshold = (3 * CYCLE_PERIOD >> 2) - (D0_cycles >> 1) + (D1_cycles >> 1);

// t*₇ = 0.75 + D₀/2 - D₂/2
assign t7_threshold = (3 * CYCLE_PERIOD >> 2) + (D0_cycles >> 1) - (D2_cycles >> 1);

// t*₈ = 0.75 + D₀/2 + D₂/2
assign t8_threshold = (3 * CYCLE_PERIOD >> 2) + (D0_cycles >> 1) + (D2_cycles >> 1);

// Clock buffer - same as led.v
`ifdef SYNTHESIS
    IBUFDS IBUFDS_inst(
        .O(sys_clk),
        .I(sys_clk_p),
        .IB(sys_clk_n)
    );
`else
    assign sys_clk = sys_clk_p;
`endif

// Cycle counter - counts from 0 to CYCLE_PERIOD-1
always @(posedge sys_clk) begin
    if (!rst_n) begin
        cycle_counter <= 32'd0;
    end
    else if (cycle_counter >= CYCLE_PERIOD - 1) begin
        cycle_counter <= 32'd0;
    end
    else begin
        cycle_counter <= cycle_counter + 32'd1;
    end
end

// Q1 Output Logic: OFF at t*=0, ON at t*₁, OFF at t*₅
always @(posedge sys_clk) begin
    if (!rst_n) begin
        Q1 <= 1'b0;
    end
    else if (cycle_counter == 0) begin
        Q1 <= 1'b0;  // Beginning of cycle: Turn OFF
    end
    else if (cycle_counter == t1_threshold) begin
        Q1 <= 1'b1;  // t*₁: Turn ON
    end
    else if (cycle_counter == t5_threshold) begin
        Q1 <= 1'b0;  // t*₅: Turn OFF
    end
end

// Q2 Output Logic: ON at t*=0, OFF at t*₁, ON at t*₅
always @(posedge sys_clk) begin
    if (!rst_n) begin
        Q2 <= 1'b0;
    end
    else if (cycle_counter == 0) begin
        Q2 <= 1'b1;  // Beginning of cycle: Turn ON
    end
    else if (cycle_counter == t1_threshold) begin
        Q2 <= 1'b0;  // t*₁: Turn OFF
    end
    else if (cycle_counter == t5_threshold) begin
        Q2 <= 1'b1;  // t*₅: Turn ON
    end
end

// Q3 Output Logic: ON at t*=0, OFF at t*₂, ON at t*₆
always @(posedge sys_clk) begin
    if (!rst_n) begin
        Q3 <= 1'b0;
    end
    else if (cycle_counter == 0) begin
        Q3 <= 1'b1;  // Beginning of cycle: Turn ON
    end
    else if (cycle_counter == t2_threshold) begin
        Q3 <= 1'b0;  // t*₂: Turn OFF
    end
    else if (cycle_counter == t6_threshold) begin
        Q3 <= 1'b1;  // t*₆: Turn ON
    end
end

// Q4 Output Logic: OFF at t*=0, ON at t*₂, OFF at t*₆
always @(posedge sys_clk) begin
    if (!rst_n) begin
        Q4 <= 1'b0;
    end
    else if (cycle_counter == 0) begin
        Q4 <= 1'b0;  // Beginning of cycle: Turn OFF
    end
    else if (cycle_counter == t2_threshold) begin
        Q4 <= 1'b1;  // t*₂: Turn ON
    end
    else if (cycle_counter == t6_threshold) begin
        Q4 <= 1'b0;  // t*₆: Turn OFF
    end
end

// Q5 Output Logic: OFF at t*=0, ON at t*₃, OFF at t*₇
always @(posedge sys_clk) begin
    if (!rst_n) begin
        Q5 <= 1'b0;
    end
    else if (cycle_counter == 0) begin
        Q5 <= 1'b0;  // Beginning of cycle: Turn OFF
    end
    else if (cycle_counter == t3_threshold) begin
        Q5 <= 1'b1;  // t*₃: Turn ON
    end
    else if (cycle_counter == t7_threshold) begin
        Q5 <= 1'b0;  // t*₇: Turn OFF
    end
end

// Q6 Output Logic: ON at t*=0, OFF at t*₃, ON at t*₇
always @(posedge sys_clk) begin
    if (!rst_n) begin
        Q6 <= 1'b0;
    end
    else if (cycle_counter == 0) begin
        Q6 <= 1'b1;  // Beginning of cycle: Turn ON
    end
    else if (cycle_counter == t3_threshold) begin
        Q6 <= 1'b0;  // t*₃: Turn OFF
    end
    else if (cycle_counter == t7_threshold) begin
        Q6 <= 1'b1;  // t*₇: Turn ON
    end
end

// Q7 Output Logic: ON at t*=0, OFF at t*₄, ON at t*₈
always @(posedge sys_clk) begin
    if (!rst_n) begin
        Q7 <= 1'b0;
    end
    else if (cycle_counter == 0) begin
        Q7 <= 1'b1;  // Beginning of cycle: Turn ON
    end
    else if (cycle_counter == t4_threshold) begin
        Q7 <= 1'b0;  // t*₄: Turn OFF
    end
    else if (cycle_counter == t8_threshold) begin
        Q7 <= 1'b1;  // t*₈: Turn ON
    end
end

// Q8 Output Logic: OFF at t*=0, ON at t*₄, OFF at t*₈
always @(posedge sys_clk) begin
    if (!rst_n) begin
        Q8 <= 1'b0;
    end
    else if (cycle_counter == 0) begin
        Q8 <= 1'b0;  // Beginning of cycle: Turn OFF
    end
    else if (cycle_counter == t4_threshold) begin
        Q8 <= 1'b1;  // t*₄: Turn ON
    end
    else if (cycle_counter == t8_threshold) begin
        Q8 <= 1'b0;  // t*₈: Turn OFF
    end
end

endmodule
