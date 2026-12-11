# 31-Tap Symmetric FIR Filter

A Verilog RTL reconstruction of a 31-tap symmetric Finite Impulse Response (FIR) filter. The design is based on the supplied laboratory project report and is being rebuilt and verified module by module.

> **Project status:** Core arithmetic and supporting blocks have passed their current simulation testbenches. The complete top-level FIR integration, coefficient cross-check, end-to-end response validation, and final synthesis measurements are still in progress. Do not interpret this repository as a fully verified end-to-end implementation until those steps are complete.

## 1. Project overview

The filter processes signed 16-bit input samples and uses coefficient symmetry to reduce the number of multiplications. Instead of multiplying all 31 delayed samples independently, it adds symmetric sample pairs and multiplies those pair sums by the corresponding coefficients. The centre sample is multiplied separately.

The report describes three selectable filter modes:

| Mode | Filter | Reported frequency range |
|---|---|---|
| `2'b00` | Low-pass filter (LPF) | 5 kHz cutoff |
| `2'b01` | High-pass filter (HPF) | 5 kHz cutoff |
| `2'b10` | Band-pass filter (BPF) | 4–8 kHz passband |

The report specifies a 48 kHz sampling frequency. The Nyquist frequency is therefore 24 kHz.

## 2. Design specifications

| Parameter | Value |
|---|---|
| FIR length | 31 taps |
| Filter structure | Symmetric FIR |
| Input sample width | 16-bit signed |
| Coefficient count | 16 (15 symmetric-pair coefficients and one centre coefficient) |
| Pair-sum width | 17-bit signed |
| Multiplier architecture | Radix-4 Booth |
| Multiplier operands | 17-bit signed × 16-bit signed |
| Product / accumulation datapath | 40 bits |
| Filter modes | LPF, HPF, BPF |
| Sampling frequency in report | 48 kHz |
| Output operation shown in report | Add rounding offset, then select bits `[31:16]` |

The report's top-level output logic shows a rounding offset of `2^15` followed by extraction of accumulator bits `[31:16]`. The exact signedness, overflow behaviour, and cycle alignment will be checked during top-level reconstruction.

## 3. Architecture

The intended datapath, following the report, is:

1. **31-sample delay line** — stores the current and previous 30 input samples.
2. **Symmetric pair pre-adders** — forms 15 sums:
   `x_reg[0] + x_reg[30]`, `x_reg[1] + x_reg[29]`, …, `x_reg[14] + x_reg[16]`.
3. **Centre-sample path** — uses `x_reg[15]` as the sixteenth multiplier input.
4. **Coefficient selection** — selects the 16 coefficients for LPF, HPF, or BPF mode.
5. **Parallel multiplier bank** — 16 signed 17×16-bit radix-4 Booth multipliers.
6. **Carry-save accumulation** — compresses the 16 products into two 40-bit operands.
7. **Final adder** — adds the two remaining operands.
8. **Rounding and output register** — adds the rounding offset and registers the selected output bits, as shown in the report.

### Architecture diagram

**Attach image:** `docs/images/fir_architecture.png`

Create a clean block diagram showing the delay line, 15 symmetric pair adders, centre-sample path, coefficient ROM / mode selection, 16 Booth multipliers, CSA accumulation tree, final adder, rounding, and registered output. Label the key widths (16, 17, and 40 bits). Make the diagram match the final RTL once top-level integration is complete.

## 4. RTL modules

The reconstruction currently contains or is expected to contain these modules:

| File | Purpose |
|---|---|
| `rtl/csa.v` | 40-bit carry-save adder |
| `rtl/black_gray_cells.v` | Black and gray prefix cells |
| `rtl/han_carlson_40.v` | 40-bit final-adder implementation; topology still requires independent audit |
| `rtl/booth_mult.v` | Signed radix-4 Booth multiplier with CSA partial-product reduction |
| `rtl/fir_top.v` | 31-sample delay line; to be extended to the complete FIR top module |
| `rtl/fir_coeffs.v` | Coefficient lookup for the three filter modes |
| `rtl/fir_pair_sum.v` | 16-bit signed symmetric pair addition producing a 17-bit result |
| `rtl/fir_mult_bank.v` | Bank of 16 parallel Booth multipliers |
| `rtl/fir_accumulator.v` | 16-product, 40-bit CSA accumulation tree |

Update this table if filenames or module boundaries change during final integration.

## 5. Verification

Simulation is being performed with Icarus Verilog. GTKWave is used to inspect selected waveforms. Yosys will be used for synthesis and structural statistics.

### Current module-level results

The following test results have been reported during development:

- CSA arithmetic test: passed (directed and random vectors).
- Radix-4 Booth multiplier test: passed (17×16 signed tests, including random vectors).
- 31-sample delay-line test: passed.
- Coefficient ROM test: passed for address coverage and known-value checks performed so far; full coefficient-by-coefficient comparison against the report remains necessary.
- Symmetric pair-sum test: passed.
- 16-multiplier bank test: passed for the current test vectors.
- 16-product accumulator test: passed (4 directed and 1,000 random test cases).

These are module-level simulation results, not proof of complete filter correctness. The Han–Carlson prefix topology and the final top-level coefficient/data alignment must be independently checked. End-to-end impulse, step, and frequency-response tests are still required.

### Test evidence to attach

Save screenshots in `docs/images/`:

