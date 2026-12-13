import types::*;
module Main (
		input logic CLOCK_50,
		input logic [3:0]KEY, // [1] Load, [0] Reset
		input logic [9:0]SW, // [9] Pause/Play Sim, [8] Mode (0=Manual, 1=Auto), [7:6] Direction (00=N, 01=E, 10=S, 11=W), [5:3] Increment By, [2:0] Type (001=Car, 010=Bike, 011=Ped, 100=Bus, 101=Emergency)
		output logic [7:0] VGA_R,
		output logic [7:0] VGA_G,
		output logic [7:0] VGA_B,
		output logic VGA_HS,
		output logic VGA_VS,
		output logic VGA_CLK,
		output logic VGA_BLANK_N,
		output logic VGA_SYNC_N
);

	Signal_T Traffic_Signals[4]; // (N, E, S, W)
	Sensor_T Entity_Sensors[4][4]; // (N, E, S, W)(Left, Right, Bike, Crosswalk)
	// (N, E, S, W)(Left, Right, Bike, Crosswalk)
	// E/W: (16 queue, 30 pre-intersection, 20 intersection, 30 post-intersection)
	// N/S: (36 queue, 22 pre-intersection, 15 intersection, 23 post-intersection)

	// E/W lanes are slightly longer than the N/S ones because of the 4:3 aspect ratio. We want to use the same number
	// of slots for each lane, so the N/S lanes have more queue slots that are not rendered, and they also have
	// slightly less entity slots before and within the intersection. This makes for a more interesting intersection!
	Entity_T Entity_Slots[4][4][96]; 
	
	logic intersection_occupied_sensor;

	// Automatic mode replaces the SW inputs with a PRNG that will add entities at ranom
	Entity_T auto_entity_type;
	Direction_T auto_direction;
	logic [2:0] auto_increment_by;
	logic auto_load;
	logic CLOCK_20;

	// This project is split into three fundamental systems: The simulator, the controller, and the renderer
	// The simulator takes in SW inputs and generates traffic states, which are output and fed to the controller in the form
	// of sensor inputs, which are intended to mimic object-detection cameras that tracks the number of each entity type in each direction.
	// The controller responds according to its logic and outputs the intersection signal states, which are fed (along with additional simulator states
	// for entity position) to the renderer, which generates a VGA output that is displayed on a monitor.

	// This PLL makes two clocks: 25.2MHz for the VGA renderer, which is the standard pixel clock for 640x480@60H
	// And 20MHz clock for the rest of the project. We originally tried using the default 50MHz, but because of
	// the complex combination logic we had timing violations. And we don't need the clock to be that fast anyway,
	// because the simulator is only updating every 150ms.
    PLL clocks (
        .refclk(CLOCK_50),
        .rst(~KEY[0]),
        .outclk_0(CLOCK_20),
        .outclk_1(VGA_CLK)
	);

	TrafficGenerator Traffic_Generator (
		.CLOCK_20(CLOCK_20),
		.reset(~KEY[0]),
		.enable(SW[8]),
		.pause(SW[9]),
		.load(auto_load),
		.direction(auto_direction),
		.entity_type(auto_entity_type),
		.increment_by(auto_increment_by)
	);

	Simulator Traffic_Simulator (
		.CLOCK_20(CLOCK_20),
		.reset(~KEY[0]),
		.pause(SW[9]),
		.load(SW[8] ? auto_load : ~KEY[1]),
		.increment_by(SW[8] ? auto_increment_by : SW[5:3]),
		.Entity_Sensors(Entity_Sensors),
		.Traffic_Signals(Traffic_Signals),
		.intersection_occupied_sensor(intersection_occupied_sensor),
		.direction(SW[8] ? auto_direction : Direction_T'(SW[7:6])),
		.entity_type(SW[8] ? auto_entity_type : Entity_T'(SW[2:0])),
		.Entity_Slots(Entity_Slots)
		);

	Controller Intersection_Controller (
		.CLOCK_20(CLOCK_20),
		.reset(~KEY[0]),
		.pause(SW[9]),
		.intersection_occupied_sensor(intersection_occupied_sensor),
		.Entity_Sensors(Entity_Sensors),
		.Traffic_Signals(Traffic_Signals)
	);

	Renderer VGA_Renderer (
		.reset(~KEY[0]),
		.Traffic_Signals(Traffic_Signals),
		.Entity_Slots(Entity_Slots),
		.VGA_OUT(
			'{VGA_R, VGA_G, VGA_B}
		),
		.VGA_HS(VGA_HS),
		.VGA_VS(VGA_VS),
		.VGA_CLK(VGA_CLK),
		.VGA_BLANK_N(VGA_BLANK_N),
		.VGA_SYNC_N(VGA_SYNC_N)
	);

endmodule