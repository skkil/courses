---
course: "db-internals"
title: "Projects"
tab: "Projects"
order: 1
summary: "This course grows two database systems from the first week to the last. Each week's lab adds a piece to one of them, and the research track builds on both."
---

## At a glance

<table class="tbl"><thead><tr><th></th><th>Project A · strata</th><th>Project B · strata-dist</th></tr></thead><tbody>
<tr><td>Purpose</td><td>A single-node relational database, built from the disk page up</td><td>A replicated, sharded, transactional storage layer, built and tested in a deterministic simulator</td></tr>
<tr><td>Repository</td><td><code>strata/</code></td><td><code>strata-dist/</code></td></tr>
<tr><td>Language</td><td>Rust (the ideas port to C++ or another systems language; the specifications and tests are written for Rust)</td><td>Rust, using strata's LSM engine as local storage</td></tr>
<tr><td>Weeks</td><td>0 to 22, then 30 to 40; used again in 41 to 44</td><td>23 to 29; used again in 41 to 44</td></tr>
<tr><td>Done well means</td><td>Every component passes its tests, survives crash tests, and every performance number comes with its environment and an explanation from first principles</td><td>Every protocol survives randomized fault campaigns in the simulator, any failure replays from its seed, and the checker finds no isolation violations</td></tr>
<tr><td>Role in research</td><td>The engine in which most research prototypes are built</td><td>The testbed for distributed and cloud-native research questions</td></tr>
</tbody></table>

## How labs work

Every lab lives on a git branch named `lab/wNN-short-name`, created from the previous lab's branch, so any week can be checked out, compared and rerun. Merge each lab into your main branch when its tests pass.

Every lab text gives the same parts: a goal, the starting branch, a specification written as Rust traits and structs, named tests with what each one checks, the measurements to record, a design note to write, stretch goals, and a "done when" list. Measurements go into `results/wNN/` with the environment captured by the harness from Week 0. The design note goes into `notes/wNN.md` and records the decisions you made, the alternatives you rejected and what surprised you.

## Project A · strata

```text
strata/
  crates/
    common/       ids (PageId, RecordId, TxnId, Lsn), errors, config, metrics       (week 0)
    storage/      disk manager (4), slotted pages and heap files (5), buffer pool (6)
    index/        extendible hash (7), B+tree (8), optimistic lock coupling (9),
                  LSM engine (10), filters and a learned index (11)
    sql/          algebra reference evaluator (1), parser, binder, catalog, logical plans (12)
    exec/         Volcano executor (13), operators (14), vectorized executor (17)
    optimizer/    statistics and cost model (15), plan search and decorrelation (16)
    txn/          anomaly tests (18), lock manager (19), MVCC with SSI (20),
                  WAL with ARIES (21), group commit and checkpoints (22)
    columnar/     column files and encodings (30), OLAP scans (31), delta-main HTAP (32)
    doc/          JSON and documents (33)
    ivm/          incremental view maintenance (34)
    vector/       HNSW with filtered search (35)
    text/ spatial/ inverted index and R-tree (36)
    server/       PostgreSQL wire protocol front end (from 12)
  tests/slt/      sqllogictest corpus (from 2)
  bench/          micro-benchmarks and drivers: YCSB-like, TPC-C-like, TPC-H, JOB
  tools/          sqllogictest runner, environment capture, crash tester (from 21)
  results/        measurements, one directory per week
  notes/          design notes and research notes
```

