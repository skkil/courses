---
course: "computer-architecture"
title: "Projects"
tab: "Projects"
order: 1
summary: "The course grows two codebases from the first week to the last. Every lab adds one branch to one of them, and the research track draws on both."
---

## At a glance

<table class="tbl"><thead><tr><th></th><th>Project A · archsim</th><th>Project B · archlab</th></tr></thead><tbody>
<tr><td>Purpose</td><td>Understand a processor by building one, cycle by cycle</td><td>Evaluate ideas the way published papers do, on community infrastructure and real silicon</td></tr>
<tr><td>Repository</td><td><code>archsim</code></td><td><code>archlab</code></td></tr>
<tr><td>Languages</td><td>C++20, CMake, Python for analysis</td><td>Python, shell, C/C++ and CUDA microbenchmarks, Chisel or SystemVerilog</td></tr>
<tr><td>Ground truth</td><td>The functional model: every timing model is co-simulated against it instruction by instruction</td><td>Hardware counters, published results and championship baselines</td></tr>
<tr><td>Good work looks like</td><td>Tests pass, statistics explain the CPI, the design document says why each choice was made</td><td>Every number is scripted, repeated, reported with a confidence interval and reproducible from a clean checkout</td></tr>
<tr><td>Role in research</td><td>Where you can change anything, including things no simulator supports</td><td>Where you show a reviewer that your result holds on accepted infrastructure</td></tr>
</tbody></table>

## How the branches work

Each lab names a branch such as `lab/w07-issue-lsq`. Create it from `main`, do the lab there, write what you learned in `docs/design.md` (archsim) or `notes/` (archlab), and merge it back once its "Done when" list is complete. Tag the merge (`w07`) so you can rerun any week's experiments later. By the end, `git log --first-parent main` is a record of the whole course.

Two rules hold in both repositories:

1. **Change one thing at a time.** A lab that changes two mechanisms and reports one number teaches nothing.
2. **Every number carries its context.** The configuration, the commit hash, the machine state and the command that produced it are stored next to the result.

## Project A · archsim

A cycle-level simulator of a RISC-V multicore that you write from an empty repository.

```text
archsim/
  src/isa/        decoder and instruction tables (RV64IMA, later an RVV subset)
  src/func/       functional model: the golden reference
  src/core/       inorder/ and ooo/ timing models
  src/bp/         branch predictors, BTB, RAS
  src/mem/        caches, MSHRs, TLBs, page-table walker, DRAM model, coherence/
  src/vec/        vector unit
  src/power/      activity-based energy model
  src/sim/        event loop, configuration, statistics (JSON)
  tests/          unit tests and riscv-tests runner
  traces/         generated branch and memory traces
  scripts/        sweeps and plots
  docs/design.md  why each design choice was made
```

<table class="tbl"><thead><tr><th>Week</th><th>Branch</th><th>What it adds</th></tr></thead><tbody>
<tr><td>0</td><td><code>lab/w00-setup</code></td><td>Toolchain, repositories, first measurement</td></tr>
<tr><td>2</td><td><code>lab/w02-func</code></td><td>Functional RV64IM interpreter that passes riscv-tests and runs C programs</td></tr>
<tr><td>3</td><td><code>lab/w03-pipeline</code></td><td>Five-stage pipeline with forwarding, interlocks, CPI stacks and a co-simulation checker</td></tr>
<tr><td>4</td><td><code>lab/w04-bpred</code></td><td>Pluggable predictors: bimodal, gshare, tournament, BTB, RAS</td></tr>
<tr><td>6</td><td><code>lab/w06-ooo</code></td><td>Out-of-order core: rename, ROB, commit, three recovery schemes</td></tr>
<tr><td>7</td><td><code>lab/w07-issue-lsq</code></td><td>Issue queues with wakeup/select, load/store queue, store sets</td></tr>
<tr><td>8</td><td><code>lab/w08-ftq</code></td><td>Decoupled front-end with a fetch target queue and FDIP</td></tr>
<tr><td>9</td><td><code>lab/w09-beyond-ilp</code></td><td>Load value prediction and runahead</td></tr>
<tr><td>10</td><td><code>lab/w10-smt</code></td><td>Two-way SMT with ICOUNT</td></tr>
<tr><td>11</td><td><code>lab/w11-caches</code></td><td>Non-blocking L1/L2/L3 hierarchy with MSHRs</td></tr>
<tr><td>14</td><td><code>lab/w14-mmu</code></td><td>Sv39 TLBs, page-table walker and page walk cache</td></tr>
<tr><td>17</td><td><code>lab/w17-coherence</code></td><td>Multicore with a directory MESI protocol and a random tester</td></tr>
<tr><td>18</td><td><code>lab/w18-consistency</code></td><td>Store buffer with SC, TSO and RVWMO modes and a litmus harness</td></tr>
<tr><td>19</td><td><code>lab/w19-atomics</code></td><td>RV64A: LR/SC and near and far atomics; lock comparison</td></tr>
<tr><td>22</td><td><code>lab/w22-rvv</code></td><td>Laned, chaining vector unit for an RVV subset</td></tr>
<tr><td>27</td><td><code>lab/w27-power</code></td><td>Activity-based energy model and DVFS sweeps</td></tr>
<tr><td>28</td><td><code>lab/w28-faultinj</code></td><td>Statistical fault injection and AVF accounting</td></tr>
<tr><td>31</td><td><code>lab/w31-validate</code></td><td>Validation against gem5 and real hardware with an error budget</td></tr>
</tbody></table>

