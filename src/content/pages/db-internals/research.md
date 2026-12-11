---
course: "db-internals"
title: "Research Track"
tab: "Research"
order: 2
summary: "The goal is one research contribution to database systems, evaluated reproducibly and written for a peer-reviewed venue. This page lists six candidate directions, what is known, what is open, and how strata and strata-dist let you test them."
---

<div class="callout"><p style="margin:0"><b>About this page.</b> The references below were checked in December 2026. The field moves quickly, and recent work will be missing. Week 42 has you redo the literature search for the direction you choose before you commit to a question. Every week of the course also ends with two to four open research questions; the directions here group the strongest of them.</p></div>

## Where database research lives

<table class="tbl">
<thead><tr><th>Community</th><th>Venues</th><th>What reviewers expect</th></tr></thead>
<tbody>
<tr><td>Database systems</td><td>SIGMOD, VLDB (PVLDB), ICDE, CIDR</td><td>A clear problem, a design, a careful experimental comparison against strong and well-configured baselines, and an artifact</td></tr>
<tr><td>Database theory</td><td>PODS, ICDT</td><td>Definitions, theorems and proofs; complexity results; precise semantics</td></tr>
<tr><td>Hardware and data</td><td>DaMoN, ADMS, and systems venues for storage (FAST)</td><td>Measurements on real hardware that explain where the time goes, and designs that exploit what is found</td></tr>
<tr><td>Testing and correctness</td><td>DBTest, and software engineering venues (ICSE, OOPSLA, ESEC/FSE)</td><td>Bugs found in real systems, confirmed by developers, and an argument why the method finds them</td></tr>
<tr><td>Distributed systems</td><td>OSDI, SOSP, NSDI, EuroSys, USENIX ATC</td><td>A working system, an evaluation at scale or under faults, and a story about why the design is right</td></tr>
<tr><td>Machine learning for systems</td><td>aiDM and similar workshops, and the main database venues</td><td>Gains over classical methods that hold on realistic and shifted workloads, with the cost of training and inference counted</td></tr>
</tbody>
</table>

