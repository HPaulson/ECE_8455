import types::*;
module TrafficGenerator 
(
        input logic CLOCK_20, reset, enable, pause,
        output logic load,
        output Direction_T direction,
        output Entity_T entity_type,
        output logic [2:0] increment_by
);

    localparam int SEED = 482_947_194;

    integer random_state;
    integer arrival_delay;
    logic event_tick;
    logic period_tick;
    logic busy;

    Timer event_timer(
        .CLOCK_20(CLOCK_20),
        .pause(pause),
        .reset(reset),
        .duration_ms(arrival_delay),
        .milliseconds_remaining(),
        .timer_finished_pulse(event_tick),
        .timer_finished_sticky()
    );

    Timer period_timer (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .pause(pause),
        .duration_ms(20000),
        .milliseconds_remaining(),
        .timer_finished_pulse(period_tick),
        .timer_finished_sticky()
    );

    always_ff @(posedge CLOCK_20) begin

        if (reset) begin
            random_state <= SEED;
            arrival_delay <= 500;
            busy <= 1'b1;
            load <= 1'b0;
            direction <= NORTH;
            entity_type <= CAR;
            increment_by <= 0;
        end

        else begin

            random_state <= {
                random_state[30:0],
                random_state[31] ^ random_state[21] ^ random_state[1] ^ random_state[0]
            };

            load <= 1'b0;

            if (!enable) begin
                arrival_delay <= 500;
                busy <= 1'b1;
            end
            else if (!pause) begin

                // We want to fluctuate between busy and quiet periods to show off the capabilities of the
                // controller, so every 20 seconds we'll set the busy state using one of the rand bits
                if (period_tick)
                    busy <= random_state[20];

                if (event_tick) begin
                    load <= 1'b1;
                    direction <= Direction_T'(random_state[9:8]);

                    // This should keep the distrubution of entities relatively sane
                    if (random_state[17:10] < 220)
                        entity_type <= CAR;
                    else if (random_state[17:10] < 232)
                        entity_type <= BIKE;
                    else if (random_state[17:10] < 244)
                        entity_type <= PED;
                    else if (random_state[17:10] < 253)
                        entity_type <= BUS;
                    else // VERY rare
                        entity_type <= EMERGENCY;

                    // We'll allow multiple spawns per opprotunity in busy but ideally it'll be rare. Not for
                    // emergencies though, because this can get messy & isn't realistic
                    if (random_state[17:10] >= 253)
                        increment_by <= 3'd1;
                    else if (busy && random_state[27:20] < 6) // 2% & BUSY
                        increment_by <= 3'd4; 
                    else if (random_state[27:20] < 3) // 1%
                        increment_by <= 3'd3;
                    else if (random_state[27:20] < 10) // 4%
                        increment_by <= 3'd2;
                    else
                        increment_by <= 3'd1;

                    // We choose a random delay between entity opprotunities to space things out naturally
                    // Busy = 50-305ms,  Quiet = 1200-3247ms
                    if (busy)
                        arrival_delay <= 50 + random_state[28:21];
                    else
                        arrival_delay <= 1200 + random_state[31:21];
                end
            end
        end
    end

endmodule