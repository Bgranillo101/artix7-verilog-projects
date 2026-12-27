`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2026 11:23:23 AM
// Design Name: 
// Module Name: bin2bcd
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


module bin2bcd(
    input clk100MHz, rst,
    input [9:0] bin,
    output reg [11:0] bcd
    );
    
    reg [21:0] sh;
    reg [4:0] step;
    
    always @(posedge clk100MHz)
        if(rst)begin
            sh <= 0; step <= 0; bcd <=0;
        end
        else begin
            if (step == 0)
                sh <= {12'd0, bin};
            else if (step == 21)
                bcd <= sh[21:10];
            else if (step[0]) begin
                if (sh[21:18] >= 5) sh[21:18] <= sh[21:18] + 3;
                if (sh[17:14] >= 5) sh[17:14] <= sh[17:14] + 3;
                if (sh[13:10] >= 5) sh[13:10] <= sh[13:10] + 3;
            end
            else
                sh <= sh << 1;
                
                
             step <= (step == 21) ? 0 : step +1;
             
         end  
endmodule
