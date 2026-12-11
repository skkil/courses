{
const C = window.COURSE;
const W = window.W = {};
const esc = s => String(s).replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
W.hw = () => Object.assign({}, C.hwDefaults, (window.STORE && window.STORE.get("hw", null)) || {});

/* ---------- formatting ---------- */
const f1 = x => x >= 100 ? Math.round(x).toLocaleString() : x >= 10 ? x.toFixed(1) : x.toFixed(2);
const fB = b => b >= 1e9 ? f1(b / 1e9) + " GB" : b >= 1e6 ? f1(b / 1e6) + " MB" : b >= 1e3 ? f1(b / 1e3) + " KB" : Math.round(b) + " B";
const fGiB = b => f1(b / 2 ** 30) + " GiB";
const fT = s => s >= 1 ? f1(s) + " s" : s >= 1e-3 ? f1(s * 1e3) + " ms" : f1(s * 1e6) + " µs";
const fP = p => p >= 1e9 ? f1(p / 1e9) + "B" : f1(p / 1e6) + "M";

/* ---------- model arithmetic ---------- */
function arch(m) {
  const attn = m.d * (m.h * m.hd) + 2 * m.d * (m.kvh * m.hd) + (m.h * m.hd) * m.d;
  const emb = m.vocab * m.d;
  let ffT, ffA, expert = 0;
  if (m.E) { expert = 3 * m.d * m.effn; ffT = m.d * m.E + m.E * expert; ffA = m.d * m.E + m.k * expert; }
  else { ffT = ffA = 3 * m.d * m.ffn; }
  return {
    attn, emb, expert, ffT, ffA,
    total: m.L * (attn + ffT) + emb * (m.tied ? 1 : 2),
    active: m.L * (attn + ffA) + emb,               // params touched per token (lm_head counted, embedding lookup is one row)
    kvTok: b => 2 * m.L * m.kvh * m.hd * b,           // bytes of KV per token
    distinct: B => m.E ? m.E * (1 - Math.pow(1 - m.k / m.E, B)) : 0,
    readParams: B => m.E ? m.L * (attn + m.d * m.E + (m.E * (1 - Math.pow(1 - m.k / m.E, B))) * expert) + emb : m.L * (attn + ffA) + emb
  };
}
W.arch = arch;

/* ---------- small DOM helpers ---------- */
const opt = (o, sel) => Object.entries(o).map(([k, v]) => `<option value="${k}"${k === sel ? " selected" : ""}>${esc(v)}</option>`).join("");
const modelOpts = sel => opt(Object.fromEntries(Object.entries(C.models).map(([k, m]) => [k, m.name])), sel);
const quantOpts = sel => C.quants.map(([n, b]) => `<option value="${b}"${n === sel ? " selected" : ""}>${n} (${b} bit)</option>`).join("");
function svgFig(el, draw) {
  const s = el.querySelector("svg");
  const redraw = () => draw(s, s.clientWidth, s.clientHeight);
  if (window.ResizeObserver) new ResizeObserver(redraw).observe(s);
  else window.addEventListener("resize", redraw);
  return () => draw(s, s.clientWidth, s.clientHeight);
}
const logs = (lo, hi, a, b) => v => a + (Math.log10(v) - Math.log10(lo)) / (Math.log10(hi) - Math.log10(lo)) * (b - a);
const sup = n => String(n).replace(/[-0-9]/g, c => "⁻⁰¹²³⁴⁵⁶⁷⁸⁹"["-0123456789".indexOf(c)]);

/* ---------- hardware summary ---------- */
W.hwsummary = el => {
  const r = () => {
    const h = W.hw(), a = arch(C.models.llama8b), bytes = a.active * 4.9 / 8;
    el.innerHTML = `<h4>With these values</h4><div class="kv">
      <div>GPU ridge point<b>${f1(h.gpuF * 1e12 / (h.gpuBW * 1e9))} FLOP/B</b></div>
      <div>CPU ridge point<b>${f1(h.cpuF * 1e12 / (h.cpuBW * 1e9))} FLOP/B</b></div>
      <div>8B Q4_K_M decode ceiling, GPU<b>${f1(h.gpuBW * 1e9 / bytes)} tok/s</b></div>
      <div>Same model, CPU<b>${f1(h.cpuBW * 1e9 / bytes)} tok/s</b></div>
      <div>All weights over PCIe once<b>${fT(bytes / (h.pcie * 1e9))}</b></div></div>
      <p class="note">The ceiling counts only the time to read the weights once. Measured decode speed is usually 60–85% of it; Week 3 explains why.</p>`;
  };
  r(); document.addEventListener("hwchange", r);
};

/* ---------- sampler (L1) ---------- */
W.sampler = el => {
  const toks = [[" Paris", 9.1], [" a", 6.0], [" the", 5.6], [" located", 5.2], [" Lyon", 3.9], [" not", 3.5], [" known", 3.2], [" one", 3.0]];
  el.innerHTML = `<h4>Sampling the next token: temperature and top-p</h4><p class="small muted" style="margin:0">Eight candidate tokens after the prompt "The capital of France is". The logits are made up for illustration.</p>
  <div class="wgrid"><div class="ctl">
   <label>temperature <output id="tv"></output><input type="range" id="t" min="0.05" max="2" step="0.05" value="1"></label>
   <label>top-p <output id="pv"></output><input type="range" id="p" min="0.05" max="1" step="0.05" value="1"></label>
   <button id="go" type="button">Sample 20 times</button><div id="res" class="small"></div></div>
   <div><div class="bars" id="bars"></div><p class="note">Grey bars are candidates removed by top-p. As temperature approaches 0, the largest logit is always chosen (greedy).</p></div></div>`;
  const $ = id => el.querySelector("#" + id);
  let probs = [];
  const r = () => {
    const T = +$("t").value, P = +$("p").value; $("tv").textContent = T.toFixed(2); $("pv").textContent = P.toFixed(2);
    const mx = Math.max(...toks.map(t => t[1])), ex = toks.map(t => Math.exp((t[1] - mx) / T)), s = ex.reduce((a, b) => a + b, 0);
    let pr = toks.map((t, i) => ({ t: t[0], p: ex[i] / s }));
    let acc = 0; pr.forEach(o => { o.keep = acc < P; acc += o.p; });
    const ks = pr.filter(o => o.keep).reduce((a, o) => a + o.p, 0);
    probs = pr.map(o => ({ t: o.t, p: o.keep ? o.p / ks : 0, raw: o.p }));
    $("bars").innerHTML = probs.map(o => `<div class="bar"><span><code>${esc(o.t.replace(" ", "␣"))}</code></span><div class="tr"><i style="width:${(o.p || o.raw) * 100}%;${o.p ? "" : "background:var(--line)"}"></i></div><span class="v">${(o.p * 100).toFixed(1)}%</span></div>`).join("");
  };
  $("t").addEventListener("input", r); $("p").addEventListener("input", r);
  $("go").addEventListener("click", () => {
    const cnt = {};
    for (let i = 0; i < 20; i++) { let u = Math.random(), j = 0; while (j < probs.length - 1 && (u -= probs[j].p) > 0) j++; cnt[probs[j].t] = (cnt[probs[j].t] || 0) + 1; }
    $("res").innerHTML = "Result: " + Object.entries(cnt).sort((a, b) => b[1] - a[1]).map(([t, c]) => `<code>${esc(t.replace(" ", "␣"))}</code> ×${c}`).join(", ");
  });
  r();
};

/* ---------- roofline (L2) ---------- */
W.roofline = el => {
  const Bs = [1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096];
  el.innerHTML = `<h4>Roofline calculator: one step on your hardware</h4>
  <div class="wgrid"><div class="ctl">
    <label>Model<select id="m">${modelOpts("llama8b")}</select></label>
    <label>Weight quantization<select id="q">${quantOpts("Q4_K_M")}</select></label>
    <label>Device<select id="dv"><option value="gpu">GPU</option><option value="cpu">CPU</option></select></label>
    <label>Phase<select id="md"><option value="dec">decode: B requests, 1 token each</option><option value="pre">prefill: 1 request, B tokens</option></select></label>
    <label>B (tokens per step) <output id="bv"></output><input type="range" id="b" min="0" max="12" step="1" value="0"></label>
    <label>Context length per request (decode) <output id="sv"></output><input type="range" id="s" min="0" max="32768" step="512" value="1024"></label>
  </div><div>
    <div class="big" id="big"></div><div class="small muted" id="bigl"></div>
    <div class="kv" id="kv"></div>
    <div class="fig" style="min-height:280px"><svg role="img" aria-label="Roofline chart"></svg></div>
    <p class="note" id="warn"></p>
  </div></div>`;
  const $ = id => el.querySelector("#" + id);
  let st = {};
  const calc = () => {
    const h = W.hw(), m = C.models[$("m").value], a = arch(m), bpw = +$("q").value, B = Bs[+$("b").value], S = +$("s").value, dec = $("md").value === "dec", gpu = $("dv").value === "gpu";
    const F = (gpu ? h.gpuF : h.cpuF) * 1e12, BW = (gpu ? h.gpuBW : h.cpuBW) * 1e9;
    const wBytes = a.readParams(B) * bpw / 8;
    const kvB = dec ? B * S * a.kvTok(2) : 0;
    const attnF = dec ? B * 4 * m.L * m.h * m.hd * S : 2 * m.L * m.h * m.hd * B * B;
    const flops = 2 * a.active * B + attnF, bytes = wBytes + kvB;
    const tC = flops / F, tM = bytes / BW, t = Math.max(tC, tM);
    st = { h, F, BW, AI: flops / bytes, B, gpu, perf: flops / t, other: gpu ? [h.cpuF * 1e12, h.cpuBW * 1e9] : [h.gpuF * 1e12, h.gpuBW * 1e9] };
    $("bv").textContent = B; $("sv").textContent = S.toLocaleString() + " tokens";
    $("s").disabled = !dec;
    $("big").textContent = "≤ " + f1(B / t) + " tok/s";
    $("bigl").textContent = dec ? `Throughput ceiling · each request ≤ ${f1(1 / t)} tok/s (TPOT ≥ ${fT(t)})` : `Prefill throughput ceiling · ${B}-token prompt in ${fT(t)}`;
    $("kv").innerHTML = `<div>Bottleneck<b>${tM >= tC ? '<span class="badge mem">memory</span>' : '<span class="badge">compute</span>'}</b></div>
      <div>Arithmetic intensity<b>${f1(flops / bytes)} FLOP/B</b></div><div>Ridge point<b>${f1(F / BW)} FLOP/B</b></div>
      <div>Bytes read per step<b>${fB(bytes)}</b></div><div>of which KV<b>${fB(kvB)}</b></div><div>FLOPs per step<b>${f1(flops / 1e9)} G</b></div>`;
    const wt = a.total * bpw / 8;
    $("warn").textContent = gpu && wt > h.vram * 1e9 * 0.92 ? `The weights of this model (${fB(wt)}) do not fit in ${h.vram} GB of VRAM. This is the ceiling if they did fit; in practice you need the offloading of Week 14.` : "The ceiling is the larger of the time to read weights and KV once and the time for the FLOPs. Kernel efficiency, synchronization and sampling are left out.";
    redraw();
  };
  const redraw = svgFig(el, (s, Wd, Ht) => {
    if (!st.F || !Wd) return;
    const small = Wd < 520, pl = small ? 34 : 52, pr = 12, pt = 12, pb = 34;
    const xs = logs(0.1, 1e4, pl, Wd - pr), ys = logs(1e9, 1e14, Ht - pb, pt);
    const roof = (F, BW) => { const r = F / BW; const pts = [[0.1, 0.1 * BW], [r, F], [1e4, F]].map(([x, y]) => [xs(x), ys(Math.max(1e9, Math.min(1e14, y)))]); return pts.map(p => p.join(",")).join(" "); };
    let g = "";
    for (let e = -1; e <= 4; e++) { const x = xs(10 ** e); g += `<line x1="${x}" x2="${x}" y1="${pt}" y2="${Ht - pb}" stroke="var(--line)"/>${small && e % 2 ? "" : `<text x="${x}" y="${Ht - pb + 16}" text-anchor="middle">10${sup(e)}</text>`}`; }
    for (let e = 9; e <= 14; e++) { const y = ys(10 ** e); g += `<line x1="${pl}" x2="${Wd - pr}" y1="${y}" y2="${y}" stroke="var(--line)"/><text x="${pl - 6}" y="${y + 4}" text-anchor="end">10${sup(e)}</text>`; }
    g += `<polyline points="${roof(st.other[0], st.other[1])}" fill="none" stroke="var(--mut)" stroke-width="1.5" stroke-dasharray="4 4"/>`;
    g += `<polyline points="${roof(st.F, st.BW)}" fill="none" stroke="var(--ink)" stroke-width="2.5"/>`;
    const px = xs(Math.min(1e4, Math.max(0.1, st.AI))), py = ys(Math.max(1e9, st.perf));
    g += `<circle cx="${px}" cy="${py}" r="7" fill="var(--acc)"/>`;
    g += `<text x="${Wd - pr}" y="${Ht - 4}" text-anchor="end">FLOP/B →</text><text x="${pl + 4}" y="${pt + 12}">FLOP/s</text>`;
    g += `<text x="${Wd - pr}" y="${ys(st.F) - 6}" text-anchor="end">${st.gpu ? "GPU" : "CPU"} (solid)</text>`;
    s.innerHTML = g;
  });
  el.querySelectorAll("select,input").forEach(i => i.addEventListener("input", calc));
  document.addEventListener("hwchange", calc);
  calc();
};

/* ---------- ladder (L3) ---------- */
W.ladder = el => {
  const sizes = { w8: ["All weights of an 8B model, Q4_K_M", 4.92e9], l1: ["One layer of it", 4.92e9 / 32], moe: ["Weights one token reads in Qwen3-30B-A3B", 3.03e9 * 4.88 / 8], kv: ["KV cache, 16K tokens (8B, f16)", 2 * 2 ** 30], ctx: ["KV of a 4 KB prompt", 4096 * 131072 / 1000] };
  el.innerHTML = `<h4>How long it takes to move the bytes</h4><div class="wgrid"><div class="ctl">
   <label>What to move<select id="sz">${opt(Object.fromEntries(Object.entries(sizes).map(([k, v]) => [k, v[0]])), "w8")}</select></label>
   <label>Or enter GB<input type="number" id="cu" min="0" step="any" placeholder="e.g. 1.5"></label>
   <p class="note" style="margin:0">Bar length is on a log scale: each step is 10× slower. NVMe and network figures are typical assumed values.</p></div>
   <div><div class="big" id="big"></div><div class="small muted">to move it</div><div class="bars" id="bars"></div></div></div>`;
  const $ = id => el.querySelector("#" + id);
  const r = () => {
    const h = W.hw(), cu = parseFloat($("cu").value), b = cu > 0 ? cu * 1e9 : sizes[$("sz").value][1];
    $("big").textContent = fB(b);
    const tiers = [["GPU VRAM", h.gpuBW], ["CPU DRAM", h.cpuBW], ["PCIe (CPU→GPU)", h.pcie], ["NVMe SSD (assumed 7 GB/s)", 7], ["10GbE network", 1.25], ["Wi-Fi 6, effective (assumed)", 0.08], ["1GbE network", 0.118]].map(([n, bw]) => [n, b / (bw * 1e9)]).sort((x, y) => x[1] - y[1]);
    const lo = Math.log10(tiers[0][1]) - 0.3, hi = Math.log10(tiers[tiers.length - 1][1]);
    $("bars").innerHTML = tiers.map(([n, t]) => `<div class="bar"><span>${n}</span><div class="tr"><i style="width:${Math.max(4, (Math.log10(t) - lo) / (hi - lo) * 100)}%"></i></div><span class="v">${fT(t)}</span></div>`).join("");
  };
  el.querySelectorAll("select,input").forEach(i => i.addEventListener("input", r));
  document.addEventListener("hwchange", r); r();
};

/* ---------- PCIe crossover (L3) ---------- */
W.pcie = el => {
  el.innerHTML = `<h4>A layer that lives in CPU memory: compute it there, or ship it to the GPU?</h4>
  <div class="wgrid"><div class="ctl">
   <label>Model<select id="m">${modelOpts("llama8b")}</select></label>
   <label>Weight quantization<select id="q">${quantOpts("Q4_K_M")}</select></label>
   <div class="kv" id="kv" style="margin:0"></div></div>
   <div><div class="fig" style="min-height:260px"><svg role="img" aria-label="Layer time by batch size"></svg></div>
   <p class="note">For one layer. Orange: compute on the CPU (the larger of bandwidth time and compute time). Black: send the weights over PCIe and compute on the GPU. A simple model with no overlap of transfer and compute.</p></div></div>`;
  const $ = id => el.querySelector("#" + id);
  let st;
  const calc = () => {
    const h = W.hw(), m = C.models[$("m").value], a = arch(m), bpw = +$("q").value;
    const n = a.attn + a.ffA, nAll = a.attn + a.ffT, w = B => (m.E ? a.attn + m.d * m.E + a.distinct(B) * a.expert : n) * bpw / 8;
    const tc = B => Math.max(w(B) / (h.cpuBW * 1e9), 2 * n * B / (h.cpuF * 1e12));
    const tg = B => w(B) / (h.pcie * 1e9) + Math.max(w(B) / (h.gpuBW * 1e9), 2 * n * B / (h.gpuF * 1e12));
    let cross = null; for (let B = 1; B <= 4096; B++) if (tg(B) < tc(B)) { cross = B; break; }
    st = { tc, tg, cross };
    $("kv").innerHTML = `<div>Layer weights<b>${fB(nAll * bpw / 8)}</b></div><div>B=1, CPU compute<b>${fT(tc(1))}</b></div><div>B=1, ship to GPU<b>${fT(tg(1))}</b></div><div>B where shipping wins<b>${cross ? "≥ " + cross : "none up to 4096"}</b></div>`;
    redraw();
  };
  const redraw = svgFig(el, (s, Wd, Ht) => {
    if (!st || !Wd) return;
    const pl = 52, pr = 12, pt = 12, pb = 34, Bmax = 4096;
    const all = []; for (let e = 0; e <= 12; e += 0.25) { const B = 2 ** e; all.push(st.tc(B), st.tg(B)); }
    const lo = Math.min(...all) * 0.7, hi = Math.max(...all) * 1.4;
    const xs = logs(1, Bmax, pl, Wd - pr), ys = logs(lo, hi, Ht - pb, pt);
    let g = "";
    for (const B of [1, 4, 16, 64, 256, 1024, 4096]) { const x = xs(B); g += `<line x1="${x}" x2="${x}" y1="${pt}" y2="${Ht - pb}" stroke="var(--line)"/><text x="${x}" y="${Ht - pb + 16}" text-anchor="middle">${B}</text>`; }
    for (let e = Math.ceil(Math.log10(lo)); e <= Math.log10(hi); e++) { const y = ys(10 ** e); g += `<line x1="${pl}" x2="${Wd - pr}" y1="${y}" y2="${y}" stroke="var(--line)"/><text x="${pl - 6}" y="${y + 4}" text-anchor="end">${fT(10 ** e)}</text>`; }
    const path = f => { let p = ""; for (let e = 0; e <= 12; e += 0.1) { const B = 2 ** e; p += (p ? "L" : "M") + xs(B).toFixed(1) + "," + ys(f(B)).toFixed(1); } return p; };
    g += `<path d="${path(st.tc)}" fill="none" stroke="var(--acc)" stroke-width="2.5"/><path d="${path(st.tg)}" fill="none" stroke="var(--ink)" stroke-width="2.5"/>`;
    if (st.cross) { const x = xs(st.cross); g += `<line x1="${x}" x2="${x}" y1="${pt}" y2="${Ht - pb}" stroke="var(--acc)" stroke-dasharray="3 3"/>`; }
    g += `<text x="${Wd - pr}" y="${Ht - 4}" text-anchor="end">B (tokens) →</text>`;
    s.innerHTML = g;
  });
  el.querySelectorAll("select").forEach(i => i.addEventListener("input", calc));
  document.addEventListener("hwchange", calc); calc();
};

/* ---------- anatomy (L4) ---------- */
W.anatomy = el => {
  el.innerHTML = `<h4>Bytes one decode step reads: weights vs KV</h4><div class="wgrid"><div class="ctl">
   <label>Model<select id="m">${modelOpts("llama8b")}</select></label>
   <label>Weight quantization<select id="q">${quantOpts("Q4_K_M")}</select></label>
   <label>KV data type<select id="kt">${C.kvTypes.map(([n, b]) => `<option value="${b}">${n}</option>`).join("")}</select></label>
   <label>Context length <output id="sv"></output><input type="range" id="s" min="0" max="17" step="1" value="10"></label></div>
   <div><div class="scroll"><table id="tb"></table></div>
   <div class="stk" id="stk" aria-hidden="true"></div><div class="small" id="lg"></div><p class="note" id="nt"></p></div></div>`;
  const $ = id => el.querySelector("#" + id);
  const r = () => {
    const m = C.models[$("m").value], a = arch(m), bpw = +$("q").value, kb = +$("kt").value, S = $("s").value == 0 ? 0 : 2 ** (+$("s").value);
    $("sv").textContent = S.toLocaleString() + " tokens";
    const rows = [["Attention projections (Q,K,V,O)", m.L * a.attn, m.L * a.attn], [m.E ? `Expert FFN (${m.k} of ${m.E})` : "MLP (SwiGLU)", m.L * a.ffT, m.L * a.ffA], ["Embedding + LM head", a.emb * (m.tied ? 1 : 2), a.emb]];
    const kv = S * a.kvTok(kb), wsum = rows.reduce((x, r) => x + r[2], 0) * bpw / 8;
    $("tb").innerHTML = `<thead><tr><th>Part</th><th class="n">Parameters</th><th class="n">Read per token</th></tr></thead><tbody>${rows.map(r => `<tr><td>${r[0]}</td><td class="n">${fP(r[1])}</td><td class="n">${fB(r[2] * bpw / 8)}</td></tr>`).join("")}<tr><td>KV cache reads</td><td class="n">—</td><td class="n">${fB(kv)}</td></tr><tr><th>Total</th><th class="n">${fP(a.total)}</th><th class="n">${fB(wsum + kv)}</th></tr></tbody>`;
    const tot = wsum + kv, cols = ["var(--cD)", "var(--cB)", "var(--cF)", "var(--acc)"], parts = [rows[0][2] * bpw / 8, rows[1][2] * bpw / 8, rows[2][2] * bpw / 8, kv];
    $("stk").innerHTML = parts.map((p, i) => `<i style="width:${p / tot * 100}%;background:${cols[i]}"></i>`).join("");
    $("lg").innerHTML = ["attention", m.E ? "experts" : "MLP", "LM head", "KV"].map((n, i) => `<span style="margin-right:14px"><span style="display:inline-block;width:10px;height:10px;background:${cols[i]};border-radius:2px;margin-right:5px"></span>${n} ${Math.round(parts[i] / tot * 100)}%</span>`).join("");
    const cross = wsum / a.kvTok(kb);
    $("nt").textContent = `KV per token = ${fB(a.kvTok(kb))}. Past about ${Math.round(cross).toLocaleString()} tokens of context, one request's KV reads exceed the weight reads.` + (m.E ? " An MoE reads few weights per token, so it reaches this point much sooner." : "");
  };
  el.querySelectorAll("select,input").forEach(i => i.addEventListener("input", r)); r();
};

/* ---------- MoE distinct experts (L4) ---------- */
W.moe = el => {
  el.innerHTML = `<h4>MoE under batching: how many experts wake up per layer</h4><div class="wgrid"><div class="ctl">
   <label>Concurrent decode requests B <output id="bv"></output><input type="range" id="b" min="0" max="8" value="0"></label>
   <div class="kv" id="kv" style="margin:0"></div></div>
   <div><div class="bars" id="bars"></div><p class="note">Qwen3-30B-A3B, Q4_K_M, expected value under uniform routing: 128 × (1 − (1 − 8/128)<sup>B</sup>). Real routing is skewed, so fewer experts wake up; you measure by how much in Week 15.</p></div></div>`;
  const $ = id => el.querySelector("#" + id), m = C.models.qwen30a3, a = arch(m);
  const r = () => {
    const B = 2 ** +$("b").value, d = a.distinct(B), wb = a.readParams(B) * 4.88 / 8, w1 = a.readParams(1) * 4.88 / 8;
    $("bv").textContent = B;
    $("kv").innerHTML = `<div>Experts awake per layer<b>${f1(d)} / 128</b></div><div>Weights read per step<b>${fB(wb)}</b></div><div>Bytes per request<b>${fB(wb / B)}</b></div><div>Efficiency vs B=1<b>${f1(w1 * B / wb)}×</b></div>`;
    $("bars").innerHTML = [1, 2, 4, 8, 16, 32, 64, 128, 256].map(b => `<div class="bar"><span>B = ${b}</span><div class="tr"><i style="width:${a.distinct(b) / 128 * 100}%;${b === B ? "background:var(--acc)" : ""}"></i></div><span class="v">${f1(a.distinct(b))}</span></div>`).join("");
  };
  $("b").addEventListener("input", r); r();
};

/* ---------- KV budget (L4) ---------- */
W.kvbudget = el => {
  el.innerHTML = `<h4>What fits in VRAM: the KV budget and concurrent requests</h4><div class="wgrid"><div class="ctl">
   <label>Model<select id="m">${modelOpts("llama8b")}</select></label>
   <label>Weight quantization<select id="q">${quantOpts("Q4_K_M")}</select></label>
   <label>Weights on the GPU<select id="pl"><option value="all">All</option><option value="noexp">MoE experts on CPU (attention etc. on GPU)</option><option value="half">Half of the layers</option></select></label>
   <label>KV data type<select id="kt">${C.kvTypes.map(([n, b]) => `<option value="${b}">${n}</option>`).join("")}</select></label>
   <label>Reserved for compute buffers etc. (GB) <output id="rv"></output><input type="range" id="rs" min="0.2" max="1.5" step="0.05" value="0.8"></label>
   <label>Context length per request <output id="cv"></output><input type="range" id="c" min="9" max="15" step="1" value="12"></label></div>
   <div><div class="big" id="big"></div><div class="small muted" id="bigl"></div><div class="stk" id="stk" aria-hidden="true"></div><div class="small" id="lg"></div><p class="note" id="nt"></p></div></div>`;
  const $ = id => el.querySelector("#" + id);
  const r = () => {
    const h = W.hw(), m = C.models[$("m").value], a = arch(m), bpw = +$("q").value, kb = +$("kt").value, res = +$("rs").value * 1e9, ctx = 2 ** +$("c").value, vram = h.vram * 2 ** 30;
    $("rv").textContent = (+$("rs").value).toFixed(2); $("cv").textContent = ctx.toLocaleString() + " tokens";
    const pl = $("pl").value, full = a.total * bpw / 8;
    let wg = pl === "all" ? full : pl === "half" ? full / 2 : (m.L * (a.attn + m.d * m.E) + a.emb * (m.tied ? 1 : 2)) * bpw / 8;
    if (pl === "noexp" && !m.E) wg = full;
    const kvB = Math.max(0, vram - wg - res), toks = kvB / a.kvTok(kb), reqs = Math.floor(toks / ctx);
    $("big").textContent = wg + res > vram ? "Does not fit" : `${reqs.toLocaleString()} concurrent`;
    $("bigl").textContent = wg + res > vram ? `Weights ${fB(wg)} plus the reserve exceed ${h.vram} GiB of VRAM.` : `At ${ctx.toLocaleString()} tokens per request · KV space ${fB(kvB)} ≈ ${Math.floor(toks).toLocaleString()} tokens`;
    const parts = [[Math.min(wg, vram), "weights", "var(--ink)"], [Math.min(res, Math.max(0, vram - wg)), "reserve", "var(--mut)"], [kvB, "KV", "var(--acc)"]];
    $("stk").innerHTML = parts.map(p => `<i style="width:${p[0] / vram * 100}%;background:${p[2]}"></i>`).join("");
    $("lg").innerHTML = parts.map(p => `<span style="margin-right:14px"><span style="display:inline-block;width:10px;height:10px;background:${p[2]};border-radius:2px;margin-right:5px"></span>${p[1]} ${fB(p[0])}</span>`).join("");
    $("nt").textContent = pl === "noexp" && m.E ? "With experts in CPU RAM, only attention and the LM head stay on the GPU, so KV space grows a lot. In exchange, expert compute during decode is bound by CPU bandwidth." : pl === "noexp" ? "This model is not an MoE, so this is the same as All." : pl === "half" ? "Moving half the layers to the CPU frees KV space, but the CPU half then sets decode speed." : `VRAM is taken from your hardware page (${h.vram} GiB). The reserve covers the CUDA context and compute buffers; replace it with what you measure in the Week 5 lab (compute buffer size in the llama.cpp log, and nvidia-smi).`;
  };
  el.querySelectorAll("select,input").forEach(i => i.addEventListener("input", r));
  document.addEventListener("hwchange", r); r();
};

W.mountAll = root => { for (const el of root.querySelectorAll("[data-w]")) { if (el.dataset.mounted) continue; el.dataset.mounted = 1; const f = W[el.dataset.w]; if (f) { el.classList.add("w"); try { f(el); } catch (e) { el.textContent = "This calculator failed to load: " + e.message; } } } };
}
