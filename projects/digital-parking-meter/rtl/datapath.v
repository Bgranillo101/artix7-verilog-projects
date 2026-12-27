`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2026 01:42:28 PM
// Design Name: 
// Module Name: datapath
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


module datapath(
    input clk100Mhz, rst, add_en, load15, dec_en,
    input [3:0] btn_pulse,
    output reg [9:0] count,
    output zero,
    output reg oflow
    );
    
    wire [9:0] coin = btn_pulse [3] ? 10'd300 :
                      btn_pulse [2] ? 10'd180 :
                      btn_pulse [1] ? 10'd120 : 10'd30;
                      
    wire [15:0] sum;
    assign sum = count + coin;
     
    //cla16 u_cla (.a({6'b0,count}), .b({6'b0,coin}), .cin(1'b0), .sum(sum), .cout());
    
    assign zero = (count == 0);
    
    always @(posedge clk100Mhz)
      if(rst) begin
        count <= 0; oflow <= 0;
        end
      else if (add_en)
       begin 
            if(sum > 999) begin count <= 999;
            oflow <= 1;
            end
            else begin
            count <= sum[9:0];
            oflow <= 0;
            end
      end
      else if (load15)
         begin
        count <= 15; 
        oflow <= 0;
        end
      else if ( dec_en && !zero) begin
        count <= count - 1;
        oflow <= 0;
      end
endmodule
