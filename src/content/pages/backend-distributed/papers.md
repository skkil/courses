---
course: "backend-distributed"
title: "Reading List"
tab: "Reading list"
order: 3
summary: "The course's canonical reading list: 180 papers and reports grouped by the parts of the course, plus books, courses, talks and engineering blogs. The 42 entries tagged Core are the ones a PhD qualifying exam in this area would expect you to know."
---


This page collects everything the lectures ask you to read, in one place, organized by the parts of the course. Each lecture's own Readings section tells you what to read that week and which sections matter; this page tells you how the whole literature fits together, and gives you a list to come back to when you study for a qualifying exam or start a related-work section. Each entry gives the authors, the title, the venue and year, the week or weeks it supports (follow the link to the lecture), and one line on why it matters. The venue and year are enough to find any paper on the publisher's page, the authors' pages or the conference site.

<div class="callout"><p style="margin:0"><b>What the Core tag means.</b> 42 papers are tagged Core. These are the papers a PhD qualifying exam in distributed systems would expect you to have read closely: you should be able to state each one's problem, its key mechanism, its main invariant or result, and its most important limitation, without notes. Everything else is supporting reading: read it when the week calls for it or when your research needs it.</p></div>

## How to read these papers

Use the three-pass method from S. Keshav's "How to Read a Paper" (the first entry under Research method below), adapted for systems work:

1. **First pass, about ten minutes.** Read the title, abstract, introduction, section headings and conclusion, and look at every figure. Write down, in one sentence each: the problem, the claimed contribution, and the assumptions about failures and timing. Many papers on this list can be dropped after this pass for a given week.
2. **Second pass, about an hour.** Read the design and evaluation sections. For a protocol, trace one normal-case run and one failure run by hand, message by message. For an evaluation, ask what workload, what baseline and what hardware were used, and which figure supports which claim.
3. **Third pass, several hours, for Core papers.** Re-derive the mechanism as if you had to implement it: write the invariant, find the step where it could break, and check how the paper prevents that. Then list what the paper does not say: the failure model it ignores, the workloads it never tried, the operational cost it hides. That list is where research questions come from, and the research gap boxes in each lecture are examples of it.

Keep a reading log: for each paper, the date, the pass you reached, a three-line summary and one open question. The [research notes](../notes/) page collects your gap notes; your reading log is the other half of the same notebook.

## What to read first

If you are starting the course now, read these twelve in this order before or during part 4. Together they give you the vocabulary for everything else on this page:

1. Lamport, *Time, Clocks, and the Ordering of Events in a Distributed System* (week 20).
2. Fischer, Lynch and Paterson, *Impossibility of Distributed Consensus with One Faulty Process* (week 19).
3. Schneider, *Implementing Fault-Tolerant Services Using the State Machine Approach* (week 21).
4. Herlihy and Wing, *Linearizability* (week 22).
5. Berenson et al., *A Critique of ANSI SQL Isolation Levels* (weeks 5 and 22).
6. Lamport, *Paxos Made Simple* (week 25).
7. Ongaro and Ousterhout, *In Search of an Understandable Consensus Algorithm* (week 26).
8. DeCandia et al., *Dynamo* (week 21).
9. Corbett et al., *Spanner* (week 33).
10. Dean and Barroso, *The Tail at Scale* (week 3).
11. Bailis et al., *Coordination Avoidance in Database Systems* (week 35).
12. Newcombe et al., *How Amazon Web Services Uses Formal Methods* (week 38).

Parts 1 to 3 (weeks 1 to 18) are more practice-driven: read the Core entries there when the week comes, and lean on the books and the Amazon Builders' Library for the practical side.

The sibling courses on this site cover neighboring literatures in depth: the Database Internals course for storage engines, B-trees, LSM trees, write-ahead logging and MVCC implementation; the Game Server Development course for the kernel network stack, congestion control and UDP protocol design; and the Computer Architecture course for caches, memory and microarchitecture. This list includes only the papers from those areas that this course needs.

## Foundations: the request path and performance

Weeks 1 to 6 and 12. What happens to one request on one machine, how to model and measure it, and how to make it fast.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td>Roy Fielding, Mark Nottingham, Julian Reschke (eds.), <i>HTTP Semantics (RFC 9110)</i> (IETF RFC, 2022)</td><td><a href="../w01/">w01</a>, <a href="../w04/">w04</a></td><td>Defines safe and idempotent methods, conditional requests and status codes; the contract every API inherits.</td></tr>
<tr><td>Adam Langley et al., <i>The QUIC Transport Protocol: Design and Internet-Scale Deployment</i> (SIGCOMM 2017)</td><td><a href="../w01/">w01</a></td><td>Google's deployment data: where QUIC wins (lossy, high-RTT paths) and what it cost in CPU.</td></tr>
<tr><td>Daniel E. Eisenbud et al., <i>Maglev: A Fast and Reliable Software Network Load Balancer</i> (NSDI 2016)</td><td><a href="../w01/">w01</a></td><td>Software L4 load balancing with consistent hashing and connection tracking at Google scale.</td></tr>
<tr><td>Matt Welsh, David Culler, Eric Brewer, <i>SEDA: An Architecture for Well-Conditioned, Scalable Internet Services</i> (SOSP 2001)</td><td><a href="../w02/">w02</a></td><td>Staged event-driven servers with explicit queues and admission control; the ancestor of many backpressure ideas.</td></tr>
<tr><td>Rob von Behren, Jeremy Condit, Eric Brewer, <i>Why Events Are a Bad Idea (for High-Concurrency Servers)</i> (HotOS 2003)</td><td><a href="../w02/">w02</a></td><td>The case that threads with good runtimes match event systems; read alongside Ousterhout's opposite talk.</td></tr>
<tr><td>John Ousterhout, <i>Why Threads Are a Bad Idea (for Most Purposes)</i> (Invited talk, USENIX ATC 1996)</td><td><a href="../w02/">w02</a></td><td>The classic argument for events; the debate frames the Go and async-runtime designs of week 2.</td></tr>
<tr><td>Simon Peter et al., <i>Arrakis: The Operating System is the Control Plane</i> (OSDI 2014)</td><td><a href="../w02/">w02</a></td><td>Removes the kernel from the data path; the reference point for every kernel-bypass argument.</td></tr>
<tr><td>Amy Ousterhout, Joshua Fried, Jonathan Behrens, Adam Belay, Hari Balakrishnan, <i>Shenango: Achieving High CPU Efficiency for Latency-sensitive Datacenter Workloads</i> (NSDI 2019)</td><td><a href="../w02/">w02</a></td><td>Reallocates cores every 5 microseconds; the key idea behind modern microsecond-scale runtimes.</td></tr>
<tr><td>Luiz Barroso, Mike Marty, David Patterson, Parthasarathy Ranganathan, <i>Attack of the Killer Microseconds</i> (Communications of the ACM, 2017)</td><td><a href="../w02/">w02</a>, <a href="../w40/">w40</a></td><td>Why microsecond-scale events fall between the tools built for nanoseconds and milliseconds.</td></tr>
<tr><td><span class="tag">Core</span>Jeffrey Dean, Luiz Andre Barroso, <i>The Tail at Scale</i> (Communications of the ACM, 2013)</td><td><a href="../w03/">w03</a>, <a href="../w10/">w10</a></td><td>Fan-out turns rare slowness into common slowness; hedged and tied requests as the fix.</td></tr>
<tr><td>John D. C. Little, <i>A Proof for the Queuing Formula: L = lambda W</i> (Operations Research, 1961)</td><td><a href="../w03/">w03</a></td><td>The original proof of Little's law, the most used equation in capacity work.</td></tr>
<tr><td>Bianca Schroeder, Adam Wierman, Mor Harchol-Balter, <i>Open Versus Closed: A Cautionary Tale</i> (NSDI 2006)</td><td><a href="../w03/">w03</a></td><td>Load generators that wait for responses hide overload; read before building your load generator.</td></tr>
<tr><td>Charles Masson, Jee E. Rim, Homin K. Lee, <i>DDSketch: A Fast and Fully-Mergeable Quantile Sketch with Relative-Error Guarantees</i> (VLDB 2019)</td><td><a href="../w03/">w03</a>, <a href="../w13/">w13</a></td><td>Mergeable percentiles with relative error; why you can combine sketches but never average percentiles.</td></tr>
<tr><td><span class="tag">Core</span>Jerome H. Saltzer, David P. Reed, David D. Clark, <i>End-to-End Arguments in System Design</i> (ACM TOCS, 1984)</td><td><a href="../w04/">w04</a>, <a href="../w07/">w07</a></td><td>Why reliability guarantees belong at the endpoints; the theory behind idempotency keys and deduplication.</td></tr>
<tr><td><span class="tag">Core</span>Jim Waldo, Geoff Wyant, Ann Wollrath, Sam Kendall, <i>A Note on Distributed Computing</i> (Sun Microsystems Laboratories TR SMLI TR-94-29, 1994)</td><td><a href="../w04/">w04</a>, <a href="../w09/">w09</a></td><td>Latency, memory access, partial failure and concurrency make remote calls different from local ones.</td></tr>
<tr><td>Brandur Leach, <i>Designing robust and predictable APIs with idempotency</i> (Stripe engineering blog, 2017)</td><td><a href="../w04/">w04</a></td><td>The design of idempotency keys at a payments company; the model for Tally's idempotency table.</td></tr>
<tr><td><span class="tag">Core</span>Hal Berenson, Phil Bernstein, Jim Gray, Jim Melton, Elizabeth O'Neil, Patrick O'Neil, <i>A Critique of ANSI SQL Isolation Levels</i> (SIGMOD 1995)</td><td><a href="../w05/">w05</a>, <a href="../w22/">w22</a></td><td>Shows the ANSI definitions are ambiguous and introduces snapshot isolation and its anomalies.</td></tr>
<tr><td>Atul Adya, <i>Weak Consistency: A Generalized Theory and Optimistic Implementations for Distributed Transactions</i> (PhD thesis, MIT, 1999)</td><td><a href="../w05/">w05</a>, <a href="../w22/">w22</a></td><td>Defines isolation levels by dependency-graph cycles; the basis of Elle and modern anomaly checkers.</td></tr>
<tr><td>Dan R. K. Ports, Kevin Grittner, <i>Serializable Snapshot Isolation in PostgreSQL</i> (VLDB 2012)</td><td><a href="../w05/">w05</a></td><td>How SSI was engineered into a production database, including read-only optimizations.</td></tr>
<tr><td>Peter Bailis, Alan Fekete, Michael J. Franklin, Ali Ghodsi, Joseph M. Hellerstein, Ion Stoica, <i>Feral Concurrency Control: An Empirical Investigation of Modern Application Integrity</i> (SIGMOD 2015)</td><td><a href="../w05/">w05</a>, <a href="../w35/">w35</a></td><td>Application-level validations in ORMs silently fail under concurrency; measured on real Rails apps.</td></tr>
<tr><td><span class="tag">Core</span>Rajesh Nishtala et al., <i>Scaling Memcache at Facebook</i> (NSDI 2013)</td><td><a href="../w06/">w06</a></td><td>Leases, invalidation from the commit log, regional pools: the canonical look-aside cache at scale.</td></tr>
<tr><td>Nathan Bronson et al., <i>TAO: Facebook's Distributed Data Store for the Social Graph</i> (USENIX ATC 2013)</td><td><a href="../w06/">w06</a></td><td>A graph-aware write-through cache in front of MySQL with read-after-write within a region.</td></tr>
<tr><td><span class="tag">Core</span>David Karger, Eric Lehman, Tom Leighton, Rina Panigrahy, Matthew Levine, Daniel Lewin, <i>Consistent Hashing and Random Trees: Distributed Caching Protocols for Relieving Hot Spots on the World Wide Web</i> (STOC 1997)</td><td><a href="../w06/">w06</a>, <a href="../w21/">w21</a>, <a href="../w31/">w31</a></td><td>The origin of consistent hashing, with the load and spread guarantees usually skipped in blog posts.</td></tr>
<tr><td>Andrea Vattani, Flavio Chierichetti, Keegan Lowenstein, <i>Optimal Probabilistic Cache Stampede Prevention</i> (VLDB 2015)</td><td><a href="../w06/">w06</a></td><td>The XFetch rule for early recomputation, with a proof that it is optimal.</td></tr>
<tr><td>Juncheng Yang, Yazhuo Zhang, Ziyue Qiu, Yao Yue, Rashmi Vinayak, <i>FIFO Queues are All You Need for Cache Eviction</i> (SOSP 2023)</td><td><a href="../w06/">w06</a></td><td>S3-FIFO: simple FIFO queues beat LRU-family policies on thousands of production traces.</td></tr>
<tr><td>Svilen Kanev et al., <i>Profiling a Warehouse-Scale Computer</i> (ISCA 2015)</td><td><a href="../w12/">w12</a>, <a href="../w18/">w18</a></td><td>Names the datacenter tax: serialization, RPC, compression and allocation eat a large share of fleet cycles.</td></tr>
<tr><td>Charlie Curtsinger, Emery D. Berger, <i>Coz: Finding Code that Counts with Causal Profiling</i> (SOSP 2015)</td><td><a href="../w12/">w12</a></td><td>Virtual speedups answer what a profile cannot: which optimization would actually help.</td></tr>
</tbody></table>

