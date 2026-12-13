module ModKCounter
	#( parameter K = 20)
	(
		input wire clk, reset,
		output reg [$clog2(K)-1:0]count = 0,
		output wire rollover
	);
	
	assign rollover = count == K-1;
		
	always @(posedge clk or posedge reset) begin
		
		if (reset) begin
			count <= 0;
		end
		else if (count == K-1) begin
				count <= 0;
		end
		else count <= count + 1;
	end
endmodule