---
course: "ml-systems"
title: "Hardware"
tab: "Hardware"
order: 3
summary: "What you need to take this course, typical machines at four price points, and the numbers every calculator in the lectures uses. Pick a preset or enter your own measurements."
scripts: true
---

Every calculator in this course (rooflines, decode ceilings, KV-cache budgets, offloading) reads seven numbers that describe a machine. Pick the preset closest to yours, then replace the values with your own measurements from the Week 4 lab. Values are saved in this browser only.

<div class="pan"><div id="hw-root"></div></div>

<div class="w" data-w="hwsummary"></div>

## What you need

<table class="tbl"><thead><tr><th>Part of the course</th><th>Minimum</th><th>Comfortable</th></tr></thead><tbody>
<tr><td>Foundations, CPU work, Project A core labs (Weeks 1–6, 11–15)</td><td>Any x86-64 or ARM64 Linux or macOS machine with 16 GB RAM</td><td>32 GB RAM or more, so that 8B-parameter models fit in memory</td></tr>
<tr><td>CUDA, Triton and engine labs (Weeks 16–23)</td><td>One NVIDIA GPU with 8 GB memory and a recent driver</td><td>A 16–24 GB GPU, or rented cloud GPU hours</td></tr>
<tr><td>Production platform, Project B (Weeks 7–10, 24, 28–29, 36)</td><td>Docker and a local Kubernetes (kind or k3d); a small model on CPU is enough</td><td>One GPU node, or a small managed Kubernetes cluster</td></tr>
<tr><td>Multi-GPU and cluster topics (Weeks 25–27)</td><td>Simulators and models; no cluster needed</td><td>A few hours on a rented multi-GPU node</td></tr>
<tr><td>On-device inference (Week 34)</td><td>Any laptop</td><td>An Apple Silicon Mac, an Android phone or an iPhone</td></tr>
<tr><td>Research (Weeks 37–41)</td><td>Simulation with calibrated models</td><td>A budget for cloud GPU time agreed with your advisor or team</td></tr>
</tbody></table>

Labs state their requirements at the top. When a lab needs more than you have, it gives a simulation or a smaller model as an alternative, so the course can be completed with the minimum column.

## The presets and where their numbers come from

Peak numbers from datasheets are ceilings, not what you will measure. Sustained bandwidth is usually 70–90% of peak, and effective tensor throughput depends on data type, matrix shape, clocks and power limits. The "effective FP16/BF16" values below are deliberately rounded estimates for calculators; Week 4 shows how to measure your own.

<table class="tbl"><thead><tr><th>Preset</th><th>Memory bandwidth</th><th>Basis</th></tr></thead><tbody>
<tr><td>Entry: 8 GB consumer GPU (for example GeForce RTX 4060)</td><td class="n">272 GB/s</td><td>8 GB GDDR6 on a 128-bit interface per <a href="https://www.nvidia.com/en-us/geforce/graphics-cards/40-series/rtx-4060-4060ti/">NVIDIA's product page</a>. Bandwidth derived as 128 bit ÷ 8 × 17 Gbps, assuming 17 Gbps memory. Host link assumed PCIe 4.0 x8, about 12 GB/s in practice. CPU: dual-channel DDR5-5600, 2 × 8 B × 5600 MT/s = 89.6 GB/s.</td></tr>
<tr><td>Workstation: 24 GB GPU (for example GeForce RTX 4090)</td><td class="n">1008 GB/s</td><td>24 GB GDDR6X on a 384-bit interface per <a href="https://www.nvidia.com/en-us/geforce/graphics-cards/40-series/rtx-4090/">NVIDIA's product page</a>. Bandwidth derived as 384 bit ÷ 8 × 21 Gbps, assuming 21 Gbps memory. Host link PCIe 4.0 x16, about 25 GB/s in practice.</td></tr>
<tr><td>Apple Silicon: unified memory (for example M4 Pro, 64 GB)</td><td class="n">273 GB/s</td><td>273 GB/s and up to 64 GB unified memory per <a href="https://www.apple.com/newsroom/2024/10/apple-introduces-m4-pro-and-m4-max/">Apple's announcement</a> (M4 Max: up to 546 GB/s, 128 GB). CPU and GPU share one memory, so there is no host-to-device copy; the preset sets the transfer value equal to memory bandwidth. Usable GPU memory is assumed to be about three quarters of the total.</td></tr>
<tr><td>Cloud: H100 SXM 80 GB</td><td class="n">3350 GB/s</td><td>80 GB and 3.35 TB/s per <a href="https://www.nvidia.com/en-us/data-center/h100/">NVIDIA's H100 page</a>, which lists 1,979 BF16 TFLOPS with sparsity (about half without). The preset uses 700 TFLOPS as an effective dense value. PCIe Gen5: 128 GB/s listed (both directions), about 50 GB/s one way in practice. Host CPU numbers are typical of a dual-socket server and vary by instance type.</td></tr>
</tbody></table>

## Measure your own

The Week 4 lab turns these guesses into measurements:

- **Accelerator bandwidth:** a device-to-device copy or a streaming kernel, reported as GB/s.
- **Effective tensor throughput:** a large BF16 or FP16 matrix multiply, reported as TFLOPS.
- **CPU DRAM bandwidth:** a STREAM-style triad across all cores.
- **Host-to-device transfer:** pinned-memory copies, for example with `nvbandwidth` or a short CUDA program.
- **Memory sizes:** `nvidia-smi` for the GPU, `free -g` for the host.

Record each number with the machine state that produced it (driver, clocks, power mode, other load) in Project A's `notes/machines.md`.
