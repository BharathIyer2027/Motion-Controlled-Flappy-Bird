`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2025 08:49:31 PM
// Design Name: 
// Module Name: score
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


module score(

    input logic clk,
    input logic reset,
    input logic game_reset,
    input logic game_freeze,
    
    // Bird position
    input logic [9:0] BirdX,
    
    // Pipe positions
    input logic [9:0] PipeX0,
    input logic [9:0] PipeX1,
    input logic [9:0] PipeX2,
    
    // Score output (0-99)
    output logic [7:0] score

    );
    
    //parameters
    localparam BIRD_X = 150;
    localparam PIPE_WIDTH = 55;
    
    logic scored0, scored1, scored2;
    
    logic [9:0] prev_PipeX0, prev_PipeX1, prev_PipeX2;
    
    //score logic
    
    always_ff @(posedge clk) begin 
        if(reset || game_reset) begin 
            score <= 8'd0; 
            scored0 <= 1'b0;
            scored1 <= 1'b0;
            scored2 <= 1'b0;
            prev_PipeX0 <= 10'd640;
            prev_PipeX1 <= 10'd640;
            prev_PipeX2 <= 10'd640;
         end 
         else if (!game_freeze) begin 
            prev_PipeX0 <= PipeX0;
            prev_PipeX1 <= PipeX1;
            prev_PipeX2 <= PipeX2;
            
            //pipe 0
            if(!scored0 && prev_PipeX0 > BIRD_X && PipeX0 <= BIRD_X) 
                begin 
                score <= score +1;
                scored0 <= 1'b1; 
                end 
                
              //pipe 0
            if(!scored1 && prev_PipeX1 > BIRD_X && PipeX1 <= BIRD_X) 
                begin 
                score <= score +1;
                scored1 <= 1'b1; 
                end 
            
               //pipe 0
            if(!scored2 && prev_PipeX2 > BIRD_X && PipeX2 <= BIRD_X) 
                begin 
                score <= score +1;
                scored2 <= 1'b1; 
                end 
              
             // Reset scored flags when pipes wrap around (go off left side)
            if (PipeX0 > prev_PipeX0) scored0 <= 1'b0;  // Wrapped around
            if (PipeX1 > prev_PipeX1) scored1 <= 1'b0;
            if (PipeX2 > prev_PipeX2) scored2 <= 1'b0;
        end
    end


            
endmodule
