# SliceForge on Agilex 3

A port of the idea in [SliceForge](https://arxiv.org/abs/2612.44618v1) (arXiv 2612.44618, code at
[yaoss96/SliceForge](https://github.com/yaoss96/SliceForge)) to the Altera Agilex 3 A3CY100BM16AE7S.

**Verdict: Ported.** The area benefit did not carry over at 4 and 8 bits. This is a different device and tool from the paper's, so it
says nothing about whether the paper's 34% figure is right.

SliceForge builds multipliers from tiles that fill a Xilinx slice and lets an integer program pick the cheapest set.
Its savings come from carry-chain tiles that add up to three bits per column in one LUT site. An Agilex 3 adder bit
cannot do that, for the reasons under "What the fabric allows".

## Results

One ALUT is half an ALM. Each design is instantiated 16 times between registers, unsigned, combinational.

| Width | `a*b` in logic | SliceForge-style, synthesized | Solver optimum |
|---|---|---|---|
| 4x4 | 14 ALUTs | 17 | 16 |
| 8x8 | 60 | 66 | 64 |
| 12x12 | 146 | pending | 144 |
| 16x16 | 241 | pending | 256 |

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
- The four-input control (`quartus/gate/ctl`) broke that sharing rule. The fitter stopped with an internal error, "An
  illegal ALE was detected", instead of a design error. Log in `results/crash`.

## Limits

- Not run on a board. Everything here is simulation, synthesis, fit and static timing.
- The solver ignores the input-sharing rule, so its counts are optimistic. Synthesis came out one or two ALUTs higher.
- The solver is optimal only for its own tiles and a fixed number of compression levels. Quartus beats it at 4 and 8 bits,
  so better structures exist outside this library.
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