<table class="tbl"><thead><tr><th>Week</th><th>Branch</th><th>Milestone</th></tr></thead><tbody>
<tr><td>0</td><td><code>lab/w00-setup</code></td><td>Workspace, common types, sqllogictest runner, benchmark harness with environment capture, CI</td></tr>
<tr><td>1</td><td><code>lab/w01-relalg</code></td><td>Reference evaluator for relational algebra under set and bag semantics, and a semi-naive Datalog engine</td></tr>
<tr><td>2</td><td><code>lab/w02-slt-corpus</code></td><td>A sqllogictest corpus for the hard parts of SQL, run differentially against reference engines</td></tr>
<tr><td>3</td><td><code>lab/w03-dependencies</code></td><td>Dependency toolkit (closures, keys, normal forms, decomposition), dependency discovery and a JSON schema advisor</td></tr>
<tr><td>4</td><td><code>lab/w04-disk-manager</code></td><td>Disk manager with buffered, direct and asynchronous I/O paths, and fsync measurements</td></tr>
<tr><td>5</td><td><code>lab/w05-heap-file</code></td><td>Slotted pages, tuple format, variable-length and large values, heap files</td></tr>
<tr><td>6</td><td><code>lab/w06-buffer-pool</code></td><td>Buffer pool with pluggable replacement policies, measured on page traces</td></tr>
<tr><td>7</td><td><code>lab/w07-hash-index</code></td><td>Extendible hash index on the buffer pool</td></tr>
<tr><td>8</td><td><code>lab/w08-btree</code></td><td>Disk B+tree with splits, merges, bulk loading and prefix truncation</td></tr>
<tr><td>9</td><td><code>lab/w09-olc-btree</code></td><td>Concurrent B+tree with optimistic lock coupling, stress tested</td></tr>
<tr><td>10</td><td><code>lab/w10-lsm</code></td><td>LSM engine: memtable, SSTables, leveled and tiered compaction</td></tr>
<tr><td>11</td><td><code>lab/w11-filters-learned</code></td><td>Bloom and xor filters for the LSM engine, and a learned index</td></tr>
<tr><td>12</td><td><code>lab/w12-sql-frontend</code></td><td>SQL parser, binder, catalog, logical plans, and the PostgreSQL wire protocol</td></tr>
<tr><td>13</td><td><code>lab/w13-volcano</code></td><td>Volcano executor; strata first answers SQL end to end</td></tr>
<tr><td>14</td><td><code>lab/w14-operators</code></td><td>External sort, hash and sort-merge joins, aggregation, set operations</td></tr>
<tr><td>15</td><td><code>lab/w15-stats-cost</code></td><td>Histograms, sketches and sampling; a cost model checked on the Join Order Benchmark</td></tr>
<tr><td>16</td><td><code>lab/w16-plan-search</code></td><td>Join enumeration by dynamic programming and subquery decorrelation</td></tr>
<tr><td>17</td><td><code>lab/w17-vectorized</code></td><td>Vectorized executor compared with the Volcano executor</td></tr>
<tr><td>18</td><td><code>lab/w18-isolation-tests</code></td><td>A test suite that detects each isolation anomaly</td></tr>
<tr><td>19</td><td><code>lab/w19-lock-manager</code></td><td>Lock manager with strict two-phase locking, deadlock handling and phantom protection</td></tr>
<tr><td>20</td><td><code>lab/w20-mvcc-ssi</code></td><td>Multiversion concurrency control with snapshot isolation and serializable snapshot isolation</td></tr>
<tr><td>21</td><td><code>lab/w21-wal-aries</code></td><td>Write-ahead log and ARIES recovery, checked by kill-and-restart crash tests</td></tr>
<tr><td>22</td><td><code>lab/w22-group-commit</code></td><td>Group commit, early lock release and an in-memory engine with fuzzy checkpoints</td></tr>
<tr><td>30</td><td><code>lab/w30-columnar</code></td><td>Column files with lightweight encodings and zone maps</td></tr>
<tr><td>31</td><td><code>lab/w31-tpch</code></td><td>All 22 TPC-H queries on strata, with a performance analysis</td></tr>
<tr><td>32</td><td><code>lab/w32-htap</code></td><td>Delta-main storage for mixed transactional and analytical work</td></tr>
<tr><td>33</td><td><code>lab/w33-documents</code></td><td>JSON type, path expressions and indexes</td></tr>
<tr><td>34</td><td><code>lab/w34-ivm</code></td><td>Incrementally maintained views</td></tr>
<tr><td>35</td><td><code>lab/w35-hnsw</code></td><td>HNSW vector index with filtered search</td></tr>
<tr><td>36</td><td><code>lab/w36-text-spatial</code></td><td>Inverted index with ranking, and an R-tree</td></tr>
<tr><td>37</td><td><code>lab/w37-numa-simd</code></td><td>NUMA-aware parallel scans with SIMD kernels</td></tr>
<tr><td>38</td><td><code>lab/w38-learned-card</code></td><td>A learned cardinality estimator compared with histograms on JOB</td></tr>
<tr><td>39</td><td><code>lab/w39-operations</code></td><td>Vacuum with a garbage-collection horizon, and online schema change</td></tr>
<tr><td>40</td><td><code>lab/w40-security</code></td><td>Row-level security and encryption at rest</td></tr>
</tbody></table>

