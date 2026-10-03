module HW6
	(
		input wire [1:0]KEY,
		output wire [9:0]LEDR
	);
	
	ModKCounter counter (~KEY[0], ~KEY[1], LEDR[7:0], LEDR[9]);

		
endmodule