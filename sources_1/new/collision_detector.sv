`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2025 08:49:03 PM
// Design Name: 
// Module Name: collision_detector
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


module collision_detector(

    input  logic [9:0] BirdX, 
    input  logic [9:0] BirdY, 
    input  logic [9:0] Bird_size,
    input  logic [9:0] PipeX,
    input  logic [9:0] PipeH,       
    output logic collision

    );
    
    localparam SCREEN_W = 640;
    localparam SCREEN_H = 480;
    localparam PIPE_W   = 40;

    logic screen_collision;
    logic pipe_collision;
    logic pipe_overlap_x;
    logic pipe_overlap_y;
    
    logic [9:0] bird_left, bird_right, bird_top, bird_bottom;

    //boundaries
    assign bird_left   = BirdX - Bird_size;
    assign bird_right  = BirdX + Bird_size;
    assign bird_top    = BirdY - Bird_size;
    assign bird_bottom = BirdY + Bird_size;
    
    logic [9:0] pipe_left, pipe_right, pipe_top;

    assign pipe_left  = PipeX;
    assign pipe_right = PipeX + PIPE_W;

    assign pipe_top   = SCREEN_H - PipeH;
    
    //screen collision top or bottom
    assign screen_collision =(bird_top <= 0) ||(bird_bottom >= SCREEN_H);
    
    //horizontal overlap pipe collision 
    assign pipe_overlap_x =(bird_right >= pipe_left) &&(bird_left  <  pipe_right);
    
    //vertical overlap pipe collision
    assign pipe_overlap_y = (bird_bottom >= pipe_top);
    
    //final pipe collision
    assign pipe_collision = pipe_overlap_x && pipe_overlap_y;
    
    //final output 
    assign collision = screen_collision || pipe_collision;

    
endmodule
