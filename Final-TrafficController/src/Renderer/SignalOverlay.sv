import types::*;

module SignalOverlay (
    input logic [9:0] pixel[2],
    input logic pixel_visible,

    input logic [7:0] VGA_IN[3],
    input Signal_T Traffic_Signals[4],

    output logic [7:0] VGA_OUT[3]
);

    localparam int BULB_RADIUS = 3; // 7x7

    localparam int GREEN_SIGNAL_COORDS[4][2] = '{
        // This is the CENTER of the green bulb. The +/- pixels in every direction is added later
        '{347, 286}, // N (X, Y)
        '{259, 262}, // E (X, Y)
        '{308, 197}, // S (X, Y)
        '{386, 237} // W (X, Y)
    };
    
    // Offset of yellow & red bulbs from the green
    localparam int BULB_OFFSET[2][3] = '{
        // (NS, EW)(Red, Yellow, Green)
        '{18, 9, 0},
        '{15, 7, 0}
    };
    localparam logic [7:0] BULB_COLORS [3][3] = '{
        // R, G, B
        '{8'hFF, 8'h00, 8'h00}, // Red
        '{8'hFF, 8'hFF, 8'h00}, // Yellow
        '{8'h00, 8'hFF, 8'h00}  // Green
    };

    int bulb_x;
    int bulb_y;

    always_comb begin
        VGA_OUT = VGA_IN;
        bulb_x = 0;
        bulb_y = 0;

        // If the current pixel is visible, check if it part of an illuminated signal bulb. If so, color it accordingly
     
        if (pixel_visible) begin
            for (int d = 0; d < 4; d++) begin   

                // All signal heads are horizontal relative to the traveling cars, but in the actual VGA
                // image the E/W signals are vertical relative to the screen, so the offset needs to be
                // applied in Y instead of X
                if (d == 0 || d == 2) begin
                    bulb_x = GREEN_SIGNAL_COORDS[d][0] - BULB_OFFSET[0][Traffic_Signals[d]];
                    bulb_y = GREEN_SIGNAL_COORDS[d][1];
                end
                else begin
                    bulb_x = GREEN_SIGNAL_COORDS[d][0];
                    bulb_y = GREEN_SIGNAL_COORDS[d][1] - BULB_OFFSET[1][Traffic_Signals[d]];
                end

                if ((pixel[0] >= bulb_x - BULB_RADIUS) && (pixel[0] <= bulb_x + BULB_RADIUS) &&
                    (pixel[1] >= bulb_y - BULB_RADIUS) && (pixel[1] <= bulb_y + BULB_RADIUS)) begin
                        VGA_OUT = BULB_COLORS[Traffic_Signals[d]];
                    end
            end
        end
    end

endmodule