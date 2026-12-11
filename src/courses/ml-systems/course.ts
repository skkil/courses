import type { Course } from "../types";

const course: Course = {
  slug: "ml-systems",
  code: "MLSYS 600",
  title: "ML Serving Systems: From First Principles to the Research Frontier",
  en: "How models turn into tokens, actions and bills, and how to make that cheaper",
  tagline:
    "From how a neural network computes a token to the research that makes cloud inference cheaper: kernels, engines, production services, fleets, real-time and edge serving.",
  description:
    "A graduate-depth course on machine-learning serving systems for engineers who want to work at the level of a frontier lab's inference team. It starts from the arithmetic of a single forward pass and climbs through hardware, kernels, compilers, serving engines, production platforms, clusters and cloud economics, real-time and on-device inference, and ends with a research project on reducing the cost of serving. Every week pairs a deep lecture with a lab on one of two long-running projects, a problem set, open research questions and an annotated reading list.",
  level: "Starts at upper-level undergraduate; ends at PhD research level",
  language: "English",
  status: "active",
  prerequisites: [
    "Programming fluency in one systems or backend language (C, C++, Go, Rust or Java) and in Python.",
    "Linux command line, git, and building C/C++ projects with CMake or make.",
    "Undergraduate linear algebra (matrix products) and basic probability. Calculus helps for Week 1; the lecture reviews what it needs.",
    "An introductory computer-architecture or operating-systems course helps but is not required; Weeks 4, 11 and 12 rebuild what this course needs.",
    "Hardware: see the Hardware tab. Everything core runs on a machine with one consumer NVIDIA GPU (8 GB or more); multi-node topics use simulation and optional rented GPUs.",
  ],
  outcomes: [
    "Derive, for any model and accelerator, where time and memory go in prefill and decode, and predict throughput and latency within a small factor before measuring.",
    "Write and profile CPU SIMD, CUDA and Triton kernels for the operators that dominate inference, and reason about compilers that generate them.",
    "Read and modify the internals of serving engines such as vLLM, SGLang and llama.cpp: batching, scheduling, paged KV memory, prefix caching, speculative decoding.",
    "Build and operate a production AI platform: an OpenAI-compatible gateway with auth, quotas and admission control, containers and CI/CD, observability and SLOs, Kubernetes autoscaling, mobile and desktop clients.",
    "Design serving for very different requirements: LLM chat, embeddings and vision, RL rollouts, real-time robot control with VLA policies, and on-device inference.",
    "Model the cost of a serving fleet, find where capacity is wasted, and evaluate an idea with calibrated simulators, public traces and real measurements.",
    "Formulate a novel systems research question, check its novelty, build and evaluate a prototype rigorously, and write it up as a workshop paper with a reproducible artifact.",
  ],
  parts: [
    { key: "P0", title: "Orientation", en: "Week 0", blurb: "The map of the field, the two projects, the research question this course builds towards, and how to study." },
    { key: "P1", title: "Foundations", en: "Weeks 1–6", blurb: "Neural networks and transformers from scratch, the arithmetic of a token, the hardware it runs on, and the families of models a serving system must handle." },
    { key: "P2", title: "Your First Production Service", en: "Weeks 7–10", blurb: "Put a real service in front of an engine: API, gateway, packaging and deployment, observability and load testing. Project B starts here." },
    { key: "P3", title: "Single-Node Performance", en: "Weeks 11–18", blurb: "CPU microarchitecture and SIMD, threads and the OS, quantization, offloading, mixture-of-experts, CUDA and Triton kernels, and ML compilers." },
    { key: "P4", title: "Inside the Serving Engine", en: "Weeks 19–23", blurb: "Batching and scheduling, KV-cache memory management, decoding acceleration, long context, and GPU sharing and preemption." },
    { key: "P5", title: "Clusters and the Cloud", en: "Weeks 24–31", blurb: "Distributed systems, model parallelism and collectives, datacenter networking, disaggregated serving, fleet routing, Kubernetes and autoscaling, cost engineering, and inference for training." },
    { key: "P6", title: "Real-Time, Robotics and Edge", en: "Weeks 32–35", blurb: "Deadlines and real-time scheduling, serving VLA robot policies, on-device inference on Apple and Android hardware, and reliability, security and multi-tenancy." },
    { key: "P7", title: "Production Capstone", en: "Week 36", blurb: "Finish Project B as a service you could hand to an on-call team." },
    { key: "P8", title: "Research", en: "Weeks 37–41", blurb: "Turn the open problems into one research question, check novelty, build simulators and a prototype, evaluate rigorously and write the paper." },
  ],
  projects: [
    {
      key: "A",
      name: "Project A · Testbed",
      en: "Measurement and experimentation codebase",
      blurb:
        "A measurement and experimentation codebase that starts by building llama.cpp from source. Each week adds an instrument, a kernel or a scheduler experiment; later it calibrates serving simulators and hosts the research prototype. The rule: change one variable at a time and record the machine state with every number.",
      milestones: [
        { week: 2, text: "Build llama.cpp from source and generate the first tokens" },
        { week: 3, text: "Measure decode and prefill against their roofline ceilings" },
        { week: 4, text: "Microbenchmark memory, cache and PCIe bandwidth into a hardware profile" },
        { week: 11, text: "Write a SIMD quantized GEMV kernel and compare it with ggml" },
        { week: 16, text: "Write CUDA GEMV kernels that approach the memory-bandwidth limit" },
        { week: 23, text: "Co-locate a deadline job and a batch job on one GPU and measure interference" },
        { week: 38, text: "Calibrate a serving simulator with real measurements" },
      ],
    },
    {
      key: "B",
      name: "Project B · Serving Platform",
      en: "A production AI platform and the application on top of it",
      blurb:
        "Nobody deploys a hand-built engine binary to production. Project B is a multi-model platform (LLM, embedding and vision models) behind an OpenAI-compatible API, plus a real application on top: document search and question answering. It grows a Go gateway with auth, quotas and admission control, containers and CI/CD, metrics and traces, Kubernetes autoscaling, and native macOS, iOS and Android clients.",
      milestones: [
        { week: 7, text: "Stand up a model server and define the API contract" },
        { week: 8, text: "A gateway with auth, token quotas, queues and cancellation" },
        { week: 9, text: "Container images, model artifacts and CI/CD" },
        { week: 10, text: "Dashboards, traces and a load test that finds the knee" },
        { week: 29, text: "Run on Kubernetes and scale with load" },
        { week: 34, text: "Connect desktop and mobile clients and on-device models" },
        { week: 36, text: "Canary releases, failure drills and a cost dashboard" },
      ],
    },
    {
      key: "R",
      name: "Research Track",
      en: "From open problems to a paper",
      blurb:
        "Every lecture leaves open problems. Your notes on them become one research question about making inference cheaper or more predictable. Two candidate directions are developed along the way: harvesting idle capacity across a serving fleet, and GPU sharing that understands how much delay a real-time job can tolerate. You choose in Week 37.",
      milestones: [
        { week: 0, text: "The research landscape and two candidate directions" },
        { week: 23, text: "First data on GPU sharing and interference" },
        { week: 30, text: "Fleet cost model and trace analysis" },
        { week: 37, text: "Commit to a question and re-check novelty" },
        { week: 41, text: "Workshop paper draft and public artifact" },
      ],
    },
  ],
  resources: [
    { title: "CMU 15-779 Advanced Topics in ML Systems (LLM Edition)", href: "https://www.cs.cmu.edu/~zhihaoj2/15-779/", kind: "course", note: "Graduate LLM-systems course; strong slides and paper lists." },
    { title: "CMU 11-868 LLM Systems", href: "https://llmsystem.github.io/llmsystem2026spring", kind: "course", note: "Mixed undergraduate and graduate course with practical assignments." },
    { title: "Stanford CS336 Language Modeling from Scratch", href: "https://cs336.stanford.edu/spring2025", kind: "course", note: "Build a model end to end; the systems and inference lectures are excellent." },
    { title: "How to Scale Your Model", href: "https://jax-ml.github.io/scaling-book/roofline/", kind: "book", note: "The clearest free text on rooflines, sharding and inference at scale." },
    { title: "Computer Systems: A Programmer's Perspective", href: "https://csapp.cs.cmu.edu/", kind: "book", note: "Memory hierarchy, linking and concurrency underneath everything here." },
    { title: "BentoML LLM Inference Handbook", href: "https://bentoml.com/llm", kind: "book", note: "Practitioner vocabulary and metrics for LLM serving." },
    { title: "Modal GPU Glossary", href: "https://modal.com/gpu-glossary", kind: "docs", note: "Look up any GPU term here first." },
    { title: "Inside vLLM (Aleksa Gordić)", href: "https://www.aleksagordic.com/blog/vllm", kind: "blog", note: "The architecture of a modern serving engine in one long post." },
    { title: "GPU MODE", href: "https://www.youtube.com/@GPUMODE", kind: "video", note: "Talks on CUDA, Triton and inference engines by the people who write them." },
    { title: "llama.cpp", href: "https://github.com/ggml-org/llama.cpp", kind: "tool", note: "Starting point of Project A." },
    { title: "Vidur, an LLM serving simulator", href: "https://github.com/microsoft/vidur", kind: "tool", note: "Experiment with scheduling and placement without a cluster." },
    { title: "Azure Public Dataset (LLM inference traces)", href: "https://github.com/Azure/AzurePublicDataset", kind: "tool", note: "Real arrival patterns and token lengths for evaluation." },
  ],
  scripts: ["data.js", "widgets.js"],
  extraPages: [
    { slug: "hardware", label: "Hardware" },
    { slug: "notes", label: "Research notes" },
  ],
};

export default course;
