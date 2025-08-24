`timescale 1ns / 1ps

module image_enhancement(
    input clk, // Clock signal
    input reset,
    input [23:0] pixel_in,// RGB Inputs
    output reg [23:0] pixel_out // RGB Outputs
);
  reg [7:0] brightness_factor = 150;
    always @(posedge clk) begin
        // Process Red Component
        if(reset) pixel_out <= 0;
        else 
            if (pixel_in[23:16] + brightness_factor > 255)
                pixel_out [23:16] <= 255;
            else
                pixel_out [23:16] <= pixel_in [23:16] + brightness_factor;
    end

    always @(posedge clk) begin        // Process Green Component
    if(reset) pixel_out <= 0;
        else
             if (pixel_in [15:8] + brightness_factor > 255)
                pixel_out [15:8] <= 255;
            else
                pixel_out [15:8] <= pixel_in [15:8]+ brightness_factor;
    end 

    always @(posedge clk) begin
         // Process Blue Component
         if(reset) pixel_out <= 0;
        else
             if (pixel_in [7:0] + brightness_factor > 255)
                pixel_out [7:0] <= 255;
            else
                pixel_out [7:0] <= pixel_in [7:0] + brightness_factor;
    end


endmodule