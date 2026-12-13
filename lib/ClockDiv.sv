module ClockDiv
    #(parameter HZ = 1)
    (
        input wire CLOCK_50,
        output wire Q
    );

    localparam K = 50_000_000 / HZ;

    wire [$clog2(K)-1:0] count;

    ModKCounter #(K) ClockDivider (
        .clk(CLOCK_50),
        .reset(1'b0),
        .count(count)
	);

    assign Q = (count < K/2);

endmodule