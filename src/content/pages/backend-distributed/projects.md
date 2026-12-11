---
course: "backend-distributed"
title: "Projects"
tab: "Projects"
order: 1
summary: "The handbook for the two systems you build all year: Tally, a multi-tenant double-entry ledger and payments API that grows into a multi-region, cell-based production service, and Strata, a replicated, sharded, transactional key-value store written from scratch on a deterministic simulator. Domain model, architecture, stack, layouts, milestones, testing standards, experiment logging, and how both become research platforms."
---

Every lecture in this course ends with a lab, and every lab adds one piece to one of two projects. Project A, **Tally**, is where production lessons become measurable: a payments ledger that must never lose or duplicate money, operated with real telemetry, SLOs, deployment pipelines and failure drills. Project B, **Strata**, is where distributed systems theory becomes code: a key-value store built from an RPC layer up to Raft, sharding and transactions, tested on a deterministic simulator that has explored millions of failure schedules. The research track (R) ties them together: the open questions you record in each lecture's research gaps (collected on the [Research notes](../notes/) tab) become, in weeks 42 to 45, a study run on one of these two systems.

This page is the reference for both projects: what they are for, their domain models and architecture as they stand at the end of the course, the stack, repository layouts, the week-by-week milestones, the testing and acceptance standards, how experiments are logged, and how the projects become research platforms. Read it once in week 0, and come back whenever a lab refers to "the state of the project".

## At a glance

<table class="tbl"><thead><tr><th></th><th>Project A · Tally</th><th>Project B · Strata</th></tr></thead><tbody>
<tr><td>What it is</td><td>Multi-tenant double-entry ledger and payments API</td><td>Replicated, sharded, transactional key-value store from scratch</td></tr>
<tr><td>Purpose</td><td>Learn to build and operate a production service, with measurements</td><td>Learn to design and verify distributed protocols, with proofs and simulation</td></tr>
<tr><td>Weeks</td><td>0 to 18, then 34 to 41</td><td>19 to 33, then 37 to 41</td></tr>
<tr><td>Language</td><td>Go 1.22 or later</td><td>Go 1.22 or later</td></tr>
<tr><td>Runs on</td><td>Docker Compose, then kind and Kubernetes, then three emulated regions</td><td>A single-threaded deterministic simulator; optionally real processes at the end</td></tr>
<tr><td>The core invariant</td><td>Every journal entry balances; no money is lost or duplicated under any tested failure</td><td>Every history is linearizable (or serializable for transactions) under any simulated fault schedule</td></tr>
<tr><td>How you know it works</td><td>Invariant checker, load tests with HDR histograms, SLO reports, game days</td><td>Seeds run, Porcupine checks, TLA+ model checking, trace validation</td></tr>
<tr><td>Role in research</td><td>Where production questions come from and get measured</td><td>Where protocol questions get answered reproducibly</td></tr>
</tbody></table>

## Project A: Tally

### Purpose

Payments systems are an unforgiving teaching domain: a cache that serves a stale value, a retry that runs twice, a saga that forgets a compensation, or a failover that drops the last few writes each translates directly into money created or destroyed. That makes every production technique in the course testable against a crisp correctness criterion. Tally starts in week 1 as a single Go HTTP service and ends in week 41 as a three-region, cell-based, observable, canaried system with a design document, a readiness review and a game-day postmortem.

Tally is deliberately not a toy. It is small enough for one person to build, but every mechanism in it exists in real payments and ledger systems, and every one is introduced because a measured problem made it necessary.

### Domain model

