`timescale 1ns/1ps
import types::*;

module ControllerSwitchTB;

    localparam Sensor_T INIT_SENSOR = '{cars: 0, bikes: 0, pedestrians: 0, buses: 0, emergency: 0};

    logic CLOCK_20, reset;
    Sensor_T Entity_Sensors[4][4];
    Signal_T Traffic_Signals[4];

    // Show lights, controller state, and demand in the default wave window
    Signal_T north_sig, east_sig, south_sig, west_sig;
    Intersection_Phase_T phase;
    integer ns_demand, ew_demand;
    assign north_sig = Traffic_Signals[NORTH];
    assign east_sig = Traffic_Signals[EAST];
    assign south_sig = Traffic_Signals[SOUTH];
    assign west_sig = Traffic_Signals[WEST];
    assign phase = Intersection_Controller.current_state;
    assign ns_demand = Intersection_Controller.green_machine.ns_demand;
    assign ew_demand = Intersection_Controller.green_machine.ew_demand;

    Controller Intersection_Controller (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .pause(1'b0),
        .Entity_Sensors(Entity_Sensors),
        .intersection_occupied_sensor(1'b0),
        .Traffic_Signals(Traffic_Signals)
    );

    // 1 clock = 1ms so sim finishes fast
    defparam Intersection_Controller.timer.CYCLES_PER_MS = 1;
    defparam Intersection_Controller.green_machine.one_sec.CYCLES_PER_MS = 1;

    always #25 CLOCK_20 = ~CLOCK_20;

    initial begin
        CLOCK_20 = 1'b0;
        reset = 1'b1;
        Entity_Sensors = '{default: INIT_SENSOR};
        repeat (5) @(posedge CLOCK_20);
        reset = 1'b0;

        // Wait for NS_GREEN
        repeat (1500) @(posedge CLOCK_20);

        // 2 North cars vs 6 East cars (diff is 4 <= SWITCH_MARGIN of 5, so NS stays green)
        Entity_Sensors[NORTH][Left].cars = 2;
        Entity_Sensors[EAST][Left].cars = 6;
        repeat (7000) @(posedge CLOCK_20);

        // Bump East to 8 -> passes margin and switches to EW_GREEN
        Entity_Sensors[EAST][Left].cars = 8;
        repeat (3500) @(posedge CLOCK_20);

        // Clear East, put 1 North car -> switches back since EW has 0 demand
        Entity_Sensors = '{default: INIT_SENSOR};
        Entity_Sensors[NORTH][Left].cars = 1;
        repeat (9500) @(posedge CLOCK_20);

        $stop;
    end

endmodule
