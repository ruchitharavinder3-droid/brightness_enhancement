`timescale 1ns / 1ps

module tb_image_enhancement();
    reg clk;
    reg reset;
    reg [23:0] pixel_in;   // Input pixel (RGB)
    wire [23:0] pixel_out; // Output pixel (RGB)

    integer file_in, file_out, i;
    reg [7:0] red, green, blue;

    // Instantiate DUT
    image_enhancement dut (
        .clk(clk),
        .reset(reset),
        .pixel_in(pixel_in),
        .pixel_out(pixel_out)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        #100 reset = 0; // Deassert reset after 100 ns

        // Open input and output files
        file_in = $fopen("vivado.bmp", "rb");
        file_out = $fopen("vivadooutput_150.bmp", "wb");

        if (file_in == 0 || file_out == 0) begin
            $display("Error: Unable to open image files.");
            $finish;
        end

        // Read BMP header and write it to the output file directly (54 bytes)
        for (i = 0; i < 54; i = i + 1) begin
            $fscanf(file_in, "%c", red); // Read header byte
            $fwrite(file_out, "%c", red); // Write header byte to output
        end

        // Test Reset Condition
        reset = 1;
        @(posedge clk);
        reset = 0;

        // Test Edge Cases for Brightness Factor
        test_pixel(24'hFF0000); // Red at max value
        test_pixel(24'h00FF00); // Green at max value
        test_pixel(24'h0000FF); // Blue at max value
        test_pixel(24'h000000); // Black (all channels at min value)
        test_pixel(24'hFFFFFF); // White (all channels at max value)

        // Test Random Pixel Values
        for (i = 0; i < 10; i = i + 1) begin
            pixel_in = {$random} % (24'hFFFFFF + 1); // Generate random RGB values
            @(posedge clk);
            $display("Random Pixel Test - Input: %h, Output: %h", pixel_in, pixel_out);
        end

        // Process Pixel Data from BMP File
        while (!$feof(file_in)) begin
            // Read RGB values from BMP file (BGR format)
            $fscanf(file_in, "%c%c%c", blue, green, red); // Read BGR

            // Combine into a single signal (RGB format for processing)
            pixel_in = {red, green, blue};

            @(posedge clk); // Wait for one clock cycle to process the pixel

            // Write processed RGB values back to BMP file (convert back to BGR)
            $fwrite(file_out, "%c%c%c", 
                pixel_out[7:0], 
                pixel_out[15:8], 
                pixel_out[23:16]); // Write BGR format
        end

        $fclose(file_in);
        $fclose(file_out);
        
        $display("Image processing complete.");
        $stop;
    end

    task test_pixel(input [23:0] test_value);
    begin
        pixel_in = test_value;
        @(posedge clk);
        
        $display("Test Pixel - Input: %h, Output: %h", pixel_in, pixel_out);
    end
    endtask
endmodule