<table class="tbl"><thead><tr><th>Entity</th><th>Meaning</th><th>Key fields and rules</th></tr></thead><tbody>
<tr><td>Tenant</td><td>A customer of Tally (a business that uses the API); the unit of isolation, quota and cell placement</td><td>id, plan (rate limits, quotas), home region, cell; every other row carries tenant_id</td></tr>
<tr><td>Account</td><td>A ledger account owned by a tenant</td><td>id, tenant_id, type (asset, liability, revenue, expense, equity), currency, flags (for example no_overdraft); normal balance side follows the type</td></tr>
<tr><td>Journal entry</td><td>One atomic business event recorded in the ledger</td><td>id, tenant_id, effective time, description, idempotency key reference; immutable once committed; corrections are new reversing entries</td></tr>
<tr><td>Posting</td><td>One line of a journal entry: an amount against one account</td><td>entry_id, account_id, amount in integer minor units (signed: debit positive, credit negative), currency; the postings of an entry sum to zero per currency</td></tr>
<tr><td>Transfer</td><td>The API-level operation that moves value between accounts</td><td>Creates one journal entry with two or more postings; may be cross-tenant (then executed as a saga from week 9)</td></tr>
<tr><td>Hold</td><td>A reservation of funds before final settlement</td><td>States authorized, captured (fully or partially), voided, expired; reduces available balance while active; capture creates the journal entry</td></tr>
<tr><td>Idempotency key</td><td>Client-supplied key that makes a request safe to retry</td><td>(tenant_id, key) unique; stores request fingerprint, status and the response; retention 24 hours (ADR 0002)</td></tr>
<tr><td>Event and outbox row</td><td>A record of a state change to publish</td><td>Written in the same transaction as the change (week 7); relayed to Redpanda and to webhooks; carries a stable event ID</td></tr>
<tr><td>Webhook endpoint and delivery</td><td>A tenant's URL that receives events</td><td>Signed payloads, at-least-once delivery, retries with backoff, dead-letter after a limit; receivers dedupe on event ID</td></tr>
<tr><td>Balance</td><td>A projection of postings</td><td>Ledger balance = sum of postings; available balance = ledger balance minus active holds; cached and projected, never the source of truth</td></tr>
</tbody></table>

The invariants are the heart of the project. Every lab ends by running the invariant checker against them:

1. **Balance.** For every journal entry and currency, the sum of posting amounts is zero.
2. **Exactly-once effects.** For every (tenant, idempotency key), at most one journal entry exists, and a retried request returns the stored response.
3. **No overdraft where forbidden.** For every account with the no_overdraft flag, the available balance is never negative at any committed state.
4. **Projection consistency.** Every balance projection, rebuilt from the log, equals the sum of postings in the database.
5. **Hold conservation.** Captured plus voided plus expired plus still-active amounts of a hold equal its authorized amount.
6. **Saga completion.** Every cross-tenant transfer saga ends either completed or fully compensated; none stays in an intermediate state beyond its timeout.
7. **Tenant isolation.** No API call authenticated as tenant T can read or change any row of another tenant (tested with the authorization suite from week 11).

A minimal schema sketch (week 5 develops the full version, including constraints and indexes):

```sql
CREATE TABLE accounts (
  id          uuid PRIMARY KEY,
  tenant_id   uuid NOT NULL,
  type        text NOT NULL CHECK (type IN ('asset','liability','revenue','expense','equity')),
  currency    char(3) NOT NULL,
  no_overdraft boolean NOT NULL DEFAULT false
);

CREATE TABLE journal_entries (
  id          uuid PRIMARY KEY,
  tenant_id   uuid NOT NULL,
  effective_at timestamptz NOT NULL,
  idem_key    text,
  UNIQUE (tenant_id, idem_key)
);

CREATE TABLE postings (
  entry_id    uuid NOT NULL REFERENCES journal_entries(id),
  account_id  uuid NOT NULL REFERENCES accounts(id),
  amount      bigint NOT NULL CHECK (amount <> 0),  -- minor units, signed
  currency    char(3) NOT NULL
);
-- The balance invariant is enforced in the posting transaction (serializable)
-- and checked by a deferred constraint trigger plus the offline invariant checker.
```

### API surface

<table class="tbl"><thead><tr><th>Endpoint</th><th>Semantics</th><th>Introduced</th></tr></thead><tbody>
<tr><td><code>POST /v1/accounts</code>, <code>GET /v1/accounts/{id}</code></td><td>Create and read accounts</td><td>Week 1, contract in week 4</td></tr>
<tr><td><code>POST /v1/transfers</code></td><td>Create a transfer; requires <code>Idempotency-Key</code>; returns the journal entry</td><td>Weeks 4 and 5</td></tr>
<tr><td><code>POST /v1/holds</code>, <code>POST /v1/holds/{id}/capture</code>, <code>POST /v1/holds/{id}/void</code></td><td>Authorize, capture (full or partial) and void holds</td><td>Week 4</td></tr>
<tr><td><code>GET /v1/accounts/{id}/balance</code></td><td>Ledger and available balance; cached with leases</td><td>Weeks 5 and 6</td></tr>
<tr><td><code>GET /v1/accounts/{id}/postings?cursor=</code></td><td>Keyset-paginated posting history</td><td>Week 4</td></tr>
<tr><td><code>POST /v1/webhook-endpoints</code></td><td>Register a webhook receiver and its signing secret</td><td>Week 7</td></tr>
<tr><td><code>POST /v1/transfers</code> with a counterparty tenant</td><td>Cross-tenant transfer, executed as an orchestrated saga</td><td>Week 9</td></tr>
<tr><td><code>POST /v1/imports</code></td><td>Bulk import of postings; long-running operation; the expensive request class used in overload and fairness experiments</td><td>Weeks 4 and 10</td></tr>
</tbody></table>

