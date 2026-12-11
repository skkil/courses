/* Course data: hardware defaults, model presets, syllabus. Rendered by app.js. */
window.COURSE = {
  updated: "2026-12-11",
  /* Your laptop (ThinkPad P16 Gen 2). spec = from vendor pages, est = estimate to replace with Lab 3 measurements. */
  hwDefaults: {
    gpuBW: 192,   // GB/s  RTX 1000 Ada Laptop, GDDR6 96-bit 16 Gbps (spec)
    gpuF: 40,     // TFLOPS effective FP16 tensor (est)
    cpuBW: 64,    // GB/s  DDR5-4000 x 2 channels, theoretical (Lenovo PSREF: 2-DIMM configs run at 4000)
    cpuF: 1.0,    // TFLOPS FP32 AVX2, all cores (est)
    pcie: 25,     // GB/s  PCIe 4.0 x16 practical H2D (est; x8 link would be ~12)
    vram: 6,      // GB
    ram: 64       // GB
  },
  hwMeta: {
    gpuBW: ["GPU 메모리 대역폭", "GB/s", "스펙"],
    gpuF: ["GPU 실효 FP16 연산", "TFLOPS", "추정"],
    cpuBW: ["CPU DRAM 대역폭", "GB/s", "이론값"],
    cpuF: ["CPU 실효 연산 (AVX2)", "TFLOPS", "추정"],
    pcie: ["PCIe 호스트→GPU", "GB/s", "추정"],
    vram: ["VRAM", "GB", "스펙"],
    ram: ["시스템 RAM", "GB", "스펙"]
  },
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