## Building services

Weeks 7 to 11. Asynchronous work, logs, service boundaries, resilience and security.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td>Jay Kreps, <i>The Log: What every software engineer should know about real-time data's unifying abstraction</i> (LinkedIn engineering blog, 2013)</td><td><a href="../w08/">w08</a></td><td>The essay that made the append-only log the center of data architecture.</td></tr>
<tr><td>Jay Kreps, Neha Narkhede, Jun Rao, <i>Kafka: a Distributed Messaging System for Log Processing</i> (NetDB 2011)</td><td><a href="../w08/">w08</a></td><td>The original Kafka design: pull-based consumers, partitioned logs and the page cache.</td></tr>
<tr><td>Apache Kafka project, <i>KIP-98: Exactly Once Delivery and Transactional Messaging</i> (Kafka design proposal, 2017)</td><td><a href="../w07/">w07</a>, <a href="../w08/">w08</a></td><td>Producer IDs, sequence numbers and transaction markers; read to find exactly where the guarantee ends.</td></tr>
<tr><td>Mahesh Balakrishnan, Dahlia Malkhi, Vijayan Prabhakaran, Ted Wobber, Michael Wei, John D. Davis, <i>CORFU: A Shared Log Design for Flash Clusters</i> (NSDI 2012)</td><td><a href="../w08/">w08</a></td><td>A shared log with a sequencer and striped storage; the start of the shared-log line of work.</td></tr>
<tr><td><span class="tag">Core</span>Hector Garcia-Molina, Kenneth Salem, <i>Sagas</i> (SIGMOD 1987)</td><td><a href="../w09/">w09</a>, <a href="../w32/">w32</a></td><td>Long-lived transactions as sequences with compensations; the basis of every saga framework.</td></tr>
<tr><td>Marius Eriksen, <i>Your Server as a Function</i> (PLOS 2013)</td><td><a href="../w09/">w09</a></td><td>Futures, services and filters as the composable core of an RPC system (Finagle).</td></tr>
<tr><td>Yu Gan et al., <i>An Open-Source Benchmark Suite for Microservices and Their Hardware-Software Implications for Cloud and Edge Systems</i> (ASPLOS 2019)</td><td><a href="../w09/">w09</a>, <a href="../w43/">w43</a></td><td>DeathStarBench: realistic microservice applications to test ideas on.</td></tr>
<tr><td>Shutian Luo et al., <i>Characterizing Microservice Dependency and Performance: Alibaba Trace Analysis</i> (SoCC 2021)</td><td><a href="../w09/">w09</a></td><td>What production call graphs actually look like: dynamic, deep and heavy-tailed.</td></tr>
<tr><td>Sanjay Ghemawat et al., <i>Towards Modern Development of Cloud Applications</i> (HotOS 2023)</td><td><a href="../w09/">w09</a></td><td>Write a modular monolith, decide the process boundaries at deploy time (Service Weaver).</td></tr>
<tr><td>Korakit Seemakhupt et al., <i>A Cloud-Scale Characterization of Remote Procedure Calls</i> (SOSP 2023)</td><td><a href="../w09/">w09</a>, <a href="../w12/">w12</a></td><td>Fleet-wide RPC measurements at Google: where RPC latency and CPU go.</td></tr>
<tr><td>Haoran Zhang, Adney Cardoza, Peter Baile Chen, Sebastian Angel, Vincent Liu, <i>Fault-tolerant and Transactional Stateful Serverless Workflows</i> (OSDI 2020)</td><td><a href="../w07/">w07</a></td><td>Beldi: exactly-once semantics for serverless functions through a linked DAAL log.</td></tr>
<tr><td>Zhipeng Jia, Emmett Witchel, <i>Boki: Stateful Serverless Computing with Shared Logs</i> (SOSP 2021)</td><td><a href="../w07/">w07</a></td><td>Durable workflows on a shared log; connects durable execution to week 8's logs.</td></tr>
<tr><td>Marc Brooker, <i>Exponential Backoff And Jitter</i> (AWS Architecture Blog, 2015)</td><td><a href="../w10/">w10</a></td><td>Simulations of full, equal and decorrelated jitter; the reason every retry library adds randomness.</td></tr>
<tr><td>Hao Zhou et al., <i>Overload Control for Scaling WeChat Microservices</i> (SoCC 2018)</td><td><a href="../w10/">w10</a></td><td>DAGOR: priority-based load shedding that stays consistent across a deep call graph.</td></tr>
<tr><td>Inho Cho, Ahmed Saeed, Joshua Fried, Seo Jin Park, Mohammad Alizadeh, Adam Belay, <i>Overload Control for microsecond-scale RPCs with Breakwater</i> (OSDI 2020)</td><td><a href="../w10/">w10</a></td><td>Server-driven credits and demand speculation keep goodput high under overload.</td></tr>
<tr><td>Ruoming Pang et al., <i>Zanzibar: Google's Consistent, Global Authorization System</i> (USENIX ATC 2019)</td><td><a href="../w11/">w11</a></td><td>Relation tuples, userset rewrites and zookies; the design behind OpenFGA and most ReBAC systems.</td></tr>
<tr><td>Rory Ward, Betsy Beyer, <i>BeyondCorp: A New Approach to Enterprise Security</i> (;login:, 2014)</td><td><a href="../w11/">w11</a></td><td>Moving trust from the network to devices and users; the founding zero-trust paper.</td></tr>
<tr><td>John Backes et al., <i>Semantic-based Automated Reasoning for AWS Access Policies using SMT</i> (FMCAD 2018)</td><td><a href="../w11/">w11</a></td><td>Zelkova: encodes IAM policies as SMT formulas to answer questions about all possible requests.</td></tr>
<tr><td>Joseph W. Cutler et al., <i>Cedar: A New Language for Expressive, Fast, Safe, and Analyzable Authorization</i> (OOPSLA 2024)</td><td><a href="../w11/">w11</a></td><td>A policy language designed for verification, with its formal semantics and analysis.</td></tr>
</tbody></table>