SIGMOD and VLDB both review artifacts after acceptance through the [SIGMOD Availability and Reproducibility Initiative](https://reproducibility.sigmod.org/) and [PVLDB Reproducibility](https://vldb.org/pvldb/reproducibility/). Plan for that from the first experiment: the labs' environment capture and results directories exist for this reason.

## D1 · Query optimization that does not regress

**What is known.** Leis and colleagues showed in [How Good Are Query Optimizers, Really?](https://15721.courses.cs.cmu.edu/spring2024/papers/16-costmodels/p204-leis.pdf) (PVLDB 2015) that cardinality estimation errors on the Join Order Benchmark grow quickly with the number of joins and dominate plan quality, and a [2025 follow-up](https://ir.cwi.nl/pub/35880/35880.pdf) revisited the question a decade later. Learned optimizers such as [Neo](https://people.csail.mit.edu/tatbul/publications/neo_vldb19.pdf) (VLDB 2019) and [Bao](https://people.csail.mit.edu/tatbul/publications/bao_sigmod21.pdf) (SIGMOD 2021) improve average performance but can regress individual queries badly.

**What is open.** Estimates that come with error bars the optimizer can use; plan enumeration that trades expected cost against risk; learned components with a provable bound on how much worse they can be than the classical optimizer; join algorithms that stay robust when estimates are wrong. Weeks 14, 15, 16 and 38 state these questions in detail.

**First experiment.** Use the cost model from Week 15 and the plan search from Week 16 on JOB. Record for every query the estimated and true cardinalities of every subplan, and the cost of the chosen plan against the best plan found by exhaustive search with true cardinalities. That table shows which errors actually change plans.

**Publishable result.** A robust optimization technique with a stated guarantee, evaluated on JOB and a second benchmark against a strong classical optimizer and a learned one. Fits SIGMOD or VLDB.

## D2 · Storage engines for current storage and memory hardware

**What is known.** NVMe drives deliver millions of operations per second, and engines designed for slow disks cannot use that. [LeanStore](https://15721.courses.cs.cmu.edu/spring2020/papers/23-largethanmemory/leis-icde2018.pdf) (ICDE 2018) showed that a buffer-managed engine can approach in-memory performance; [SplinterDB](https://www.usenix.org/conference/atc20/presentation/conway) (USENIX ATC 2020) redesigned the key-value store for NVMe bandwidth; work on [flexible I/O interfaces](https://vldb.org/cidrdb/papers/2026/p6-houlborg.pdf) (CIDR 2026) continues to change how engines talk to devices. Compaction in LSM-trees, studied in [Dostoevsky](https://scholar.harvard.edu/files/stratos/files/dostoevskykv.pdf) (SIGMOD 2018) and many later papers, still causes write amplification and tail-latency spikes.

**What is open.** The cheapest I/O path for a buffer-managed engine on arrays of NVMe drives; whether a B+tree can write as efficiently as an LSM-tree on flash; compaction schedules with tail-latency guarantees; buffer management on CXL-attached and tiered memory. Weeks 4, 6, 8, 10 and 37.

**First experiment.** With the disk manager from Week 4 and the buffer pool from Week 6, measure throughput and tail latency of a YCSB-like workload as the number of outstanding I/Os grows, for each I/O path. Then compare the write amplification of your B+tree and LSM engine on the same workload.

**Publishable result.** A storage design that closes a measured gap on current hardware, with a model that explains why. Fits SIGMOD, VLDB, DaMoN or FAST.

## D3 · Finding correctness bugs in database systems

**What is known.** [Jepsen](https://jepsen.io/) and its checker [Elle](https://github.com/jepsen-io/elle/raw/master/paper/elle.pdf) (PVLDB 2020) find isolation violations from observed histories. Rigger and Su's methods, implemented in [SQLancer](https://github.com/sqlancer/sqlancer), found hundreds of logic bugs in widely used engines with oracles such as [pivoted query synthesis](https://www.usenix.org/system/files/osdi20-rigger.pdf) (OSDI 2020) and [ternary logic partitioning](https://dl.acm.org/doi/pdf/10.1145/3428279) (OOPSLA 2020). Deterministic simulation testing is spreading in industry.

**What is open.** Black-box checking of isolation for predicate reads, not only key-value histories; coverage metrics that say how much of a system's failure space a fault campaign explored; oracles that test the optimizer and the transaction layer together; per-engine executable semantics for SQL. Weeks 2, 18, 21, 23 and 29.

**First experiment.** Run the history checker from Week 29 against strata's MVCC from Week 20 with deliberately injected bugs, and measure how many runs each bug needs to be found. Then extend the checker to a predicate-read workload and see which bugs it starts to catch.

**Publishable result.** A testing method that finds new, confirmed bugs in real systems, with an argument for why it finds them. Fits SIGMOD, VLDB, OSDI, or software engineering venues.

## D4 · Transactions on disaggregated and cloud storage

**What is known.** Cloud databases separate compute from storage and ship logs instead of pages to a storage service; [Neon](https://github.com/neondatabase/neon) is an open-source example with a page server and a safekeeper log service. Analytical engines can reach high throughput directly on object storage, as Durner, Leis and Neumann showed in [Exploiting Cloud Object Storage for High-Performance Analytics](https://www.vldb.org/pvldb/vol16/p2769-durner.pdf) (PVLDB 2023). Transactional work on object storage is harder, because of its latency and its pricing per request.

**What is open.** Cost-optimal placement of the log and of pages across memory, local SSD and object storage; multiple writers on shared storage without heavy coherence traffic; high transaction rates on object storage; the latency floor for geo-distributed transactions. Weeks 26 and 28.

**First experiment.** Using the page server from Week 28 in the simulator, measure commit latency and dollar cost per million transactions as the log moves between local SSD, a replicated log service and object storage, with realistic request prices.

**Publishable result.** A design with a cost model that predicts the measured cost and latency across configurations. Fits SIGMOD, VLDB or CIDR.

## D5 · Incremental and streaming computation inside the database

**What is known.** [Differential dataflow](https://www.microsoft.com/en-us/research/publication/differential-dataflow/) (CIDR 2013) and [DBSP](https://www.vldb.org/pvldb/vol16/p1601-budiu.pdf) (PVLDB 2023) give general algebraic frameworks for maintaining query results under changes, including recursive queries. Commercial systems now offer incrementally maintained views and streaming SQL.

**What is open.** What isolation an incrementally maintained view should provide when it is read together with base tables; a cost-based optimizer that chooses between incremental and full recomputation per operator; recursive views under deletions at scale. Week 34.

**First experiment.** With the IVM module from Week 34, measure update latency and memory for a set of TPC-H-derived views as the update rate grows, and find the point where recomputation is cheaper than incremental maintenance for each view.

**Publishable result.** A technique or optimizer for incremental plans with a correctness argument and an evaluation on a standard benchmark. Fits SIGMOD or VLDB.

## D6 · Vector search as a first-class database feature

**What is known.** Graph-based indexes such as [HNSW](https://arxiv.org/pdf/1603.09320) and [DiskANN](https://papers.nips.cc/paper/9527-rand-nsg-fast-accurate-billion-point-nearest-neighbor-search-on-a-single-node.pdf) (NeurIPS 2019) dominate approximate nearest-neighbor search, and [Filtered-DiskANN](https://harsha-simhadri.org/pubs/Filtered-DiskANN23.pdf) (WWW 2023) handles some filtered queries. Relational engines are adding vector types and indexes, but most of them treat the vector index as a black box beside the rest of the system.

**What is open.** Cost-based optimization of queries that combine vector similarity with relational predicates; graph indexes that support deletes, versions and transactional isolation; graph indexes that work through the buffer pool on pages instead of assuming memory. Weeks 35 and 36.

**First experiment.** With the HNSW index from Week 35, measure recall and latency of filtered queries as the filter's selectivity varies from 0.1 percent to 100 percent, for pre-filtering, post-filtering and in-graph filtering, and find where each strategy wins.

**Publishable result.** An optimizer rule or index design that picks the right strategy automatically, evaluated against the ANN benchmarks and a relational workload. Fits SIGMOD or VLDB.

## How the track runs

<table class="tbl">
<thead><tr><th>Week</th><th>Milestone</th></tr></thead>
<tbody>
<tr><td>0</td><td>Read this page; learn the paper-reading method; start writing in the open research question boxes</td></tr>
<tr><td>Every week</td><td>Write a sentence or more in each open research question box; the notes collect on the Research notes page</td></tr>
<tr><td>22</td><td>Midpoint: reread your notes and choose three candidate problems</td></tr>
<tr><td>29</td><td>Testing tools in place: simulator, history checker and fault campaigns</td></tr>
<tr><td>41</td><td>Benchmarking method and a statistically sound harness</td></tr>
<tr><td>42</td><td>Problem chosen, novelty checked against the recent literature, related work written, proposal and feasibility spike</td></tr>
<tr><td>43</td><td>Prototype and evaluation against strong baselines</td></tr>
<tr><td>44</td><td>Paper draft in conference format, released artifact and an internal review</td></tr>
</tbody>
</table>

## What makes a good problem

- **An assumption has changed.** New hardware, a new deployment model or a new workload makes a classic design choice wrong, and you can measure by how much.
- **Two known techniques interact.** Each is well studied alone, and nobody has measured or designed for their combination (for example, MVCC and vector indexes, or compaction and replication).
- **A guarantee is broken.** Systems claim a property that a new testing method shows they do not have, under a condition nobody tested.
- **A result does not reproduce.** Repeating a well-known experiment on current hardware gives a different answer, and you can explain why.

Each of these can be tested on strata or strata-dist in weeks, not years, and each leads to a paper whose central claim is a measurement, a design or a proof that someone else can check.
