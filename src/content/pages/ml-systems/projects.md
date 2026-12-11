---
course: "ml-systems"
title: "Projects"
tab: "Projects"
order: 1
summary: "This course grows two projects from the first week to the last. Each week's lab adds a piece to one of them, and the research track connects the two."
---

## At a glance

<table class="tbl"><thead><tr><th></th><th>Project A · Testbed</th><th>Project B · Serving platform</th></tr></thead><tbody>
<tr><td>Purpose</td><td>Understand and measure performance</td><td>Operate a service that real users depend on</td></tr>
<tr><td>Repository</td><td><code>mlsys-testbed</code></td><td><code>serving-platform</code></td></tr>
<tr><td>Main languages</td><td>C/C++, CUDA, Triton, Python for analysis</td><td>Go for the gateway, Python for model servers, Swift and Kotlin for clients</td></tr>
<tr><td>What good looks like</td><td>Numbers reproduce, and their explanation agrees with hardware limits</td><td>Deployment is automatic, and the service behaves predictably under overload and failure</td></tr>
<tr><td>Role in research</td><td>Where hypotheses are measured</td><td>Where hypotheses come from</td></tr>
</tbody></table>

## Project A · Testbed

It starts by building llama.cpp from source on your own machine. Two rules hold throughout: change one variable at a time, and attach a record of the machine state to every number.

```text
mlsys-testbed/
  env/          capture.sh: records machine state with every measurement
  bench/        bandwidth, GEMV, kernel and scheduler experiments
  analysis/     scripts that turn results into plots and tables
  results/      results by date, each with its environment record
  notes/        machines.md, a copy of your research notes
  third_party/  llama.cpp and others, pinned to a commit
```

<table class="tbl"><thead><tr><th>Week</th><th>Milestone</th></tr></thead><tbody>
<tr><td>1</td><td>A micro autodiff engine and FLOP and byte counts for a forward pass</td></tr>
<tr><td>2</td><td>Build llama.cpp, generate first tokens, record a llama-bench baseline</td></tr>
<tr><td>3</td><td>Compare predicted tokens per second with measurements on a roofline</td></tr>
<tr><td>4</td><td>Measure accelerator, CPU and host-transfer bandwidth; replace the Hardware page values</td></tr>
<tr><td>11</td><td>A SIMD quantised GEMV kernel and its efficiency against memory bandwidth</td></tr>
<tr><td>16</td><td>CUDA GEMV kernels compared on the same scale</td></tr>
<tr><td>17–18</td><td>Triton attention kernels; torch.compile and CUDA graphs</td></tr>
<tr><td>19–23</td><td>Scheduler, KV-cache, speculation and long-context experiments in a real engine; GPU-sharing experiment with a deadline job and a batch job</td></tr>
<tr><td>38</td><td>Calibrate a serving simulator and replay traces</td></tr>
</tbody></table>

## Project B · Serving platform

Nobody deploys a hand-built engine binary straight to production. Project B is an AI service of the kind a company would actually run: several models behind one OpenAI-compatible API, and a real application on top of it.

<div class="flow">
<div><b>Clients</b><small>Web, macOS, iOS, Android</small></div>
<div><b>Gateway (Go)</b><small>Auth, quotas, queues, routing, streaming</small></div>
<div><b>Model servers</b><small>vLLM, llama.cpp, embedding and vision servers</small></div>
<div><b>Infrastructure</b><small>Containers, CI/CD, Kubernetes, autoscaling</small></div>
<div class="hot"><b>Observability</b><small>Metrics, traces, logs, cost</small></div>
</div>

```text
serving-platform/
  gateway/       Go: OpenAI-compatible API, auth and quotas, admission control, routing
  models/        model server configuration and containers (LLM, embedding, vision)
  app/           the application on the platform: document search and question answering
  clients/       web, macOS and iOS (Swift), Android (Kotlin)
  deploy/        Docker Compose, Helm charts, autoscaling configuration
  observability/ dashboards, alerts, load-test scenarios
  .github/       CI: tests, image builds, deployment
```

<table class="tbl"><thead><tr><th>Week</th><th>Milestone</th></tr></thead><tbody>
<tr><td>7</td><td>Stand up one model server and define the API contract</td></tr>
<tr><td>8</td><td>Gateway: streaming, auth, quotas, admission control</td></tr>
<tr><td>9</td><td>Containers and CI/CD; deploy with one command</td></tr>
<tr><td>10</td><td>Metrics, traces and logs; a load test that finds the limit</td></tr>
<tr><td>24</td><td>Replicas, failure injection, retries and timeouts</td></tr>
<tr><td>28</td><td>Cache-aware routing and multi-LoRA serving</td></tr>
<tr><td>29</td><td>Kubernetes, autoscaling, shorter cold starts</td></tr>
<tr><td>34</td><td>macOS, iOS and Android clients and on-device models</td></tr>
<tr><td>35–36</td><td>Failure drills, security review, cost dashboard, runbooks</td></tr>
</tbody></table>

<div class="lens"><h4>Why two projects</h4><p style="margin:0">A testbed has to be simple and controlled; a service has to be robust and automated. Mixing them makes experiments noisy and fills the service with experiment code. Instead, Project B's operating metrics (queue length, GPU utilisation, cost per request) become Project A's experimental questions.</p></div>

## Research track

Observations from both projects become research questions. The candidate directions and milestones are on the [Research](../research/) page.
