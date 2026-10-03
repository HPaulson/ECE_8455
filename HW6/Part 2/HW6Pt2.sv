module HW6Pt2
	(
		input wire CLOCK_50,
		input wire [1:0]KEY,
		output wire [0:6]HEX0,
		output wire [0:6]HEX1,
		output wire [0:6]HEX2
	);
	
	reg [25:0]clock_cycle_count;
	wire Clock_1Hz;
	wire [11:0] count;
	wire [1:0]rollover;
	
	
	
	ModKCounter #(50_000_000)  ClockDivider (0, CLOCK_50, clock_cycle_count, Clock_1Hz);
	
	ModKCounter #(10) Ones_Counter (~KEY[0], Clock_1Hz, count[3:0], rollover[0]);
	ModKCounter #(10) Tens_Counter (~KEY[0], ~rollover[0], count[7:4], rollover[1]);
	ModKCounter #(10) Hundreds_Counter (~KEY[0], ~rollover[1], count[11:8], );
	
	seven_led Ones_Led (count[3:0], HEX0);
	seven_led Tend_Led (count[7:4], HEX1);
	seven_led Hundreds_Led (count[11:8], HEX2);

		
endmodule