Errors follow RFC 9457 problem details, with explicit retryable and non-retryable classes and <code>Retry-After</code> on 429 and 503 (week 4).

### Architecture at the end of the course

By week 41 a request travels through this path:

<div class="flow"><div><b>1. Edge</b><small>TLS termination, regional load balancer, region chosen by tenant's home region</small></div><div class="hot"><b>2. Cell router</b><small>static table refreshed by constant work; tenant to cell; shuffle-sharded lanes (week 40)</small></div><div><b>3. API lane</b><small>authn (OIDC), authz (OpenFGA, cached), admission control, deadlines, idempotency</small></div><div><b>4. Postgres</b><small>serializable posting transaction plus outbox row, synchronous standby in another zone</small></div><div><b>5. Async</b><small>outbox relay and CDC into Redpanda; projections, webhooks, saga steps, stream aggregation</small></div></div>

Components, with the week each was added:

- **Cell router** (`cmd/tally-router`, week 40): the only shared data-plane component; statically stable; constant-work configuration from `cmd/tally-cellctl`.
- **Cells** (week 40): four per region, each a full stack: eight API lanes, a Postgres primary with a synchronous standby, Valkey, a worker pool and an outbox relay.
- **API service** (`cmd/tally-api`): handlers, idempotency, admission control and priority shedding (week 10), resilience wrappers (deadlines, retry budgets, breakers, adaptive concurrency).
- **Worker** (`cmd/tally-worker`): outbox relay, webhook delivery with per-endpoint breakers and dead-letter queues (week 7), hold expiry with fenced leases, projection consumers (week 8).
- **Notifications service** (week 9): split out of the monolith as a separate binary under `cmd/`, consuming events; the first real service boundary.
- **Saga orchestrator** (week 9): runs cross-tenant transfers as steps with compensations, persisted state and idempotent steps.
- **Event backbone**: Redpanda topics fed by the outbox relay and Postgres logical decoding (CDC, week 8); balance projections rebuildable from the log.
- **Stream aggregation** (week 36): event-time balance and risk aggregation with watermarks and barrier checkpoints, verified against a batch recomputation.
- **Identity and authorization** (week 11): Keycloak for OIDC, OpenFGA for relationship-based checks, signed images verified at admission.
- **Telemetry** (week 13): OpenTelemetry SDK and collector, Prometheus with native histograms and exemplars, Tempo for traces, Loki for logs, Grafana dashboards per runbook; SLOs with multi-window burn-rate alerts (week 14).
- **Platform** (weeks 15 to 17): minimal signed OCI images, Kubernetes with probes, PodDisruptionBudgets and autoscaling, a tenant operator that provisions per-tenant resources, Argo CD for GitOps and Argo Rollouts for canaries with automated SLI comparison.
- **Regions** (week 34): three emulated regions with injected latency; each tenant has a home region; asynchronous replication with measured RPO and RTO; region evacuation drills.
- **Coordination avoidance** (week 35): coordination-free credits and escrow-based debits that stay correct across partitions.
- **Fault injection**: toxiproxy in front of every dependency, network emulation between regions, and the game-day runner (`cmd/tally-gameday`, week 41).

### Tech stack

<table class="tbl"><thead><tr><th>Concern</th><th>Choice</th><th>Week</th></tr></thead><tbody>
<tr><td>Language and HTTP</td><td>Go 1.22+, net/http (with the 1.22 routing patterns) or chi</td><td>1</td></tr>
<tr><td>Load generation</td><td>Own open-loop generator <code>loadgen/</code> with HDR histograms and coordinated-omission correction</td><td>3</td></tr>
<tr><td>Database</td><td>Postgres 16+, pgx, PgBouncer where pooling experiments need it</td><td>5</td></tr>
<tr><td>Cache</td><td>Valkey (Redis protocol)</td><td>6</td></tr>
<tr><td>Log and streaming</td><td>Redpanda (Kafka API), Postgres logical decoding</td><td>7, 8</td></tr>
<tr><td>Fault injection</td><td>toxiproxy; Linux netem for inter-region links</td><td>10, 34</td></tr>
<tr><td>Identity and authorization</td><td>Keycloak (OIDC), OpenFGA (ReBAC), cosign for image signing</td><td>11</td></tr>
<tr><td>Profiling</td><td>pprof, perf, bpftrace, benchstat in CI</td><td>12</td></tr>
<tr><td>Observability</td><td>OpenTelemetry, Prometheus, Grafana, Tempo, Loki</td><td>13</td></tr>
<tr><td>Local orchestration</td><td>Docker Compose, then kind and Kubernetes</td><td>1, 16</td></tr>
<tr><td>Delivery</td><td>Argo CD, Argo Rollouts, a feature-flag service with kill switches</td><td>17</td></tr>
<tr><td>Formal methods</td><td>TLA+ with TLC for the outbox protocol</td><td>38</td></tr>
</tbody></table>

