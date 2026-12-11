---
course: "game-servers"
title: "Research Track"
tab: "Research"
order: 2
summary: "The goal is one research contribution about networked games, evaluated reproducibly and written for a peer-reviewed venue. This page lists six candidate directions, what is known, where the gaps are, and how your two projects let you test them."
---

<div class="callout"><p style="margin:0"><b>About this page.</b> The references below were checked in December 2026. The field moves quickly, and some recent work will be missing. Week 32 has you redo the literature search for the direction you choose, using the method described there, before you commit to a question.</p></div>

## Where research in networked games lives

Work on game networking and game servers is spread over several communities. Knowing which one you are writing for decides how you evaluate and what reviewers expect.

<table class="tbl">
<thead><tr><th>Community</th><th>Typical venues</th><th>What they value</th></tr></thead>
<tbody>
<tr><td>Networking and systems</td><td>SIGCOMM, NSDI, IMC, CoNEXT, EuroSys, SoCC, USENIX ATC</td><td>New mechanisms with careful evaluation at realistic scale; measurement studies with new data</td></tr>
<tr><td>Multimedia and games systems</td><td>ACM MMSys, NOSSDAV, NetGames workshop, MMVE</td><td>Quality of experience, latency compensation, streaming and interaction</td></tr>
<tr><td>Human-computer interaction and games</td><td>CHI, CHI PLAY, IEEE Conference on Games (CoG), FDG</td><td>User studies, perception, player behavior, design implications</td></tr>
<tr><td>Security</td><td>USENIX Security, IEEE S&amp;P, CCS, NDSS</td><td>Threat models, attacks and defenses with honest evaluation</td></tr>
<tr><td>Graphics and simulation</td><td>SIGGRAPH and ACM Transactions on Graphics, I3D, PADS</td><td>Prediction and reconstruction of motion; distributed simulation</td></tr>
</tbody>
</table>

