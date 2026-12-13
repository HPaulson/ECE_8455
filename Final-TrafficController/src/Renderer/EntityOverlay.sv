import types::*;

module EntityOverlay (
    input logic [9:0] pixel[2],
    input logic pixel_visible,

    input logic [7:0] VGA_IN[3],
    input Entity_T Entity_Slots[4][4][96],

    output logic [7:0] VGA_OUT[3]
);

    localparam int ENTITY_RADIUS = 3; // Entities are 7x7 pixels

    // Center of the first visible slot in each lane.
    localparam int FIRST_SLOT_COORDS[4][4][2] = '{
        // (N, E, S, W)(Left, Right, Bike, Crosswalk)(X, Y)
        '{'{331, 471}, '{349, 471}, '{366, 471}, '{380, 471}},
        '{'{4, 248},   '{4, 263},   '{4, 276},   '{4, 289}},
        '{'{309, 11},  '{291, 11},  '{273, 11},  '{260, 11}},
        '{'{635, 235}, '{635, 217}, '{635, 204}, '{635, 191}}
    };

    // Distance from the first visible slot to the start of each segment
    // This will be y pixels for N/S, and x pixels for E/W because the lane slots are straight, so no need to
    // have full coords here, just an offset will do.
    localparam int SEGMENT_OFFSET[4][3] = '{
        // (N, E, S, W)(Before Intersection, Intersection, Post Intersection)
        '{0, -175, -292},
        '{0, 240, 399},
        '{0, 175, 292},
        '{0, -240, -400}
    };

    // Direction and spacing between slots in each segment.
    // N/S intersection uses -1 or 1 for direction; its distance is calculated separately below.
    localparam int SLOT_STEP[4][3] = '{
        // (N, E, S, W)(Before Intersection, Intersection, Post Intersection)
        '{-8, -1, -8},
        '{8, 8, 8},
        '{8, 1, 8},
        '{-8, -8, -8}
    };

    localparam logic [7:0] ENTITY_COLORS[5][3] = '{
        // (Car, Bike, Ped, Bus, Emergency)(R, G, B)
        '{8'h00, 8'h66, 8'hFF}, // Blue (Car)
        '{8'h00, 8'hFF, 8'hFF}, // Cyan (Bike)
        '{8'hFF, 8'h00, 8'hFF}, // Magenta (Pedestrian)
        '{8'hFF, 8'hCC, 8'h00}, // Orange (Bus)
        '{8'hFF, 8'h00, 8'h00} // Red (Emergency)
    };

    int entity_x;
    int entity_y;
    int segment;
    int slot_offset;
    int slot_distance;
    int position_offset;
    Entity_T entity;

    always_comb begin
        // Pass through the previous layer unless an entity is drawn.
        VGA_OUT[0] = VGA_IN[0];
        VGA_OUT[1] = VGA_IN[1];
        VGA_OUT[2] = VGA_IN[2];

        entity_x = 0;
        entity_y = 0;
        segment = 0;
        slot_offset = 0;
        slot_distance = 0;
        position_offset = 0;
        entity = EMPTY;

        if (pixel_visible) begin
            // Check each visible slot in each lane to see if the current pixel belongs to an entity.
            for (int d = 0; d < 4; d++) begin
                for (int l = 0; l < 4; l++) begin
                    for (int s = 16; s < 96; s++) begin

                        // The N/S queue extends through slot 35 and is not drawn.
                        if ((d == EAST || d == WEST) || s >= 36) begin

                            // Find the segment and the slot's offset within it.
                            // N/S: 36-57 before, 58-72 in, 73-95 after.
                            // E/W: 16-45 before, 46-65 in, 66-95 after.
                            if (d == NORTH || d == SOUTH) begin
                                if (s <= 57) begin
                                    segment = 0;
                                    slot_offset = s - 36;
                                end
                                else if (s <= 72) begin
                                    segment = 1;
                                    slot_offset = s - 58;
                                end
                                else begin
                                    segment = 2;
                                    slot_offset = s - 73;
                                end
                            end
                            else begin
                                if (s <= 45) begin
                                    segment = 0;
                                    slot_offset = s - 16;
                                end
                                else if (s <= 65) begin
                                    segment = 1;
                                    slot_offset = s - 46;
                                end
                                else begin
                                    segment = 2;
                                    slot_offset = s - 66;
                                end
                            end

                            // N/S has 15 intersection slots spread over 110 pixels.
                            // Integer division produces steps of 7 or 8 pixels.
                            if ((d == NORTH || d == SOUTH) && segment == 1)
                                slot_distance = (slot_offset * 110) / 14;
                            else
                                slot_distance = slot_offset;

                            // Find the position along the road relative to the lane's first visible slot.
                            position_offset =
                                SEGMENT_OFFSET[d][segment] +
                                (slot_distance * SLOT_STEP[d][segment]);

                            entity_x = FIRST_SLOT_COORDS[d][l][0];
                            entity_y = FIRST_SLOT_COORDS[d][l][1];

                            if (d == NORTH || d == SOUTH)
                                entity_y = entity_y + position_offset;
                            else
                                entity_x = entity_x + position_offset;

                            // If this pixel falls inside the slot's 7x7 area, draw the entity in that slot.
                            if (
                                int'(pixel[0]) >= entity_x - ENTITY_RADIUS &&
                                int'(pixel[0]) <= entity_x + ENTITY_RADIUS &&
                                int'(pixel[1]) >= entity_y - ENTITY_RADIUS &&
                                int'(pixel[1]) <= entity_y + ENTITY_RADIUS
                            ) begin
                                entity = Entity_Slots[d][l][s];
                                // We do this instead of != empty because it also ensures the entity is in bounds,
                                if ( CAR <= entity && entity <= EMERGENCY ) begin
                                    // -1 because entity 0 is EMPTY, & the entity_colors array is 0 indexed
                                    VGA_OUT[0] = ENTITY_COLORS[entity - 1][0];
                                    VGA_OUT[1] = ENTITY_COLORS[entity - 1][1];
                                    VGA_OUT[2] = ENTITY_COLORS[entity - 1][2];
                                end
                            end
                        end
                    end
                end
            end
        end
    end

endmodule