`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2025 07:40:05 PM
// Design Name: 
// Module Name: final_toplevel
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


module final_toplevel(

    input logic reset, 
    input logic Clk,
    input logic arduino_signal,
    
    output logic led,
    output logic hdmi_tmds_clk_n,
    output logic hdmi_tmds_clk_p,
    output logic [2:0] hdmi_tmds_data_n,
    output logic [2:0] hdmi_tmds_data_p,
    output logic [7:0] hex_segA,
    output logic [3:0] hex_gridA
    );
    
    logic clk_25MHz;
    logic clk_125MHz;
    logic locked;
    logic reset_ah;
    
    //VGA signals
    logic hsync, vsync, vde;
    logic [9:0] drawX, drawY;
    logic [3:0] red, green, blue;
    
     //Bird signals
    logic [9:0] birdX, birdY, birdSize;
    
    //pipe signals
    logic [9:0] PipeX0, PipeH0;
    logic [9:0] PipeX1, PipeH1;
    logic [9:0] PipeX2, PipeH2; 
    
     //background color signals
    logic [3:0] BR, BG, BB;
    logic [3:0] FR, FG, FB;
    
    //fsm signals
    logic game_freeze;
    logic game_reset;
    logic collision;
    logic col0, col1, col2;
    
    logic [7:0] score;
    
    //basic signal assignments
    assign reset_ah = reset;
    assign collision = col0 || col1 || col2;
    assign led = arduino_signal;
    
    clk_wiz_0 clock_wizard(
        .clk_in1(Clk),                  // 100MHz input
        .clk_out1(clk_25MHz),           // 25MHz pixel clock
        .clk_out2(clk_125MHz),          // 125MHz HDMI clock
        .reset(reset_ah),
        .locked(locked)
    ); 
    
    vga_controller vga(
        .pixel_clk(clk_25MHz),
        .reset(reset_ah),
        .hs(hsync),
        .vs(vsync),
        .active_nblank(vde),
        .drawX(drawX),
        .drawY(drawY)
    );
    
    hdmi_tx_0 vga_to_hdmi(
        .pix_clk(clk_25MHz),
        .pix_clkx5(clk_125MHz),
        .pix_clk_locked(locked),
        .rst(reset_ah),
        
        .red(red),
        .green(green),
        .blue(blue),
        .hsync(hsync),
        .vsync(vsync),
        .vde(vde),
        
        .aux0_din(4'b0),
        .aux1_din(4'b0),
        .aux2_din(4'b0),
        .ade(1'b0),
        
        .TMDS_CLK_P(hdmi_tmds_clk_p),
        .TMDS_CLK_N(hdmi_tmds_clk_n),
        .TMDS_DATA_P(hdmi_tmds_data_p),
        .TMDS_DATA_N(hdmi_tmds_data_n)
    );
    
      hex_driver hexA(
        .clk(clk),
        .reset(reset_ah),
        .in({4'h0, 4'h0, score[7:4], score[3:0]}), 
         .hex_seg(hex_segA),
        .hex_grid(hex_gridA)
    );
    
     background_example background_instance(        
        .vga_clk(clk_25MHz),
        .DrawX(drawX),
        .DrawY(drawY),
        .blank(vde),
        .red(BR),
        .green(BG),
        .blue(BB)
    );
    
    birdphysics_final bird(
        .reset(reset_ah),
        .frame_clk(vsync),              // Update on each frame
        .arduino_signal(arduino_signal),      // Jump signal from HC-SR04
        .game_reset(game_reset),
        .game_freeze(game_freeze),
        .BirdX(birdX),
        .BirdY(birdY),
        .BirdS(birdSize)       
    
    );
    
    color_mapper color_instance(
        .DrawX(drawX),
        .DrawY(drawY),
        .BirdX(birdX),
        .BirdY(birdY),
        .Bird_size(birdSize),
        
        .FR(FR),
        .FG(FG),
        .FB(FB),
        
        .PipeX0(PipeX0),
        .PipeH0(PipeH0),
        .PipeX1(PipeX1),
        .PipeH1(PipeH1),
        .PipeX2(PipeX2),
        .PipeH2(PipeH2),
        
        .BR(BR),
        .BG(BG),
        .BB(BB),
        
        .Red(red),
        .Green(green),
        .Blue(blue) 
        
      );
      
      Control Flappy_FSM(
            .vsync(vsync),
            .reset(reset_ah),
            .collision(collision),
            .game_freeze(game_freeze),
            .game_reset(game_reset)      
      
      );
      
      pipes obstacles_instance(
         .reset(reset_ah),
        .frame_clk(vsync),
        .game_reset(game_reset),
        .game_freeze(game_freeze),
        
        .PipeX0(PipeX0),
        .PipeH0(PipeH0),
        
        .PipeX1(PipeX1),
        .PipeH1(PipeH1),
        
        .PipeX2(PipeX2),
        .PipeH2(PipeH2)
      );
    
        
       collision_detector c0 (
            .BirdX(birdX),
            .BirdY(birdY),
            .Bird_size(birdSize),
            .PipeX(PipeX0),
            .PipeH(PipeH0),
            .collision(col0)
        );
        
        collision_detector c1 (
            .BirdX(birdX),
            .BirdY(birdY),
            .Bird_size(birdSize),
            .PipeX(PipeX1),
            .PipeH(PipeH1),
            .collision(col1)
        );
        
        collision_detector c2 (
            .BirdX(birdX),
            .BirdY(birdY),
            .Bird_size(birdSize),
            .PipeX(PipeX2),
            .PipeH(PipeH2),
            .collision(col2)
        );
        
        score score_checker(
             .clk(clk),
            .reset(reset_ah),
            .game_reset(game_reset),
            .game_freeze(game_freeze),
            .BirdX(birdX),
            .PipeX0(PipeX0),
            .PipeX1(PipeX1),
            .PipeX2(PipeX2),
            .score(score)        
        
        );
    
    
endmodule
