`timescale 1ns/1ps
import types::*;

module ControllerEmergencyTB;

    localparam Sensor_T INIT_SENSOR = '{cars: 0, bikes: 0, pedestrians: 0, buses: 0, emergency: 0};

    logic CLOCK_20, reset;
    Sensor_T Entity_Sensors[4][4];
    Signal_T Traffic_Signals[4];

    // Show lights, controller state, and emergency flag in waves
    Signal_T north_sig, east_sig, south_sig, west_sig;
    Intersection_Phase_T phase;
    logic emergency_flag;
    assign north_sig = Traffic_Signals[NORTH];
    assign east_sig = Traffic_Signals[EAST];
    assign south_sig = Traffic_Signals[SOUTH];
    assign west_sig = Traffic_Signals[WEST];
    assign phase = Intersection_Controller.current_state;
    assign emergency_flag = Intersection_Controller.emergency_flag;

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

        // Wait for NS_GREEN, put 10 cars on North
        repeat (1500) @(posedge CLOCK_20);
        Entity_Sensors[NORTH][Left].cars = 10;

        // East emergency interrupts -> yellow -> all-red -> EMERGENCY_E
        Entity_Sensors[EAST][Left].emergency = 1;
        repeat (4000) @(posedge CLOCK_20);

        // Clear East emergency -> since North has traffic, East gets yellow (EMERGENCY_END) before NS_GREEN
        Entity_Sensors[EAST][Left].emergency = 0;
        repeat (4000) @(posedge CLOCK_20);

        // North emergency -> EMERGENCY_N, then clears straight back to NS_GREEN without yellow
        Entity_Sensors[NORTH][Left].emergency = 1;
        repeat (4000) @(posedge CLOCK_20);
        Entity_Sensors[NORTH][Left].emergency = 0;
        repeat (2000) @(posedge CLOCK_20);

        $stop;
    end

endmodule