| Suggested filename | What the screenshot should show |
|---|---|
| `csa_test_pass.png` | Terminal output showing the CSA testbench passes |
| `booth_multiplier_test_pass.png` | Terminal output showing the 17×16 Booth tests pass |
| `delay_line_test_pass.png` | Terminal output showing the 31-sample delay-line test passes |
| `pair_sum_test_pass.png` | Terminal output showing the symmetric pair-sum test passes |
| `multiplier_bank_test_pass.png` | Terminal output showing all 16 multiplier instances pass |
| `accumulator_test_pass.png` | Terminal output showing 4 directed and 1,000 random accumulator tests pass |
| `delay_line_waveform.png` | GTKWave view showing input samples shifting through `x_reg[0]` onward |
| `booth_waveform.png` | GTKWave view of representative signed operands and the multiplier product |
| `fir_impulse_response.png` | End-to-end impulse-response waveform after the complete top-level is verified |
| `fir_frequency_response.png` | MATLAB / Python frequency-response plot generated from the verified coefficient set |
| `yosys_statistics.png` | Yosys synthesis statistics for the final top-level design |

Only add the end-to-end response and synthesis screenshots after those tests have actually been run. Do not create screenshots with fabricated results.

## 6. Tools

- Verilog / SystemVerilog RTL
- Icarus Verilog — simulation
- GTKWave — waveform inspection
- Yosys — synthesis and hardware statistics
- WSL Ubuntu — development environment

The original report also references Xilinx Vivado and LTspice. Add them to the implemented-tools list only if they are actually used for this reconstructed version.

## 7. Repository layout

Suggested structure:

```text
fir-filter-reconstruction/
├── rtl/
│   ├── black_gray_cells.v
│   ├── booth_mult.v
│   ├── csa.v
│   ├── fir_accumulator.v
│   ├── fir_coeffs.v
│   ├── fir_mult_bank.v
│   ├── fir_pair_sum.v
│   ├── fir_top.v
│   └── han_carlson_40.v
├── tb/
│   ├── tb_booth_mult.sv
│   ├── tb_csa.sv
│   ├── tb_fir_accumulator.sv
│   ├── tb_fir_mult_bank.sv
│   ├── tb_fir_top.sv
│   ├── tb_fir_pair_sum.sv
│   └── tb_han_carlson.sv
├── sim/
├── results/
├── docs/
│   └── images/
└── README.md
```

Keep generated simulation executables and temporary files out of version control. Add an appropriate `.gitignore`.

## 8. Running simulations

Run commands from the repository root. Example commands for the current module testbenches:

### CSA

```bash
iverilog -g2012 -o sim/csa_test rtl/csa.v tb/tb_csa.sv
vvp sim/csa_test
```

### Booth multiplier

```bash
iverilog -g2012 -o sim/booth_test \
  rtl/csa.v rtl/black_gray_cells.v rtl/han_carlson_40.v \
  rtl/booth_mult.v tb/tb_booth_mult.sv
vvp sim/booth_test
```

### Accumulator

```bash
iverilog -g2012 -o sim/fir_accumulator_test \
  rtl/csa.v rtl/black_gray_cells.v rtl/han_carlson_40.v \
  rtl/fir_accumulator.v tb/tb_fir_accumulator.sv
vvp sim/fir_accumulator_test
```

Use the corresponding testbench and RTL dependencies for the other modules. Update these commands if the testbench filenames or module dependencies change.

## 9. Remaining work

- [ ] Cross-check all 16 coefficient values and their ordering against the original report.
- [ ] Reproduce the exact CSA tree connections from the report and verify that every product is included.
- [ ] Audit the 40-bit final-adder prefix topology against a trusted arithmetic reference over extensive directed and random tests.
- [ ] Complete the top-level `fir_filter_31tap_sym` module.
- [ ] Verify reset behaviour, mode selection, pipeline latency, signed arithmetic, rounding, and output slicing.
- [ ] Run end-to-end impulse and step-response tests.
- [ ] Generate and inspect LPF, HPF, and BPF frequency responses using the verified coefficients.
- [ ] Run Yosys synthesis and record cell / logic statistics.
- [ ] If available, run timing and resource analysis in the intended FPGA toolchain.
- [ ] Add final screenshots and update the verification table with actual results.

## 10. Results and performance

No area, maximum-frequency, latency, power, or percentage-improvement claims are made in this README because final synthesis and timing measurements have not yet been completed.

When reporting results, include the tool and version, target device (if applicable), clock constraint, synthesis settings, and the exact baseline used for comparison. Distinguish simulated functionality from post-synthesis or post-implementation measurements.

## 11. Project images checklist

Before publishing the repository, aim to include:

1. **Architecture diagram** — the full datapath and bit widths.
2. **RTL screenshots** — only a few readable, relevant excerpts (Booth recoding / partial-product generation, CSA tree, and top-level symmetry).
3. **Simulation pass screenshots** — terminal output for key module tests.
4. **GTKWave screenshots** — delay-line shifting and representative arithmetic waveforms.
5. **Filter response plots** — LPF, HPF, and BPF magnitude responses, generated from the final verified coefficients.
6. **Synthesis report screenshot** — Yosys statistics, and FPGA timing/resource reports if available.

Prefer exported diagrams and plots over photographs of a screen. Crop terminal screenshots so the command and complete pass summary are visible. Avoid uploading all 37 pages of the original report; include only project-owned diagrams, concise evidence, and any material you have permission to share.

## 12. Author

**Author:** [Your Name]  
**Project:** 31-Tap Symmetric FIR Filter  
**Language:** Verilog / SystemVerilog
