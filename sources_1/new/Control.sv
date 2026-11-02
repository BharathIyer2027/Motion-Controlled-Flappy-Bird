`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2025 08:28:42 PM
// Design Name: 
// Module Name: Control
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


module Control(

    input logic vsync, 
    input logic reset, 
    input logic collision, 
    
    output logic game_freeze,
    output logic game_reset

    );
    
    typedef enum logic [1:0] {
        play, 
        freeze,
        restart
    } game_state_t;
    
    game_state_t state, next_state;
    
    localparam freeze_time = 16'd60;
    
    logic [15:0] freeze_counter;
    logic collision_reg; 
    
    always_ff @(posedge vsync) begin 
        if(reset) begin 
            collision_reg <=1'b0; 
            end  
        else if(state == play && collision) begin 
            collision_reg <=1'b1; 
         end 
         else if(state == restart) begin 
            collision_reg <=1'b0; 
         end 
         end
         
         always_comb begin 
            next_state = state;
            
            case(state)
                play: begin
                   if(collision && !collision_reg)
                    next_state = freeze;
                    end 
                 freeze: begin 
                    if(freeze_counter >= freeze_time) 
                        next_state = restart; 
                        end 
                  restart: begin 
                    next_state = play;
                  end  
                  
                  default: begin 
                    next_state = play; 
                    end 
                    endcase
                 end 
                 
       always_ff @(posedge vsync or posedge reset) begin
            if (reset) begin
                state <= play;
                freeze_counter <= 16'd0;
            end else begin
                state <= next_state;
                
                // Freeze counter logic
                if (state == freeze) begin
                    if (freeze_counter < freeze_time)
                        freeze_counter <= freeze_counter + 1;
                end else begin
                    freeze_counter <= 16'd0;
                end
            end
        end
        
        assign game_freeze = (state == freeze);
        assign game_reset  = (state == restart);     
            
    
endmodule
