---
course: "ml-systems"
title: "Research track"
tab: "Research"
order: 2
summary: "The goal is one method that makes cloud inference cheaper, with reproducible results. This page collects the landscape as checked so far, two candidate directions, and the tools and data to use."
---

<div class="callout"><p style="margin:0"><b>About this page.</b> Each paper below was checked against its abstract page in December 2026. The field changes within months, so before choosing a direction in Week 37 you repeat the search; Week 37 explains how.</p></div>

## Where the money goes

Cloud inference cost is mostly accelerator time. There are three ways to reduce it.

1. **Make each accelerator do more work:** batching, quantisation, kernels, decoding acceleration. These are Parts III and IV, and the most crowded area.
2. **Leave fewer accelerators idle:** traffic swings within a day and between models, and capacity sized for the peak sits idle in the troughs. This is Part V.
3. **Move work to cheaper resources:** older GPUs, spot instances, CPUs, edge devices. Meeting the same quality target on cheaper resources is a placement problem.

The course's two candidate directions sit between the second and third.

## The landscape

<table class="tbl">
<thead><tr><th>Area</th><th>State</th><th>Representative work</th></tr></thead>
<tbody>
<tr><td>KV-aware routing, prefill/decode disaggregation</td><td>Crowded</td><td>Mooncake (FAST '25), llm-d, NVIDIA Dynamo</td></tr>
<tr><td>Multi-LoRA serving, model multiplexing</td><td>Crowded</td><td>S-LoRA, dLoRA (OSDI '24)</td></tr>
<tr><td>Cold starts, serverless inference</td><td>Active</td><td>ServerlessLLM (OSDI '24)</td></tr>
<tr><td>Heterogeneous and spot GPU placement</td><td>Active</td><td><a href="https://arxiv.org/abs/2404.14527">Mélange</a>, <a href="https://arxiv.org/abs/2311.15566">SpotServe</a></td></tr>
<tr><td>Online and offline co-serving within one GPU</td><td>Largely solved</td><td><a href="https://arxiv.org/abs/2410.01228">ConServe</a>, <a href="https://arxiv.org/abs/2504.03651">Echo</a>, <a href="https://arxiv.org/abs/2604.07874">Valve</a> (8,054 production GPUs, 34.6% higher utilisation, about 2,170 GPUs saved)</td></tr>
<tr><td>Sharing a GPU between deadline-bound and best-effort work</td><td>Active, with gaps</td><td><a href="https://www.usenix.org/conference/osdi25/presentation/shen-weihang">XSched (OSDI '25)</a>, <a href="https://www.pdl.cmu.edu/PDL-FTP/BigLearning/lithos_sosp25_abs.shtml">LithOS (SOSP '25)</a>, <a href="https://arxiv.org/abs/2611.25091">Berth</a>, <a href="https://arxiv.org/abs/2611.01067">Ripple</a></td></tr>
<tr><td>Serving VLA and robot policies</td><td>Just starting</td><td><a href="https://arxiv.org/abs/2506.07339">Real-Time Chunking</a>, <a href="https://arxiv.org/abs/2512.01031">VLASH</a>, <a href="https://arxiv.org/abs/2609.12075">Robion</a></td></tr>
</tbody>
</table>

## Direction A · GPU sharing that knows how much delay a job tolerates

**Observation.** A robot policy that emits actions in chunks keeps executing the current chunk even if the next one arrives a little late. Real-Time Chunking and related work make the policy tolerate that delay. GPU-sharing schedulers such as XSched, LithOS and Berth, however, treat a deadline job as "as fast as possible".

**Question.** If the scheduler knew a policy's delay tolerance and guaranteed only that much, how much more LLM batch or offline work could share the same GPU, without raising the deadline-miss rate?

**Setup.** One GPU, a small VLA or a synthetic load with the same compute shape, and a batch job on llama.cpp or vLLM. The Week 23 lab is the starting point, and Weeks 32–33 add real-time theory and VLA serving.

**Risk.** Ripple and Robion are close. A contribution has to cover what they do not, for example tolerances that change with the situation.

## Direction B · Harvesting idle capacity across a fleet

**Observation.** Slipping offline work between online requests inside one GPU already runs in production (Valve). Deciding **which instance gets offline work, and when**, remains a fleet-level problem. Grouping jobs that share a prefix raises cache reuse, and predicting traffic troughs lets offline work use GPUs that an autoscaler would otherwise release.

**Question.** How many more GPUs does offline-work placement save when it considers prefix affinity, diurnal traffic and autoscaling decisions together, compared with filling each instance independently, while keeping the online SLO?

**Setup.** Calibrate a serving simulator with your own measurements and replay public production traces. No cluster is needed, and the result comes out in GPUs saved. Weeks 30, 31 and 38 are the starting points.

**Risk.** Simulation alone is weak evidence. The core placement policy should run at least once on two or three real engine instances, which means renting cloud GPUs for a short time.

<div class="lens"><h4>Current lean</h4><p style="margin:0">Direction B connects most directly to making cloud inference cheaper. Direction A can be carried to the end on a single GPU. The decision is made in Week 37, after rereading your research notes from the top.</p></div>

## Tools and data

<ul class="reads">
<li><span class="tag">Simulator</span><a href="https://github.com/microsoft/vidur">Vidur</a>: an LLM serving simulator that is calibrated with a small set of operator measurements.</li>
<li><span class="tag">Simulator</span><a href="https://arxiv.org/abs/2605.21312">Frontier</a>: a recent simulator that also covers disaggregated serving and MoE.</li>
<li><span class="tag">Trace</span><a href="https://github.com/Azure/AzurePublicDataset">Azure Public Dataset</a>: Azure LLM inference traces with arrival times and input and output token counts.</li>
<li><span class="tag">Trace</span><a href="https://github.com/HPMLL/BurstGPT">BurstGPT</a>: an LLM service trace spanning months.</li>
<li><span class="tag">Trace</span><a href="https://arxiv.org/abs/2608.13573">A Year in LLM Serving</a>: a year of traces from a public inference platform, with analysis.</li>
</ul>

## Milestones

<table class="tbl"><thead><tr><th>When</th><th>What</th></tr></thead><tbody>
<tr><td>Week 0</td><td>Write down problems you have met in practice in your research notes</td></tr>
<tr><td>Every week</td><td>Fill in the open problems: hypotheses, observations, experiments you would like to run</td></tr>
<tr><td>Week 23</td><td>GPU-sharing experiment: the first measurement for Direction A</td></tr>
<tr><td>Week 30</td><td>Cost model and trace analysis: the first measurement for Direction B</td></tr>
<tr><td>Week 31</td><td>Batch and rollout work as idle-capacity filler</td></tr>
<tr><td>Week 37</td><td>Choose a direction, repeat the related-work search, write the question in one sentence</td></tr>
<tr><td>Weeks 38–40</td><td>Simulators and traces, prototype, evaluation</td></tr>
<tr><td>Week 41</td><td>Workshop paper draft and public repository</td></tr>
</tbody></table>
