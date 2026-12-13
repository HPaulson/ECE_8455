import types::*;

module GreenMachine 
(
    input logic CLOCK_20, reset, pause, timer_flip_state,
    input Intersection_Phase_T current_state,
    input Sensor_T Entity_Sensors[4][4],
    output logic end_ns_green, end_ew_green, emergency_flag,
    output logic ns_should_yield, ew_should_yield,
    output Intersection_Phase_T emergency_state
);

    localparam integer SWITCH_MARGIN    = 5; // We don't want to switch constantly if the demand is ~ equal, so the diff must surpass this margin

     // Busses & peds have a higher weight than cars seperately, but if there is heavy car traffic, they will still get outwighed by the cars.
     // So, we will have max waits to allow them through even in this case, that way a ped isn't waiting forever because of constant traffic.
    localparam integer PED_MAX_WAIT     = 15;
    localparam integer BUS_MAX_WAIT     = 8;
    localparam integer BIKE_MAX_OPPOSING_DEMAND = 20; // Maximum opposing demand for a new bike to receive special priority.
    localparam integer BIKE_SWITCH_MARGIN = 10; // Density required in our lane to justify a bike switch during opposing lanes have heavy traffic

    localparam Weight_T Weights = '{
        CAR: 1,
        BIKE: 6,
        PEDESTRIAN: 4,
        BUS: 15 // This might feel high, but busses can get very late because of heavy traffic which can make riders miss transfers, compounding the problem.    };
    };

    integer ns_demand;
    integer ew_demand;

    // NESW
    integer previous_bikes[4];
    integer ped_wait_seconds[4];
    integer bus_wait_seconds[4];
    logic bike_pending[4];

    logic one_second_tick;


    // One second timer used to track waiting times for peds and busses
    Timer one_sec (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .pause(pause),
        .duration_ms(1000),
        .timer_finished_pulse(one_second_tick)
    );


    // Calculate weighted demand for each direction
    always_comb begin
        ns_demand = 0;
        ew_demand = 0;

        for (int lane = 0; lane < 4; lane++) begin

            // North
            ns_demand += Entity_Sensors[0][lane].cars * Weights.CAR;
            ns_demand += Entity_Sensors[0][lane].bikes * Weights.BIKE;
            ns_demand += Entity_Sensors[0][lane].pedestrians * Weights.PEDESTRIAN;
            ns_demand += Entity_Sensors[0][lane].buses * Weights.BUS;

            // South
            ns_demand += Entity_Sensors[2][lane].cars * Weights.CAR;
            ns_demand += Entity_Sensors[2][lane].bikes * Weights.BIKE;
            ns_demand += Entity_Sensors[2][lane].pedestrians * Weights.PEDESTRIAN;
            ns_demand += Entity_Sensors[2][lane].buses * Weights.BUS;


            // East
            ew_demand += Entity_Sensors[1][lane].cars * Weights.CAR;
            ew_demand += Entity_Sensors[1][lane].bikes * Weights.BIKE;
            ew_demand += Entity_Sensors[1][lane].pedestrians * Weights.PEDESTRIAN;
            ew_demand += Entity_Sensors[1][lane].buses * Weights.BUS;


            // West
            ew_demand += Entity_Sensors[3][lane].cars * Weights.CAR;
            ew_demand += Entity_Sensors[3][lane].bikes * Weights.BIKE;
            ew_demand += Entity_Sensors[3][lane].pedestrians * Weights.PEDESTRIAN;
            ew_demand += Entity_Sensors[3][lane].buses * Weights.BUS;
        end
    end




    // Determine the emergency state & flag
    always_comb begin

        emergency_flag = 1'b0;
        emergency_state = ALL_RED_EW;

        if (Entity_Sensors[0][0].emergency > 0 || Entity_Sensors[0][1].emergency > 0) begin
            emergency_state = EMERGENCY_N;
            emergency_flag = 1'b1;
        end

        else if (Entity_Sensors[1][0].emergency > 0 || Entity_Sensors[1][1].emergency > 0) begin
            emergency_state = EMERGENCY_E;
            emergency_flag = 1'b1;
        end

        else if (Entity_Sensors[2][0].emergency > 0 || Entity_Sensors[2][1].emergency > 0) begin
            emergency_state = EMERGENCY_S;
            emergency_flag = 1'b1;
        end

        else if (Entity_Sensors[3][0].emergency > 0 || Entity_Sensors[3][1].emergency > 0) begin
            emergency_state = EMERGENCY_W;
            emergency_flag = 1'b1;
        end
    end


    // Tracking for newly arrived bikes
    // For bikes, we ideally want them to have 0 wait time because momentum on a bike is much harder to regain than in a vehicle or on foot.
    // So, we track when they first enter the intersection and try to give them priority to get green before they have to stop.
    // If they cannot get the green immediately (after min green on other side), however, then they have no special priority because they have already
    // lost momentum.
    always_ff @(posedge CLOCK_20) begin
        if (reset) begin
            for (int d = 0; d < 4; d++) begin
                previous_bikes[d] <= 0;
                bike_pending[d] <= 1'b0;
                ped_wait_seconds[d] <= 0;
                bus_wait_seconds[d] <= 0;
            end
        end
        else begin
            for (int d = 0; d < 4; d++) begin

                previous_bikes[d] <= Entity_Sensors[d][Bike].bikes;

                // Clear priorty because the light is green
                if (((current_state == NS_GREEN) && ((d == 0) || (d == 2))) ||
                    ((current_state == EW_GREEN) && ((d == 1) || (d == 3)))) begin

                    bike_pending[d] <= 1'b0;
                end

                // Give an incoming bike with momentum priority if the opposing lanes don't have *too* much traffic. We really want them to be able
                // to maintain momentum, and try our best, but can't do it at the expense of tons and tons of traffic for just one bike. However, if
                // there is enough demand also in our lane (margin), then we will still switch for the bike. This is so that in a case wehre there is
                // equally heavy traffic in both directions, we will switch to the one with the bike to protect it's momentum, because the cars are
                // equal either way.
                else if (Entity_Sensors[d][Bike].bikes > previous_bikes[d]) begin

                    // N/S Bike approaching red
                    if (((d == 0) || (d == 2)) &&
                        (current_state == EW_GREEN) &&
                        (
                            (ew_demand <= BIKE_MAX_OPPOSING_DEMAND) ||
                            (ns_demand + BIKE_SWITCH_MARGIN >= ew_demand)
                        )) begin

                        bike_pending[d] <= 1'b1;
                    end

                    // E/W Bike approaching red
                    else if (((d == 1) || (d == 3)) &&
                            (current_state == NS_GREEN) &&
                            (
                                (ns_demand <= BIKE_MAX_OPPOSING_DEMAND) ||
                                (ew_demand + BIKE_SWITCH_MARGIN >= ns_demand)
                            )) begin

                        bike_pending[d] <= 1'b1;
                    end

                    else begin
                        bike_pending[d] <= 1'b0;
                    end
                end

                if (one_second_tick) begin

                    if (((current_state == NS_GREEN) && ((d == 0) || (d == 2))) ||
                        ((current_state == EW_GREEN) && ((d == 1) || (d == 3)))) begin

                        ped_wait_seconds[d] <= 0;
                        bus_wait_seconds[d] <= 0;
                    end
                    else begin

                        if (Entity_Sensors[d][Crosswalk].pedestrians > 0)
                            ped_wait_seconds[d] <= ped_wait_seconds[d] + 1;
                        else
                            ped_wait_seconds[d] <= 0;

                        if (Entity_Sensors[d][Right].buses > 0)
                            bus_wait_seconds[d] <= bus_wait_seconds[d] + 1;
                        else
                            bus_wait_seconds[d] <= 0;
                    end
                end
            end
        end
    end

    assign ns_should_yield =
        bike_pending[1] ||
        bike_pending[3] ||

        (ped_wait_seconds[1] >= PED_MAX_WAIT) ||
        (ped_wait_seconds[3] >= PED_MAX_WAIT) ||

        (bus_wait_seconds[1] >= BUS_MAX_WAIT) ||
        (bus_wait_seconds[3] >= BUS_MAX_WAIT) ||

        ((ns_demand == 0) && (ew_demand > 0)) ||
        (ew_demand > ns_demand + SWITCH_MARGIN);

    assign ew_should_yield =
        bike_pending[0] ||
        bike_pending[2] ||

        (ped_wait_seconds[0] >= PED_MAX_WAIT) ||
        (ped_wait_seconds[2] >= PED_MAX_WAIT) ||

        (bus_wait_seconds[0] >= BUS_MAX_WAIT) ||
        (bus_wait_seconds[2] >= BUS_MAX_WAIT) ||

        ((ew_demand == 0) && (ns_demand > 0)) ||
        (ns_demand > ew_demand + SWITCH_MARGIN);
    
    assign end_ns_green = timer_flip_state && ns_should_yield;
    assign end_ew_green = timer_flip_state && ew_should_yield;

endmodule