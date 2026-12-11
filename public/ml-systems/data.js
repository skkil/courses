/* Course data for the ML Serving Systems calculators: hardware defaults and presets, model presets. */
window.COURSE = {
  updated: "2026-12-11",
  /* Default machine: the entry tier below. Every calculator reads these values; a student replaces
     them with their own measurements from Week 4. */
  hwDefaults: { gpuBW: 272, gpuF: 45, cpuBW: 89.6, cpuF: 1.0, pcie: 12, vram: 8, ram: 32 },
  hwMeta: {
    gpuBW: ["Accelerator memory bandwidth", "GB/s", "datasheet peak"],
    gpuF: ["Accelerator effective FP16/BF16 throughput", "TFLOPS", "estimate"],
    cpuBW: ["CPU DRAM bandwidth", "GB/s", "theoretical"],
    cpuF: ["CPU effective throughput (SIMD)", "TFLOPS", "estimate"],
    pcie: ["Host-to-accelerator transfer", "GB/s", "estimate"],
    vram: ["Accelerator memory", "GB", "datasheet"],
    ram: ["System memory", "GB", "typical"]
  },
  /* Typical machines. Sources and assumptions are on the Hardware page. */
  hwPresets: [
    { name: "Entry: 8 GB consumer GPU", values: { gpuBW: 272, gpuF: 45, cpuBW: 89.6, cpuF: 1.0, pcie: 12, vram: 8, ram: 32 } },
    { name: "Workstation: 24 GB GPU", values: { gpuBW: 1008, gpuF: 150, cpuBW: 89.6, cpuF: 1.5, pcie: 25, vram: 24, ram: 64 } },
    { name: "Apple Silicon: unified memory", values: { gpuBW: 273, gpuF: 9, cpuBW: 273, cpuF: 1.0, pcie: 273, vram: 48, ram: 64 } },
    { name: "Cloud: H100 SXM 80 GB", values: { gpuBW: 3350, gpuF: 700, cpuBW: 300, cpuF: 3.0, pcie: 50, vram: 80, ram: 1024 } }
  ],
  /* Architecture presets (from each model's config.json). */
  models: {
    llama8b: { name: "Llama-3.1-8B", L: 32, d: 4096, h: 32, kvh: 8, hd: 128, ffn: 14336, vocab: 128256, tied: false },
    qwen8b: { name: "Qwen3-8B", L: 36, d: 4096, h: 32, kvh: 8, hd: 128, ffn: 12288, vocab: 151936, tied: false },
    qwen30a3: { name: "Qwen3-30B-A3B (MoE)", L: 48, d: 2048, h: 32, kvh: 4, hd: 128, E: 128, k: 8, effn: 768, vocab: 151936, tied: false },
    llama1b: { name: "Llama-3.2-1B", L: 16, d: 2048, h: 32, kvh: 8, hd: 64, ffn: 8192, vocab: 128256, tied: true }
  },
  /* Effective bits per weight, from bartowski GGUF file sizes of Llama-3.1-8B (size*8/params). */
  quants: [
    ["F16", 16], ["Q8_0", 8.51], ["Q6_K", 6.58], ["Q4_K_M", 4.90], ["Q3_K_M", 4.00], ["Q2_K", 3.17]
  ],
  kvTypes: [["f16", 2], ["q8_0", 1.0625], ["q4_0", 0.5625]]
};
