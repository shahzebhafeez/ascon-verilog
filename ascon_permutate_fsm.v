`timescale 1ns / 1ps

module ascon_permutate_fsm (
    input  wire        clk,
    input  wire        reset,              // Active high based on Figure 5
    input  wire        permutate_enable,
    input  wire [3:0]  start_round_idx,    // 0 for p^12, 4 for p^8, 6 for p^6
    
    // Status Outputs
    output reg         done,               // High when permutation is complete
    
    // Control Signals to Datapath/Core
    output reg         load_initial_state, // Tells datapath to load input data
    output reg         update_state,       // Tells datapath to capture core output
    output reg [3:0]   round_idx           // 'cntr' routed to the Constant Addition layer
);

    // FSM States mapped to Figure 5
    localparam ST_INITIALIZATION = 1'b0;
    localparam ST_PERMUTATE      = 1'b1; // Encompasses Addition -> Substitution -> Diffusion

    reg state, next_state;
    reg [3:0] cntr, next_cntr;

    // Sequential Logic (State and Counter Registers)
    always @(posedge clk) begin
        if (reset) begin
            state <= ST_INITIALIZATION;
            cntr  <= 4'd0;
        end else begin
            state <= next_state;
            cntr  <= next_cntr;
        end
    end

    // Combinational Logic (State Transitions & Outputs)
    always @(*) begin
        // Default assignments
        next_state         = state;
        next_cntr          = cntr;
        
        load_initial_state = 1'b0;
        update_state       = 1'b0;
        done               = 1'b0;
        round_idx          = cntr;

        case (state)
            // ==========================================
            // STATE: INITIALIZATION
            // ==========================================
            ST_INITIALIZATION: begin
                // Loop here if !permutate_enable
                if (permutate_enable) begin
                    load_initial_state = 1'b1;
                    next_cntr          = start_round_idx; // e.g., load 0, 4, or 6
                    next_state         = ST_PERMUTATE;
                end
            end

            // ==========================================
            // STATE: PERMUTATE (Addition -> Sub -> Diff)
            // ==========================================
            ST_PERMUTATE: begin
                update_state = 1'b1; // Capture the combinational result into the register
                
                // Check if cntr == rounds? (Ascon permutations always end at round 11)
                if (cntr == 4'd11) begin
                    done       = 1'b1;
                    next_state = ST_INITIALIZATION; // Return to init 
                end else begin
                    next_cntr  = cntr + 4'd1;       // Increment round counter
                    next_state = ST_PERMUTATE;      // Loop back
                end
            end

            default: next_state = ST_INITIALIZATION;
        endcase
    end
endmodule