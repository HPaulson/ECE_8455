import types::*;
module Simulator
(
		input logic CLOCK_20, reset, load, pause,
        input Direction_T direction,
        input  logic [2:0] increment_by,
        input Entity_T entity_type, // CAR, BIKE, PED, BUS, EMERGENCY
        input Signal_T Traffic_Signals[4], // (N, E, S, W)
        output Sensor_T Entity_Sensors[4][4], // (N, E, S, W)(Left, Right, Bike, Crosswalk)
        output Entity_T Entity_Slots[4][4][96], // See Main for description
        output logic intersection_occupied_sensor
);

    localparam Sensor_T INIT_SENSOR = '{cars: 0, bikes: 0, pedestrians: 0, buses: 0, emergency: 0};
    Sensor_T modified_sensor;
    Lane_T lane;
    logic [2:0] remaining_entities[4][4];
    logic intersection_occupied_internal;
    logic timer_finished;
    logic [15:0] lane_random_counter; // We choose a bit from this counter to use as a pseudo-random toggle for lane selection.
    logic load_latch; // Latches the load signal so we don't load every cycle when pressed
    logic is_NS;
    integer final_slot; // Used to check intersection occupancy for the slot after movement

    // Tick to update the slots and sensors
    Timer simulation_timer (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .pause(pause),
        .duration_ms(150), // Entities advance every 150ms.
        .milliseconds_remaining(),
        .timer_finished_pulse(timer_finished),
        .timer_finished_sticky()
    );

    always_ff @(posedge CLOCK_20) begin
        if (reset) begin
            Entity_Sensors <= '{default: INIT_SENSOR};
            Entity_Slots <= '{default: EMPTY};
            intersection_occupied_sensor <= 1'b0;
            lane_random_counter <= 16'd0;
            load_latch <= 1'b0;
        end
        else begin
            lane_random_counter <= lane_random_counter + 16'd1;
            if (timer_finished) begin
                // Advance entities through the entire queue, but only advance into the intersection if the signal is green.
                intersection_occupied_internal = 1'b0;
                for (int d = 0; d < 4; d++) begin // 4 directions
                    is_NS = (d == 0 || d == 2); // North or South
                    for (int l = 0; l < 4; l++) begin // 4 lanes per direction

                        Entity_Slots[d][l][95] = EMPTY; // Clear the last slot, which has now left our simulation area
                        modified_sensor = INIT_SENSOR; // Clear this lane's sensor counts

                        for (int s = 94; s >= 0; s--) begin
                            if (Entity_Slots[d][l][s] != EMPTY) begin
                                // Update the sensors counts for this lane. We only consider the entities before the intersection,
                                // because we are mimicing a traffic camera that can only see these entities (& they are the only
                                // ones helpful for determining priority anyway). Slots 0-45 for EW & 0-57 for NS
                                if ((is_NS && s <= 57) ||
                                    (!is_NS && s <= 45)) begin
                                    case (Entity_Slots[d][l][s])
                                        CAR:        modified_sensor.cars++;
                                        BIKE:       modified_sensor.bikes++;
                                        PED:        modified_sensor.pedestrians++;
                                        BUS:        modified_sensor.buses++;
                                        EMERGENCY:  modified_sensor.emergency++;
                                    endcase
                                end

                                // Advance the current entity if the next slot is empty AND (the signal is green or the entitiy is not entering the intersection)
                                final_slot = s;

                                if (Entity_Slots[d][l][s+1] == EMPTY &&
                                    (Traffic_Signals[d] == GREEN ||
                                    ((is_NS && s != 57) || (!is_NS && s != 45)))) begin

                                    Entity_Slots[d][l][s+1] = Entity_Slots[d][l][s];
                                    Entity_Slots[d][l][s] = EMPTY;
                                    final_slot = s + 1;
                                end

                                // If the entity's final slot is in the intersection, then the intersection is occupied.
                                if ((is_NS && final_slot >= 58 && final_slot <= 72) ||
                                    (!is_NS && final_slot >= 46 && final_slot <= 65))
                                    intersection_occupied_internal = 1'b1;
                            end
                        end

                        Entity_Sensors[d][l] <= modified_sensor; // Update the sensor output.

                    end

                end
                intersection_occupied_sensor <= intersection_occupied_internal;

            end

            // Load new entities into the queue
            if (!load && load_latch)  load_latch <= 1'b0; // Reset the latch when the load signal is released
            // If lod && the entity is in bounds (Not empty, & not an invalid switch combo)
            else if (load && !load_latch && (CAR <= entity_type && entity_type <= EMERGENCY)) begin
                load_latch <= 1'b1; // Set latch
                case (entity_type)
                    CAR:
                        // Randomly choose left or right lane for cars and emergencies using counter bits 8 and 13
                        begin
                            if (lane_random_counter[8] ^ lane_random_counter[13])
                                lane = Left;
                            else
                                lane = Right;
                        end
                    BIKE: lane = Bike;
                    PED: lane = Crosswalk;
                    BUS: lane = Right; // Buses always run in the right lane because of the bus stops, so we don't need to randomize here.
                    EMERGENCY:
                        begin
                            if (lane_random_counter[8] ^ lane_random_counter[13])
                                lane = Left;
                            else
                                lane = Right;
                        end
                endcase

                // Fill the queue with the new entity, starting from the slot closest to the intersection.
                // N/S queue: 0-35. E/W queue: 0-15.
                for (int d = 0; d < 4; d++) begin
                    for (int l = 0; l < 4; l++) begin
                    // This is ugly, but loop + comparison compiles WAY faster than directly indexing with [direction][lane][i]
                        if (direction == d && lane == l) begin
                            remaining_entities[d][l] = increment_by;
                            for (int i = 35; i >= 0; i--) begin
                                if ((d == NORTH || d == SOUTH || i <= 15) &&
                                    remaining_entities[d][l] > 0 &&
                                    Entity_Slots[d][l][i] == EMPTY) begin

                                    Entity_Slots[d][l][i] = entity_type;
                                    remaining_entities[d][l]--;
                                end
                            end
                        end
                    end
                end
            end
        end
    end

endmodule