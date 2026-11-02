`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2025 08:39:43 PM
// Design Name: 
// Module Name: pipes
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


module pipes(

    input logic reset,
    input logic frame_clk,
    input logic game_reset,
    input logic game_freeze,
    
    output logic [9:0] PipeX0, PipeH0,
    output logic [9:0] PipeX1, PipeH1,
    output logic [9:0] PipeX2, PipeH2

    );
    
    localparam SCREEN_W = 640; 
    localparam PIPE_W = 55;
    localparam PIPE_SPACING = 160;
    localparam PIPE_SPEED = 10'd4; 
    
    localparam GAP_MIN = 90;             
    localparam GAP_MAX = 130;            
    
    // used claude.ai to help with random number generation: 
     logic [7:0] lfsr;
    
    always_ff @(posedge frame_clk) begin 
        if (reset || game_reset)
            lfsr <= 8'hA5;  
        else if (!game_freeze)
            lfsr <= {lfsr[6:0], lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3]};
    end 
    
  
    // Generate random gap center position (Y coordinate)
    logic [9:0] rand_gap_y;
    
    always_comb begin
        // Map LFSR to safe range: 100-380 (keeps pipes visible)
        rand_gap_y = 100 + (lfsr % 280);
    end
    
    // Map LFSR to gap size
    function automatic [9:0] get_gap_size(input [7:0] seed);
        return GAP_MIN + (seed[5:0] % (GAP_MAX - GAP_MIN));
    endfunction
    
     initial begin
        PipeX0 = SCREEN_W;
        PipeX1 = SCREEN_W + PIPE_SPACING;
        PipeX2 = SCREEN_W + 2*PIPE_SPACING;
        PipeH0 = 120;
        PipeH1 = 160;
        PipeH2 = 80;
    end
    
    always_ff @(posedge frame_clk) begin
        if (reset || game_reset) begin
            // Reset to starting positions
            PipeX0 <= SCREEN_W;
            PipeX1 <= SCREEN_W + PIPE_SPACING;
            PipeX2 <= SCREEN_W + 2*PIPE_SPACING;
            
            // Initial random heights
            PipeH0 <= 125;
            PipeH1 <= 155;
            PipeH2 <= 90;
        end 
        else if (!game_freeze) begin
            // Move all pipes left at constant speed
            if (PipeX0 > PIPE_SPEED)
                PipeX0 <= PipeX0 - PIPE_SPEED;
            else
                PipeX0 <= 10'd0;
                
            if (PipeX1 > PIPE_SPEED)
                PipeX1 <= PipeX1 - PIPE_SPEED;
            else
                PipeX1 <= 10'd0;
                
            if (PipeX2 > PIPE_SPEED)
                PipeX2 <= PipeX2 - PIPE_SPEED;
            else
                PipeX2 <= 10'd0;
            
            // Wrap-around logic with new random heights
            if (PipeX0 <= PIPE_SPEED) begin
                PipeX0 <= PipeX2 + PIPE_SPACING;
                PipeH0 <= rand_gap_y;  // New random height
            end
            
            if (PipeX1 <= PIPE_SPEED) begin
                PipeX1 <= PipeX0 + PIPE_SPACING;
                PipeH1 <= rand_gap_y;  // New random height
            end
            
            if (PipeX2 <= PIPE_SPEED) begin
                PipeX2 <= PipeX1 + PIPE_SPACING;
                PipeH2 <= rand_gap_y;  // New random height
            end
        end
    end
    
endmodule
