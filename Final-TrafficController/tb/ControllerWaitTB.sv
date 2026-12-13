`timescale 1ns/1ps
import types::*;

module ControllerWaitTB;

    localparam Sensor_T INIT_SENSOR = '{cars: 0, bikes: 0, pedestrians: 0, buses: 0, emergency: 0};

    logic CLOCK_20, reset;
    Sensor_T Entity_Sensors[4][4];
    logic intersection_occupied_sensor;
    Signal_T Traffic_Signals[4];

    // Show lights, controller state, demand, and wait counters in waves
    Signal_T north_sig, east_sig, south_sig, west_sig;
    Intersection_Phase_T phase;
    integer ns_demand, ew_demand;
    integer east_bus_wait_sec, south_ped_wait_sec;
    assign north_sig = Traffic_Signals[NORTH];
    assign east_sig = Traffic_Signals[EAST];
    assign south_sig = Traffic_Signals[SOUTH];
    assign west_sig = Traffic_Signals[WEST];
    assign phase = Intersection_Controller.current_state;
    assign ns_demand = Intersection_Controller.green_machine.ns_demand;
    assign ew_demand = Intersection_Controller.green_machine.ew_demand;
    assign east_bus_wait_sec = Intersection_Controller.green_machine.bus_wait_seconds[EAST];
    assign south_ped_wait_sec = Intersection_Controller.green_machine.ped_wait_seconds[SOUTH];

    Controller Intersection_Controller (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .pause(1'b0),
        .Entity_Sensors(Entity_Sensors),
        .intersection_occupied_sensor(intersection_occupied_sensor),
        .Traffic_Signals(Traffic_Signals)
    );

    // 1 clock = 1ms so sim finishes fast
    defparam Intersection_Controller.timer.CYCLES_PER_MS = 1;
    defparam Intersection_Controller.green_machine.one_sec.CYCLES_PER_MS = 1;

    always #25 CLOCK_20 = ~CLOCK_20;

    initial begin
        CLOCK_20 = 1'b0;
        reset = 1'b1;
        intersection_occupied_sensor = 1'b0;
        Entity_Sensors = '{default: INIT_SENSOR};
        repeat (5) @(posedge CLOCK_20);
        reset = 1'b0;

        // Wait for NS_GREEN
        repeat (1500) @(posedge CLOCK_20);

        // 25 North cars vs 1 East bus -> bus hits 8s max wait and switches to EW_GREEN
        Entity_Sensors[NORTH][Left].cars = 25;
        Entity_Sensors[EAST][Right].buses = 1;
        repeat (12000) @(posedge CLOCK_20);

        // 25 East cars vs 1 South ped -> ped hits 15s max wait and switches to NS_GREEN
        Entity_Sensors = '{default: INIT_SENSOR};
        Entity_Sensors[EAST][Left].cars = 25;
        Entity_Sensors[SOUTH][Crosswalk].pedestrians = 1;
        repeat (19000) @(posedge CLOCK_20);

        // Hold occupied sensor high -> controller stays in ALL_RED_NS until it clears
        Entity_Sensors = '{default: INIT_SENSOR};
        Entity_Sensors[EAST][Left].cars = 5;
        intersection_occupied_sensor = 1'b1;
        repeat (10000) @(posedge CLOCK_20);
        intersection_occupied_sensor = 1'b0;
        repeat (1500) @(posedge CLOCK_20);

        $stop;
    end

endmodule
