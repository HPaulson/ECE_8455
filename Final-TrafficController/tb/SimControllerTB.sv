`timescale 1ns/1ps
import types::*;

module SimControllerTB;

    logic CLOCK_20, reset, load;
    Direction_T direction;
    logic [2:0] increment_by;
    Entity_T entity_type;

    Signal_T Traffic_Signals[4];
    Sensor_T Entity_Sensors[4][4];
    Entity_T Entity_Slots[4][4][96];
    logic intersection_occupied_sensor;

    // Show lights, controller state, and demand in waves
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

    Simulator Traffic_Simulator (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .load(load),
        .pause(1'b0),
        .direction(direction),
        .increment_by(increment_by),
        .entity_type(entity_type),
        .Traffic_Signals(Traffic_Signals),
        .Entity_Sensors(Entity_Sensors),
        .Entity_Slots(Entity_Slots),
        .intersection_occupied_sensor(intersection_occupied_sensor)
    );

    Controller Intersection_Controller (
        .CLOCK_20(CLOCK_20),
        .reset(reset),
        .pause(1'b0),
        .Entity_Sensors(Entity_Sensors),
        .intersection_occupied_sensor(intersection_occupied_sensor),
        .Traffic_Signals(Traffic_Signals)
    );

    // 1 clock = 1ms so sim finishes fast
    defparam Traffic_Simulator.simulation_timer.CYCLES_PER_MS = 1;
    defparam Intersection_Controller.timer.CYCLES_PER_MS = 1;
    defparam Intersection_Controller.green_machine.one_sec.CYCLES_PER_MS = 1;

    always #25 CLOCK_20 = ~CLOCK_20;

    task load_entity(Direction_T dir, Entity_T etype, logic [2:0] count);
        direction = dir;
        entity_type = etype;
        increment_by = count;
        load = 1'b1;
        repeat (2) @(posedge CLOCK_20);
        load = 1'b0;
        repeat (2) @(posedge CLOCK_20);
    endtask

    initial begin
        CLOCK_20 = 1'b0;
        reset = 1'b1;
        load = 1'b0;
        direction = NORTH;
        entity_type = CAR;
        increment_by = 3'd1;
        repeat (5) @(posedge CLOCK_20);
        reset = 1'b0;

        // Wait for NS_GREEN, load 4 North cars and let them cross
        repeat (1500) @(posedge CLOCK_20);
        load_entity(NORTH, CAR, 3'd4);
        repeat (6000) @(posedge CLOCK_20);

        // East bike arrives -> switches to EW_GREEN
        load_entity(EAST, BIKE, 3'd1);
        repeat (8000) @(posedge CLOCK_20);

        // Heavy East traffic + South bus -> South bus hits 8s wait and steals green
        load_entity(EAST, CAR, 3'd7);
        load_entity(EAST, CAR, 3'd7);
        load_entity(SOUTH, BUS, 3'd1);
        repeat (14000) @(posedge CLOCK_20);

        // North emergency -> EMERGENCY_N
        load_entity(NORTH, EMERGENCY, 3'd1);
        repeat (8000) @(posedge CLOCK_20);

        $stop;
    end

endmodule
