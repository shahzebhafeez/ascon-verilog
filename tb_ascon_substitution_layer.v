`timescale 1ns / 1ps

module tb_ascon_substitution_layer();

    // Inputs (Sourced from Constant Addition Outputs)
    reg [63:0] x0_in, x1_in, x2_in, x3_in, x4_in;

    // Outputs
    wire [63:0] x0_out, x1_out, x2_out, x3_out, x4_out;

    // Internal golden model variables
    reg [63:0] tx0, tx1, tx2, tx3, tx4;
    reg [63:0] y0, y1, y2, y3, y4;
    reg [63:0] exp0, exp1, exp2, exp3, exp4;
    integer errors = 0;

    // Instantiate Substitution Layer
    ascon_substitution_layer uut (
        .x0_in(x0_in), .x1_in(x1_in), .x2_in(x2_in), .x3_in(x3_in), .x4_in(x4_in),
        .x0_out(x0_out), .x1_out(x1_out), .x2_out(x2_out), .x3_out(x3_out), .x4_out(x4_out)
    );

    initial begin
        // Initialize with outputs from your Constant Addition simulation
        x0_in = 64'ha0400c0600010203;
        x1_in = 64'h0405060708090a0b;
        x2_in = 64'h0c0d0e0f101112f2; // Value after pC (Round 1)
        x3_in = 64'h0001020304050607;
        x4_in = 64'h08090a0b0c0d0e0f;

        #10;

        // Manual Behavioral Modeling for Check
        tx0 = x0_in ^ x4_in;
        tx4 = x4_in ^ x3_in;
        tx2 = x2_in ^ x1_in;
        tx1 = x1_in;
        tx3 = x3_in;

        y0 = tx0 ^ (~tx1 & tx2);
        y1 = tx1 ^ (~tx2 & tx3);
        y2 = tx2 ^ (~tx3 & tx4);
        y3 = tx3 ^ (~tx4 & tx0);
        y4 = tx4 ^ (~tx0 & tx1);

        exp0 = y0 ^ y4;
        exp1 = y1 ^ y0;
        exp2 = ~y2;
        exp3 = y3 ^ y2;
        exp4 = y4;

        // Self-checking logic using standard Verilog syntax
        if (x0_out !== exp0) begin $display("Error x0: Got %h, Exp %h", x0_out, exp0); errors = errors + 1; end
        if (x1_out !== exp1) begin $display("Error x1: Got %h, Exp %h", x1_out, exp1); errors = errors + 1; end
        if (x2_out !== exp2) begin $display("Error x2: Got %h, Exp %h", x2_out, exp2); errors = errors + 1; end
        if (x3_out !== exp3) begin $display("Error x3: Got %h, Exp %h", x3_out, exp3); errors = errors + 1; end
        if (x4_out !== exp4) begin $display("Error x4: Got %h, Exp %h", x4_out, exp4); errors = errors + 1; end

        if (errors == 0)
            $display("--- SUCCESS: Substitution layer correctly processed pC outputs ---");
        else
            $display("--- FAILURE: %d errors detected in substitution logic ---", errors);

        $finish;
    end
endmodule