The best starting point for the whole area is the survey by [Liu, Xu and Claypool (ACM Computing Surveys, 2022)](https://web.cs.wpi.edu/~claypool/papers/lag-taxonomy/), which classifies latency compensation techniques and lists the papers behind each.

## D1 · Fairness-optimal latency compensation

**What is known.** Lag compensation decides who pays for latency. Server-side rewind favors the shooter; delaying or buffering favors consistency; both change who wins close encounters. Brun, Safaei and Boustead discussed the tension in [Managing Latency and Fairness in Networked Games (CACM, 2006)](https://cacmb4.acm.org/magazines/2006/11/5792-managing-latency-and-fairness-in-networked-games). Industry has published detailed budgets for specific effects such as peeker's advantage, for example [Riot's analysis of VALORANT's netcode](https://technology.riotgames.com/node/111).

**What is open.** There is no widely accepted formal definition of fairness for a match with heterogeneous latencies, and therefore no policy that is optimal with respect to one. Most compensation policies are fixed rules (rewind up to a cap, favor the shooter) rather than solutions to an objective.

**First experiment.** Week 19 gives you a rewind buffer and a fairness analyzer, and bots with per-bot network profiles. Define two or three candidate fairness metrics (for example, how much a player's hit probability depends on their own RTT), compare existing policies under them, then design a policy that optimizes one metric under a responsiveness constraint.

**Publishable result.** A formal fairness definition, a policy that improves it measurably over standard rewind at equal responsiveness, and a user study showing players notice. Fits CHI PLAY, CoG or MMSys.

## D2 · Learned prediction for netcode

**What is known.** Dead reckoning and input prediction are old ideas; recent work applies learned models to predict player motion or inputs, for example [Predictive Dead Reckoning (2023)](https://ece.uwaterloo.ca/~sl2smith/papers/2023TOG-Predictive_Dead_Reckoning.pdf) and [a study of machine-learned movement prediction in online games](https://www.inf.ufpr.br/elias/papers/2020/SmartReckoningEntComp.pdf). Rollback games still mostly predict "the remote player keeps pressing what they pressed last".

**What is open.** Whether learned prediction reduces rollbacks, corrections or visual error enough to matter, within the CPU budget of a server or client tick, across many players and without making the game exploitable.

**First experiment.** Record inputs from your week 20 rollback mode and your week 18 interpolation experiments; train a small sequence model offline; measure rollback depth and visual error against the baseline predictor at equal CPU cost.

**Publishable result.** Fewer rollbacks or lower perceived error at a fixed budget, with an honest account of failure cases. Fits MMSys, CoG or a graphics venue if the focus is motion.

## D3 · Replication under information-leak bounds

**What is known.** Interest management saves bandwidth and limits wallhacks by not sending what a player cannot see. Riot described server-side visibility culling in [Demolishing Wallhacks with VALORANT's Fog of War](https://technology.riotgames.com/node/108). Academic defenses include [BlackMirror (CCS 2020)](https://lifeasageek.github.io/papers/seonghyun-blackmirror.pdf), which moves rendering-relevant state into a trusted enclave.

**What is open.** A way to measure and bound how much a cheating client can learn from what the server sends, and replication policies that minimize bandwidth subject to such a bound while avoiding visible pop-in for honest players.

**First experiment.** In week 22, log what each client receives and compute an information-leak metric (for example, how often a client receives an enemy it cannot see, and how early); vary relevance margins and measure the trade-off with pop-in.

**Publishable result.** A leak metric, a policy that dominates standard line-of-sight culling on leak and bandwidth at equal pop-in, and an attack evaluation. Fits a security venue workshop, NetGames or CoG.

## D4 · Game-aware congestion control on modern access networks

**What is known.** Most congestion control research targets bulk transfers and video. Low-latency services are being standardized, notably L4S ([RFC 9330](https://www.rfc-editor.org/rfc/rfc9330)), and access networks such as Wi-Fi and 5G add their own scheduling and aggregation delays.

**What is open.** How small, periodic game flows (tens of packets per second, a few hundred bytes each) behave on these networks, and what a latency-first controller for them should do: they rarely fill a link, yet suffer from queues built by others.

**First experiment.** Week 12's rate controller and the <code>bottleneck</code> profiles; add queue disciplines that approximate L4S behavior, measure game flow latency against competing traffic, then design and test a controller.

**Publishable result.** A measurement study of game flows on real modern access networks (IMC) or a controller with clear latency gains at no fairness cost (CoNEXT, NSDI, MMSys).

## D5 · Elastic fleets for non-migratable sessions

**What is known.** Matches cannot move between machines once started, so fleets must keep buffers of ready servers and cannot easily consolidate. Orchestrators such as [Agones](https://github.com/agones-dev/agones) provide buffer-based autoscaling. Research on provisioning for online games goes back at least to work such as [Dynamic Resource Provisioning in Massively Multiplayer Online Games (Nae, Iosup and Prodan)](https://repository.tudelft.nl/record/uuid:0cec952e-b33b-41d8-b4b7-198041aa6b0e).

**What is open.** Scaling and packing policies that use demand forecasts and session-length distributions to cut idle cost without raising queue times, especially across regions and with cheaper preemptible machines.

**First experiment.** Week 29's Agones fleet plus a simulator of arrivals and match lengths; compare a fixed buffer with forecast-driven and lifetime-aware packing policies on cost and allocation latency.

**Publishable result.** A policy that cuts idle server-hours by a clear margin at equal queue time on realistic traces. Fits SoCC, EuroSys or Middleware.

## D6 · Consistency across server boundaries

**What is known.** Systems such as [Colyseus (NSDI 2006)](https://www.usenix.org/legacy/event/nsdi06/tech/bharambe.html) and [Donnybrook (SIGCOMM 2008)](https://www.cs.cmu.edu/~srini/papers/distapps/2008-Bharambe-sigcomm) distributed game state across many machines; commercial seamless-world and server-meshing efforts continue. Interactions across a server boundary are where anomalies appear: double hits, missed hits, duplicated items.

**What is open.** Mechanisms that give clear guarantees for cross-boundary interactions (no lost or duplicated effects, bounded extra latency) and an understanding of their cost at realistic scale.

**First experiment.** Week 23's two-server split and week 24's anomaly catalog; implement two mechanisms, measure anomaly rates and added latency as load and boundary crossings grow.

**Publishable result.** A mechanism with a stated guarantee, evaluated against baselines at scale. Fits NSDI, EuroSys or MMVE.

## How the track runs

<table class="tbl">
<thead><tr><th>Week</th><th>Milestone</th></tr></thead>
<tbody>
<tr><td>0</td><td>Read this page; note which directions interest you</td></tr>
<tr><td>4</td><td>Reproducible measurement harness, used by every later experiment</td></tr>
<tr><td>Every week</td><td>Write in the open research question boxes; they collect on the Research notes page</td></tr>
<tr><td>19</td><td>First fairness measurements under heterogeneous latency</td></tr>
<tr><td>24</td><td>Survey of open problems in distributed game simulation</td></tr>
<tr><td>32</td><td>Literature search redone; research question fixed</td></tr>
<tr><td>33</td><td>Evaluation plan, pilot results, threats to validity</td></tr>
<tr><td>34</td><td>Paper draft, public artifact and talk</td></tr>
</tbody>
</table>
