import types::*;

module Renderer (
    input logic VGA_CLK,
    input logic reset,

    // See Main for descriptions
    input Signal_T Traffic_Signals[4],
    input Entity_T Entity_Slots[4][4][96],

    output logic [7:0] VGA_OUT[3],
    output logic VGA_HS,
    output logic VGA_VS,
    output logic VGA_BLANK_N,
    output logic VGA_SYNC_N
);

    localparam int SYNC_ON[2] = '{656, 490};
    localparam int SYNC_OFF[2] = '{752, 492};

    logic [9:0] pixel[2]; // Current pixel (X, Y)

    logic sync[2]; // (Hsync, Vsync)
    logic pixel_visible;

    logic [7:0] RGB_bg[3];
    logic [7:0] RGB_Entities[3];

    always_ff @(posedge VGA_CLK or posedge reset) begin
        if (reset) begin
            pixel[0] <= 0;
            pixel[1] <= 0;
            sync[0] <= 1'b1;
            sync[1] <= 1'b1;
            pixel_visible <= 1'b0;
        end
        else begin

            // Position counter
            if (pixel[0] == 799) begin
                pixel[0] <= 0;

                if (pixel[1] == 524)
                    pixel[1] <= 0;
                else
                    pixel[1] <= pixel[1] + 1;
            end
            else begin
                pixel[0] <= pixel[0] + 1;
            end

            // Horizontal sync
            if (pixel[0] == SYNC_ON[0])
                sync[0] <= 1'b0;
            else if (pixel[0] == SYNC_OFF[0])
                sync[0] <= 1'b1;

            // Vertical sync
            if (pixel[0] == 799) begin
                if (pixel[1] == SYNC_ON[1])
                    sync[1] <= 1'b0;
                else if (pixel[1] == SYNC_OFF[1])
                    sync[1] <= 1'b1;
            end

            // Visible area
            pixel_visible <=
                (pixel[0] < 640) &&
                (pixel[1] < 480);
        end
    end

    assign VGA_HS = sync[0];
    assign VGA_VS = sync[1];
    assign VGA_BLANK_N = pixel_visible;
    assign VGA_SYNC_N = 1'b0;

    BackgroundImage BackgroundImage (
        .VGA_CLK(VGA_CLK),
        .pixel(pixel),
        .pixel_visible(pixel_visible),
        .VGA_OUT(RGB_bg)
    );

    EntityOverlay EntityOverlay (
        .pixel(pixel),
        .pixel_visible(pixel_visible),
        .VGA_IN(RGB_bg),
        .Entity_Slots(Entity_Slots),
        .VGA_OUT(RGB_Entities)
    );

    SignalOverlay SignalOverlay (
        .pixel(pixel),
        .pixel_visible(pixel_visible),
        .VGA_IN(RGB_Entities),
        .Traffic_Signals(Traffic_Signals),
        .VGA_OUT(VGA_OUT)
    );

endmodule