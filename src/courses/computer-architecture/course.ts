import type { Course } from "../types";

const course: Course = {
  slug: "computer-architecture",
  code: "ARCH 700",
  title: "Computer Architecture: From First Principles to the Research Frontier",
  en: "Computer Architecture: From First Principles to the Research Frontier",
  tagline:
    "Start from the instruction set and the iron law of performance; finish able to propose, evaluate and defend new microarchitecture at the level of ISCA and MICRO.",
  description:
    "A 35-week course that takes a student who has finished an undergraduate computer organization class to the level of a researcher in a frontier architecture lab. It covers instruction sets, pipelines, branch prediction, out-of-order cores, caches, prefetching, virtual memory, DRAM, coherence and consistency, on-chip networks, vector machines, GPUs, domain-specific accelerators, power, reliability, security, hardware design and simulation methodology. Every week has a full lecture, a lab that grows one of two running projects, a set of open research questions, a quiz and a reading list of the papers, books, talks and tools that define the topic. It draws heavily on the Synthesis Lectures on Computer Architecture alongside the classic textbooks.",
  level: "Starts at upper-level undergraduate; ends at PhD research level",
  language: "English",
  status: "active",
  prerequisites: [
    "An undergraduate computer organization course (binary arithmetic, a simple MIPS or RISC-V datapath, what a cache is)",
    "Comfortable C or C++ programming, plus Python for analysis and plotting",
    "A Linux machine (x86-64 or ARM64) where you can build software; a few labs optionally use an NVIDIA GPU, and each has a simulator-only path",
    "Basic probability and statistics (means, variance, confidence intervals)",
  ],
  outcomes: [
    "Explain the performance of any program on any processor in terms of the iron law, the roofline and the microarchitectural events behind them, and measure those events on real silicon.",
    "Build, from an empty repository, a cycle-level simulator of an out-of-order multicore with caches, coherence, virtual memory and a vector unit, and validate it.",
    "Use the research community's infrastructure (gem5, ChampSim, Ramulator, BookSim, Accel-Sim, Timeloop, McPAT, Verilator, Chisel) to evaluate new ideas the way published papers do.",
    "Read an ISCA, MICRO, HPCA or ASPLOS paper critically: find its key insight, its hidden assumptions and the experiment that would break it.",
    "Formulate an open architecture problem, establish novelty against the literature, design a rigorous evaluation and write a paper and artifact ready for a top venue.",
  ],
  parts: [
    { key: "P0", title: "Orientation and Methodology", en: "How architects think and measure", blurb: "The quantitative approach: performance equations, technology trends, benchmarks, statistics and the tools you will use all course." },
    { key: "P1", title: "Instruction Sets and the Pipeline", en: "ISA, pipelining, branch prediction", blurb: "From the hardware/software contract to a pipelined core that predicts its own control flow. Project A is born here." },
    { key: "P2", title: "Out-of-Order Cores", en: "Dynamic scheduling and the limits of ILP", blurb: "Renaming, reorder buffers, issue logic, memory disambiguation, the front-end, value prediction, runahead and multithreading." },
    { key: "P3", title: "The Memory Hierarchy", en: "Caches, prefetching, translation, DRAM", blurb: "Where most of the time goes: caches and their policies, prefetchers, virtual memory, DRAM systems and emerging memory." },
    { key: "P4", title: "Multicore and Parallelism", en: "Coherence, consistency, interconnects", blurb: "Making many cores agree: coherence protocols, memory consistency models, synchronization, on-chip networks and datacenter-scale resource management." },
    { key: "P5", title: "Data Parallelism and Accelerators", en: "Vectors, GPUs, domain-specific architectures", blurb: "SIMD and vector machines, GPU architecture from SIMT to tensor cores, and accelerators for machine learning and beyond." },
    { key: "P6", title: "Cross-Cutting Constraints", en: "Power, reliability, security", blurb: "The constraints that now decide designs: energy and thermals, faults and silent data corruption, and microarchitectural security." },
    { key: "P7", title: "Building and Modeling Hardware", en: "RTL, verification, simulation", blurb: "How real chips are designed and verified, and how researchers model them credibly: RTL, agile hardware, FPGA prototyping, simulators and analytical models." },
    { key: "P8", title: "Research", en: "From open question to paper", blurb: "Map the frontier, pick a problem, evaluate it rigorously and write a paper and artifact for a top venue." },
  ],
  projects: [
    {
      key: "A",
      name: "Project A · archsim",
      en: "Project A · Build your own simulator",
      blurb:
        "A cycle-level simulator you write from an empty repository in C++. It starts as a functional RISC-V interpreter and, lab by lab, grows a pipeline, branch predictors, an out-of-order core, a cache hierarchy, a TLB, a multicore with coherence and a memory model, a vector unit and an energy model. Each lab is a git branch merged into main, so the history of the repository is the history of the course.",
      milestones: [
        { week: 2, text: "Functional RV64IM interpreter that runs the official riscv-tests and small C programs" },
        { week: 3, text: "Five-stage in-order timing model with forwarding, stalls and precise traps" },
        { week: 4, text: "Pluggable branch predictors with a BTB and return address stack" },
        { week: 6, text: "Out-of-order core: rename, ROB, physical register file" },
        { week: 7, text: "Issue queues, load/store queue and memory dependence prediction" },
        { week: 11, text: "Non-blocking cache hierarchy with MSHRs" },
        { week: 14, text: "TLBs and a hardware page-table walker" },
        { week: 17, text: "Multicore with a directory MESI protocol" },
        { week: 18, text: "TSO store buffer and a litmus-test harness" },
        { week: 22, text: "Vector unit for a subset of RVV" },
        { week: 27, text: "Activity-based energy model" },
        { week: 31, text: "Validation against gem5 and real hardware, with an error budget" },
      ],
    },
    {
      key: "B",
      name: "Project B · archlab",
      en: "Project B · Research testbed",
      blurb:
        "A measurement and experimentation lab built on the community's research infrastructure and on real silicon. You reverse-engineer the machine on your desk with performance counters and microbenchmarks, then run the championship-style experiments that top papers use: branch predictors, prefetchers and replacement policies in ChampSim, DRAM in Ramulator, networks in BookSim, GPUs in Accel-Sim, accelerators in Timeloop, and RTL in Verilator. Every result is scripted, versioned and reproducible.",
      milestones: [
        { week: 1, text: "Reproducible measurement harness with perf and top-down analysis" },
        { week: 5, text: "A TAGE-class predictor in ChampSim, scored like a championship entry" },
        { week: 8, text: "Fetch-directed instruction prefetching on server traces" },
        { week: 11, text: "Reverse-engineer the cache and TLB hierarchy of your own machine" },
        { week: 13, text: "Your own data prefetcher against the best published ones" },
        { week: 15, text: "DRAM scheduling and RowHammer mitigation in Ramulator 2" },
        { week: 20, text: "Network-on-chip design space exploration in BookSim 2" },
        { week: 24, text: "GPU microbenchmarks and Accel-Sim experiments" },
        { week: 25, text: "Dataflow accelerator exploration with Timeloop and Accelergy" },
        { week: 30, text: "Modify and verify an open-source RTL core in Verilator" },
      ],
    },
    {
      key: "R",
      name: "Research Track",
      en: "Research Track",
      blurb:
        "Every lecture ends with open questions marked as research gaps. You keep notes on them, run small probes in the labs, and at four checkpoints narrow them toward one problem. The last part of the course turns that problem into a paper: a novelty search, an evaluation methodology a reviewer would accept, a draft, and an artifact that passes artifact evaluation.",
      milestones: [
        { week: 0, text: "Research notebook and reading routine" },
        { week: 9, text: "Checkpoint 1: three candidate questions from the core" },
        { week: 16, text: "Checkpoint 2: one probe experiment on the memory system" },
        { week: 21, text: "Checkpoint 3: a one-page proposal and a related-work map" },
        { week: 32, text: "Problem chosen, novelty established" },
        { week: 34, text: "Paper draft and artifact ready for submission" },
      ],
    },
  ],
  resources: [
    { title: "Hennessy and Patterson, A New Golden Age for Computer Architecture (CACM 2019)", href: "https://cacm.acm.org/research/a-new-golden-age-for-computer-architecture/", kind: "paper", note: "The Turing lecture that frames why the field looks the way it does now. Read it in week 0 and again at the end. Their textbook, Computer Architecture: A Quantitative Approach, is the standard companion to this course." },
    { title: "Nagarajan, Sorin, Hill and Wood, A Primer on Memory Consistency and Cache Coherence, 2nd ed. (Synthesis Lectures, open access)", href: "https://library.oapen.org/handle/20.500.12657/61248", kind: "book", note: "The Synthesis Lecture behind weeks 17 and 18, free to read. Most weeks assign a Synthesis Lecture; each is linked from its week." },
    { title: "Enright Jerger, Krishna and Peh, On-Chip Networks, 2nd ed. (Synthesis Lectures)", href: "https://link.springer.com/978-3-031-00627-2", kind: "book", note: "The interconnect monograph used in week 20." },
    { title: "Aamodt, Fung and Rogers, General-Purpose Graphics Processor Architectures (Synthesis Lectures)", href: "https://link.springer.com/book/10.1007/978-3-031-01759-9", kind: "book", note: "The GPU architecture monograph used in weeks 23 and 24." },
    { title: "Eeckhout, Computer Architecture Performance Evaluation Methods (Synthesis Lectures)", href: "https://doi.org/10.2200/S00273ED1V01Y201006CAC010", kind: "book", note: "Methodology for weeks 1 and 31: simulation, sampling, statistics and analytical models." },
    { title: "gem5", href: "https://www.gem5.org/", kind: "tool", note: "The community's full-system simulator." },
    { title: "ChampSim", href: "https://github.com/ChampSim/ChampSim", kind: "tool", note: "Trace-based simulator used by the branch, prefetch and replacement championships." },
    { title: "Agner Fog's optimization manuals", href: "https://www.agner.org/optimize/", kind: "docs", note: "Measured microarchitecture and instruction tables of real x86 cores." },
  ],
  scripts: [],
  extraPages: [],
};

export default course;
