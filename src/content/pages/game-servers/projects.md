---
course: "game-servers"
title: "Projects"
tab: "Projects"
order: 1
summary: "This course grows two codebases from the first week to the last. Each week's lab adds a piece to one of them, and the research track uses both."
---

## At a glance

<table class="tbl"><thead><tr><th></th><th>Project A · netlab</th><th>Project B · arena</th></tr></thead><tbody>
<tr><td>Purpose</td><td>Measure networks and build the transport</td><td>Build, scale, defend and operate a real-time multiplayer game</td></tr>
<tr><td>Repository</td><td><code>netlab/</code></td><td><code>arena/</code></td></tr>
<tr><td>Languages</td><td>C++20 and CMake; Python for analysis (Rust accepted)</td><td>C++20 for simulation and server; Go for backend services; raylib for the optional thin client</td></tr>
<tr><td>Weeks</td><td>0–14, then used by everything after</td><td>15–31, built on libnetlab</td></tr>
<tr><td>Done well means</td><td>Every number is reproducible, comes with its environment and a distribution, and is explained by first principles</td><td>The game stays playable and fair under the course's network profiles, scales as predicted, and survives attacks and failures</td></tr>
<tr><td>Role in research</td><td>The harness every experiment runs in</td><td>The system where research questions appear and get tested</td></tr>
</tbody></table>

## Project A · netlab

A laboratory for networks and transports. It starts with tools you need to see what a network does, and ends as **libnetlab**, the transport the arena game runs on.

```text
netlab/
  emu/            namespaces, veth, netem profiles, run_experiment.py, calibration (week 4, NAT in week 5)
  tools/netprobe/ UDP RTT, jitter, loss and reordering probe (week 2)
  io/             blocking, epoll, recvmmsg/GSO, io_uring and XDP servers (weeks 6-8)
  core/           thread-per-core runtime, queues, timer wheel (weeks 6 and 9)
  transport/      bitpack (10), packets, acks, channels, fragmentation (11), congestion control (12), crypto (13)
  bench/          load generators and benchmarks
  analysis/       scripts that turn results into plots with confidence intervals
  results/        one directory per run, with env.json
  notes/          one lab notebook entry per week
```

<table class="tbl"><thead><tr><th>Week</th><th>Milestone</th></tr></thead><tbody>
<tr><td>0</td><td>Toolchain, repositories, environment capture, a first emulated link</td></tr>
<tr><td>1</td><td>Packet capture and RTT distributions to real and emulated hosts</td></tr>
<tr><td>2</td><td>netprobe: sequenced, timestamped UDP probes with CSV output</td></tr>
<tr><td>3</td><td>Head-of-line blocking measured: TCP vs UDP under loss</td></tr>
<tr><td>4</td><td>The emulation harness and named network profiles that every later lab uses</td></tr>
<tr><td>5</td><td>Rendezvous server and hole punching across emulated NAT types, with relay fallback</td></tr>
<tr><td>6–8</td><td>epoll, batched, io_uring and XDP servers benchmarked for packets per second and tail latency</td></tr>
<tr><td>9</td><td>Thread-per-core runtime hosting many rooms; tick-time tail latency vs load</td></tr>
<tr><td>10</td><td>Bit-packer, quantizers and a fuzzed decoder</td></tr>
<tr><td>11</td><td>Reliable and unreliable channels, acks, fragmentation, RTT estimation</td></tr>
<tr><td>12</td><td>Pacing and delay-based rate control, tested against competing TCP flows</td></tr>
<tr><td>13</td><td>Connect tokens, authenticated encryption, replay protection, attack tests</td></tr>
<tr><td>14</td><td>Head-to-head comparison with a QUIC datagram transport</td></tr>
</tbody></table>

## Project B · arena

A small top-down 2D arena shooter: circular players with movement and a dash, a hitscan rifle and a slow rocket with splash damage, axis-aligned walls, health, respawns and scores. Small on purpose, so every netcode mechanism is visible and measurable, and bots can fill matches with hundreds or thousands of players.

```text
arena/
  sim/        deterministic fixed-tick simulation with an ECS; optional fixed-point build
  proto/      ClientHello, ConnectChallenge, ClientInput, Snapshot, Event, TimeSync codecs
  server/     authoritative headless server: lag compensation, replication, interest management, multi-server
  client/     optional raylib client; botclient/ headless bots that play and record metrics
  rollback/   two-player rollback variant
  tools/      replay recorder, desync checker, fairness analyzer
  services/   Go: matchmaker, allocator glue, profile and persistence service
  deploy/     local Kubernetes cluster, Agones fleets, Prometheus, Grafana, OpenTelemetry
  loadtest/   orchestration for thousands of headless clients
```

<table class="tbl"><thead><tr><th>Week</th><th>Milestone</th></tr></thead><tbody>
<tr><td>15</td><td>Headless 60 Hz simulation with an ECS, bots and tick profiling</td></tr>
<tr><td>16</td><td>Deterministic simulation, per-tick checksums, desync checker, replays</td></tr>
<tr><td>17</td><td>Client prediction and server reconciliation</td></tr>
<tr><td>18</td><td>Adaptive interpolation buffer and smoothing</td></tr>
<tr><td>19</td><td>Server-side rewind and a fairness analyzer</td></tr>
<tr><td>20</td><td>Two-player rollback mode</td></tr>
<tr><td>21–22</td><td>Delta compression, prioritization and interest management with 1,000 bots</td></tr>
<tr><td>23–24</td><td>Two servers with handoff and a cross-boundary consistency mechanism</td></tr>
<tr><td>25–27</td><td>Your own cheats written and defeated; edge filtering under a synthetic flood</td></tr>
<tr><td>28</td><td>Matchmaker with skill rating and region selection</td></tr>
<tr><td>29</td><td>Agones fleet with allocation and autoscaling</td></tr>
<tr><td>30</td><td>Profile service: idempotent match results, inventory, leaderboard</td></tr>
<tr><td>31</td><td>Full-stack load test, dashboards, a game day and a postmortem</td></tr>
</tbody></table>

## Rules for both projects

- **Change one variable at a time** and keep the rest fixed and recorded.
- **Every result directory has an <code>env.json</code>**, raw samples and a plot; report p50, p99 and p99.9 with confidence intervals.
- **Run under the named network profiles** from week 4 (<code>lan</code>, <code>wifi-busy</code>, <code>lte</code>, <code>transpacific</code>, <code>bad</code>, <code>bottleneck</code>) so results are comparable across weeks.
- **Keep a notebook entry per week** in <code>notes/</code>. Surprises go in the week's open research questions box too.
