`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2025 08:00:55 PM
// Design Name: 
// Module Name: birdphysics_final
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


module birdphysics_final(

    input logic reset,
    input logic frame_clk,
    input logic game_reset,
    input logic game_freeze,
    input logic arduino_signal,
    output logic [9:0] BirdX,
    output logic [9:0] BirdY,
    output logic [9:0] BirdS
    );
    
    parameter int  BIRD_X   = 150;
    parameter int  BIRD_Y0  = 275;
    parameter [9:0] Ball_Y_Min = 0;
    parameter [9:0] Ball_Y_Max = 479;
    
    assign BirdS = 15;
    
    logic signed [9:0] velocity, velocity_next;
    logic signed [9:0] bird_y_next;
    logic jump;
    logic sensor_sync0, sensor_sync1;
    logic sensor_jump_prev;
    logic sensor_jump_edge;
    
    always_ff @(posedge frame_clk or posedge reset or posedge game_reset) begin
        if(reset || game_reset) begin
            sensor_sync0 <= 1'b0;
            sensor_sync1 <= 1'b0;
            sensor_jump_prev <= 1'b0; 
          end 
          else if (!game_freeze) begin 
            sensor_sync0 <= arduino_signal;
            sensor_sync1 <= sensor_sync0;
            sensor_jump_prev <=sensor_sync1;
            end 
      end
            //only on rising edge
            assign sensor_jump_edge = sensor_sync1 & ~sensor_jump_prev;
            
      //combinational physics logic
      
      always_comb begin 
        bird_y_next = BirdY;
        velocity_next = velocity;
        jump = 1'b0;
        
        if(arduino_signal) begin 
            jump = 1'b1; 
        end 
        
        if(jump) begin 
            velocity_next = -10'sd9;
            end else begin
                velocity_next = velocity + 10'sd1; 
            end 
            
            bird_y_next = BirdY + velocity_next; 
       end 
       
       //sequential position logic
       always_ff @(posedge frame_clk) begin
                if( reset || game_reset) begin 
                    BirdX <= BIRD_X;
                    BirdY <= BIRD_Y0;
                    velocity <=0;
                end  
                else if (!game_freeze) begin
                    velocity <= velocity_next;
                    BirdY <=bird_y_next;
                    BirdX <=BIRD_X;
                    
                    if(bird_y_next <= Ball_Y_Min) begin
                         BirdY    <= Ball_Y_Min;
                        velocity <= 0;
                end

            if (bird_y_next >= Ball_Y_Max) begin
                BirdY    <= Ball_Y_Max;
                velocity <= 0;
            end
        end
        // else game_freeze: hold position
    end
          

    
    
    
    
endmodule
