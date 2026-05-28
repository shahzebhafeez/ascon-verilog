# ASCON Authenticated Encryption on FPGA

A hardware accelerator for the NIST Lightweight Cryptography (LWC) standard cipher, **ASCON**, designed in Verilog and verified on a DE10-Lite FPGA (Intel Cyclone V).

## Project Structure
- **Verilog Source files (`*.v`)**:
  - `ascon_top.v`: Top-level module coordinating key, nonce, associated data, and plaintext/ciphertext routing.
  - `ascon_datapath.v`: Main data processing paths (state register mapping, permutations, XORs).
  - `ascon_fsm.v`: Finite State Machine controlling encryption, decryption, and processing phases.
  - `ascon_permutation_core.v`: Implements the 320-bit core permutation including substitution and diffusion layers.
  - `ascon_substitution_layer.v`: 5-bit S-box mapping for non-linear operations.
  - `ascon_linear_diffusion_layer.v`: Linear diffusion mapping using circular shifts.
  - `ascon_constant_addition.v`: Modulo round constant additions.
  - `ascon_rup_buffer.v`: Decryption buffer verifying tag authentication before outputting plaintext (security measure).
- **Testbenches (`tb_*.v`)**: Comprehensive ModelSim test verification suites.
- **Quartus Projects (`*.qpf`, `*.qsf`)**: Intel Quartus Prime synthesis configurations and pin planning files.
- **Documentation**:
  - `Lightweight_Post-Quantum_Secure_Cryptography_Based.pdf`: Thesis detailing the cryptographic and FPGA hardware architectural details.

## Key Features
- **High Throughput**: Optimized FSM and pipelined stages to minimize cycle latencies.
- **Side-Channel Protections**: Designed with modularity to support masking and leakage resilient designs.
- **ModelSim Verification**: Validated using official NIST LWC test vectors.