## Operations and SRE

Weeks 13 to 18. Observability, reliability practice, containers, orchestration, deployment and capacity.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td><span class="tag">Core</span>Benjamin H. Sigelman et al., <i>Dapper, a Large-Scale Distributed Systems Tracing Infrastructure</i> (Google Technical Report, 2010)</td><td><a href="../w13/">w13</a></td><td>The design every tracing system descends from: spans, trees, sampling and low overhead.</td></tr>
<tr><td>Jonathan Kaldor et al., <i>Canopy: An End-to-End Performance Tracing And Analysis System</i> (SOSP 2017)</td><td><a href="../w13/">w13</a></td><td>Facebook's tracing: separating trace collection from the many analyses built on it.</td></tr>
<tr><td>Lei Zhang, Zhiqiang Xie, Vaastav Anand, Ymir Vigfusson, Jonathan Mace, <i>The Benefit of Hindsight: Tracing Edge-Cases in Distributed Systems</i> (NSDI 2023)</td><td><a href="../w13/">w13</a></td><td>Retroactive sampling: keep cheap data everywhere and collect traces once you know they matter.</td></tr>
<tr><td>Colin Adams et al., <i>Monarch: Google's Planet-Scale In-Memory Time Series Database</i> (VLDB 2020)</td><td><a href="../w13/">w13</a></td><td>Regional, in-memory, push-based monitoring designed to keep working when everything else fails.</td></tr>
<tr><td>Tuomas Pelkonen et al., <i>Gorilla: A Fast, Scalable, In-Memory Time Series Database</i> (VLDB 2015)</td><td><a href="../w13/">w13</a></td><td>Delta-of-delta timestamps and XOR float compression, now used by Prometheus and others.</td></tr>
<tr><td><span class="tag">Core</span>Ding Yuan et al., <i>Simple Testing Can Prevent Most Critical Failures: An Analysis of Production Failures in Distributed Data-Intensive Systems</i> (OSDI 2014)</td><td><a href="../w14/">w14</a>, <a href="../w37/">w37</a></td><td>Most catastrophic failures come from mishandled, often trivially testable, error paths.</td></tr>
<tr><td>Haryadi S. Gunawi et al., <i>Why Does the Cloud Stop Computing? Lessons from Hundreds of Service Outages</i> (SoCC 2016)</td><td><a href="../w14/">w14</a>, <a href="../w39/">w39</a></td><td>A study of public cloud outages by root cause, impact and recovery.</td></tr>
<tr><td>Richard I. Cook, <i>How Complex Systems Fail</i> (Cognitive Technologies Laboratory, University of Chicago, 1998)</td><td><a href="../w14/">w14</a></td><td>Eighteen short points on failure in complex systems; the core text of modern postmortem practice.</td></tr>
<tr><td><span class="tag">Core</span>Abhishek Verma et al., <i>Large-scale cluster management at Google with Borg</i> (EuroSys 2015)</td><td><a href="../w16/">w16</a>, <a href="../w18/">w18</a></td><td>Cells, priorities, quota, scheduling and reclamation; the system Kubernetes learned from.</td></tr>
<tr><td>Malte Schwarzkopf, Andy Konwinski, Michael Abd-El-Malek, John Wilkes, <i>Omega: flexible, scalable schedulers for large compute clusters</i> (EuroSys 2013)</td><td><a href="../w16/">w16</a></td><td>Shared-state optimistic scheduling versus monolithic and two-level designs.</td></tr>
<tr><td>Brendan Burns, Brian Grant, David Oppenheimer, Eric Brewer, John Wilkes, <i>Borg, Omega, and Kubernetes</i> (ACM Queue, 2016)</td><td><a href="../w16/">w16</a></td><td>Lessons from a decade of container management, written by the people who built all three.</td></tr>
<tr><td>Benjamin Hindman et al., <i>Mesos: A Platform for Fine-Grained Resource Sharing in the Data Center</i> (NSDI 2011)</td><td><a href="../w16/">w16</a></td><td>Two-level scheduling with resource offers; the contrast case to Borg and Omega.</td></tr>
<tr><td>Krzysztof Rzadca et al., <i>Autopilot: Workload Autoscaling at Google</i> (EuroSys 2020)</td><td><a href="../w16/">w16</a>, <a href="../w18/">w18</a></td><td>Vertical and horizontal autoscaling with recommenders trained on usage history.</td></tr>
<tr><td>Muhammad Tirmazi et al., <i>Borg: the Next Generation</i> (EuroSys 2020)</td><td><a href="../w18/">w18</a>, <a href="../w43/">w43</a></td><td>Analysis of the 2019 Google cluster trace; how workloads and utilization changed since 2011.</td></tr>
<tr><td>Xudong Sun et al., <i>Automatic Reliability Testing for Cluster Management Controllers</i> (OSDI 2022)</td><td><a href="../w16/">w16</a></td><td>Sieve: perturbs the views controllers see to expose staleness and missed-event bugs.</td></tr>
<tr><td>Xudong Sun et al., <i>Anvil: Verifying Liveness of Cluster Management Controllers</i> (OSDI 2024)</td><td><a href="../w16/">w16</a>, <a href="../w38/">w38</a></td><td>Proves that controllers eventually reconcile; verification applied to real control loops.</td></tr>
<tr><td>Alexandru Agache et al., <i>Firecracker: Lightweight Virtualization for Serverless Applications</i> (NSDI 2020)</td><td><a href="../w15/">w15</a>, <a href="../w40/">w40</a></td><td>A minimal VMM that gives VM-grade isolation with container-like density and startup.</td></tr>
<tr><td>Tyler Harter, Brandon Salmon, Rose Liu, Andrea C. Arpaci-Dusseau, Remzi H. Arpaci-Dusseau, <i>Slacker: Fast Distribution with Lazy Docker Containers</i> (FAST 2016)</td><td><a href="../w15/">w15</a></td><td>Most of an image is never read; lazy fetching cuts startup time dramatically.</td></tr>
<tr><td>Chunqiang Tang et al., <i>Holistic Configuration Management at Facebook</i> (SOSP 2015)</td><td><a href="../w17/">w17</a></td><td>Configuration as code with validation, review and canaries; config changes treated like deploys.</td></tr>
<tr><td>Ze Li et al., <i>Gandalf: An Intelligent, End-To-End Analytics Service for Safe Deployment in Cloud-Scale Infrastructure</i> (NSDI 2020)</td><td><a href="../w17/">w17</a></td><td>Correlates deployments with fleet health signals to stop bad rollouts at Azure.</td></tr>
<tr><td>Pradeep Ambati et al., <i>Providing SLOs for Resource-Harvesting VMs in Cloud Platforms</i> (OSDI 2020)</td><td><a href="../w18/">w18</a></td><td>Harvest VMs grow and shrink with idle capacity while still offering guarantees.</td></tr>
</tbody></table>

## Distributed foundations: models, time, replication, consistency, membership and CRDTs

