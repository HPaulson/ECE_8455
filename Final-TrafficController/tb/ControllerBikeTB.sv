`timescale 1ns/1ps
import types::*;

module ControllerBikeTB;

    localparam Sensor_T INIT_SENSOR = '{cars: 0, bikes: 0, pedestrians: 0, buses: 0, emergency: 0};

    logic CLOCK_20, reset;
    Sensor_T Entity_Sensors[4][4];
    Signal_T Traffic_Signals[4];

    // Show lights, controller state, demand, and bike priority flags in waves
    Signal_T north_sig, east_sig, south_sig, west_sig;
    Intersection_Phase_T phase;
    integer ns_demand, ew_demand;
    logic east_bike_pending, north_bike_pending;
    assign north_sig = Traffic_Signals[NORTH];
    assign east_sig = Traffic_Signals[EAST];
    assign south_sig = Traffic_Signals[SOUTH];
    assign west_sig = Traffic_Signals[WEST];
    assign phase = Intersection_Controller.current_state;
    assign ns_demand = Intersection_Controller.green_machine.ns_demand;
    assign ew_demand = Intersection_Controller.green_machine.ew_demand;
    assign east_bike_pending = Intersection_Controller.green_machine.bike_pending[EAST];
    assign north_bike_pending = Intersection_Controller.green_machine.bike_pending[NORTH];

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

        // Wait for NS_GREEN, light North traffic (<= 20)
        repeat (1500) @(posedge CLOCK_20);
        Entity_Sensors[NORTH][Left].cars = 4;
        repeat (500) @(posedge CLOCK_20);

        // East bike arrives -> light opposing traffic so bike gets priority and switches to EW_GREEN
        Entity_Sensors[EAST][Bike].bikes = 1;
        repeat (9000) @(posedge CLOCK_20);

        // Heavy East traffic (> 20), send a North bike -> gets ignored since East is too busy
        Entity_Sensors = '{default: INIT_SENSOR};
        Entity_Sensors[EAST][Left].cars = 22;
        repeat (500) @(posedge CLOCK_20);
        Entity_Sensors[NORTH][Bike].bikes = 1;
        repeat (7000) @(posedge CLOCK_20);

        // Add 8 North cars so North + margin matches East, then new bike switches to NS_GREEN
        Entity_Sensors[NORTH][Bike].bikes = 0;
        Entity_Sensors[NORTH][Left].cars = 8;
        repeat (5) @(posedge CLOCK_20);
        Entity_Sensors[NORTH][Bike].bikes = 1;
        repeat (4000) @(posedge CLOCK_20);

        $stop;
    end

endmodule
