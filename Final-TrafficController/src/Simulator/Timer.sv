module Timer  (
        input logic CLOCK_20,
        input logic reset,
        input integer duration_ms,
        input logic pause,
        output integer milliseconds_remaining,
        output logic timer_finished_pulse, // Goes high for one clock cycle when the timer finishes.
        output logic timer_finished_sticky // Goes high when the timer finishes, and stays high until reset.
);

    parameter int CYCLES_PER_MS = 20_000;

    integer clock_cycles_count;
    integer milliseconds_count;

    assign milliseconds_remaining =
        (duration_ms > milliseconds_count) ?
        (duration_ms - milliseconds_count) : 0;

    always_ff @(posedge CLOCK_20) begin
        if (reset) begin
            clock_cycles_count <= 0;
            milliseconds_count <= 0;
            timer_finished_pulse <= 1'b0;
            timer_finished_sticky <= 1'b0;
        end
        else begin
            timer_finished_pulse <= 1'b0;
            if (!pause) begin
                if (clock_cycles_count >= CYCLES_PER_MS - 1) begin
                    clock_cycles_count <= 0;

                    if (milliseconds_count + 1 >= duration_ms) begin
                        milliseconds_count <= 0;
                        timer_finished_pulse <= 1'b1;
                        timer_finished_sticky <= 1'b1;
                    end
                    else milliseconds_count <= milliseconds_count + 1;
                end
                else clock_cycles_count <= clock_cycles_count + 1;
            end
        end
    end

endmodule