Weeks 19 to 24. The vocabulary and the impossibility results that everything after week 24 builds on.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td><span class="tag">Core</span>Michael J. Fischer, Nancy A. Lynch, Michael S. Paterson, <i>Impossibility of Distributed Consensus with One Faulty Process</i> (Journal of the ACM, 1985)</td><td><a href="../w19/">w19</a>, <a href="../w25/">w25</a></td><td>FLP: no deterministic asynchronous protocol can guarantee consensus with even one crash.</td></tr>
<tr><td><span class="tag">Core</span>Cynthia Dwork, Nancy Lynch, Larry Stockmeyer, <i>Consensus in the Presence of Partial Synchrony</i> (Journal of the ACM, 1988)</td><td><a href="../w19/">w19</a>, <a href="../w25/">w25</a></td><td>The partial synchrony model in which Paxos and Raft are both safe and eventually live.</td></tr>
<tr><td><span class="tag">Core</span>Tushar Deepak Chandra, Sam Toueg, <i>Unreliable Failure Detectors for Reliable Distributed Systems</i> (Journal of the ACM, 1996)</td><td><a href="../w19/">w19</a>, <a href="../w23/">w23</a></td><td>Completeness and accuracy classes; consensus becomes solvable with an eventually accurate detector.</td></tr>
<tr><td>Tushar Deepak Chandra, Vassos Hadzilacos, Sam Toueg, <i>The Weakest Failure Detector for Solving Consensus</i> (Journal of the ACM, 1996)</td><td><a href="../w19/">w19</a></td><td>Omega (eventual leader) is exactly what consensus needs; why every protocol elects a leader.</td></tr>
<tr><td>Peter Bailis, Kyle Kingsbury, <i>The Network is Reliable</i> (ACM Queue, 2014)</td><td><a href="../w19/">w19</a></td><td>A collection of real partition incidents that refutes the most common distributed-systems assumption.</td></tr>
<tr><td>Ahmed Alquraan, Hatem Takruri, Mohammed Alfatafta, Samer Al-Kiswany, <i>An Analysis of Network-Partitioning Failures in Cloud Systems</i> (OSDI 2018)</td><td><a href="../w19/">w19</a>, <a href="../w39/">w39</a></td><td>136 partition failures in 25 systems; most are catastrophic and many need only one partition.</td></tr>
<tr><td><span class="tag">Core</span>Leslie Lamport, <i>Time, Clocks, and the Ordering of Events in a Distributed System</i> (Communications of the ACM, 1978)</td><td><a href="../w20/">w20</a></td><td>Happens-before, logical clocks and state machine replication, all in one paper.</td></tr>
<tr><td>Sandeep S. Kulkarni, Murat Demirbas, Deepak Madappa, Bharadwaj Avva, Marcelo Leone, <i>Logical Physical Clocks</i> (OPODIS 2014)</td><td><a href="../w20/">w20</a>, <a href="../w33/">w33</a></td><td>Hybrid logical clocks: close to physical time, consistent with causality, bounded size.</td></tr>
<tr><td><span class="tag">Core</span>Fred B. Schneider, <i>Implementing Fault-Tolerant Services Using the State Machine Approach: A Tutorial</i> (ACM Computing Surveys, 1990)</td><td><a href="../w21/">w21</a>, <a href="../w25/">w25</a></td><td>The state machine approach stated precisely: agreement plus order plus determinism.</td></tr>
<tr><td><span class="tag">Core</span>Robbert van Renesse, Fred B. Schneider, <i>Chain Replication for Supporting High Throughput and Availability</i> (OSDI 2004)</td><td><a href="../w21/">w21</a></td><td>Strong consistency with head-to-tail propagation and an external master.</td></tr>
<tr><td>Daniel J. Scales, Mike Nelson, Ganesh Venkitachalam, <i>The Design of a Practical System for Fault-Tolerant Virtual Machines</i> (ACM SIGOPS Operating Systems Review, 2010)</td><td><a href="../w21/">w21</a></td><td>Primary-backup of whole VMs by deterministic replay, with an atomic test-and-set to prevent split brain.</td></tr>
<tr><td><span class="tag">Core</span>Giuseppe DeCandia et al., <i>Dynamo: Amazon's Highly Available Key-value Store</i> (SOSP 2007)</td><td><a href="../w21/">w21</a>, <a href="../w34/">w34</a></td><td>Sloppy quorums, hinted handoff, vector clocks and Merkle trees in one production design.</td></tr>
<tr><td>Peter Bailis, Shivaram Venkataraman, Michael J. Franklin, Joseph M. Hellerstein, Ion Stoica, <i>Probabilistically Bounded Staleness for Practical Partial Quorums</i> (VLDB 2012)</td><td><a href="../w21/">w21</a></td><td>Quantifies how stale R + W less than or equal to N quorums really are.</td></tr>
<tr><td>Alan Demers et al., <i>Epidemic Algorithms for Replicated Database Maintenance</i> (PODC 1987)</td><td><a href="../w21/">w21</a>, <a href="../w23/">w23</a></td><td>Anti-entropy and rumor mongering, with their convergence analysis.</td></tr>
<tr><td><span class="tag">Core</span>Maurice P. Herlihy, Jeannette M. Wing, <i>Linearizability: A Correctness Condition for Concurrent Objects</i> (ACM TOPLAS, 1990)</td><td><a href="../w22/">w22</a></td><td>The definition of linearizability and its locality (compositionality) property.</td></tr>
<tr><td>Leslie Lamport, <i>How to Make a Multiprocessor Computer That Correctly Executes Multiprocess Programs</i> (IEEE Transactions on Computers, 1979)</td><td><a href="../w22/">w22</a></td><td>Defines sequential consistency; compare with linearizability.</td></tr>
<tr><td>Douglas B. Terry et al., <i>Session Guarantees for Weakly Consistent Replicated Data</i> (PDIS 1994)</td><td><a href="../w22/">w22</a></td><td>Read-your-writes, monotonic reads, monotonic writes and writes-follow-reads, from Bayou.</td></tr>
<tr><td><span class="tag">Core</span>Seth Gilbert, Nancy Lynch, <i>Brewer's Conjecture and the Feasibility of Consistent, Available, Partition-Tolerant Web Services</i> (ACM SIGACT News, 2002)</td><td><a href="../w22/">w22</a></td><td>The formal CAP theorem; read to see how narrow its definitions are.</td></tr>
<tr><td>Eric Brewer, <i>CAP Twelve Years Later: How the Rules Have Changed</i> (IEEE Computer, 2012)</td><td><a href="../w22/">w22</a></td><td>The author's own correction: partitions are rare, and the choice is made per operation.</td></tr>
<tr><td>Daniel Abadi, <i>Consistency Tradeoffs in Modern Distributed Database System Design</i> (IEEE Computer, 2012)</td><td><a href="../w22/">w22</a></td><td>PACELC: without partitions, the real tradeoff is latency versus consistency.</td></tr>
<tr><td>Martin Kleppmann, <i>A Critique of the CAP Theorem</i> (arXiv, 2015)</td><td><a href="../w22/">w22</a></td><td>Why CAP is a poor tool for reasoning, and a delay-sensitivity framework instead.</td></tr>
<tr><td>Prince Mahajan, Lorenzo Alvisi, Mike Dahlin, <i>Consistency, Availability, and Convergence</i> (UT Austin Technical Report TR-11-22, 2011)</td><td><a href="../w22/">w22</a>, <a href="../w34/">w34</a></td><td>Proves that real-time causal consistency is the strongest model achievable with high availability.</td></tr>
<tr><td>Kyle Kingsbury, Peter Alvaro, <i>Elle: Inferring Isolation Anomalies from Experimental Observations</i> (VLDB 2020)</td><td><a href="../w22/">w22</a>, <a href="../w37/">w37</a></td><td>Checks transactional histories by building dependency graphs from list-append operations.</td></tr>
<tr><td>Naohiro Hayashibara, Xavier Defago, Rami Yared, Takuya Katayama, <i>The phi Accrual Failure Detector</i> (SRDS 2004)</td><td><a href="../w23/">w23</a></td><td>Outputs a suspicion level instead of a boolean; used in Cassandra and Akka.</td></tr>
<tr><td>Abhinandan Das, Indranil Gupta, Ashish Motivala, <i>SWIM: Scalable Weakly-consistent Infection-style Process Group Membership Protocol</i> (DSN 2002)</td><td><a href="../w23/">w23</a></td><td>Randomized probing, indirect probes and piggybacked dissemination with constant per-member load.</td></tr>
<tr><td><span class="tag">Core</span>Cary G. Gray, David R. Cheriton, <i>Leases: An Efficient Fault-Tolerant Mechanism for Distributed File Cache Consistency</i> (SOSP 1989)</td><td><a href="../w23/">w23</a>, <a href="../w27/">w27</a>, <a href="../w29/">w29</a></td><td>Time-bounded authority, and the clock assumptions it silently relies on.</td></tr>
<tr><td>Peng Huang, Chuanxiong Guo, Jacob R. Lorch, Lidong Zhou, Yingnong Dang, <i>Capturing and Enhancing In Situ System Observability for Failure Detection</i> (OSDI 2018)</td><td><a href="../w23/">w23</a>, <a href="../w39/">w39</a></td><td>Panorama: turns components into observers of each other to detect gray failure.</td></tr>
<tr><td><span class="tag">Core</span>Marc Shapiro, Nuno Preguica, Carlos Baquero, Marek Zawirski, <i>Conflict-free Replicated Data Types</i> (SSS 2011)</td><td><a href="../w24/">w24</a></td><td>Defines state-based and operation-based CRDTs and strong eventual consistency.</td></tr>
<tr><td>Martin Kleppmann, Alastair R. Beresford, <i>A Conflict-Free Replicated JSON Datatype</i> (IEEE Transactions on Parallel and Distributed Systems, 2017)</td><td><a href="../w24/">w24</a></td><td>Nested maps and lists as a CRDT; the formal basis of Automerge.</td></tr>
<tr><td>Joseph Gentle, Martin Kleppmann, <i>Collaborative Text Editing with Eg-walker: Better, Faster, Smaller</i> (EuroSys 2025)</td><td><a href="../w24/">w24</a></td><td>Combines operational transformation and CRDT ideas to cut memory and load time by orders of magnitude.</td></tr>
</tbody></table>

## Consensus and coordination

