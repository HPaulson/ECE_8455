module BackgroundImage (
    input logic VGA_CLK,
    input logic [9:0] pixel[2],
    input logic pixel_visible,

    output logic [7:0] VGA_OUT[3]
);

    logic [18:0] rom_address;
    logic [7:0] rom_pixel;

    always_comb begin
        if (pixel_visible)
            // Addr = 640y + x
            rom_address = (pixel[1] * 640) + pixel[0];
        else
            rom_address = 0;
    end

    VGA_ROM_0 Background_ROM (
        .address(rom_address),
        .clock(VGA_CLK),
        .q(rom_pixel)
    );

    always_comb begin
        if (pixel_visible) begin
            // Convert to RGB332
            VGA_OUT = '{
                // R
                {
                    rom_pixel[7:5],
                    rom_pixel[7:5],
                    rom_pixel[7:6]
                },
                // G
                {
                    rom_pixel[4:2],
                    rom_pixel[4:2],
                    rom_pixel[4:3]
                },
                // B
                {
                    rom_pixel[1:0],
                    rom_pixel[1:0],
                    rom_pixel[1:0],
                    rom_pixel[1:0]
                }
            };
        end
        else begin
            VGA_OUT = '{0, 0, 0};
        end
    end

endmodule