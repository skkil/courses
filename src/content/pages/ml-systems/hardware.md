---
course: "ml-systems"
title: "내 하드웨어"
tab: "내 하드웨어"
order: 3
summary: "ThinkPad P16 Gen 2 (i9-13950HX, RTX 1000 Ada Laptop 6GB, 64GB DDR5) 기준 기본값입니다. 3주차 Lab에서 측정한 값으로 바꾸면 강의의 모든 계산기가 내 기계 기준이 됩니다."
scripts: true
---

<div class="pan"><div id="hw-root"></div></div>

<div class="w" data-w="hwsummary"></div>

## 기본값의 근거

<table class="tbl"><thead><tr><th>항목</th><th>값</th><th>근거</th></tr></thead><tbody>
<tr><td>GPU 대역폭</td><td class="n">192 GB/s</td><td>RTX 1000 Ada Laptop: GDDR6 6GB, 96-bit, 16 Gbps. <a href="https://www.notebookcheck.net/Nvidia-RTX-1000-Ada-Generation-Laptop-GPU-Benchmarks-and-Specs.808670.0.html">Notebookcheck 사양</a></td></tr>
<tr><td>GPU 연산</td><td class="n">≈ 40 TFLOPS</td><td>엔비디아 표기 FP32 최대 12.1 TFLOPS, INT8 193 TOPS(희소). FP16 tensor 실효치는 노트북 전력 설정에 따라 크게 달라 추정으로 둡니다.</td></tr>
<tr><td>CPU DRAM 대역폭</td><td class="n">64 GB/s</td><td>Lenovo PSREF: 모듈 2개 구성은 DDR5-4000으로 동작. 2채널 × 8 B × 4000 MT/s = 64 GB/s 이론값. <a href="https://psref.lenovo.com/syspool/Sys/PDF/ThinkPad/ThinkPad_P16_Gen_2/ThinkPad_P16_Gen_2_Spec.html">PSREF</a>. 실제 속도는 <code>sudo dmidecode -t memory</code>의 Configured Memory Speed로 확인.</td></tr>
<tr><td>CPU 연산</td><td class="n">≈ 1 TFLOPS</td><td>P코어 8개 × AVX2 FMA 2개 × 8 lane × 2 FLOP × 클럭 + E코어 16개. 전력 제한 때문에 실효치는 측정이 필요합니다.</td></tr>
<tr><td>PCIe</td><td class="n">≈ 25 GB/s</td><td>칩은 PCIe 4.0 x16 지원(이론 약 32 GB/s 단방향). 노트북 배선이 x8이면 절반. <code>nvidia-smi -q</code>의 Link Width로 확인.</td></tr>
</tbody></table>

값은 이 브라우저에만 저장됩니다. 다른 기계(맥, 클라우드 GPU)를 다룰 때는 값을 바꿔 계산하고, 측정값은 프로젝트 A의 `notes/machines.md`에 남겨 두세요.