### Repository layout

```text
tally/
  cmd/
    tally-api/          # HTTP API service (every week)
    tally-worker/       # outbox relay, webhooks, hold expiry, projections
    tally-router/       # cell router (week 40)
    tally-cellctl/      # cell table publisher and tenant assignment (week 40)
    tally-gameday/      # scripted game-day runner (week 41)
    tally-invariants/   # offline invariant checker (week 5 onward)
  internal/
    api/                # handlers, request validation, problem details
    ledger/             # journal entries, postings, holds, transfers, sagas
    store/              # Postgres access, transactions, retries on serialization failure
    idem/               # idempotency keys and stored responses
    cache/              # Valkey cache with leases and singleflight
    outbox/             # transactional outbox and relay
    events/             # event schemas, Redpanda producers and consumers, projections
    authz/              # OIDC validation, OpenFGA checks and caching
    telemetry/          # OpenTelemetry setup, metrics, exemplars
    resilience/         # deadlines, retry budgets, breakers, concurrency limits, shedding, poison guard
    cells/              # routing table, shuffle sharding (week 40)
  migrations/           # versioned SQL migrations, expand/contract
  loadgen/              # open-loop load generator and scenarios
  deploy/
    compose/            # local stacks per week
    k8s/                # base and overlays (cells, regions), operator CRDs
  gameday/              # game-day scripts and hypotheses
  docs/
    design/             # design documents and review notes
    adr/                # architecture decision records
    prr/                # readiness checklist, FMEA
    runbooks/           # one per paging alert
    postmortems/        # incidents and game days
  experiments/          # one directory per experiment (see below)
  tla/                  # outbox specification (week 38)
```

### Milestones, week by week

The milestones marked with a star are the ones listed on the course overview; the others are the labs that lead to them.

<table class="tbl"><thead><tr><th>Week</th><th>Lab result</th></tr></thead><tbody>
<tr><td>0</td><td>Repositories, CI with lint and race-detector tests, reproducible dev environment, experiment log template, benchmark harness skeleton</td></tr>
<tr><td>1 ★</td><td>First HTTP service; handshake, keep-alive and HTTP/2 costs measured with curl timing and h2load</td></tr>
<tr><td>2</td><td>Echo service three ways (thread per connection, epoll loop, Go runtime), explained with perf and strace</td></tr>
<tr><td>3 ★</td><td>Open-loop load generator with HDR histograms; coordinated omission shown; Little's law and M/M/1 checked</td></tr>
<tr><td>4 ★</td><td>OpenAPI contract for accounts, transfers and holds; idempotency keys with stored responses</td></tr>
<tr><td>5 ★</td><td>Double-entry schema in Postgres; write skew reproduced and fixed two ways; online expand/contract migration</td></tr>
<tr><td>6</td><td>Valkey cache for balances; stale-set race and stampede reproduced and fixed with leases, singleflight and early expiration</td></tr>
<tr><td>7 ★</td><td>Transactional outbox, worker pool with visibility timeouts, DLQ; kill tests without lost or duplicated effects</td></tr>
<tr><td>8 ★</td><td>CDC into Redpanda; balance projection with exactly-once effects; rebuilt from the log</td></tr>
<tr><td>9</td><td>Notifications split out; cross-tenant transfer as an orchestrated saga tested with failures at every step</td></tr>
<tr><td>10 ★</td><td>Retry storm reproduced; deadlines, retry budgets, breaker, adaptive concurrency and priority shedding; goodput under overload</td></tr>
<tr><td>11</td><td>OIDC login, Zanzibar-style authorization with OpenFGA, tenant-isolation tests, signed images</td></tr>
<tr><td>12</td><td>Top three bottlenecks fixed with flame graphs; CI benchmark that fails on significant regressions</td></tr>
<tr><td>13 ★</td><td>End-to-end OpenTelemetry; metrics, traces and logs stack; exemplars; injected slow path found from telemetry alone</td></tr>
<tr><td>14 ★</td><td>SLIs and SLOs; multi-window multi-burn-rate alerts; first game day and postmortem</td></tr>
<tr><td>15</td><td>A minimal container runtime in Go; Tally as a small, reproducible, signed image</td></tr>
<tr><td>16 ★</td><td>Kubernetes deployment with probes, budgets and autoscaling; a tenant operator</td></tr>
<tr><td>17 ★</td><td>GitOps with automated canary analysis and rollback; feature flags with a kill switch</td></tr>
<tr><td>18</td><td>Capacity model from load tests; N+1 sizing; autoscaler tuned on a replayed trace; cost per million requests</td></tr>
<tr><td>34 ★</td><td>Three emulated regions; region failover with explicit RPO and RTO; evacuation drill</td></tr>
<tr><td>35</td><td>Invariants classified; coordination-free credits and escrow-based debits across partitions</td></tr>
<tr><td>36</td><td>Streaming balance and risk aggregation with event time, watermarks and checkpoints, verified against batch</td></tr>
<tr><td>37, 38</td><td>Simulation and formal methods applied to Tally where they fit: TLA+ specification of the outbox protocol with trace validation</td></tr>
<tr><td>39</td><td>Metastable failure reproduced (retry storm or cache-loss loop), characterized and mitigated</td></tr>
<tr><td>40 ★</td><td>Cells with shuffle sharding; poison-tenant and noisy-neighbor blast radius measured</td></tr>
<tr><td>41 ★</td><td>Design doc, ADR log, FMEA, readiness review with evidence, three-fault game day and postmortem</td></tr>
</tbody></table>

