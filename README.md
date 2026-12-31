# SliceForge on Agilex 3

A port of the idea in [SliceForge](https://arxiv.org/abs/2612.44618v1) (arXiv 2612.44618, code at
[yaoss96/SliceForge](https://github.com/yaoss96/SliceForge)) to the Altera Agilex 3 A3CY100BM16AE7S.

**Verdict: Ported.** The area benefit did not carry over at any width tested. This is a different device and tool from the paper's, so it
says nothing about whether the paper's 34% figure is right.

SliceForge builds multipliers from tiles that fill a Xilinx slice and lets an integer program pick the cheapest set.
Its savings come from carry-chain tiles that add up to three bits per column in one LUT site. An Agilex 3 adder bit
cannot do that, for the reasons under "What the fabric allows".

## Results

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

- Not run on a board. Everything here is simulation, synthesis, fit and static timing.
- The solver ignores the input-sharing rule, so its counts are optimistic. Synthesis came out 1 to 10 ALUTs higher, which
  that rule probably explains (not tested).
- The solver is optimal only for its own tiles and a fixed number of compression levels. A fifth level
  did not help at 12 or 16 bits. Quartus beats it at 4, 8 and 16 bits, so better structures exist outside this library.
- Signed multipliers, widths above 16 and the paper's CNN accelerator were not tried.
- The authors have not been contacted, and nobody outside the project has reviewed this.

## Rebuild

Needs Python with SciPy 1.9 or later, Icarus Verilog and Quartus Prime Pro 26.1 with Agilex 3 support.

```
cd model && python emit.py 8 3 60                      # width, levels, solver seconds; writes rtl/sf_mul8.v
cd ../tb && iverilog -g2012 -Ptb.W=8 -o tb8 tb.v ../rtl/sf_mul4.v ../rtl/sf_mul8.v && vvp tb8
cd ../quartus/compare && bash run.sh                   # three seeds, one fit at a time, about 4.5 GB each
cd ../gate && python gen_gate.py                       # writes the four cell tests
```

Levels used: 2, 3, 4 and 4 for 4, 8, 12 and 16 bits. No code was copied from the SliceForge repository. The integer
program follows the formulation in the paper. MIT license.

Written with Claude Code.
