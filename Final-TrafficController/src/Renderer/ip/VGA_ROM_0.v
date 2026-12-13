// ROM: 1-PORT, 307200 x 8 bits, registered output.
// This is the compact equivalent of the Quartus-generated ROM wrapper.
module VGA_ROM_0 (
    input  wire [18:0] address,
    input  wire        clock,
    output wire [7:0]  q
);
    wire [7:0] rom_q;

    altsyncram altsyncram_component (
        .address_a    (address),
        .clock0      (clock),
        .q_a         (rom_q),
        .aclr0       (1'b0),
        .aclr1       (1'b0),
        .address_b   (1'b0),
        .addressstall_a(1'b0),
        .addressstall_b(1'b0),
        .byteena_a   (1'b1),
        .byteena_b   (1'b1),
        .clock1      (1'b1),
        .clocken0    (1'b1),
        .clocken1    (1'b1),
        .clocken2    (1'b1),
        .clocken3    (1'b1),
        .data_a      (8'd0),
        .data_b      (8'd0),
        .eccstatus   (),
        .q_b         (),
        .rden_a      (1'b1),
        .rden_b      (1'b0),
        .wren_a      (1'b0),
        .wren_b      (1'b0)
    );

    defparam
        altsyncram_component.address_aclr_a = "NONE",
        altsyncram_component.clock_enable_input_a = "BYPASS",
        altsyncram_component.clock_enable_output_a = "BYPASS",
        altsyncram_component.init_file = "intersection_640x480_rgb332.mif",
        altsyncram_component.intended_device_family = "Cyclone V",
        altsyncram_component.lpm_hint = "ENABLE_RUNTIME_MOD=NO",
        altsyncram_component.lpm_type = "altsyncram",
        altsyncram_component.numwords_a = 307200,
        altsyncram_component.operation_mode = "ROM",
        altsyncram_component.outdata_aclr_a = "NONE",
        altsyncram_component.outdata_reg_a = "CLOCK0",
        altsyncram_component.widthad_a = 19,
        altsyncram_component.width_a = 8,
        altsyncram_component.width_byteena_a = 1;

    assign q = rom_q;
endmodule