## Project B: Strata

### Purpose

Strata is a key-value store you write from scratch, in Go, starting in week 19. By the end it replicates with Raft, shards across replica groups under a replicated controller, runs cross-shard transactions with two-phase commit and MVCC on hybrid logical clocks, and has a TLA+ specification linked to its implementation by trace validation. The point is not to compete with etcd or CockroachDB. The point is that every protocol in parts 4 to 7 of the course becomes code you have debugged against an adversarial scheduler, which is the only way to really understand it.

The defining design choice is that **Strata never touches a real network, clock or disk while it is being tested.** Everything runs inside a deterministic simulator, so every failure the simulator finds can be replayed exactly from a single seed. This is the approach FoundationDB made famous and TigerBeetle and others adopted (week 37 covers the history and the research).

### Simulator design

Node code is written against two interfaces. The node never creates goroutines, never reads the wall clock, never uses the global random generator and never does I/O; everything comes through `Env`.

```go
package sim

type NodeID int

// Message is any value; concrete message types are registered so traces can print them.
type Message any

type Env interface {
	Send(to NodeID, msg Message)               // enqueue a message on the simulated network
	Now() time.Time                            // simulated time; advances only between events
	SetTimer(after time.Duration) TimerID      // schedules a Tick on this node at Now()+after
	Disk() Disk                                // this node's simulated disk
	Rand() *rand.Rand                          // derived from the run's seed and the node ID
	Log(format string, args ...any)            // goes into the trace with the simulated time
}

type Disk interface {
	Write(file string, off int64, p []byte) error // lands in a volatile buffer
	Read(file string, off int64, n int) ([]byte, error)
	Sync(file string) error                       // makes buffered writes durable
}

type Node interface {
	Init(env Env)                    // called at start and after every simulated restart
	Handle(from NodeID, msg Message) // one message, run to completion
	Tick(now time.Time)              // a timer fired
}
```

The simulator is a single-threaded discrete-event loop:

<div class="flow"><div><b>1. Seed</b><small>one 64-bit seed derives every random choice: network, faults, node RNGs, client workload</small></div><div><b>2. Event queue</b><small>min-heap ordered by (simulated time, sequence number); ties broken deterministically</small></div><div class="hot"><b>3. Step</b><small>pop the next event, advance the clock to its time, call exactly one node method</small></div><div><b>4. Effects</b><small>sends and timers become new events, with delays and faults drawn from the seeded RNG</small></div><div><b>5. Record</b><small>append to the trace and to the client history for the checker</small></div></div>

Fault models, configured per test and drawn from the seed:

<table class="tbl"><thead><tr><th>Layer</th><th>Faults</th><th>Added in</th></tr></thead><tbody>
<tr><td>Network</td><td>drop, delay (distribution per link), duplicate, reorder, partitions (full, one-way, partial), healing</td><td>Week 19</td></tr>
<tr><td>Process</td><td>crash (state discarded) and restart (Init called again with the surviving disk), pause (a long GC-like stall)</td><td>Week 19; pauses in week 29</td></tr>
<tr><td>Disk</td><td>writes not yet synced are lost on crash; optional torn writes and corrupted reads for storage tests</td><td>Week 27</td></tr>
<tr><td>Clock</td><td>per-node drift and offset for clock-sensitive protocols (leases, HLC, commit wait)</td><td>Week 20; leases in week 27</td></tr>
</tbody></table>