Weeks 25 to 30. From single-decree Paxos to Raft, the wider protocol family, coordination services and Byzantine faults.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td><span class="tag">Core</span>Leslie Lamport, <i>The Part-Time Parliament</i> (ACM TOCS, 1998)</td><td><a href="../w25/">w25</a></td><td>The original Paxos paper; read after Paxos Made Simple, for the full multi-decree protocol.</td></tr>
<tr><td><span class="tag">Core</span>Leslie Lamport, <i>Paxos Made Simple</i> (ACM SIGACT News, 2001)</td><td><a href="../w25/">w25</a></td><td>Derives single-decree Paxos from the requirements in eleven pages.</td></tr>
<tr><td><span class="tag">Core</span>Tushar D. Chandra, Robert Griesemer, Joshua Redstone, <i>Paxos Made Live: An Engineering Perspective</i> (PODC 2007)</td><td><a href="../w25/">w25</a>, <a href="../w27/">w27</a></td><td>What building Chubby's Paxos actually took: disk corruption, master leases, snapshots and testing.</td></tr>
<tr><td>Robbert van Renesse, Deniz Altinbuken, <i>Paxos Made Moderately Complex</i> (ACM Computing Surveys, 2015)</td><td><a href="../w25/">w25</a></td><td>Multi-Paxos with complete pseudocode and invariants; the best blueprint for an implementation.</td></tr>
<tr><td>Chris Hawblitzel et al., <i>IronFleet: Proving Practical Distributed Systems Correct</i> (SOSP 2015)</td><td><a href="../w25/">w25</a>, <a href="../w38/">w38</a></td><td>End-to-end verified Paxos-based replication and a sharded KV store, with the cost in proof effort.</td></tr>
<tr><td><span class="tag">Core</span>Diego Ongaro, John Ousterhout, <i>In Search of an Understandable Consensus Algorithm</i> (USENIX ATC 2014)</td><td><a href="../w26/">w26</a></td><td>Raft. Read the extended version and implement Figure 2 exactly.</td></tr>
<tr><td>Diego Ongaro, <i>Consensus: Bridging Theory and Practice</i> (PhD thesis, Stanford University, 2014)</td><td><a href="../w26/">w26</a>, <a href="../w27/">w27</a></td><td>The complete Raft: membership changes, log compaction, client interaction and the safety proof.</td></tr>
<tr><td>James R. Wilcox et al., <i>Verdi: A Framework for Implementing and Formally Verifying Distributed Systems</i> (PLDI 2015)</td><td><a href="../w26/">w26</a>, <a href="../w38/">w38</a></td><td>Verified system transformers and a verified Raft in Coq.</td></tr>
<tr><td>Chris Jensen, Heidi Howard, Richard Mortier, <i>Examining Raft's Behaviour During Partial Network Failures</i> (HAOC 2021)</td><td><a href="../w26/">w26</a></td><td>Shows how Raft livelocks under partial connectivity and how PreVote and CheckQuorum help.</td></tr>
<tr><td>Heidi Howard, Richard Mortier, <i>Paxos vs Raft: Have We Reached Consensus on Distributed Consensus?</i> (PaPoC 2020)</td><td><a href="../w27/">w27</a>, <a href="../w28/">w28</a></td><td>The two protocols differ mainly in leader election; a short, precise comparison.</td></tr>
<tr><td>Barbara Liskov, James Cowling, <i>Viewstamped Replication Revisited</i> (MIT Technical Report MIT-CSAIL-TR-2012-021, 2012)</td><td><a href="../w28/">w28</a></td><td>A clean modern presentation of VR, including recovery without stable storage.</td></tr>
<tr><td>Flavio P. Junqueira, Benjamin C. Reed, Marco Serafini, <i>Zab: High-performance broadcast for primary-backup systems</i> (DSN 2011)</td><td><a href="../w28/">w28</a>, <a href="../w29/">w29</a></td><td>ZooKeeper's atomic broadcast and its primary-order guarantee.</td></tr>
<tr><td>Heidi Howard, Dahlia Malkhi, Alexander Spiegelman, <i>Flexible Paxos: Quorum Intersection Revisited</i> (OPODIS 2016)</td><td><a href="../w28/">w28</a></td><td>Only phase-1 and phase-2 quorums must intersect; opens a large design space.</td></tr>
<tr><td><span class="tag">Core</span>Iulian Moraru, David G. Andersen, Michael Kaminsky, <i>There Is More Consensus in Egalitarian Parliaments</i> (SOSP 2013)</td><td><a href="../w28/">w28</a></td><td>EPaxos: leaderless, commutativity-aware consensus with a fast path.</td></tr>
<tr><td>Michael Whittaker et al., <i>Scaling Replicated State Machines with Compartmentalization</i> (VLDB 2021)</td><td><a href="../w28/">w28</a></td><td>Decouples and scales each role of MultiPaxos to remove the leader bottleneck.</td></tr>
<tr><td>Jialin Li, Ellis Michael, Naveen Kr. Sharma, Adriana Szekeres, Dan R. K. Ports, <i>Just Say NO to Paxos Overhead: Replacing Consensus with Network Ordering</i> (OSDI 2016)</td><td><a href="../w28/">w28</a></td><td>NOPaxos: an ordered unreliable multicast in the network makes replication nearly free.</td></tr>
<tr><td>Heidi Howard, <i>Distributed Consensus Revised</i> (PhD thesis, University of Cambridge, 2019)</td><td><a href="../w28/">w28</a></td><td>Generalizes Paxos into a family; the clearest map of the design space.</td></tr>
<tr><td><span class="tag">Core</span>Mike Burrows, <i>The Chubby Lock Service for Loosely-Coupled Distributed Systems</i> (OSDI 2006)</td><td><a href="../w29/">w29</a></td><td>A coarse-grained lock service and what people really used it for (naming, configuration).</td></tr>
<tr><td><span class="tag">Core</span>Patrick Hunt, Mahadev Konar, Flavio P. Junqueira, Benjamin Reed, <i>ZooKeeper: Wait-free Coordination for Internet-scale Systems</i> (USENIX ATC 2010)</td><td><a href="../w29/">w29</a></td><td>Wait-free primitives plus ordering guarantees are enough to build locks, barriers and elections.</td></tr>
<tr><td>Martin Kleppmann, <i>How to do distributed locking</i> (Blog post, 2016)</td><td><a href="../w23/">w23</a>, <a href="../w29/">w29</a></td><td>Why a lock without fencing tokens is unsafe under process pauses; the Redlock critique.</td></tr>
<tr><td>Mahesh Balakrishnan et al., <i>Virtual Consensus in Delos</i> (OSDI 2020)</td><td><a href="../w08/">w08</a>, <a href="../w29/">w29</a></td><td>A virtual log over swappable consensus implementations, used for Meta's control-plane storage.</td></tr>
<tr><td><span class="tag">Core</span>Leslie Lamport, Robert Shostak, Marshall Pease, <i>The Byzantine Generals Problem</i> (ACM TOPLAS, 1982)</td><td><a href="../w30/">w30</a></td><td>The 3f+1 bound and the oral and signed message algorithms.</td></tr>
<tr><td><span class="tag">Core</span>Miguel Castro, Barbara Liskov, <i>Practical Byzantine Fault Tolerance</i> (OSDI 1999)</td><td><a href="../w30/">w30</a></td><td>The first BFT protocol fast enough for real services.</td></tr>
<tr><td>Maofan Yin, Dahlia Malkhi, Michael K. Reiter, Guy Golan Gueta, Ittai Abraham, <i>HotStuff: BFT Consensus with Linearity and Responsiveness</i> (PODC 2019)</td><td><a href="../w30/">w30</a></td><td>Linear view change and a pipelined chained form; the basis of many blockchain protocols.</td></tr>
<tr><td>George Danezis, Lefteris Kokoris-Kogias, Alberto Sonnino, Alexander Spiegelman, <i>Narwhal and Tusk: A DAG-based Mempool and Efficient BFT Consensus</i> (EuroSys 2022)</td><td><a href="../w30/">w30</a></td><td>Separates data dissemination from ordering, via a DAG of certified batches.</td></tr>
</tbody></table>

## Distributed data: sharding, transactions, global databases, geo-replication, coordination avoidance and streaming

