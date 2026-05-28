`timescale 1ns / 1ps

module tb_ascon_linear_diffusion_layer();

    // Inputs (Sourced from Substitution Layer Outputs)
    reg [63:0] x0_in, x1_in, x2_in, x3_in, x4_in;

    // Outputs
    wire [63:0] x0_out, x1_out, x2_out, x3_out, x4_out;

    // Golden Reference Variables
    reg [63:0] exp0, exp1, exp2, exp3, exp4;
    integer errors;

    // Instantiate Linear Diffusion Layer
    ascon_linear_diffusion_layer uut (
        .x0_in(x0_in), .x1_in(x1_in), .x2_in(x2_in), .x3_in(x3_in), .x4_in(x4_in),
        .x0_out(x0_out), .x1_out(x1_out), .x2_out(x2_out), .x3_out(x3_out), .x4_out(x4_out)
    );

    initial begin
        errors = 0;

        // Initialize with outputs from your Substitution Layer simulation (image_d6a3f8.png)
        x0_in = 64'hac4d060f141516f7;
        x1_in = 64'ha4450a01101010f1;
        x2_in = 64'hffffffffefefef0e;
        x3_in = 64'ha0400406101112f2;
        x4_in = 64'h0c0c080a08090a0b;

        #10;

        // Golden Model Logic (Manual circular rotations)
        exp0 = x0_in ^ ((x0_in >> 19) | (x0_in << 45)) ^ ((x0_in >> 28) | (x0_in << 36));
        exp1 = x1_in ^ ((x1_in >> 61) | (x1_in << 3))  ^ ((x1_in >> 39) | (x1_in << 25));
        exp2 = x2_in ^ ((x2_in >> 1)  | (x2_in << 63)) ^ ((x2_in >> 6)  | (x2_in << 58));
        exp3 = x3_in ^ ((x3_in >> 10) | (x3_in << 54)) ^ ((x3_in >> 17) | (x3_in << 47));
        exp4 = x4_in ^ ((x4_in >> 7)  | (x4_in << 57)) ^ ((x4_in >> 41) | (x4_in << 23));

        // Self-checking comparisons
        if (x0_out !== exp0) begin $display("Error x0: Got %h, Exp %h", x0_out, exp0); errors = errors + 1; end
        if (x1_out !== exp1) begin $display("Error x1: Got %h, Exp %h", x1_out, exp1); errors = errors + 1; end
        if (x2_out !== exp2) begin $display("Error x2: Got %h, Exp %h", x2_out, exp2); errors = errors + 1; end
        if (x3_out !== exp3) begin $display("Error x3: Got %h, Exp %h", x3_out, exp3); errors = errors + 1; end
        if (x4_out !== exp4) begin $display("Error x4: Got %h, Exp %h", x4_out, exp4); errors = errors + 1; end

        #10;
        if (errors == 0)
            $display("--- SUCCESS: Linear Diffusion Layer matches golden model ---");
        else
            $display("--- FAILURE: %d errors detected in diffusion logic ---", errors);

        $display("Final Permutation Outputs:");
        $display("x0: %h", x0_out);
        $display("x1: %h", x1_out);
        $display("x2: %h", x2_out);
        $display("x3: %h", x3_out);
        $display("x4: %h", x4_out);

        $finish;
    end
endmodule