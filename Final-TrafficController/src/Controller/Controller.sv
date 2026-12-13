import types::*;
module Controller
(
		input logic CLOCK_20, reset, pause,
        input Sensor_T Entity_Sensors[4][4], // (N, E, S, W)(Left, Right, Bike, Crosswalk)
        input logic intersection_occupied_sensor, // High if any entity is in the intersection.
        output Signal_T Traffic_Signals[4] // (N, E, S, W)
);

    Intersection_Phase_T current_state, next_state;
    Intersection_Phase_T ending_emergency;
    integer timer_duration;
    wire timer_flip_state;
    wire emergency_flag;
    wire end_ns_green, end_ew_green;
    wire ns_should_yield, ew_should_yield;
    Intersection_Phase_T emergency_state;

    Timer timer (
        .CLOCK_20(CLOCK_20),
        .reset(reset || (current_state != next_state)), // Reset the sticky timer if we are changing states.
        .pause(pause),
        .duration_ms(timer_duration),
        .timer_finished_sticky(timer_flip_state) // Sticky allows us to use the timer as a minimum length, with extra conditions to extend the state if needed.
    );

    // Uses sensor states to determine green & emergency signal timing
    GreenMachine green_machine (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .pause(pause),
        .current_state(current_state),
        .timer_flip_state(timer_flip_state),
        .Entity_Sensors(Entity_Sensors),
        .end_ns_green(end_ns_green),
        .end_ew_green(end_ew_green),
        .ns_should_yield(ns_should_yield),
        .ew_should_yield(ew_should_yield),
        .emergency_flag(emergency_flag),
        .emergency_state(emergency_state)
    );

    /*
    Emergency handling logic:
    - Green: If emergency flag, exit green and go to normal yellow.
    - Yellow: Process as normal. We do not just flip to red instantly because this is a safety hazard.
    - Red: After the minimum all-red time and once the intersection is clear, enter the emergency state.
    - Emergency: Keep the emergency direction green while its emergency flag is active.
    - Emergency end: If the same axis should continue, enter its normal green. Otherwise, give the
      emergency direction yellow, then all-red, before switching directions.
    */

    always_ff @(posedge CLOCK_20) begin
        if (reset) begin
            current_state <= ALL_RED_EW;
            next_state <= ALL_RED_EW;
            ending_emergency <= EMERGENCY_N;
            Traffic_Signals <= '{ RED, RED, RED, RED };
            timer_duration <= 1000;
        end
        else begin
            case (current_state)
                // --NS--
                NS_GREEN: begin
                    Traffic_Signals <= '{ GREEN, RED, GREEN, RED };
                    timer_duration <= 6000; // Min.
                    if (emergency_flag) next_state <= NS_YELLOW;
                    else if (end_ns_green) next_state <= NS_YELLOW;
                end

                NS_YELLOW: begin
                    Traffic_Signals <= '{ YELLOW, RED, YELLOW, RED };
                    timer_duration <= 2000;
                    if (timer_flip_state) next_state <= ALL_RED_NS;
                end

                ALL_RED_NS: begin
                    Traffic_Signals <= '{ RED, RED, RED, RED };
                    timer_duration <= 1000;

                    // Extend the all-red if the intersection is occupied.
                    if (timer_flip_state && !intersection_occupied_sensor) begin
                        if (emergency_flag) next_state <= emergency_state;
                        else next_state <= EW_GREEN;
                    end
                end

                // --EW--
                EW_GREEN: begin
                    Traffic_Signals <= '{ RED, GREEN, RED, GREEN };
                    timer_duration <= 6000; // Min.
                    if (emergency_flag) next_state <= EW_YELLOW;
                    else if (end_ew_green) next_state <= EW_YELLOW;
                end

                EW_YELLOW: begin
                    Traffic_Signals <= '{ RED, YELLOW, RED, YELLOW };
                    timer_duration <= 2000;
                    // No emergency handling because the yellow phase must fully complete.
                    if (timer_flip_state) next_state <= ALL_RED_EW;
                end

                ALL_RED_EW: begin
                    Traffic_Signals <= '{ RED, RED, RED, RED };
                    timer_duration <= 1000;

                    // Extend the all-red if the intersection is occupied.
                    if (timer_flip_state && !intersection_occupied_sensor) begin
                        if (emergency_flag) next_state <= emergency_state;
                        else next_state <= NS_GREEN;
                    end
                end

                // --EMERGENCY--
                EMERGENCY_N: begin
                    Traffic_Signals <= '{ GREEN, RED, RED, RED };

                    if (emergency_flag && emergency_state == EMERGENCY_N)
                        next_state <= EMERGENCY_N;
                    else if (!emergency_flag && !ns_should_yield)
                    // If this direction has traffic, just make the parallel side green and keep going
                        next_state <= NS_GREEN;
                    else begin
                        // but if the other direction has more traffic, transition the emergency lane to yellow &
                        // then give green to the other direction.
                        ending_emergency <= EMERGENCY_N;
                        next_state <= EMERGENCY_END;
                    end
                end

                EMERGENCY_E: begin
                    Traffic_Signals <= '{ RED, GREEN, RED, RED };

                    if (emergency_flag && emergency_state == EMERGENCY_E)
                        next_state <= EMERGENCY_E;
                    else if (!emergency_flag && !ew_should_yield)
                        next_state <= EW_GREEN;
                    else begin
                        ending_emergency <= EMERGENCY_E;
                        next_state <= EMERGENCY_END;
                    end
                end

                EMERGENCY_S: begin
                    Traffic_Signals <= '{ RED, RED, GREEN, RED };

                    if (emergency_flag && emergency_state == EMERGENCY_S)
                        next_state <= EMERGENCY_S;
                    else if (!emergency_flag && !ns_should_yield)
                        next_state <= NS_GREEN;
                    else begin
                        ending_emergency <= EMERGENCY_S;
                        next_state <= EMERGENCY_END;
                    end
                end

                EMERGENCY_W: begin
                    Traffic_Signals <= '{ RED, RED, RED, GREEN };

                    if (emergency_flag && emergency_state == EMERGENCY_W)
                        next_state <= EMERGENCY_W;
                    else if (!emergency_flag && !ew_should_yield)
                        next_state <= EW_GREEN;
                    else begin
                        ending_emergency <= EMERGENCY_W;
                        next_state <= EMERGENCY_END;
                    end
                end

                EMERGENCY_END: begin
                    timer_duration <= 2000;

                    // Only the direction that was green transitions to yellow.
                    case (ending_emergency)
                        EMERGENCY_N: Traffic_Signals <= '{ YELLOW, RED, RED, RED };
                        EMERGENCY_E: Traffic_Signals <= '{ RED, YELLOW, RED, RED };
                        EMERGENCY_S: Traffic_Signals <= '{ RED, RED, YELLOW, RED };
                        EMERGENCY_W: Traffic_Signals <= '{ RED, RED, RED, YELLOW };
                        default:     Traffic_Signals <= '{ RED, RED, RED, RED };
                    endcase

                    if (timer_flip_state) begin
                        if (ending_emergency == EMERGENCY_N || ending_emergency == EMERGENCY_S)
                            next_state <= ALL_RED_NS;
                        else
                            next_state <= ALL_RED_EW;
                    end
                end

                // --DEFAULT--
                default: begin
                    Traffic_Signals <= '{ RED, RED, RED, RED };
                    next_state <= ALL_RED_EW;
                end
            endcase

            current_state <= next_state;
        end
    end

endmodule