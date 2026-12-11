---
course: "computer-architecture"
title: "Research track"
tab: "Research"
order: 2
summary: "The goal is one result worth submitting to ISCA, MICRO, HPCA or ASPLOS, with an artifact that someone else can rerun. This page shows how the course gets you there and where the open questions are."
---

<div class="callout"><p style="margin:0"><b>How to use this page.</b> Every week ends with two to four research gaps: what is known, what is open, and a first experiment small enough to run in a weekend. Write in the box under each gap as you go; the <a href="../notes/">Research notes</a> tab collects what you wrote. The map below groups the gaps by theme so you can see which ones connect.</p></div>

## The path

<table class="tbl"><thead><tr><th>When</th><th>Milestone</th><th>Deliverable</th></tr></thead><tbody>
<tr><td><a href="../w00/">W00</a></td><td>Start a research notebook</td><td>A notebook repository and a weekly reading routine: one recent ISCA or MICRO paper per week, summarized in a fixed format</td></tr>
<tr><td><a href="../w09/">W09</a></td><td>Checkpoint 1</td><td>Three candidate questions from the gaps of the core weeks, each with a one-paragraph motivation and a first experiment</td></tr>
<tr><td><a href="../w16/">W16</a></td><td>Checkpoint 2</td><td>One probe experiment on the memory system, run and written up, that either supports or kills a candidate</td></tr>
<tr><td><a href="../w21/">W21</a></td><td>Checkpoint 3</td><td>A one-page proposal and a related-work map</td></tr>
<tr><td><a href="../w32/">W32</a></td><td>Choose the problem</td><td>Problem statement, novelty-search log, related-work matrix, falsifiable hypothesis with kill criteria, limit study</td></tr>
<tr><td><a href="../w33/">W33</a></td><td>Evaluate and write</td><td>Evaluation plan, first results with confidence intervals, draft sections</td></tr>
<tr><td><a href="../w34/">W34</a></td><td>Capstone</td><td>Full paper draft, packaged artifact with an artifact appendix, venue decision</td></tr>
</tbody></table>

## Map of open questions by theme

These are the gaps written into the lectures, grouped so that related questions sit together. A strong project often joins two of them.

### The core: prediction, scheduling and width

- Realistic predictor update timing, predictors for small cores, and the cost of isolating predictor state for security: [W04](../w04/)
- Data-dependent branches, the accuracy-latency-energy frontier, and whether we overfit championship traces: [W05](../w05/)
- Which parts of a large window do useful work, register file pressure, fast recovery: [W06](../w06/)
- Scheduling for very large windows, the cost and leakage of speculative scheduling, dynamic memory dependences: [W07](../w07/)
- Front-end metadata for huge code footprints, when a micro-op cache pays, front-end state after context switches: [W08](../w08/)
- Value prediction in wide cores, runahead against pattern prefetchers, where width stops paying: [W09](../w09/)
- SMT under isolation, SMT policies for co-located latency-critical and batch work, helper threads: [W10](../w10/)

### The memory system

- Miss-handling parallelism as memory moves farther away, cheap but slow last-level capacity, software hints: [W11](../w11/)
- The right replacement objective with prefetchers and many cores, instruction-heavy server workloads, cheap and safe learned policies: [W12](../w12/)
- Irregular-miss coverage from on-chip metadata, sharing bandwidth among prefetchers, content-aware prefetching that is safe: [W13](../w13/)
- Translation at terabyte scale, OS contiguity and its hardware interface, translation for virtualized accelerator-rich servers: [W14](../w14/)
- Read-disturbance mitigation at very low thresholds, scheduling for deadline-driven agents, DDR5 and HBM mapping and refresh: [W15](../w15/)
- Hotness tracking for CXL tiers, when real processing-in-memory pays, persistence beyond the DDR bus: [W16](../w16/)

### Parallelism and scale

- Coherence across chiplets, GPUs and CXL devices, directories for hundreds of cores, protocol verification that keeps up: [W17](../w17/)
- The cost of strong memory models in wide cores, consistency for heterogeneous memory, checking simulators and RTL against axiomatic models: [W18](../w18/)
- Where atomics should execute, a viable transactional memory after TSX, the cost of fences around atomics: [W19](../w19/)
- Package-level networks for chiplets, whether NoC models predict real behaviour, networks for collective-heavy ML, deadlock recovery: [W20](../w20/)
- Microsecond-scale isolation, interference attribution from counters, the remaining datacenter tax: [W21](../w21/)

### Data parallelism and accelerators

- Performance portability of vector-length-agnostic code, long vectors with out-of-order cores, gather and scatter: [W22](../w22/)
- Warp width for irregular code, the real cost of independent thread scheduling, GPU simulator error on modern kernels: [W23](../w23/)
- Modeling asynchronous warp-specialized kernels, large last-level caches for inference, dynamic GPU partitioning: [W24](../w24/)
- Mapping whole transformer blocks, numerics co-design with accuracy in the loop, where the memory system breaks analytical models: [W25](../w25/)
- Unstructured sparsity at LLM scale, balancing capacity, bandwidth, compute and interconnect for serving, honest accounting of specialization: [W26](../w26/)

### Constraints and methodology

- Measurement bias, sampled simulation beyond SPEC, portable top-down attribution: [W01](../w01/)
- What single number to report, where single-thread gains still come from, reproducibility: [W00](../w00/)
- ISA effects with the microarchitecture held fixed, macro-op fusion, correct binary translation across memory models: [W02](../w02/)
- Optimal pipeline depth with energy included, CPI stacks with overlapping stalls, cheap latency tolerance for in-order cores: [W03](../w03/)
- Small, trustworthy power models, embodied carbon, leak-free power management: [W27](../w27/)
- Screening for mercurial cores, the gap between modeled and RTL vulnerability, error-tolerant ML: [W28](../w28/)
- Coverage metrics for out-of-order cores, performance bugs, RTL cost of published ideas, language models writing RTL: [W30](../w30/)
- When simulator error changes a conclusion, sampling long-lived state, trustworthy learned performance models: [W31](../w31/)
- Carbon-aware evaluation, systematic limit studies, reproducible literature search: [W32](../w32/)
- Statistical soundness of the literature, artifact decay, summarizing speedups: [W33](../w33/)
- Open workloads for the next decade, which classic results still hold: [W34](../w34/)

## Venues

The main conferences are ISCA, MICRO, HPCA and ASPLOS; IEEE Computer Architecture Letters takes short results, and IEEE Micro Top Picks republishes the most significant papers of each year. Most of these venues run artifact evaluation alongside the paper review. Deadlines move from year to year, so check each venue's own site. [W33](../w33/) and [W34](../w34/) explain the cycle, how reviewing works and how to choose.

## Ground rules

1. A gap is a starting point, not a claim of novelty. Before you invest, run the novelty search from [W32](../w32/): papers move fast, and a question that was open when a lecture was written may since have been answered.
2. Every result you write down names its configuration, commit and machine, so that it can be rerun.
3. Kill ideas early. A probe experiment that shows a gap is not worth pursuing is a successful week.
