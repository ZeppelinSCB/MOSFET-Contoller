`timescale 1ns / 1ns
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2025 02:30:00 PM
// Design Name: 
// Module Name: vtf_tps_edges_test
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Testbench for TPS edges generator module
// 
// Dependencies: tps_edges.v
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// Parameters chosen based on energies-14-04264-v2.pdf
// 
//////////////////////////////////////////////////////////////////////////////////

module vtf_tps_edges_test;

// Inputs
reg sys_clk_p;
reg rst_n;

// Outputs
wire sys_clk_n;
wire Q1, Q2, Q3, Q4, Q5, Q6, Q7, Q8;

// Parameters based on the paper:
// - Switching frequency: 40 kHz (Table 2 from paper)
// - Clock frequency: 200 MHz (5ns period, based on LED test)
// - Switching period = 1/40kHz = 25 μs = 25000 ns
// - CYCLE_PERIOD = 25000 ns / 5 ns = 5000 clock cycles
//
// Phase shift parameters (in 0.001% units):
// - Example values for testing TPS modulation
// - D0 = 5.000% (external phase shift)
// - D1 = 2.500% (H1 internal shift)
// - D2 = 2.500% (H2 internal shift)

// Instantiate the Unit Under Test (UUT)
tps_edges #(
    .CYCLE_PERIOD(32'd5000),    // T = 5000 clock cycles (25 μs at 200 MHz)
    .D0(32'd5000),              // External Phase shift D₀ = 5.000%
    .D1(32'd2500),              // H1 internal shift D₁ = 2.500%
    .D2(32'd2500)               // H2 internal shift D₂ = 2.500%
) uut (
    .sys_clk_p(sys_clk_p),
    .sys_clk_n(sys_clk_n),
    .rst_n(rst_n),
    .Q1(Q1),
    .Q2(Q2),
    .Q3(Q3),
    .Q4(Q4),
    .Q5(Q5),
    .Q6(Q6),
    .Q7(Q7),
    .Q8(Q8)
);

// Clock generation
// 200 MHz clock (period = 5ns, consistent with LED test)
initial begin
    sys_clk_p = 0;
    rst_n = 0;
    #1000;              // Hold reset for 1000 ns
    rst_n = 1;
end

always #2.5 sys_clk_p = ~sys_clk_p;     // Toggle every 2.5 ns -> 200 MHz
assign sys_clk_n = ~sys_clk_p;           // Differential clock

// Optional: Monitor outputs
initial begin
    $display("Starting TPS Edges Simulation");
    $display("Parameters:");
    $display("  CYCLE_PERIOD = %d clock cycles", 5000);
    $display("  D0 = 5.000%% (5000 in 0.001%% units)");
    $display("  D1 = 2.500%% (2500 in 0.001%% units)");
    $display("  D2 = 2.500%% (2500 in 0.001%% units)");
    $display("  Switching Period = 25 us (40 kHz)");
    $display("  Clock Frequency = 200 MHz");
    
    // Monitor signal changes
    $monitor("Time=%0t ns | Q1=%b Q2=%b Q3=%b Q4=%b Q5=%b Q6=%b Q7=%b Q8=%b", 
             $time, Q1, Q2, Q3, Q4, Q5, Q6, Q7, Q8);
    
    // Run simulation for several switching cycles
    #200000;            // Run for 200 μs (8 switching cycles)
    $display("Simulation completed successfully");
    $finish;
end

// Optional: Generate VCD file for waveform viewing
initial begin
    $dumpfile("tps_edges_test.vcd");
    $dumpvars(0, vtf_tps_edges_test);
end

endmodule