Weeks 31 to 36. Putting the foundations together into systems that store and process data at scale.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td><span class="tag">Core</span>Fay Chang et al., <i>Bigtable: A Distributed Storage System for Structured Data</i> (OSDI 2006)</td><td><a href="../w31/">w31</a></td><td>Range-partitioned tablets, Chubby-based assignment and the SSTable/memtable design.</td></tr>
<tr><td>Atul Adya et al., <i>Slicer: Auto-Sharding for Datacenter Applications</i> (OSDI 2016)</td><td><a href="../w31/">w31</a></td><td>A general sharding service with load-aware rebalancing and strong assignment consistency.</td></tr>
<tr><td>Sangmin Lee et al., <i>Shard Manager: A Generic Shard Management Framework for Geo-distributed Applications</i> (SOSP 2021)</td><td><a href="../w31/">w31</a></td><td>Meta's shard management: placement constraints, graceful migration and the operational lessons.</td></tr>
<tr><td><span class="tag">Core</span>Jim Gray, Leslie Lamport, <i>Consensus on Transaction Commit</i> (ACM TODS, 2006)</td><td><a href="../w32/">w32</a></td><td>Paxos Commit: replace the single coordinator with consensus to remove blocking.</td></tr>
<tr><td><span class="tag">Core</span>Daniel Peng, Frank Dabek, <i>Large-scale Incremental Processing Using Distributed Transactions and Notifications</i> (OSDI 2010)</td><td><a href="../w32/">w32</a></td><td>Percolator: snapshot isolation over Bigtable with a timestamp oracle and primary locks.</td></tr>
<tr><td><span class="tag">Core</span>Alexander Thomson, Thaddeus Diamond, Shu-Chun Weng, Kun Ren, Philip Shao, Daniel J. Abadi, <i>Calvin: Fast Distributed Transactions for Partitioned Database Systems</i> (SIGMOD 2012)</td><td><a href="../w32/">w32</a>, <a href="../w33/">w33</a></td><td>Agree on the order first, then execute deterministically; no two-phase commit needed.</td></tr>
<tr><td>Irene Zhang, Naveen Kr. Sharma, Adriana Szekeres, Arvind Krishnamurthy, Dan R. K. Ports, <i>Building Consistent Transactions with Inconsistent Replication</i> (SOSP 2015)</td><td><a href="../w32/">w32</a></td><td>TAPIR: strong transactions over a replication layer with no ordering guarantees.</td></tr>
<tr><td>Aleksandar Dragojevic et al., <i>No compromises: distributed transactions with consistency, availability, and performance</i> (SOSP 2015)</td><td><a href="../w32/">w32</a></td><td>FaRM transactions: optimistic concurrency and fast recovery over RDMA.</td></tr>
<tr><td><span class="tag">Core</span>James C. Corbett et al., <i>Spanner: Google's Globally-Distributed Database</i> (OSDI 2012)</td><td><a href="../w20/">w20</a>, <a href="../w33/">w33</a></td><td>TrueTime and commit wait give external consistency across continents.</td></tr>
<tr><td>Rebecca Taft et al., <i>CockroachDB: The Resilient Geo-Distributed SQL Database</i> (SIGMOD 2020)</td><td><a href="../w33/">w33</a>, <a href="../w34/">w34</a></td><td>Serializable transactions on HLCs with uncertainty intervals, parallel commits and geo-partitioning.</td></tr>
<tr><td>Jingyu Zhou et al., <i>FoundationDB: A Distributed Unbundled Transactional Key Value Store</i> (SIGMOD 2021)</td><td><a href="../w33/">w33</a>, <a href="../w37/">w37</a></td><td>An unbundled architecture, and the deterministic simulation testing that made it reliable.</td></tr>
<tr><td><span class="tag">Core</span>Alexandre Verbitski et al., <i>Amazon Aurora: Design Considerations for High Throughput Cloud-Native Relational Databases</i> (SIGMOD 2017)</td><td><a href="../w33/">w33</a></td><td>The log is the database: ship redo to storage nodes with quorum writes across zones.</td></tr>
<tr><td>Mostafa Elhemali et al., <i>Amazon DynamoDB: A Scalable, Predictably Performant, and Fully Managed NoSQL Database Service</i> (USENIX ATC 2022)</td><td><a href="../w31/">w31</a>, <a href="../w33/">w33</a></td><td>Ten years of DynamoDB: partitioning, admission control and predictable latency.</td></tr>
<tr><td>Joseph Idziorek et al., <i>Distributed Transactions at Scale in Amazon DynamoDB</i> (USENIX ATC 2023)</td><td><a href="../w33/">w33</a></td><td>Timestamp-ordered transactions added without hurting non-transactional performance.</td></tr>
<tr><td><span class="tag">Core</span>Wyatt Lloyd, Michael J. Freedman, Michael Kaminsky, David G. Andersen, <i>Don't Settle for Eventual: Scalable Causal Consistency for Wide-Area Storage with COPS</i> (SOSP 2011)</td><td><a href="../w34/">w34</a></td><td>Causal+ consistency with dependency tracking across a geo-replicated store.</td></tr>
<tr><td>Cheng Li et al., <i>Making Geo-Replicated Systems Fast as Possible, Consistent when Necessary</i> (OSDI 2012)</td><td><a href="../w34/">w34</a>, <a href="../w35/">w35</a></td><td>RedBlue consistency: only operations that break invariants need coordination.</td></tr>
<tr><td><span class="tag">Core</span>Peter Bailis, Alan Fekete, Michael J. Franklin, Ali Ghodsi, Joseph M. Hellerstein, Ion Stoica, <i>Coordination Avoidance in Database Systems</i> (VLDB 2015)</td><td><a href="../w35/">w35</a></td><td>Invariant confluence decides exactly when an invariant can be kept without coordination.</td></tr>
<tr><td>Peter Bailis et al., <i>Highly Available Transactions: Virtues and Limitations</i> (VLDB 2014)</td><td><a href="../w35/">w35</a></td><td>Which isolation levels and session guarantees can be had without coordination.</td></tr>
<tr><td>Joseph M. Hellerstein, Peter Alvaro, <i>Keeping CALM: When Distributed Consistency Is Easy</i> (Communications of the ACM, 2020)</td><td><a href="../w35/">w35</a></td><td>Monotone programs are exactly those with coordination-free consistent implementations.</td></tr>
<tr><td>Peter Alvaro, Neil Conway, Joseph M. Hellerstein, William R. Marczak, <i>Consistency Analysis in Bloom: a CALM and Collected Approach</i> (CIDR 2011)</td><td><a href="../w35/">w35</a></td><td>A language whose compiler points out where coordination is needed.</td></tr>
<tr><td>Alvin Cheung, Natacha Crooks, Joseph M. Hellerstein, Mae Milano, <i>New Directions in Cloud Programming</i> (CIDR 2021)</td><td><a href="../w35/">w35</a></td><td>The Hydro agenda: compile high-level programs into coordination-aware distributed code.</td></tr>
<tr><td>Patrick E. O'Neil, <i>The Escrow Transactional Method</i> (ACM TODS, 1986)</td><td><a href="../w35/">w35</a></td><td>Reserve parts of a numeric quantity so concurrent debits never overdraw.</td></tr>
<tr><td><span class="tag">Core</span>Jeffrey Dean, Sanjay Ghemawat, <i>MapReduce: Simplified Data Processing on Large Clusters</i> (OSDI 2004)</td><td><a href="../w36/">w36</a></td><td>Deterministic re-execution as the fault-tolerance mechanism of large-scale batch processing.</td></tr>
<tr><td>Tyler Akidau et al., <i>The Dataflow Model: A Practical Approach to Balancing Correctness, Latency, and Cost in Massive-Scale, Unbounded, Out-of-Order Data Processing</i> (VLDB 2015)</td><td><a href="../w36/">w36</a></td><td>Event time, windows, watermarks, triggers and accumulation as separate, composable choices.</td></tr>
<tr><td><span class="tag">Core</span>K. Mani Chandy, Leslie Lamport, <i>Distributed Snapshots: Determining Global States of Distributed Systems</i> (ACM TOCS, 1985)</td><td><a href="../w36/">w36</a></td><td>Consistent global snapshots with markers; the basis of Flink's checkpoints.</td></tr>
<tr><td>Paris Carbone, Stephan Ewen, Gyula Fora, Seif Haridi, Stefan Richter, Kostas Tzoumas, <i>State Management in Apache Flink</i> (VLDB 2017)</td><td><a href="../w36/">w36</a></td><td>Large keyed state, incremental checkpoints and rescaling in production.</td></tr>
<tr><td>Derek G. Murray, Frank McSherry, Rebecca Isaacs, Michael Isard, Paul Barham, Martin Abadi, <i>Naiad: A Timely Dataflow System</i> (SOSP 2013)</td><td><a href="../w36/">w36</a></td><td>Timestamps with loop counters allow iterative, incremental and streaming computation in one model.</td></tr>
<tr><td>Frank McSherry, Derek G. Murray, Rebecca Isaacs, Michael Isard, <i>Differential Dataflow</i> (CIDR 2013)</td><td><a href="../w36/">w36</a></td><td>Incremental computation over partially ordered versions; the engine idea behind Materialize.</td></tr>
</tbody></table>

## Testing, verification and failure

