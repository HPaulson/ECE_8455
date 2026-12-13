`timescale 1ns/1ps
import types::*;

module TrafficGeneratorTB;

    logic CLOCK_20, reset, enable, pause;
    logic load;
    Direction_T direction;
    Entity_T entity_type;
    logic [2:0] increment_by;

    // Show internal busy toggle in waves
    logic busy;
    assign busy = Traffic_Generator.busy;

    TrafficGenerator Traffic_Generator (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .enable(enable),
        .pause(pause),
        .load(load),
        .direction(direction),
        .entity_type(entity_type),
        .increment_by(increment_by)
    );

    // 1 clock = 1ms so sim finishes fast
    defparam Traffic_Generator.event_timer.CYCLES_PER_MS = 1;
    defparam Traffic_Generator.period_timer.CYCLES_PER_MS = 1;

    always #25 CLOCK_20 = ~CLOCK_20;

    initial begin
        CLOCK_20 = 1'b0;
        reset = 1'b1;
        enable = 1'b0;
        pause = 1'b0;
        repeat (5) @(posedge CLOCK_20);
        reset = 1'b0;
        enable = 1'b1;

        // Run 45s to see busy/quiet flips every 20s
        repeat (45000) @(posedge CLOCK_20);

        // Pause check
        pause = 1'b1;
        repeat (5000) @(posedge CLOCK_20);
        pause = 1'b0;
        repeat (5000) @(posedge CLOCK_20);

        $stop;
    end

endmodule