## Project B · strata-dist

```text
strata-dist/
  crates/
    sim/       deterministic simulator: seeded randomness, simulated network with delay,
               loss, reordering and partitions, skewed clocks, faulty disks       (week 23)
    raft/      elections, log replication, snapshots, leases, membership change (24)
    shard/     range partitioning, splits, merges, rebalancing, routing         (25)
    txn/       cross-shard transactions: two-phase commit over Raft groups,
               hybrid logical clocks, parallel commit                           (26)
    crdt/      CRDTs and Merkle-tree anti-entropy                               (27)
    pagesrv/   page server and log service on an object store                   (28)
    checker/   history recorder; linearizability and isolation-cycle checkers   (29)
```

<table class="tbl"><thead><tr><th>Week</th><th>Branch</th><th>Milestone</th></tr></thead><tbody>
<tr><td>23</td><td><code>lab/w23-sim</code></td><td>Deterministic simulator in which every run replays exactly from its seed</td></tr>
<tr><td>24</td><td><code>lab/w24-raft</code></td><td>Raft, tested under thousands of randomized fault schedules</td></tr>
<tr><td>25</td><td><code>lab/w25-shard</code></td><td>Range sharding with splits, merges and rebalancing</td></tr>
<tr><td>26</td><td><code>lab/w26-dist-txn</code></td><td>Serializable cross-range transactions</td></tr>
<tr><td>27</td><td><code>lab/w27-crdt</code></td><td>CRDT replication with anti-entropy across simulated regions</td></tr>
<tr><td>28</td><td><code>lab/w28-pagesrv</code></td><td>strata's storage split into compute, log service and page server over an object store</td></tr>
<tr><td>29</td><td><code>lab/w29-checker</code></td><td>History checker and fault campaigns run against everything built so far</td></tr>
</tbody></table>

## Research track

<table class="tbl"><thead><tr><th>Week</th><th>Branch</th><th>Milestone</th></tr></thead><tbody>
<tr><td>0</td><td>none</td><td>Read the research page; start writing in each week's open research question boxes</td></tr>
<tr><td>Every week</td><td>none</td><td>Write in the open research question boxes; the notes collect on the Research notes page</td></tr>
<tr><td>22</td><td>none</td><td>Midpoint review: reread your notes and choose three candidate problems</td></tr>
<tr><td>41</td><td><code>lab/w41-bench-harness</code></td><td>A benchmarking harness with repetitions, confidence intervals and environment capture</td></tr>
<tr><td>42</td><td><code>lab/w42-proposal</code></td><td>Research proposal: problem, related work, hypothesis and evaluation plan</td></tr>
<tr><td>43</td><td><code>lab/w43-prototype</code></td><td>Prototype and evaluation</td></tr>
<tr><td>44</td><td><code>lab/w44-paper</code></td><td>Paper draft in conference format, a released artifact and an internal review</td></tr>
</tbody></table>

## Rules for both projects

- **Tests first.** Every lab names its required tests. A lab is not done until they pass in CI, and later labs must keep earlier tests passing.
- **Reference implementations are oracles.** The algebra evaluator from Week 1 and the reference engines from Week 2 check strata's answers. When strata disagrees, find out which one is wrong before changing anything.
- **Numbers come with their environment.** Every result file records the git commit, build flags, CPU, memory, storage device, operating system and command line.
- **Explain every number.** A measurement is finished when you can explain it from device latencies, cache behavior and operation counts.
- **Crash and fault tests are not optional.** From Week 21, strata must survive being killed at any point; from Week 23, strata-dist must survive every fault the simulator can inject.
- **Write the design note.** A few paragraphs per lab are what you will draw on when you write the paper in Week 44.