Weeks 37 to 39. How to find the bugs before production does, how to prove their absence, and how large systems actually fail.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td>Tanakorn Leesatapornwongsa, Mingzhe Hao, Pallavi Joshi, Jeffrey F. Lukman, Haryadi S. Gunawi, <i>SAMC: Semantic-Aware Model Checking for Fast Discovery of Deep Bugs in Cloud Systems</i> (OSDI 2014)</td><td><a href="../w37/">w37</a></td><td>Uses protocol knowledge to prune the state space and reach deep bugs.</td></tr>
<tr><td>Ruijie Meng, George Pirlea, Abhik Roychoudhury, Ilya Sergey, <i>Greybox Fuzzing of Distributed Systems</i> (CCS 2023)</td><td><a href="../w37/">w37</a></td><td>Mallory: coverage-guided fuzzing of network schedules and faults.</td></tr>
<tr><td>Peter Alvaro, Joshua Rosen, Joseph M. Hellerstein, <i>Lineage-driven Fault Injection</i> (SIGMOD 2015)</td><td><a href="../w37/">w37</a></td><td>Uses the lineage of good outcomes to choose which faults could break them.</td></tr>
<tr><td>Ali Basiri et al., <i>Chaos Engineering</i> (IEEE Software, 2016)</td><td><a href="../w37/">w37</a></td><td>Netflix's principles for experimenting on production systems.</td></tr>
<tr><td>Koen Claessen, John Hughes, <i>QuickCheck: A Lightweight Tool for Random Testing of Haskell Programs</i> (ICFP 2000)</td><td><a href="../w37/">w37</a></td><td>The origin of property-based testing.</td></tr>
<tr><td><span class="tag">Core</span>Chris Newcombe, Tim Rath, Fan Zhang, Bogdan Munteanu, Marc Brooker, Michael Deardeuff, <i>How Amazon Web Services Uses Formal Methods</i> (Communications of the ACM, 2015)</td><td><a href="../w38/">w38</a></td><td>TLA+ found serious design bugs in DynamoDB, S3 and others; the case for specs in industry.</td></tr>
<tr><td>James Bornholt et al., <i>Using Lightweight Formal Methods to Validate a Key-Value Storage Node in Amazon S3</i> (SOSP 2021)</td><td><a href="../w38/">w38</a></td><td>Executable reference models and property-based conformance checking for ShardStore.</td></tr>
<tr><td>Ankush Desai et al., <i>P: Safe Asynchronous Event-Driven Programming</i> (PLDI 2013)</td><td><a href="../w38/">w38</a></td><td>A state-machine language with systematic testing, now used for AWS service design.</td></tr>
<tr><td>Oded Padon, Kenneth L. McMillan, Aurojit Panda, Mooly Sagiv, Sharon Shoham, <i>Ivy: Safety Verification by Interactive Generalization</i> (PLDI 2016)</td><td><a href="../w38/">w38</a></td><td>Decidable logic and counterexample-guided search for inductive invariants.</td></tr>
<tr><td>Jianan Yao, Runzhou Tao, Ronghui Gu, Jason Nieh, Suman Jana, Gabriel Ryan, <i>DistAI: Data-Driven Automated Invariant Learning for Distributed Protocols</i> (OSDI 2021)</td><td><a href="../w38/">w38</a></td><td>Learns inductive invariants from simulated traces and checks them with Ivy.</td></tr>
<tr><td>Heidi Howard, Markus A. Kuppe, Edward Ashton, Amaury Chamayou, Natacha Crooks, <i>Smart Casual Verification of the Confidential Consortium Framework</i> (NSDI 2025)</td><td><a href="../w38/">w38</a></td><td>Trace validation, model checking and simulation linking a TLA+ spec to a production consensus implementation.</td></tr>
<tr><td>Peng Huang et al., <i>Gray Failure: The Achilles' Heel of Cloud-Scale Systems</i> (HotOS 2017)</td><td><a href="../w39/">w39</a></td><td>Differential observability: the system thinks it is healthy while clients see failure.</td></tr>
<tr><td>Haryadi S. Gunawi et al., <i>Fail-Slow at Scale: Evidence of Hardware Performance Faults in Large Production Systems</i> (FAST 2018)</td><td><a href="../w39/">w39</a></td><td>101 reports of slow hardware and how slowness cascades through software.</td></tr>
<tr><td>Nathan Bronson, Abutalib Aghayev, Aleksey Charapko, Timothy Zhu, <i>Metastable Failures in Distributed Systems</i> (HotOS 2021)</td><td><a href="../w10/">w10</a>, <a href="../w39/">w39</a></td><td>Triggers, sustaining effects and vulnerable states; why some outages outlive their cause.</td></tr>
<tr><td>Lexiang Huang et al., <i>Metastable Failures in the Wild</i> (OSDI 2022)</td><td><a href="../w39/">w39</a></td><td>A study of 22 metastable incidents and an approach to finding vulnerable states.</td></tr>
<tr><td>Amazon Web Services, <i>Summary of the Amazon S3 Service Disruption in the Northern Virginia (US-EAST-1) Region</i> (AWS post-event summary, 2017)</td><td><a href="../w39/">w39</a></td><td>A mistyped command, a slow restart and a long dependency chain.</td></tr>
</tbody></table>

## Cloud infrastructure

Week 40, with links back to weeks 15 to 18. How cloud providers build control planes, storage and serverless platforms.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td><span class="tag">Core</span>Sanjay Ghemawat, Howard Gobioff, Shun-Tak Leung, <i>The Google File System</i> (SOSP 2003)</td><td><a href="../w40/">w40</a></td><td>A single master, large chunks and relaxed consistency; the design choices and their later costs.</td></tr>
<tr><td>Cheng Huang et al., <i>Erasure Coding in Windows Azure Storage</i> (USENIX ATC 2012)</td><td><a href="../w40/">w40</a></td><td>Local reconstruction codes cut repair cost while keeping storage overhead low.</td></tr>
<tr><td>Marc Brooker, Tao Chen, Fan Ping, <i>Millions of Tiny Databases</i> (NSDI 2020)</td><td><a href="../w40/">w40</a></td><td>Physalia: cell-based, Paxos-backed configuration store designed to minimize blast radius.</td></tr>
<tr><td>Marc Brooker, Mike Danilov, Chris Greenwood, Phil Piwonka, <i>On-demand Container Loading in AWS Lambda</i> (USENIX ATC 2023)</td><td><a href="../w15/">w15</a>, <a href="../w40/">w40</a></td><td>Block-level lazy loading with deduplication and erasure-coded caches.</td></tr>
<tr><td>Joseph M. Hellerstein et al., <i>Serverless Computing: One Step Forward, Two Steps Back</i> (CIDR 2019)</td><td><a href="../w40/">w40</a></td><td>Serverless as it stood: great for embarrassingly parallel work, poor for state and communication.</td></tr>
<tr><td>Eric Jonas et al., <i>Cloud Programming Simplified: A Berkeley View on Serverless Computing</i> (arXiv, 2019)</td><td><a href="../w40/">w40</a></td><td>The research agenda for serverless: state, networking, security and pricing.</td></tr>
<tr><td>Mohammad Shahrad et al., <i>Serverless in the Wild: Characterizing and Optimizing the Serverless Workload at a Large Cloud Provider</i> (USENIX ATC 2020)</td><td><a href="../w18/">w18</a>, <a href="../w40/">w40</a></td><td>Azure Functions traces and a hybrid keep-alive policy for cold starts.</td></tr>
<tr><td>Anuj Kalia, Michael Kaminsky, David G. Andersen, <i>Datacenter RPCs can be General and Fast</i> (NSDI 2019)</td><td><a href="../w40/">w40</a></td><td>eRPC: microsecond RPCs over lossy Ethernet without special hardware.</td></tr>
</tbody></table>

## Research method

Weeks 0 and 42 to 45. How to read, evaluate and write systems research.

<table class="tbl"><thead><tr><th>Reading</th><th>Weeks</th><th>Why it matters</th></tr></thead><tbody>
<tr><td>S. Keshav, <i>How to Read a Paper</i> (ACM SIGCOMM Computer Communication Review, 2007)</td><td><a href="../w00/">w00</a>, <a href="../w42/">w42</a></td><td>The three-pass method this page asks you to use.</td></tr>
<tr><td>Richard Hamming, <i>You and Your Research</i> (Talk at Bell Communications Research, 1986)</td><td><a href="../w42/">w42</a></td><td>On choosing important problems and working on them.</td></tr>
<tr><td>Roy Levin, David D. Redell, <i>An Evaluation of the Ninth SOSP Submissions; or, How (and How Not) to Write a Good Systems Paper</i> (ACM SIGOPS Operating Systems Review, 1983)</td><td><a href="../w45/">w45</a></td><td>What a program committee looks for, from the chairs of an early SOSP.</td></tr>
<tr><td>Erik van der Kouwe, Dennis Andriesse, Herbert Bos, Cristiano Giuffrida, Gernot Heiser, <i>Benchmarking Crimes: An Emerging Threat in Systems Security</i> (IEEE EuroS&amp;P 2019)</td><td><a href="../w43/">w43</a></td><td>A catalog of common evaluation mistakes and how often published papers make them.</td></tr>
<tr><td>Torsten Hoefler, Roberto Belli, <i>Scientific Benchmarking of Parallel Computing Systems: Twelve Ways to Tell the Masses when Reporting Performance Results</i> (SC 2015)</td><td><a href="../w43/">w43</a></td><td>Rules for reporting performance honestly, with statistics.</td></tr>
<tr><td>Aleksander Maricq et al., <i>Taming Performance Variability</i> (OSDI 2018)</td><td><a href="../w43/">w43</a></td><td>How much results vary across identical cloud machines and how many runs you need.</td></tr>
</tbody></table>

## Books

The books below are reference companions. None is required reading in full; each lecture names the chapters it relies on.

