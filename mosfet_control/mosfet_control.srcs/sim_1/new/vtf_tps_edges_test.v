`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: vtf_tps_edges_test
// Description: Testbench for TPS edges generator module with dynamic D changes
// 
// Dependencies: tps_edges.v
// 
// Revision 0.02 - Updated for dynamic D0, D1, D2 inputs
// Additional Comments:
// - Tests dynamic phase shift changes
// - Changes D values after several periods to test correction algorithm
//////////////////////////////////////////////////////////////////////////////////

module vtf_tps_edges_test;

// Inputs
reg sys_clk_p;
reg rst_n;
reg [9:0] D0;  // Dynamic input
reg [9:0] D1;  // Dynamic input
reg [9:0] D2;  // Dynamic input

// Outputs
wire sys_clk_n;
wire Q1, Q2, Q3, Q4, Q5, Q6, Q7, Q8;

// Parameters based on the paper:
// - Switching frequency: 40 kHz (Table 2 from paper)
// - Clock frequency: 200 MHz (5ns period)
// - Switching period = 1/40kHz = 25 μs = 25000 ns
// - CYCLE_PERIOD = 25000 ns / 5 ns = 5000 clock cycles
//
// Phase shift parameters (in 0.1% units):
// D0, D1, D2 now range from 0 to 1000 (representing 0.0% to 100.0%)

// Instantiate the Unit Under Test (UUT)
tps_edges #(
    .CYCLE_PERIOD(32'd5000)     // T = 5000 clock cycles (25 μs at 200 MHz)
) uut (
    .sys_clk_p(sys_clk_p),
    .sys_clk_n(sys_clk_n),
    .rst_n(rst_n),
    .D0(D0),                    // Now connected to register
    .D1(D1),                    // Now connected to register
    .D2(D2),                    // Now connected to register
    .Q1(Q1),
    .Q2(Q2),
    .Q3(Q3),
    .Q4(Q4),
    .Q5(Q5),
    .Q6(Q6),
    .Q7(Q7),
    .Q8(Q8)
);

// Clock generation - 200 MHz clock (period = 5ns)
initial begin
    sys_clk_p = 0;
end

always #2.5 sys_clk_p = ~sys_clk_p;     // Toggle every 2.5 ns -> 200 MHz
assign sys_clk_n = ~sys_clk_p;           // Differential clock

// Counter for tracking cycles
integer cycle_count;

// Test stimulus - change D values over time
initial begin
    // Initialize
    rst_n = 0;
    D0 = 10'd0;
    D1 = 10'd0;
    D2 = 10'd0;
    cycle_count = 0;
    
    // Display test information
    $display("========================================");
    $display("Starting TPS Edges Dynamic Test");
    $display("========================================");
    $display("Parameters:");
    $display("  CYCLE_PERIOD = %d clock cycles", 5000);
    $display("  Switching Period = 25 us (40 kHz)");
    $display("  Clock Frequency = 200 MHz");
    $display("  D values in 0.1%% units (0-1000)");
    $display("========================================\n");
    
    // Hold reset for 1000 ns
    #1000;
    rst_n = 1;
    $display("Time=%0t ns | Reset released", $time);
    
    // Phase 1: Initial values (run for 3 cycles)
    // D0 = 5.0%, D1 = 2.5%, D2 = 2.5%
    D0 = 10'd50;
    D1 = 10'd25;
    D2 = 10'd25;
    $display("Time=%0t ns | Phase 1: D0=5.0%%, D1=2.5%%, D2=2.5%%", $time);
    #75000;  // 3 switching cycles @ 25us each
    
    // Phase 2: Change D0 (run for 4 cycles to see correction settle)
    // D0 = 10.0%, D1 = 2.5%, D2 = 2.5%
    D0 = 10'd100;
    D1 = 10'd25;
    D2 = 10'd25;
    $display("\nTime=%0t ns | Phase 2: D0=10.0%%, D1=2.5%%, D2=2.5%% (D0 changed)", $time);
    $display("               Expected correction: c0 = (10.0-5.0)/4 = 1.25%% per cycle");
    #100000; // 4 switching cycles
    
    // Phase 3: Change D1 and D2
    // D0 = 10.0%, D1 = 5.0%, D2 = 3.5%
    D0 = 10'd100;
    D1 = 10'd50;
    D2 = 10'd35;
    $display("\nTime=%0t ns | Phase 3: D0=10.0%%, D1=5.0%%, D2=3.5%% (D1, D2 changed)", $time);
    $display("               Expected corrections:");
    $display("               c1 = (5.0-2.5)/4 = 0.625%% per cycle");
    $display("               c2 = (3.5-2.5)/4 = 0.25%% per cycle");
    #100000; // 4 switching cycles
    
    // Phase 4: Reduce all values
    // D0 = 3.0%, D1 = 1.5%, D2 = 1.0%
    D0 = 10'd30;
    D1 = 10'd15;
    D2 = 10'd10;
    $display("\nTime=%0t ns | Phase 4: D0=3.0%%, D1=1.5%%, D2=1.0%% (All reduced)", $time);
    $display("               Expected corrections (negative):");
    $display("               c0 = (3.0-10.0)/4 = -1.75%% per cycle");
    $display("               c1 = (1.5-5.0)/4 = -0.875%% per cycle");
    $display("               c2 = (1.0-3.5)/4 = -0.625%% per cycle");
    #100000; // 4 switching cycles
    
    // Phase 5: Back to initial values
    D0 = 10'd50;
    D1 = 10'd25;
    D2 = 10'd25;
    $display("\nTime=%0t ns | Phase 5: D0=5.0%%, D1=2.5%%, D2=2.5%% (Back to initial)", $time);
    #75000;  // 3 switching cycles
    
    // Phase 6: Zero phase shifts (special case)
    D0 = 10'd0;
    D1 = 10'd0;
    D2 = 10'd0;
    $display("\nTime=%0t ns | Phase 6: D0=0.0%%, D1=0.0%%, D2=0.0%% (Zero phase)", $time);
    #50000;  // 2 switching cycles
    
    $display("\n========================================");
    $display("Time=%0t ns | Simulation completed successfully", $time);
    $display("========================================");
    $finish;
end

// Monitor signal changes (reduced verbosity - only on changes)
reg [7:0] last_outputs;
wire [7:0] current_outputs = {Q8, Q7, Q6, Q5, Q4, Q3, Q2, Q1};

initial begin
    last_outputs = 8'b0;
end

always @(current_outputs) begin
    if (current_outputs !== last_outputs && rst_n) begin
        $display("Time=%7.1f ns | Q8-Q1=%b_%b_%b_%b_%b_%b_%b_%b", 
                 $time/1.0, Q8, Q7, Q6, Q5, Q4, Q3, Q2, Q1);
        last_outputs = current_outputs;
    end
end

// Track cycle boundaries for debugging
always @(posedge sys_clk_p) begin
    if (rst_n && uut.cycle_counter == 0) begin
        cycle_count = cycle_count + 1;
        if (cycle_count % 1 == 0) begin  // Report every cycle
            $display("\n--- Cycle %0d complete at time %0t ns ---", cycle_count, $time);
            $display("    Current D values: D0=%0d.%0d%%, D1=%0d.%0d%%, D2=%0d.%0d%%",
                    D0/10, D0%10, D1/10, D1%10, D2/10, D2%10);
            $display("    Threshold values:");
            $display("      t1=%0d, t2=%0d, t3=%0d, t4=%0d",
                    uut.t1_threshold, uut.t2_threshold, uut.t3_threshold, uut.t4_threshold);
            $display("      t5=%0d, t6=%0d, t7=%0d, t8=%0d",
                    uut.t5_threshold, uut.t6_threshold, uut.t7_threshold, uut.t8_threshold);
            $display("    Corrections: C0=%0d, C1=%0d, C2=%0d",
                    uut.C0_cycles, uut.C1_cycles, uut.C2_cycles);
        end
    end
end

// Generate VCD file for waveform viewing
initial begin
    $dumpfile("tps_edges_test.vcd");
    $dumpvars(0, vtf_tps_edges_test);
    $dumpvars(0, uut.cycle_counter);
    $dumpvars(0, uut.D0_cycles);
    $dumpvars(0, uut.D1_cycles);
    $dumpvars(0, uut.D2_cycles);
    $dumpvars(0, uut.C0_cycles);
    $dumpvars(0, uut.C1_cycles);
    $dumpvars(0, uut.C2_cycles);
    $dumpvars(0, uut.t1_threshold);
    $dumpvars(0, uut.t2_threshold);
    $dumpvars(0, uut.t3_threshold);
    $dumpvars(0, uut.t4_threshold);
    $dumpvars(0, uut.t5_threshold);
    $dumpvars(0, uut.t6_threshold);
    $dumpvars(0, uut.t7_threshold);
    $dumpvars(0, uut.t8_threshold);
end

endmodule
