import type { Course } from "../types";

const course: Course = {
  slug: "db-internals",
  code: "DBSYS 600",
  title: "Database Internals: From Storage Engines to Research",
  en: "Database Systems, from the disk page to the frontier",
  tagline:
    "Build a database from the disk page up, then a distributed one, and finish with research worth submitting to SIGMOD or VLDB.",
  description:
    "A course on how database systems work inside, for students who want to reach the level of a researcher at a top database lab. It starts from the relational model and the storage hardware, builds a complete relational engine in Rust one lab branch at a time (storage, indexes, query processing, optimization, transactions, recovery, columnar analytics, vector search), then builds a replicated, sharded, transactional key-value store on top of a deterministic simulator. Every week pairs a long lecture with a lab, a reading list of primary sources, and open research questions; the final part turns those questions into a research project.",
  level: "Starts at upper-level undergraduate; ends at PhD research level",
  language: "English",
  status: "active",
  prerequisites: [
    "An undergraduate course in data structures and algorithms (trees, hashing, sorting, asymptotic analysis)",
    "An undergraduate course in computer systems or operating systems (processes, threads, virtual memory, caches, file systems)",
    "Comfortable programming in a systems language; the labs use Rust and the course teaches the parts of Rust that the labs need",
    "Discrete mathematics: sets, relations, first-order logic, basic probability",
    "Linux command line and git",
  ],
  outcomes: [
    "Explain, for any query, what happens from the SQL text to the bytes read from storage, and predict its cost from first principles.",
    "Design and implement the core components of a relational database: storage, buffer pool, B+trees and LSM-trees, an optimizer, vectorized execution, MVCC, and ARIES-style recovery.",
    "Reason precisely about isolation levels and consistency models, and find anomalies in real systems with tests and checkers.",
    "Build a replicated, sharded, transactional store and test it under failures with deterministic simulation.",
    "Read SIGMOD, VLDB and CIDR papers critically, reproduce their key experiments, and judge whether a claim is novel.",
    "Choose an open problem, build a prototype, evaluate it with standard benchmarks and sound methodology, and write a paper at the standard of a top database venue.",
  ],
  parts: [
    { key: "P0", title: "Orientation", en: "Orientation", blurb: "The map of the field, the two projects you will build, how to read papers, and the lab toolchain." },
    { key: "P1", title: "Foundations: Models and Languages", en: "Foundations", blurb: "The relational model, relational algebra, SQL's exact semantics, dependency theory, and the non-relational models that keep returning." },
    { key: "P2", title: "Storage", en: "Storage", blurb: "Storage hardware and the OS interface, page and record layout, and buffer management." },
    { key: "P3", title: "Access Methods", en: "Access Methods", blurb: "Hashing, B+trees, concurrent and in-memory indexes, LSM-trees, filters, and learned indexes." },
    { key: "P4", title: "Query Processing and Optimization", en: "Query Processing", blurb: "From SQL text to plans, execution models, operator algorithms, cardinality estimation, plan search, and high-performance execution." },
    { key: "P5", title: "Transactions and Recovery", en: "Transactions and Recovery", blurb: "Isolation theory, locking, optimistic and multiversion concurrency control, logging and ARIES, and in-memory architectures." },
    { key: "P6", title: "Distributed Data Systems", en: "Distributed Data", blurb: "Time and consistency, consensus, partitioning, distributed transactions, weak consistency, cloud-native designs, and testing for correctness." },
    { key: "P7", title: "Analytics and Specialized Systems", en: "Analytics and Beyond", blurb: "Column stores, analytical engines, HTAP, NoSQL, streaming, vector search, other data types, modern hardware, learned systems, operations and security." },
    { key: "P8", title: "Research", en: "Research", blurb: "Benchmarking and experimental method, then a research project from problem to submission-ready paper." },
  ],
  projects: [
    {
      key: "A",
      name: "Project A · strata",
      en: "Project A · strata, a relational database",
      blurb:
        "A single-node relational database written in Rust, grown one lab branch at a time: a pager and buffer pool, heap files, B+tree, hash and LSM indexes, a SQL front end, a cost-based optimizer, Volcano and vectorized executors, MVCC with serializable snapshot isolation, ARIES recovery, columnar storage for analytics, and vector search. By the end it speaks the PostgreSQL wire protocol and runs TPC-C-style and TPC-H workloads.",
      milestones: [
        { week: 0, text: "Workspace, sqllogictest runner, benchmark harness, CI" },
        { week: 2, text: "Differential SQL test corpus checked against reference engines" },
        { week: 6, text: "Disk manager, slotted pages, heap files and a buffer pool" },
        { week: 9, text: "Hash index and a concurrent B+tree" },
        { week: 10, text: "An LSM-tree storage engine behind the same key-value interface" },
        { week: 13, text: "SQL front end and a Volcano executor run real queries" },
        { week: 17, text: "Cost-based optimizer and a vectorized executor" },
        { week: 21, text: "MVCC, serializable snapshot isolation, WAL and ARIES restart" },
        { week: 31, text: "Columnar storage and TPC-H" },
        { week: 35, text: "Vector index with filtered search" },
      ],
    },
    {
      key: "B",
      name: "Project B · strata-dist",
      en: "Project B · strata-dist, a distributed store",
      blurb:
        "A replicated, range-sharded, transactional key-value store, built on a deterministic simulator that controls the network, clocks and disks so every bug can be replayed. It grows from Raft to range splits and rebalancing, distributed transactions, a disaggregated storage tier, and a checker that finds isolation anomalies in histories.",
      milestones: [
        { week: 23, text: "Deterministic simulator with fault injection" },
        { week: 24, text: "Raft replication with leases and membership change" },
        { week: 25, text: "Range sharding, splits and rebalancing" },
        { week: 26, text: "Distributed transactions across ranges" },
        { week: 28, text: "Storage disaggregated onto an object store" },
        { week: 29, text: "History checker and fault campaigns" },
      ],
    },
    {
      key: "R",
      name: "Research track",
      en: "Research Track",
      blurb:
        "Every week ends with open research questions. You keep notes on them as you go, then in Part 8 narrow them to one problem, build a prototype on top of Project A or B, evaluate it with standard benchmarks, and write a paper aimed at a top venue (SIGMOD, VLDB, CIDR) or one of their workshops.",
      milestones: [
        { week: 0, text: "Research notes started; paper-reading method" },
        { week: 22, text: "Midpoint: pick three candidate problems from your notes" },
        { week: 41, text: "Benchmarking and experimental method" },
        { week: 42, text: "Problem chosen, novelty checked, related work written" },
        { week: 43, text: "Prototype and evaluation" },
        { week: 44, text: "Paper draft, artifact, and internal review" },
      ],
    },
  ],
  resources: [
    { title: "CMU 15-445/645 Intro to Database Systems", href: "https://15445.courses.cs.cmu.edu/fall2025/", kind: "course", note: "The best open introductory course; lectures are on YouTube. Use it as a second explanation for Parts 2 to 5." },
    { title: "CMU 15-721 Advanced Database Systems", href: "https://15721.courses.cs.cmu.edu/spring2024", kind: "course", note: "Graduate course on modern analytical and in-memory systems, with a paper list per lecture." },
    { title: "Architecture of a Database System (Hellerstein, Stonebraker, Hamilton)", href: "https://www.cs.cmu.edu/~15721-f25/papers/DBMS_Architecture.pdf", kind: "paper", note: "A 120-page tour of how a real DBMS is put together. Read it in Week 0 and again at the end." },
    { title: "Readings in Database Systems, 5th edition (the Red Book)", href: "https://highscalability.com/free-red-book-readings-in-database-systems-5th-edition/", kind: "book", note: "Opinionated commentary on the papers that matter, by Bailis, Hellerstein and Stonebraker." },
    { title: "Database Management Systems (Ramakrishnan and Gehrke)", href: "https://pages.cs.wisc.edu/~dbbook/", kind: "book", note: "The standard textbook. Good for the classical algorithms in Parts 2 to 5." },
    { title: "Database Internals (Alex Petrov)", href: "https://www.oreilly.com/library/view/database-internals/9781492040330/", kind: "book", note: "Storage engines and distributed systems from an engineer's view." },
    { title: "Designing Data-Intensive Applications, 2nd edition (Kleppmann, Riccomini)", href: "https://www.oreilly.com/library/view/designing-data-intensive/9781098119058/", kind: "book", note: "The clearest book on replication, partitioning and consistency." },
    { title: "Transactional Information Systems (Weikum and Vossen)", href: "https://shop.elsevier.com/books/transactional-information-systems/weikum/978-1-55860-508-4", kind: "book", note: "The rigorous reference for concurrency control and recovery theory." },
    { title: "The Internals of PostgreSQL (Hironobu Suzuki)", href: "https://www.interdb.jp/pg", kind: "docs", note: "A free, detailed walk through PostgreSQL's storage, MVCC, WAL and planner." },
    { title: "Jepsen", href: "https://jepsen.io/", kind: "tool", note: "Analyses of real databases under faults, and a clear map of consistency models." },
    { title: "What Goes Around Comes Around... And Around (Stonebraker, Pavlo, 2024)", href: "https://db.cs.cmu.edu/papers/2024/whatgoesaround-sigmodrec2024.pdf", kind: "paper", note: "Twenty years of data models and system architectures in one argument." },
  ],
  scripts: [],
  extraPages: [
    { slug: "projects", label: "Projects" },
    { slug: "research", label: "Research" },
    { slug: "notes", label: "Research notes" },
  ],
};

export default course;
