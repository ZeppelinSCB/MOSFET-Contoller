`timescale 1ns / 1ns
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2025 12:38:19 PM
// Design Name: 
// Module Name: led
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module led(
    input sys_clk_p,
    input sys_clk_n,
    input rst_n,
    output reg led
    );

reg[31:0] timer_cnt;
wire sys_clk;

`ifdef SYNTHESIS
    // Real IBUFDS for FPGA synthesis
    IBUFDS IBUFDS_inst(
        .O(sys_clk),
        .I(sys_clk_p),
        .IB(sys_clk_n)
    );
`else
    // Simple behavioral model for simulation
    assign sys_clk = sys_clk_p;
`endif

always @(posedge sys_clk) 
begin
    if (!rst_n)
    begin
        led <= 1'b0;
        timer_cnt <= 32'd0;
    end

    //else if(timer_cnt >= 32'd199_999_999) //1 second
    else if(timer_cnt >= 32'd1000)
    begin
        led <= ~led;
        timer_cnt <= 32'd0;
    end

    else
    begin
        led <= led;
        timer_cnt <=timer_cnt+32'd1;
    end
end
endmodule