<ul class="reads">
<li><span class="tag">Book</span>Martin Kleppmann, <i>Designing Data-Intensive Applications</i> (O'Reilly, 2017). Weeks w05-w08, w21-w24, w31-w36. The best single bridge from backend practice to distributed systems theory; read it alongside the course.</li>
<li><span class="tag">Book</span>Nancy A. Lynch, <i>Distributed Algorithms</i> (Morgan Kaufmann, 1996). Weeks w19-w25. The rigorous treatment of models, impossibility results and consensus.</li>
<li><span class="tag">Book</span>Christian Cachin, Rachid Guerraoui, Luis Rodrigues, <i>Introduction to Reliable and Secure Distributed Programming (2nd ed.)</i> (Springer, 2011). Weeks w19, w23, w24, w30. Broadcast, registers and consensus as layered abstractions with pseudocode.</li>
<li><span class="tag">Book</span>Maarten van Steen, Andrew S. Tanenbaum, <i>Distributed Systems (4th ed.)</i> (distributed-systems.net, 2023). Weeks w19-w24. A broad textbook covering naming, replication and fault tolerance; free for personal use.</li>
<li><span class="tag">Book</span>Philip A. Bernstein, Vassos Hadzilacos, Nathan Goodman, <i>Concurrency Control and Recovery in Database Systems</i> (Addison-Wesley, 1987). Weeks w05, w32. Serializability theory, two-phase locking, multiversion schemes and commit protocols.</li>
<li><span class="tag">Book</span>Leslie Lamport, <i>Specifying Systems: The TLA+ Language and Tools for Hardware and Software Engineers</i> (Addison-Wesley, 2002). Weeks w38. The TLA+ reference, by its author.</li>
<li><span class="tag">Book</span>Betsy Beyer, Chris Jones, Jennifer Petoff, Niall Richard Murphy (eds.), <i>Site Reliability Engineering: How Google Runs Production Systems</i> (O'Reilly, 2016). Weeks w10, w14, w41. Read the chapters on SLOs, overload, cascading failures and postmortems.</li>
<li><span class="tag">Book</span>Betsy Beyer, Niall Richard Murphy, David K. Rensin, Kent Kawahara, Stephen Thorne (eds.), <i>The Site Reliability Workbook</i> (O'Reilly, 2018). Weeks w14. The practical companion; the chapter on alerting on SLOs gives the burn-rate numbers.</li>
<li><span class="tag">Book</span>Luiz Andre Barroso, Urs Holzle, Parthasarathy Ranganathan, <i>The Datacenter as a Computer: Designing Warehouse-Scale Machines (3rd ed.)</i> (Morgan and Claypool, 2018). Weeks w18, w40. The economics and architecture of warehouse-scale computing.</li>
<li><span class="tag">Book</span>Mor Harchol-Balter, <i>Performance Modeling and Design of Computer Systems: Queueing Theory in Action</i> (Cambridge University Press, 2013). Weeks w03. Queueing theory written for systems people, including scheduling and heavy tails.</li>
<li><span class="tag">Book</span>Brendan Gregg, <i>Systems Performance: Enterprise and the Cloud (2nd ed.)</i> (Addison-Wesley, 2020). Weeks w12. Methodologies and tools for performance analysis on Linux.</li>
<li><span class="tag">Book</span>Michael T. Nygard, <i>Release It! Design and Deploy Production-Ready Software (2nd ed.)</i> (Pragmatic Bookshelf, 2018). Weeks w10. Stability patterns and anti-patterns, including circuit breakers and bulkheads.</li>
<li><span class="tag">Book</span>Nicole Forsgren, Jez Humble, Gene Kim, <i>Accelerate: The Science of Lean Software and DevOps</i> (IT Revolution, 2018). Weeks w17. The research behind the four delivery metrics.</li>
<li><span class="tag">Book</span>Tyler Akidau, Slava Chernyak, Reuven Lax, <i>Streaming Systems</i> (O'Reilly, 2018). Weeks w36. The Dataflow model explained at length by its designers.</li>
</ul>

## Courses

Other universities' courses whose lectures, labs and reading lists complement this one. Their schedules are also a good way to check that you have not missed a classic paper.

<ul class="reads">
<li><span class="tag">Course</span><b>MIT 6.5840 (formerly 6.824): Distributed Systems</b>. The model for Project B's labs (MapReduce, Raft, fault-tolerant KV, sharded KV), with a paper per lecture. Most useful for weeks w19-w33.</li>
<li><span class="tag">Course</span><b>CMU 15-440: Distributed Systems</b>. An undergraduate course covering RPC, consistency, replication and fault tolerance with Go projects. Most useful for weeks w19-w24.</li>
<li><span class="tag">Course</span><b>CMU 15-712: Advanced Operating Systems and Distributed Systems</b>. A graduate paper-reading course; its reading list is a good cross-check on this page. Most useful for weeks w19-w40.</li>
<li><span class="tag">Course</span><b>UC Berkeley CS262A: Advanced Topics in Computer Systems</b>. Berkeley's graduate systems course, mixing classic and recent papers from OS, databases and distributed systems. Most useful for weeks w02, w19-w40.</li>
<li><span class="tag">Course</span><b>University of Cambridge: Concurrent and Distributed Systems (Martin Kleppmann)</b>. Lecture notes and a video series covering time, broadcast, replication, consensus and CRDTs; the best short introduction to part 4. Most useful for weeks w19-w24.</li>
<li><span class="tag">Course</span><b>Stanford CS244b: Distributed Systems</b>. A graduate course with a strong consensus, Byzantine fault tolerance and blockchain component. Most useful for weeks w25-w30.</li>
<li><span class="tag">Course</span><b>UC Santa Cruz CSE 138: Distributed Systems (Lindsey Kuper)</b>. Recorded lectures that move from clocks to consensus with unusual care for definitions. Most useful for weeks w19-w26.</li>
</ul>

## Talks

Talks that explain an idea faster than its paper, or that add the practitioner's view the paper leaves out.

<ul class="reads">
<li><span class="tag">Talk</span>Will Wilson, <i>Testing Distributed Systems w/ Deterministic Simulation</i> (Strange Loop 2014). Weeks w37. How FoundationDB tested itself in simulation; the inspiration for Strata's simulator.</li>
<li><span class="tag">Talk</span>Gil Tene, <i>How NOT to Measure Latency</i> (Various venues, 2013 onward). Weeks w03. Coordinated omission and why most latency graphs lie.</li>
<li><span class="tag">Talk</span>Martin Kleppmann, <i>Turning the Database Inside-Out with Apache Samza</i> (Strange Loop 2014). Weeks w08. Databases as materialized views over a log.</li>
<li><span class="tag">Talk</span>Martin Kleppmann, <i>Transactions: Myths, Surprises and Opportunities</i> (Strange Loop 2015). Weeks w05, w22. What isolation levels actually guarantee, with concrete anomalies.</li>
<li><span class="tag">Talk</span>Heidi Howard, <i>Distributed Consensus: Making Impossible Possible</i> (QCon London 2016). Weeks w25, w28. Paxos and its generalizations in one hour.</li>
<li><span class="tag">Talk</span>Leslie Lamport, <i>Thinking Above the Code</i> (Microsoft Research Faculty Summit 2014). Weeks w38. The argument for specifying before coding.</li>
</ul>

## Blogs and engineering libraries

Ongoing writing that tracks how these ideas are used, tested and broken in production. Following three or four of these is the cheapest way to stay current after the course.

<ul class="reads">
<li><span class="tag">Blog</span><b>Amazon Builders' Library</b>. Articles by AWS engineers on timeouts and retries, load shedding, static stability, shuffle sharding, constant work and safe deployments. Weeks w10, w17, w34, w40.</li>
<li><span class="tag">Blog</span><b>Jepsen analyses (Kyle Kingsbury)</b>. Detailed consistency tests of real databases; read at least three reports in full before week 37. Weeks w22, w37.</li>
<li><span class="tag">Blog</span><b>Aphyr (Kyle Kingsbury's blog)</b>. Essays on distributed systems correctness, including the original Call Me Maybe series. Weeks w22, w37.</li>
<li><span class="tag">Blog</span><b>Martin Kleppmann's blog</b>. Essays on locking, CRDTs, local-first software and consistency. Weeks w22-w24, w29.</li>
<li><span class="tag">Blog</span><b>Marc Brooker's blog</b>. Short, precise essays on latency, retries, consensus and systems design from an AWS distributed systems engineer. Weeks w03, w10, w40.</li>
<li><span class="tag">Blog</span><b>Metadata (Murat Demirbas)</b>. Paper summaries and commentary covering most distributed systems venues for over a decade. Weeks all parts.</li>
<li><span class="tag">Blog</span><b>Heidi Howard's writing and talks</b>. Consensus research explained, including Flexible Paxos and Paxos versus Raft. Weeks w25-w28.</li>
<li><span class="tag">Blog</span><b>The Morning Paper archive (Adrian Colyer)</b>. Daily summaries of computer science papers from 2014 to 2021; a fast way to triage a paper before a full read. Weeks all parts.</li>
<li><span class="tag">Blog</span><b>Brendan Gregg's site</b>. Methodologies, flame graphs and eBPF tooling. Weeks w12.</li>
<li><span class="tag">Blog</span><b>Dan Luu's collection of postmortems</b>. A curated list of public postmortems grouped by cause. Weeks w14, w39.</li>
</ul>