**Determinism rules.** A single violation makes seeds unreplayable, so the rules are enforced by review and by a determinism test:

1. No goroutines, channels, `select`, or `sync` primitives in node code. The simulator is the only scheduler.
2. No `time.Now`, `time.Sleep` or `time.After`; use `env.Now()` and `env.SetTimer`.
3. No global `math/rand`; use `env.Rand()`.
4. Never depend on Go map iteration order, which the runtime deliberately randomizes. Iterate over sorted keys whenever the order can affect behavior (which peer to contact first, which entries to send).
5. No real I/O: no files, sockets or environment variables in node code.
6. The determinism test runs every simulation twice with the same seed and compares the full traces byte for byte. It runs in CI.

**Seed replay.** Every simulation test takes a number of seeds and a fault profile, runs one simulation per seed, checks invariants and the recorded history, and on failure prints the failing seed and the command to replay it with a full trace:

```bash
go test ./raft -run TestElection -seeds=1000 -faults=partitions,crashes
# FAIL: seed 7734214 violated ElectionSafety at t=14.203s (two leaders in term 9)
go run ./cmd/strata-sim -pkg raft -test TestElection -seed=7734214 -trace > trace.txt
go run ./cmd/strata-sim -pkg raft -test TestElection -seed=7734214 -minimize   # shrink the fault schedule
```

The trace lists every event with simulated time, node, message and the node's log lines, which makes a failing run readable like a story. The `-minimize` mode (week 37) removes faults from the schedule while the failure still reproduces, which usually reduces thousands of events to a few dozen.

### Repository layout

```text
strata/
  sim/          # event loop, simulated network, disk and clock, fault profiles, trace
  rpc/          # request/response over the simulated network, timeouts, retries (week 19)
  clock/        # Lamport, vector, hybrid logical clocks (week 20)
  replication/  # primary-backup with view service, Dynamo-style quorums, Merkle anti-entropy (week 21)
  membership/   # SWIM with suspicion and indirect probes; fencing tokens (week 23)
  broadcast/    # reliable, FIFO and causal broadcast (week 24)
  crdt/         # counters, registers, OR-set, RGA sequence (week 24)
  paxos/        # single-decree and Multi-Paxos (week 25); flexible quorums (week 28)
  raft/         # election, replication, persistence, snapshots, membership changes (weeks 26 to 28)
  kv/           # linearizable KV service on Raft with client sessions and ReadIndex (week 27)
  lock/         # lock and leader-election service with sessions, watches, fencing (week 29)
  bft/          # PBFT normal case with an equivocating replica (week 30)
  shardctrl/    # replicated shard controller and configurations (week 31)
  shardkv/      # sharded KV with shard migration (week 31)
  txn/          # two-phase commit, replicated coordinator, MVCC with HLC, commit wait (weeks 32 and 33)
  checker/      # history recording, Porcupine models, invariant checkers (week 22 onward)
  tla/          # TLA+ specification and trace validation (week 38)
  cmd/strata-sim/  # runs seeds, prints failing seed and trace, minimizes schedules
```

### Milestones, week by week

