`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2025 08:20:14 PM
// Design Name: 
// Module Name: color_mapper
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


module color_mapper(

    input logic [9:0] DrawX, DrawY,
    input logic [9:0] BirdX, BirdY, Bird_size,
    input logic [3:0] FR, FG, FB,
    input logic [9:0] PipeX0, PipeH0,
    input logic [9:0] PipeX1, PipeH1,
    input logic [9:0] PipeX2, PipeH2,
    
    input logic [3:0] BR, BG, BB,
    
    output logic [3:0] Red, Green, Blue
    );
    
    logic ball_on;
    int DistX, DistY, Size;
    
    assign DistX = DrawX - BirdX;
    assign DistY = DrawY - BirdY;
    assign Size = Bird_size;
    
    always_comb begin
        if ((DistX*DistX + DistY*DistY) <= (Size * Size))
            ball_on = 1;
        else
            ball_on = 0;
    end
    
    localparam PIPE_W = 55;
    localparam SCREEN_H = 480;
    
    logic in_p0, in_p1, in_p2;

    assign in_p0 = (DrawX >= PipeX0 && DrawX < PipeX0 + PIPE_W) &&
                   (DrawY >= SCREEN_H - PipeH0);

    assign in_p1 = (DrawX >= PipeX1 && DrawX < PipeX1 + PIPE_W) &&
                   (DrawY >= SCREEN_H - PipeH1);

    assign in_p2 = (DrawX >= PipeX2 && DrawX < PipeX2 + PIPE_W) &&
                   (DrawY >= SCREEN_H - PipeH2);
                   
                   
     always_comb begin
        Red = BR;
        Green = BG;
        Blue = BB;
        
        if(in_p0 || in_p1 || in_p2) begin 
            Red = 4'h0;
            Green = 4'hF;
            Blue = 4'h0;
        end 
        
        if(ball_on) begin 
            Red = FR;
            Green = FG;
            Blue = FB;
        end 
        
        end
    
endmodule