## Project B · archlab

A measurement and experiment repository built on the tools the research community uses.

```text
archlab/
  harness/     environment capture, pinning, repeated runs, result storage
  micro/       pointer chase, bandwidth, branch, TLB and GPU microbenchmarks
  champsim/    branch predictor, prefetcher and replacement modules
  gem5/        configurations and scripts
  ramulator/   DRAM schedulers and RowHammer mitigations
  booksim/     network-on-chip configurations and sweeps
  gpu/         Accel-Sim runs and CUDA microbenchmarks
  accel/       Timeloop, Accelergy and SCALE-Sim studies
  rtl/         Verilator builds of open-source cores
  results/     <date>-<experiment>/ with raw data and environment records
  analysis/    Python notebooks and plotting scripts
  notes/       what each experiment showed
```

<table class="tbl"><thead><tr><th>Week</th><th>Branch</th><th>What it adds</th></tr></thead><tbody>
<tr><td>1</td><td><code>lab/w01-harness</code></td><td>Reproducible measurement harness with perf and top-down analysis</td></tr>
<tr><td>5</td><td><code>lab/w05-tage</code></td><td>A TAGE-SC-L-lite predictor in ChampSim under a storage budget</td></tr>
<tr><td>8</td><td><code>lab/w08-iprefetch</code></td><td>An instruction prefetcher on server-like traces</td></tr>
<tr><td>11</td><td><code>lab/w11-hierarchy</code></td><td>Reverse-engineering your machine's cache and TLB hierarchy</td></tr>
<tr><td>12</td><td><code>lab/w12-replacement</code></td><td>SRRIP, SHiP and Hawkeye-lite against LRU and Belady</td></tr>
<tr><td>13</td><td><code>lab/w13-prefetch</code></td><td>Your own throttled L2 prefetcher against published ones</td></tr>
<tr><td>14</td><td><code>lab/w14-tlb-reach</code></td><td>TLB reach and huge pages on real hardware</td></tr>
<tr><td>15</td><td><code>lab/w15-dram</code></td><td>DRAM scheduling and RowHammer mitigation cost in Ramulator 2</td></tr>
<tr><td>16</td><td><code>lab/w16-tiering</code></td><td>Tiered-memory placement policies</td></tr>
<tr><td>18</td><td><code>lab/w18-litmus</code></td><td>litmus7 on real x86-64 and ARM64 machines</td></tr>
<tr><td>20</td><td><code>lab/w20-noc</code></td><td>Network-on-chip design space in BookSim 2</td></tr>
<tr><td>21</td><td><code>lab/w21-colocation</code></td><td>Interference and partitioning for a latency-critical service</td></tr>
<tr><td>23</td><td><code>lab/w23-simt</code></td><td>Coalescing, bank conflicts, divergence and occupancy in Accel-Sim</td></tr>
<tr><td>24</td><td><code>lab/w24-gpumem</code></td><td>GPU microbenchmark suite and a measured GEMM roofline</td></tr>
<tr><td>25</td><td><code>lab/w25-dsa</code></td><td>Dataflow exploration in Timeloop, Accelergy and SCALE-Sim</td></tr>
<tr><td>26</td><td><code>lab/w26-decode</code></td><td>An analytical model of an LLM decode step, validated</td></tr>
<tr><td>27</td><td><code>lab/w27-energy</code></td><td>Energy versus frequency on real hardware</td></tr>
<tr><td>30</td><td><code>lab/w30-rtl</code></td><td>An RTL core in Verilator, modified and verified by co-simulation</td></tr>
<tr><td>31</td><td><code>lab/w31-interval</code></td><td>An interval model checked against simulation</td></tr>
</tbody></table>

## Hardware you need

Any Linux machine, x86-64 or ARM64, with a few cores and 16 GB of memory is enough for every lab. Labs that read hardware performance counters need a bare-metal machine or a cloud instance that exposes them; each such lab says what to do when counters are missing. GPU labs run fully in simulation, with an optional path for an NVIDIA GPU. The ARM-specific part of the consistency lab can use a short-lived cloud ARM instance.