<table class="tbl"><thead><tr><th>Week</th><th>Lab result</th></tr></thead><tbody>
<tr><td>19 ★</td><td>RPC layer over a deterministic simulated network with drop, delay, duplicate, reorder and partitions; seeded, replayable runs</td></tr>
<tr><td>20 ★</td><td>Lamport, vector and hybrid logical clocks on messages; concurrent-write detector; clock-skew experiments</td></tr>
<tr><td>21 ★</td><td>Primary-backup with a view service; Dynamo-style quorums with read repair and Merkle anti-entropy; both tested under partitions</td></tr>
<tr><td>22 ★</td><td>Histories recorded and checked for linearizability with Porcupine; a planted stale-read bug caught and visualized</td></tr>
<tr><td>23 ★</td><td>SWIM membership compared with heartbeats under loss and slow nodes; fencing tokens on every write path</td></tr>
<tr><td>24</td><td>Causal broadcast and a CRDT library; convergence property-tested under arbitrary reordering</td></tr>
<tr><td>25 ★</td><td>Single-decree Paxos and Multi-Paxos with randomized simulation tests for agreement and validity</td></tr>
<tr><td>26 ★</td><td>Raft election and log replication following Figure 2; thousands of partition and restart schedules</td></tr>
<tr><td>27 ★</td><td>Linearizable KV on Raft with snapshots, InstallSnapshot, client sessions, ReadIndex and single-server membership changes; Porcupine-verified</td></tr>
<tr><td>28</td><td>Leader bottleneck measured; flexible quorums and a commutativity-aware fast path compared</td></tr>
<tr><td>29</td><td>Lock and leader-election service with sessions, watches and fencing; GC-pause bug shown and prevented</td></tr>
<tr><td>30</td><td>PBFT normal case with one equivocating replica: properties hold with 3f+1 and break with 3f</td></tr>
<tr><td>31 ★</td><td>Sharded store: replicated shard controller, shard migration under load without lost writes, configuration-numbered routing</td></tr>
<tr><td>32 ★</td><td>Two-phase commit across shards with durable coordinator state; coordinator crashed at every step; replicated coordinator</td></tr>
<tr><td>33 ★</td><td>MVCC with HLC timestamps, lock-free snapshot reads, a commit-wait option; commit latency against clock uncertainty</td></tr>
<tr><td>37 ★</td><td>Full deterministic simulation test harness: fault schedules, invariant checkers, seed replay and minimization; millions of simulated hours; at least one real bug found and fixed</td></tr>
<tr><td>38 ★</td><td>TLA+ specification of replication (or of Tally's outbox), safety and liveness checked with TLC, trace validation linking test runs to the spec</td></tr>
<tr><td>41</td><td>Evidence pack: seeds and simulated hours per package, Porcupine results, TLC summaries, bugs found with their seeds, known limitations</td></tr>
</tbody></table>

## Testing and acceptance standards

Both projects share a baseline, and each adds its own standards.

### Shared baseline

- **CI on every push:** `gofmt`, `go vet`, a linter (staticcheck or golangci-lint), and `go test -race ./...`. The race detector is not optional: a data race in Tally can corrupt money, and a data race in Strata's harness breaks determinism.
- **No flaky tests.** A test that fails intermittently is either a real bug (investigate it) or a nondeterministic test (fix it). Never retry tests to make CI green.
- **Every lab ends with an acceptance check** stated in the lab's "Done when" paragraph. Treat it as a contract: if you cannot meet it, write down why in the experiment record.

### Tally

<table class="tbl"><thead><tr><th>Standard</th><th>How it is checked</th></tr></thead><tbody>
<tr><td>Ledger invariants hold after every test, load test and game day</td><td><code>cmd/tally-invariants</code> over the database (and all regions from week 34); zero violations</td></tr>
<tr><td>Retries never double-apply</td><td>Idempotency suite: concurrent duplicates, retries after timeouts, retries across failover</td></tr>
<tr><td>Crashes lose nothing acknowledged (within the stated RPO for region loss)</td><td>Kill tests on API and worker processes mid-request; client acknowledgment log compared with the ledger</td></tr>
<tr><td>Dependencies fail softly</td><td>toxiproxy scenarios per dependency: latency, errors, resets, blackhole</td></tr>
<tr><td>Performance claims are measured with an open-loop generator</td><td>HDR histograms, corrected for coordinated omission, with environment metadata; no closed-loop numbers in reports</td></tr>
<tr><td>Performance regressions are caught</td><td>CI benchmarks compared with benchstat (week 12); significant regressions fail the build</td></tr>
<tr><td>SLOs are met under forecast load</td><td>SLO recording rules and burn-rate alerts (week 14); load-test reports against the SLO document</td></tr>
<tr><td>Changes are safe</td><td>Canary analysis gates rollouts (week 17); expand/contract for every schema change</td></tr>
</tbody></table>

You set Tally's actual SLOs in week 14 and use them through week 41. A reasonable starting point, used in the examples of later lectures: availability of transfer and hold endpoints 99.9% per 30 days, measured at the load balancer; latency p99 under 150 ms for transfers and under 50 ms for balance reads at forecast load; webhook freshness (event commit to first delivery attempt) under 30 seconds for 99% of events; projection freshness under 5 seconds for 99% of the time.

### Strata

<table class="tbl"><thead><tr><th>Standard</th><th>How it is checked</th></tr></thead><tbody>
<tr><td>Determinism</td><td>Every simulation test runs twice per seed in CI with byte-identical traces</td></tr>
<tr><td>Protocol invariants</td><td>Checked after every event in simulation (for example Raft's election safety, log matching, state machine safety)</td></tr>
<tr><td>Client-visible correctness</td><td>Histories checked for linearizability with Porcupine (KV) or for serializability anomalies by cycle detection (transactions)</td></tr>
<tr><td>Coverage of schedules</td><td>Pull requests: at least 1,000 seeds per changed package with the default fault profile; nightly: 100,000 or more seeds across all profiles</td></tr>
<tr><td>Liveness under good conditions</td><td>After faults heal, the system makes progress within a bound (for example a leader within a few election timeouts)</td></tr>
<tr><td>Spec conformance</td><td>From week 38, TLC checks the specification's invariants, and trace validation checks that simulator traces are behaviors of the spec</td></tr>
<tr><td>Regression seeds</td><td>Every seed that ever found a bug is kept in a regression list and run on every commit</td></tr>
</tbody></table>

## How experiments are logged

Every measurement that supports a claim, in a lab, a design document or a research paper, lives in `experiments/` as a directory that someone else could rerun. This habit, started in week 0, is what makes weeks 42 to 45 possible.

```text
experiments/
  w10-overload-goodput/
    README.md          # the record (template below)
    env.json           # captured automatically: hardware, OS, kernel, Go version, git SHA, dirty flag
    config/            # every config file used, copied, not referenced
    run.sh             # the exact commands; one command reproduces every figure
    raw/               # HDR histogram logs, Prometheus snapshots, traces; never edited
    analysis/          # scripts that turn raw data into tables and figures
    figures/
```

The README follows a fixed template:

1. **Question and hypothesis.** What you expect and why, written before running anything.
2. **Setup.** System version (git SHA), topology, configuration, workload (generator settings, tenant distribution, duration, warm-up), fault schedule.
3. **Environment.** Summarized from `env.json`, plus anything the capture misses. Do not assume the hardware is fixed: record it every time, because results change with it.
4. **Method.** Number of repetitions, how outliers are handled, which statistic is reported (percentiles from HDR histograms, never averages of percentiles) and the confidence intervals.
5. **Results.** Tables and figures generated by the analysis scripts.
6. **Analysis.** Whether the hypothesis held, what explains each surprising point, and what you would test next.
7. **Limitations.** What this experiment does not show.

Rules: raw data is immutable; figures are generated, never hand-edited; failed and negative results are kept, because they often matter more than successes; a result without its environment and SHA is not a result. Week 43 extends this with the full methodology of systems evaluation, and week 0's harness skeleton captures the environment automatically.

## From projects to research platforms (weeks 42 to 45)

In the research part you pick one question, usually from your own research-gap notes, and run a study on Tally, on Strata, or on a simulator derived from them. Both projects were built with this in mind.

**Tally as a platform** is suited to questions about production behavior: overload and metastability (weeks 10 and 39), cache consistency and stampedes (week 6), canary statistics (week 17), autoscaling and capacity (week 18), failover and multi-region behavior (week 34), cell and shuffle-shard sizing (week 40), and readiness and incident response (week 41). Its strengths are realism (real Postgres, real Kubernetes, real telemetry) and full observability. Its weakness is noise: experiments must be repeated and reported with confidence intervals, and some effects need a cloud testbed rather than one machine.

**Strata as a platform** is suited to protocol questions: adaptive election timeouts (week 26), lease safety under clock faults (week 27), leaderless and flexible-quorum performance (week 28), quorum choice and staleness (week 21), linearizability-checking cost (week 22), failure detectors for gray failure (week 23), shard placement (week 31), and commit latency across replication and commit protocols (week 32). Its strengths are determinism (any result can be replayed exactly) and the ability to explore millions of failure schedules cheaply. Its weakness is that the simulator's network and disk models are only models: a performance claim from simulation needs either a validated model or a confirmation on real processes, which is why week 43 discusses simulation versus emulation versus real deployment.

Before week 42, check that your chosen platform has:

- **Knobs as configuration.** The parameters your hypothesis varies (timeouts, quorum sizes, cell counts, retry budgets) are flags or config files, not code edits.
- **Measurement built in.** The metrics your claims need are exported, timestamped and recorded per run.
- **One command per figure.** A script regenerates every figure from raw data, and another reruns the experiment.
- **Trace capture.** For Tally, workload traces can be recorded and replayed; for Strata, seeds and fault schedules can be saved and replayed.
- **A baseline.** The unmodified system, measured with the same harness, is the first baseline your idea must beat.

The [Reading list](../papers/) tab collects the literature both projects draw on, and week 42 explains how to turn a research gap into a proposal with a falsifiable hypothesis and a plan to evaluate it on one of these platforms.
