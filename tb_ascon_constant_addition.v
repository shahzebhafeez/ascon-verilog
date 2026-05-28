`timescale 1ns / 1ps

module tb_ascon_constant_addition();

    // Inputs
    reg [63:0] x0_in, x1_in, x2_in, x3_in, x4_in;
    reg [3:0]  round_idx;

    // Outputs
    wire [63:0] x0_out, x1_out, x2_out, x3_out, x4_out;

    // Expected Output variable for self-checking
    reg [63:0] expected_x2;
    integer errors = 0;

    // Instantiate the Unit Under Test (UUT)
    ascon_constant_addition uut (
        .x0_in(x0_in), .x1_in(x1_in), .x2_in(x2_in), .x3_in(x3_in), .x4_in(x4_in),
        .round_idx(round_idx),
        .x0_out(x0_out), .x1_out(x1_out), .x2_out(x2_out), .x3_out(x3_out), .x4_out(x4_out)
    );

    // Task for checking results to keep code clean
    task check_results;
        input [3:0] current_round;
        reg [7:0] constant;
        begin
            constant = {(4'd15 - current_round), current_round};
            expected_x2 = x2_in ^ {56'h0, constant};
            
            // Check if modified register x2 is correct
            if (x2_out !== expected_x2) begin
                $display("[ERROR] Round %d: x2_out mismatch! Got %h, Expected %h", current_round, x2_out, expected_x2);
                errors = errors + 1;
            end
            
            // Check if other registers remained unchanged
            if (x0_out !== x0_in || x1_out !== x1_in || x3_out !== x3_in || x4_out !== x4_in) begin
                $display("[ERROR] Round %d: Passthrough register modified incorrectly!", current_round);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        // Initialize Inputs using values from your simulation
        x0_in = 64'ha0400c0600010203;
        x1_in = 64'h0405060708090a0b;
        x2_in = 64'h0c0d0e0f10111213;
        x3_in = 64'h0001020304050607;
        x4_in = 64'h08090a0b0c0d0e0f;
        
        $display("Starting Self-Checking Testbench...");

        // Test Round 0
        round_idx = 4'd0;
        #10;
        check_results(0);
        
        // Test Round 1
        #10;
        round_idx = 4'd1;
        #10;
        check_results(1);

        // Final Report
        if (errors == 0)
            $display("--- TEST PASSED: All constants and passthroughs are correct ---");
        else
            $display("--- TEST FAILED: %d errors detected ---", errors);

        $finish;
    end
      
endmodule