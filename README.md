# SliceForge on Agilex 3

[SliceForge](https://arxiv.org/abs/2612.44618v1) (arXiv 2612.44618, code at [yaoss96/SliceForge](https://github.com/yaoss96/SliceForge))
makes small multipliers take less space on AMD (Xilinx) FPGAs. This project checks that on one of the paper's own AMD devices, then
tries the same idea on an Altera Agilex 3.

| Question | Answer |
|---|---|
| Does it work on AMD? | Yes. All eight Artix-7 results rerun here match the authors' published numbers exactly. |
| Does it carry over to Agilex 3? | No. Multipliers built the same way came out 3% to 21% larger than plain `a*b`. |
| Would Agilex 5 help? | No. ALUT counts are the same as on Agilex 3 at every width. |
| Is that true of every Altera device? | Not shown. Older families have a logic cell that might suit it. See "Which Altera devices". |

## The problem

FPGAs have hard multipliers, called DSP blocks, but only a few hundred on a small chip. A design that needs thousands of small
multiplications, such as an 8-bit neural network, runs out and has to build the rest from ordinary logic. Those "soft" multipliers can
fill the chip, so their size matters.

Most tools that generate them try to use the fewest look-up tables (LUTs). That is the wrong thing to count. An AMD chip hands out logic
in slices, each with several LUTs, one carry chain and a fixed set of outputs. Two multipliers with the same number of LUTs can need
different numbers of slices, because LUTs get stranded in slices that nothing else can use. The paper's example is a pair of 4x4
multipliers with 12 LUTs each. One takes 6 slices and the other takes 3.

SliceForge counts slices from the start. It has a library of small building blocks ("tiles") that are known to fit a slice, and an
integer program picks the set that covers the multiplication with the fewest slices.

## Why it doesn't carry over

Multiplying produces a pile of bits that have to be added up. The more bits one logic cell can absorb, the smaller the multiplier.

On AMD, SliceForge's best tile adds **three bits per column** using one LUT per column. The LUT works out the sum bit and, on a second
output, a carry bit for its neighbor. On paper it removes up to 1.9 bits from the pile per LUT.

An Agilex 3 adder bit can add **two**. It sees four inputs and has one output, so the carry bit has nowhere to go. Each cell removes at
most one bit from the pile, and Quartus already gets close to that limit. There is little left for a cleverer packing to save.

Altera documents this. Its Hyperflex design handbook says the ALM "can implement only a two-input add" and lacks "a shared arithmetic
mode that previous FPGA technologies have" ([ternary adders](https://www.intel.com/content/www/us/en/docs/programmable/683353/24-3/ternary-adders.html)).
The cell tests below show the same thing directly.

## AMD and Altera side by side

These two chips are close in size. The Artix-7 is one of the devices in the paper.

| | AMD Artix-7 XC7A100T | Altera Agilex 3 A3CY100 |
|---|---|---|
| Logic | 15,850 slices, 63,400 LUTs | 34,000 ALMs, 68,000 ALUTs |
| DSP blocks | 240 | 276 |
| Logic cluster | Slice: 4 LUTs, 4 carry bits | ALM: 2 ALUTs, 2 adder bits |
| Inputs per adder bit | up to 6, or 5 when both LUT outputs are used | 4, with two of them shared across the ALM |
| Outputs per adder bit | sum and a second function | sum only |
| Bits added per column, per cell | 3 | 2 |

### The same multipliers on both

Unsigned, combinational, built from logic only. "Plain" is `a*b` with DSP blocks turned off. Percentages compare with plain on the same
chip.

| Width | AMD plain | AMD SliceForge dense | AMD SliceForge fast | Agilex 3 plain | Agilex 3 SliceForge-style |
|---|---|---|---|---|---|
| 4x4 | 5 slices | 5 (0%) | 3 (-40%) | 14 ALUTs | 17 (+21%) |
| 8x8 | 22 | 12 (-45%) | 15 (-32%) | 60 | 66 (+10%) |
| 12x12 | 45 | 26 (-42%) | 34 (-24%) | 146 | 150 (+3%) |
| 16x16 | 79 | 48 (-39%) | 62 (-22%) | 241 | 266 (+10%) |

Averaged over 8 bits and up, the dense variant saves 42% on AMD, and the Agilex version costs 8% more. The AMD saving is larger than the
34% in the paper's abstract because the baselines differ. The paper compares with AMD's multiplier IP core, which is smaller than plain
`a*b`. Against the authors' figures for that core on this same Artix-7, the dense variant saves 31%.

A slice and an ALUT are different units, so don't compare those columns directly. The cells that hold one adder bit are the closest
match, a LUT on AMD and an ALUT on Agilex:

| Width | AMD plain | AMD SliceForge dense | Agilex 3 plain | Agilex 3 SliceForge-style |
|---|---|---|---|---|
| 4x4 | 16 LUTs | 11 | 14 ALUTs | 17 |
| 8x8 | 69 | 43 | 60 | 66 |
| 12x12 | 154 | 96 | 146 | 150 |
| 16x16 | 278 | 176 | 241 | 266 |

Quartus's plain multiplier uses fewer cells than Vivado's plain one. SliceForge on AMD beats both, because of the three-input add.

Delay in ns on the Artix-7 (slowest speed grade, -1):

| Width | Plain | SliceForge dense | SliceForge fast |
|---|---|---|---|
| 4x4 | 3.22 | 4.32 | 3.99 |
| 8x8 | 6.05 | 9.04 | 7.22 |
| 12x12 | 7.07 | 9.31 | 7.55 |
| 16x16 | 9.36 | 10.82 | 8.46 |

So on AMD the smaller multipliers are slower than plain `a*b`, except the fast one at 16 bits. Agilex 3 delays are further down. They
come from a much newer chip and a different test setup, so they say nothing about which method is better.

### Which Altera devices

| Device | Three-input add in one cell | SliceForge-style result |
|---|---|---|
| Agilex 3 A3CY100 | No | 3% to 21% larger, placed and routed |
| Agilex 5 A5ED065 | No | Same ALUT counts, synthesis only |
| Stratix 10, Agilex 7 | No, same Hyperflex ALM according to Altera | Not tested |
| Cyclone V, Arria V, Arria 10 | Yes, [shared arithmetic mode](https://www.intel.com/content/www/us/en/docs/programmable/683375/current/shared-arithmetic-mode.html) | Not tested |

Cyclone V and Arria V are the closest Altera counterparts in age to the paper's 7-series chips, and they are where the idea has the best
chance. Testing them needs device support that wasn't installed for this project. The paper's main device, the Virtex-7 XC7VX330T, and
its UltraScale+ parts weren't installed either, so those results are not checked here.

## Agilex 3 results in detail

One ALUT is half an ALM. Each design is instantiated 16 times between registers, unsigned, combinational.

| Width | `a*b` in logic | Fractal mode | SliceForge-style | Change vs `a*b` | Solver optimum |
|---|---|---|---|---|---|
| 4x4 | 14 ALUTs | 14 | 17 | +21% | 16 |
| 8x8 | 60 | 61 | 66 | +10% | 64 |
| 12x12 | 146 | 146 | 150 | +3% | 144 |
| 16x16 | 241 | 242 | 266 | +10% | 256 |

ALUT counts were the same for all three fitter seeds. Register-to-register delay in ns, range over the seeds, worst of 16
copies, slowest of four timing corners:

| Width | `a*b` in logic | Fractal mode | SliceForge-style |
|---|---|---|---|
| 4x4 | 2.47-2.60 | 2.87-3.27 | 2.27-2.33 |
| 8x8 | 3.50-3.70 | 4.29-4.33 | 3.53-3.67 |
| 12x12 | 5.65-5.86 | 5.78-5.83 | 5.92-6.10 |
| 16x16 | 6.09-6.20 | 6.41-6.69 | 6.11-6.24 |

Fractal mode was compiled as a separate project, so part of its delay gap may come from placement. No hold violations at
any corner. The only unconstrained path is the LED output, which is not part of a multiplier (`results/ucp_*.txt`).

Raw per-seed ALM and timing output is in `results/`. Negative slack there is expected: the 3 ns clock is a measuring
stick, not a target.

The generated multipliers match `a*b` in simulation: every input pair at 4 and 8 bits, and all corner pairs plus
200,000 random vectors at 12 and 16 bits.

## What the fabric allows

- One cell cannot give both a sum and a second function. Quartus rejects it: "cannot use sumout port and combout port at
  the same time". That rules out the paper's dense tile (`quartus/gate/dual`).
- A fifth input to an adder bit is dropped. Quartus 26.1 accepted the cell, gave no message about the input, and built a
  three-input XOR (`quartus/gate/five_e`, `five_f`). That rules out the fast tile. `tennm_lcell_comb` has no public
  documentation that I could find, so this may be intended.
- The two adder bits in an ALM share two of their inputs, for at most six distinct inputs, in about 7,000 placed ALMs
  (`quartus/alm_inputs.py`).
- The four-input control (`quartus/gate/ctl`) broke that sharing rule. Synthesis accepted it and the fitter stopped with an
  internal error, "An illegal ALE was detected", in both of two attempts (`results/crash`). The same design fits when each
  pair of bits shares two inputs (`share_ab`, `share_cd`). `gen_gate.py` writes the first four variants. The two `share`
  variants are edits of `ctl`.

## Limits

- Not run on a board, on either vendor. Everything here is simulation, synthesis, fit and static timing.
- The solver ignores the input-sharing rule, so its counts are optimistic. Synthesis came out 1 to 10 ALUTs higher, which
  that rule probably explains (not tested).
- The solver is optimal only for its own tiles and a fixed number of compression levels. A fifth level
  did not help at 12 or 16 bits. Quartus beats it at 4, 8 and 16 bits, so better structures exist outside this library.
- The authors' netlists were implemented on Artix-7 but not simulated here. They report checking them themselves.
- Artix-7 numbers are single runs, following the paper's two-pass method. Agilex 3 numbers use three seeds.
- Signed multipliers, widths above 16 and the paper's CNN accelerator were not tried.
- The authors have not been contacted, and nobody outside the project has reviewed this.

## Rebuild

Needs Python with SciPy 1.9 or later, Icarus Verilog and Quartus Prime Pro 26.1 with Agilex 3 support.

```
cd model && python emit.py 8 3 60                      # width, levels, solver seconds; writes rtl/sf_mul8.v
cd ../tb && iverilog -g2012 -Ptb.W=8 -o tb8 tb.v ../rtl/sf_mul4.v ../rtl/sf_mul8.v && vvp tb8
cd ../quartus/compare && bash run.sh                   # three seeds, one fit at a time, about 4.5 GB each
cd ../gate && python gen_gate.py                       # writes the four cell tests
# Artix-7: clone yaoss96/SliceForge, then for each of ab, sfd, sff (Vivado 2025.2)
vivado -mode batch -source vivado/run.tcl -tclargs sfd xc7a100tcsg324-1 out.txt <SliceForge>/rtl
```

Levels used: 2, 3, 4 and 4 for 4, 8, 12 and 16 bits. No code from the SliceForge repository is included here. The integer
program follows the formulation in the paper. MIT license.

Written with Claude Code.
