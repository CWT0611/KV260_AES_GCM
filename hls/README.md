# AES-128-GCM Encryption HLS project — KV260

## Purpose
A first reproducible HLS baseline for AES-128-GCM encryption, based on the
AMD Vitis Libraries `security/L1/tests/gcm/aes128enc` example in the uploaded
Vitis_Libraries archive.

This is an **encryption-only** IP baseline. Decryption is intentionally out
of scope for this first milestone.

## Project layout
- `src/test.cpp`, `src/test.hpp`: upstream AES-128-GCM HLS top wrapper.
- `tb/main.cpp`, `tb/gld.dat`: upstream C-simulation / co-simulation testbench
  and golden vectors.
- `include/`: Security L1 headers copied from the supplied Vitis Libraries.
- `scripts/run_hls.tcl`: KV260-targeted HLS flow.

The upstream `test` top accepts HLS streams for plaintext, key, IV, AAD and
length metadata, and emits ciphertext, ciphertext length, and 128-bit tag.
It is not yet a memory-mapped software-control interface.

## Target and clock
- KV260 / Kria K26 part: `xck26-sfvc784-2LV-c`
- Initial clock constraint: 10.0 ns (100 MHz)

The clock is an initial synthesis constraint only. It is not a guarantee that
the design meets timing at 100 MHz. We will inspect synthesis timing and
resource reports before changing it.

## Run on Ubuntu
1. Install and source the AMD Vitis / Vivado 2026.1 settings for your install.
2. From this directory, check that the HLS executable is on PATH:
   `which vitis_hls`
3. Run:
   `vitis_hls -f scripts/run_hls.tcl`

Depending on the installation, the executable may be named `vitis_hls` or
the newer Vitis HLS launcher. If the command is not found, source the
appropriate AMD settings script first.

## Expected flow
1. C Simulation (`csim_design`)
2. C Synthesis (`csynth_design`)
3. C/RTL Co-Simulation (`cosim_design`)
4. IP Catalog export (`export_design`)

The official testbench exercises 300 plaintext lengths (0–255 bytes,
cycling) and checks ciphertext and GCM authentication tags against
`gld.dat`.

## Important interface note
This initial baseline preserves the upstream stream-oriented top so that we
can first prove the algorithm and the toolchain. For a practical KV260 system,
we will likely add a separate integration wrapper using AXI4-Stream for data
and AXI4-Lite for configuration/status, or another interface selected for
the eventual Vivado block design. We should not redesign the interface until
this baseline passes.

## Known limitations / next steps
- No physical KV260 board is required for C simulation, synthesis, or RTL
  co-simulation.
- Vivado block-design integration and clock/reset wiring are a later stage.
- Timing/resource figures from HLS are estimates; final implementation
  analysis requires Vivado implementation, and board measurements require
  hardware.
- Before running, verify the exact Vitis HLS 2026.1 command and compatibility
  with this 2024.2-era Vitis Libraries snapshot. The HLS C++ source is
  preserved unchanged to make compatibility issues easy to isolate.
