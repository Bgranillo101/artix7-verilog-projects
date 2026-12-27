`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2026 11:36:23 AM
// Design Name: 
// Module Name: sevenseg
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


module bcd_seven_1digit(
    input [3:0] bcd,
    output reg [7:1] seven
    );
    
    always @(bcd)
    begin
        case(bcd)
            0: seven = 7'b1000000;
            1: seven = 7'b1111001;
            2: seven = 7'b0100100;
            3: seven = 7'b0110000;
            4: seven = 7'b0011001;
            5: seven = 7'b0010010;
            6: seven = 7'b0000010;
            7: seven = 7'b1111000;
            8: seven = 7'b0000000;
            9: seven = 7'b0011000;
            10: seven = 7'b1110111;
            default: seven = 7'b1111111;
         endcase
     end
endmodule


module sevenseg #(parameter REFRESH = 100_000) 
(
    input clk100Mhz, rst,
    input [11:0] bcd,
    input blank,
    output reg [7:0] anode,
    output [7:1] cathode,
    output DP
    );
    
    reg [16:0] cnt;
    reg [1:0] sel;
    reg [3:0] digit;
    
    assign DP = 1;
    
    always @(posedge clk100Mhz)
        if(rst) begin
            cnt <= 0; sel <=0;
        end 
        else if (cnt == REFRESH - 1) begin
            cnt <= 0;
            sel <= (sel == 3) ? 0 : sel + 1;
        end
        else 
            cnt <= cnt + 1;
            
     always @(*) begin
        anode = 8'b1111_1111;
        digit = bcd[3:0];
        case(sel)
            0: anode[0] = 0;
            1: begin anode[1] = 0; digit = bcd[7:4]; end
            2: begin anode[2] = 0; digit = bcd[11:8]; end
            3: begin anode[3] = 0; digit = 4'd0; end
        endcase
        if (blank) anode = 8'b1111_1111;
      end 
      
      bcd_seven_1digit dec (digit, cathode);  
    
    endmodule