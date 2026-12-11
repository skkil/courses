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
    el.innerHTML = `<h4>이 값으로 계산하면</h4><div class="kv">
      <div>GPU ridge point<b>${f1(h.gpuF * 1e12 / (h.gpuBW * 1e9))} FLOP/B</b></div>
      <div>CPU ridge point<b>${f1(h.cpuF * 1e12 / (h.cpuBW * 1e9))} FLOP/B</b></div>
      <div>8B Q4_K_M decode 상한, GPU<b>${f1(h.gpuBW * 1e9 / bytes)} tok/s</b></div>
      <div>같은 모델, CPU<b>${f1(h.cpuBW * 1e9 / bytes)} tok/s</b></div>
      <div>전체 가중치를 PCIe로 한 번<b>${fT(bytes / (h.pcie * 1e9))}</b></div></div>
      <p class="note">상한은 '가중치를 한 번 읽는 시간'만 센 값입니다. 실제 측정은 보통 이 값의 60–85%입니다. 이유는 2강에서 다룹니다.</p>`;
  };
  r(); document.addEventListener("hwchange", r);
};

/* ---------- sampler (L1) ---------- */
W.sampler = el => {
  const toks = [[" Paris", 9.1], [" a", 6.0], [" the", 5.6], [" located", 5.2], [" Lyon", 3.9], [" not", 3.5], [" known", 3.2], [" one", 3.0]];
  el.innerHTML = `<h4>다음 토큰 뽑기: temperature와 top-p</h4><p class="small muted" style="margin:0">입력 "The capital of France is" 뒤에 올 후보 8개입니다. logit 값은 설명을 위해 만든 숫자입니다.</p>
  <div class="wgrid"><div class="ctl">
   <label>temperature <output id="tv"></output><input type="range" id="t" min="0.05" max="2" step="0.05" value="1"></label>
   <label>top-p <output id="pv"></output><input type="range" id="p" min="0.05" max="1" step="0.05" value="1"></label>
   <button id="go" type="button">20번 뽑기</button><div id="res" class="small"></div></div>
   <div><div class="bars" id="bars"></div><p class="note">회색 막대는 top-p에서 잘린 후보입니다. temperature가 0에 가까우면 항상 가장 큰 logit(greedy)이 뽑힙니다.</p></div></div>`;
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
    $("res").innerHTML = "결과: " + Object.entries(cnt).sort((a, b) => b[1] - a[1]).map(([t, c]) => `<code>${esc(t.replace(" ", "␣"))}</code> ×${c}`).join(", ");
  });
  r();
};

/* ---------- roofline (L2) ---------- */
W.roofline = el => {
  const Bs = [1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096];
  el.innerHTML = `<h4>Roofline 계산기: 내 노트북에서 한 스텝</h4>
  <div class="wgrid"><div class="ctl">
    <label>모델<select id="m">${modelOpts("llama8b")}</select></label>
    <label>가중치 양자화<select id="q">${quantOpts("Q4_K_M")}</select></label>
    <label>장치<select id="dv"><option value="gpu">GPU (RTX 1000 Ada)</option><option value="cpu">CPU (i9-13950HX)</option></select></label>
    <label>단계<select id="md"><option value="dec">decode: 요청 B개가 1토큰씩</option><option value="pre">prefill: 요청 1개의 토큰 B개</option></select></label>
    <label>B (한 번에 처리하는 토큰) <output id="bv"></output><input type="range" id="b" min="0" max="12" step="1" value="0"></label>
    <label>요청당 문맥 길이 (decode) <output id="sv"></output><input type="range" id="s" min="0" max="32768" step="512" value="1024"></label>
  </div><div>
    <div class="big" id="big"></div><div class="small muted" id="bigl"></div>
    <div class="kv" id="kv"></div>
    <div class="fig" style="min-height:280px"><svg role="img" aria-label="roofline 그래프"></svg></div>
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
    $("bv").textContent = B; $("sv").textContent = S.toLocaleString() + " 토큰";
    $("s").disabled = !dec;
    $("big").textContent = "≤ " + f1(B / t) + " tok/s";
    $("bigl").textContent = dec ? `전체 처리량 상한 · 요청 하나는 ≤ ${f1(1 / t)} tok/s (TPOT ≥ ${fT(t)})` : `prefill 처리량 상한 · 프롬프트 ${B}토큰을 ${fT(t)}에`;
    $("kv").innerHTML = `<div>병목<b>${tM >= tC ? '<span class="badge mem">메모리</span>' : '<span class="badge">연산</span>'}</b></div>
      <div>Arithmetic intensity<b>${f1(flops / bytes)} FLOP/B</b></div><div>Ridge point<b>${f1(F / BW)} FLOP/B</b></div>
      <div>한 스텝에 읽는 바이트<b>${fB(bytes)}</b></div><div>그중 KV<b>${fB(kvB)}</b></div><div>한 스텝 FLOP<b>${f1(flops / 1e9)} G</b></div>`;
    const wt = a.total * bpw / 8;
    $("warn").textContent = gpu && wt > h.vram * 1e9 * 0.92 ? `이 모델의 가중치(${fB(wt)})는 VRAM ${h.vram} GB에 다 들어가지 않습니다. 이 계산은 '다 들어간다면'의 상한이고, 실제로는 8강의 오프로딩이 필요합니다.` : "상한은 가중치와 KV를 한 번씩 읽는 시간과 FLOP 중 큰 쪽입니다. 커널 효율, 동기화, 샘플링 시간은 빠져 있습니다.";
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
    g += `<text x="${Wd - pr}" y="${ys(st.F) - 6}" text-anchor="end">${st.gpu ? "GPU" : "CPU"} (실선)</text>`;
    s.innerHTML = g;
  });
  el.querySelectorAll("select,input").forEach(i => i.addEventListener("input", calc));
  document.addEventListener("hwchange", calc);
  calc();
};

/* ---------- ladder (L3) ---------- */
W.ladder = el => {
  const sizes = { w8: ["8B Q4_K_M 가중치 전체", 4.92e9], l1: ["그중 레이어 하나", 4.92e9 / 32], moe: ["Qwen3-30B-A3B 토큰 하나가 읽는 가중치", 3.03e9 * 4.88 / 8], kv: ["KV cache 16K 토큰 (8B, f16)", 2 * 2 ** 30], ctx: ["프롬프트 한 줄 4KB의 KV", 4096 * 131072 / 1000] };
  el.innerHTML = `<h4>바이트를 옮기는 데 걸리는 시간</h4><div class="wgrid"><div class="ctl">
   <label>무엇을 옮기나<select id="sz">${opt(Object.fromEntries(Object.entries(sizes).map(([k, v]) => [k, v[0]])), "w8")}</select></label>
   <label>또는 직접 (GB)<input type="number" id="cu" min="0" step="any" placeholder="예: 1.5"></label>
   <p class="note" style="margin:0">막대 길이는 로그 눈금입니다. 한 칸 길어질 때마다 10배 느립니다. NVMe와 네트워크 값은 흔한 대표값을 가정했습니다.</p></div>
   <div><div class="big" id="big"></div><div class="small muted">를 옮기는 데</div><div class="bars" id="bars"></div></div></div>`;
  const $ = id => el.querySelector("#" + id);
  const r = () => {
    const h = W.hw(), cu = parseFloat($("cu").value), b = cu > 0 ? cu * 1e9 : sizes[$("sz").value][1];
    $("big").textContent = fB(b);
    const tiers = [["GPU VRAM", h.gpuBW], ["CPU DRAM", h.cpuBW], ["PCIe (CPU→GPU)", h.pcie], ["NVMe SSD (가정 7)", 7], ["10GbE 네트워크", 1.25], ["Wi-Fi 6 실효 (가정)", 0.08], ["1GbE 네트워크", 0.118]].map(([n, bw]) => [n, b / (bw * 1e9)]).sort((x, y) => x[1] - y[1]);
    const lo = Math.log10(tiers[0][1]) - 0.3, hi = Math.log10(tiers[tiers.length - 1][1]);
    $("bars").innerHTML = tiers.map(([n, t]) => `<div class="bar"><span>${n}</span><div class="tr"><i style="width:${Math.max(4, (Math.log10(t) - lo) / (hi - lo) * 100)}%"></i></div><span class="v">${fT(t)}</span></div>`).join("");
  };
  el.querySelectorAll("select,input").forEach(i => i.addEventListener("input", r));
  document.addEventListener("hwchange", r); r();
};

/* ---------- PCIe crossover (L3) ---------- */
W.pcie = el => {
  el.innerHTML = `<h4>CPU에 있는 레이어: 그 자리에서 계산할까, GPU로 보내서 계산할까</h4>
  <div class="wgrid"><div class="ctl">
   <label>모델<select id="m">${modelOpts("llama8b")}</select></label>
   <label>가중치 양자화<select id="q">${quantOpts("Q4_K_M")}</select></label>
   <div class="kv" id="kv" style="margin:0"></div></div>
   <div><div class="fig" style="min-height:260px"><svg role="img" aria-label="배치 크기에 따른 레이어 처리 시간"></svg></div>
   <p class="note">레이어 하나 기준. 주황 선은 CPU에서 계산(대역폭과 연산 중 큰 쪽), 검은 선은 가중치를 PCIe로 GPU에 보낸 뒤 GPU에서 계산. 전송과 계산을 겹치지 않는 단순 모델입니다.</p></div></div>`;
  const $ = id => el.querySelector("#" + id);
  let st;
  const calc = () => {
    const h = W.hw(), m = C.models[$("m").value], a = arch(m), bpw = +$("q").value;
    const n = a.attn + a.ffA, nAll = a.attn + a.ffT, w = B => (m.E ? a.attn + m.d * m.E + a.distinct(B) * a.expert : n) * bpw / 8;
    const tc = B => Math.max(w(B) / (h.cpuBW * 1e9), 2 * n * B / (h.cpuF * 1e12));
    const tg = B => w(B) / (h.pcie * 1e9) + Math.max(w(B) / (h.gpuBW * 1e9), 2 * n * B / (h.gpuF * 1e12));
    let cross = null; for (let B = 1; B <= 4096; B++) if (tg(B) < tc(B)) { cross = B; break; }
    st = { tc, tg, cross };
    $("kv").innerHTML = `<div>레이어 가중치<b>${fB(nAll * bpw / 8)}</b></div><div>B=1, CPU 계산<b>${fT(tc(1))}</b></div><div>B=1, GPU로 전송<b>${fT(tg(1))}</b></div><div>전송이 이기는 B<b>${cross ? "≥ " + cross : "4096까지 없음"}</b></div>`;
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
    g += `<text x="${Wd - pr}" y="${Ht - 4}" text-anchor="end">B (토큰) →</text>`;
    s.innerHTML = g;
  });
  el.querySelectorAll("select").forEach(i => i.addEventListener("input", calc));
  document.addEventListener("hwchange", calc); calc();
};

/* ---------- anatomy (L4) ---------- */
W.anatomy = el => {
  el.innerHTML = `<h4>decode 한 스텝이 읽는 바이트: 가중치 대 KV</h4><div class="wgrid"><div class="ctl">
   <label>모델<select id="m">${modelOpts("llama8b")}</select></label>
   <label>가중치 양자화<select id="q">${quantOpts("Q4_K_M")}</select></label>
   <label>KV 자료형<select id="kt">${C.kvTypes.map(([n, b]) => `<option value="${b}">${n}</option>`).join("")}</select></label>
   <label>문맥 길이 <output id="sv"></output><input type="range" id="s" min="0" max="17" step="1" value="10"></label></div>
   <div><div class="scroll"><table id="tb"></table></div>
   <div class="stk" id="stk" aria-hidden="true"></div><div class="small" id="lg"></div><p class="note" id="nt"></p></div></div>`;
  const $ = id => el.querySelector("#" + id);
  const r = () => {
    const m = C.models[$("m").value], a = arch(m), bpw = +$("q").value, kb = +$("kt").value, S = $("s").value == 0 ? 0 : 2 ** (+$("s").value);
    $("sv").textContent = S.toLocaleString() + " 토큰";
    const rows = [["Attention 투영 (Q,K,V,O)", m.L * a.attn, m.L * a.attn], [m.E ? `전문가 FFN (${m.E}개 중 ${m.k}개)` : "MLP (SwiGLU)", m.L * a.ffT, m.L * a.ffA], ["임베딩 + LM head", a.emb * (m.tied ? 1 : 2), a.emb]];
    const kv = S * a.kvTok(kb), wsum = rows.reduce((x, r) => x + r[2], 0) * bpw / 8;
    $("tb").innerHTML = `<thead><tr><th>부분</th><th class="n">파라미터</th><th class="n">토큰당 읽기</th></tr></thead><tbody>${rows.map(r => `<tr><td>${r[0]}</td><td class="n">${fP(r[1])}</td><td class="n">${fB(r[2] * bpw / 8)}</td></tr>`).join("")}<tr><td>KV cache 읽기</td><td class="n">—</td><td class="n">${fB(kv)}</td></tr><tr><th>합계</th><th class="n">${fP(a.total)}</th><th class="n">${fB(wsum + kv)}</th></tr></tbody>`;
    const tot = wsum + kv, cols = ["var(--cD)", "var(--cB)", "var(--cF)", "var(--acc)"], parts = [rows[0][2] * bpw / 8, rows[1][2] * bpw / 8, rows[2][2] * bpw / 8, kv];
    $("stk").innerHTML = parts.map((p, i) => `<i style="width:${p / tot * 100}%;background:${cols[i]}"></i>`).join("");
    $("lg").innerHTML = ["attention", m.E ? "전문가" : "MLP", "LM head", "KV"].map((n, i) => `<span style="margin-right:14px"><span style="display:inline-block;width:10px;height:10px;background:${cols[i]};border-radius:2px;margin-right:5px"></span>${n} ${Math.round(parts[i] / tot * 100)}%</span>`).join("");
    const cross = wsum / a.kvTok(kb);
    $("nt").textContent = `KV 한 토큰 = ${fB(a.kvTok(kb))}. 문맥이 약 ${Math.round(cross).toLocaleString()} 토큰을 넘으면 요청 하나의 KV 읽기가 가중치 읽기보다 커집니다.` + (m.E ? " MoE는 토큰당 읽는 가중치가 작아서 이 지점이 훨씬 빨리 옵니다." : "");
  };
  el.querySelectorAll("select,input").forEach(i => i.addEventListener("input", r)); r();
};

/* ---------- MoE distinct experts (L4) ---------- */
W.moe = el => {
  el.innerHTML = `<h4>MoE에서 배치가 커지면: 레이어마다 깨어나는 전문가 수</h4><div class="wgrid"><div class="ctl">
   <label>동시에 decode하는 요청 B <output id="bv"></output><input type="range" id="b" min="0" max="8" value="0"></label>
   <div class="kv" id="kv" style="margin:0"></div></div>
   <div><div class="bars" id="bars"></div><p class="note">Qwen3-30B-A3B, Q4_K_M, 라우팅이 균등하다고 가정한 기대값입니다: 128 × (1 − (1 − 8/128)<sup>B</sup>). 실제 라우팅은 치우쳐 있어서 이보다 적게 깨어납니다. 얼마나 적은지는 9강에서 직접 잽니다.</p></div></div>`;
  const $ = id => el.querySelector("#" + id), m = C.models.qwen30a3, a = arch(m);
  const r = () => {
    const B = 2 ** +$("b").value, d = a.distinct(B), wb = a.readParams(B) * 4.88 / 8, w1 = a.readParams(1) * 4.88 / 8;
    $("bv").textContent = B;
    $("kv").innerHTML = `<div>레이어당 깨어난 전문가<b>${f1(d)} / 128</b></div><div>스텝당 읽는 가중치<b>${fB(wb)}</b></div><div>요청 하나당 바이트<b>${fB(wb / B)}</b></div><div>B=1 대비 효율<b>${f1(w1 * B / wb)}×</b></div>`;
    $("bars").innerHTML = [1, 2, 4, 8, 16, 32, 64, 128, 256].map(b => `<div class="bar"><span>B = ${b}</span><div class="tr"><i style="width:${a.distinct(b) / 128 * 100}%;${b === B ? "background:var(--acc)" : ""}"></i></div><span class="v">${f1(a.distinct(b))}개</span></div>`).join("");
  };
  $("b").addEventListener("input", r); r();
};

/* ---------- KV budget (L4) ---------- */
W.kvbudget = el => {
  el.innerHTML = `<h4>6GB에 무엇을 올릴까: KV 예산과 동시 요청 수</h4><div class="wgrid"><div class="ctl">
   <label>모델<select id="m">${modelOpts("llama8b")}</select></label>
   <label>가중치 양자화<select id="q">${quantOpts("Q4_K_M")}</select></label>
   <label>GPU에 올리는 가중치<select id="pl"><option value="all">전부</option><option value="noexp">MoE 전문가만 CPU에 (attention 등은 GPU)</option><option value="half">레이어 절반만</option></select></label>
   <label>KV 자료형<select id="kt">${C.kvTypes.map(([n, b]) => `<option value="${b}">${n}</option>`).join("")}</select></label>
   <label>계산 버퍼 등 예약 (GB) <output id="rv"></output><input type="range" id="rs" min="0.2" max="1.5" step="0.05" value="0.8"></label>
   <label>요청당 문맥 길이 <output id="cv"></output><input type="range" id="c" min="9" max="15" step="1" value="12"></label></div>
   <div><div class="big" id="big"></div><div class="small muted" id="bigl"></div><div class="stk" id="stk" aria-hidden="true"></div><div class="small" id="lg"></div><p class="note" id="nt"></p></div></div>`;
  const $ = id => el.querySelector("#" + id);
  const r = () => {
    const h = W.hw(), m = C.models[$("m").value], a = arch(m), bpw = +$("q").value, kb = +$("kt").value, res = +$("rs").value * 1e9, ctx = 2 ** +$("c").value, vram = h.vram * 2 ** 30;
    $("rv").textContent = (+$("rs").value).toFixed(2); $("cv").textContent = ctx.toLocaleString() + " 토큰";
    const pl = $("pl").value, full = a.total * bpw / 8;
    let wg = pl === "all" ? full : pl === "half" ? full / 2 : (m.L * (a.attn + m.d * m.E) + a.emb * (m.tied ? 1 : 2)) * bpw / 8;
    if (pl === "noexp" && !m.E) wg = full;
    const kvB = Math.max(0, vram - wg - res), toks = kvB / a.kvTok(kb), reqs = Math.floor(toks / ctx);
    $("big").textContent = wg + res > vram ? "안 들어감" : `동시 ${reqs.toLocaleString()}개`;
    $("bigl").textContent = wg + res > vram ? `가중치 ${fB(wg)} + 예약이 VRAM ${h.vram} GiB를 넘습니다.` : `요청당 ${ctx.toLocaleString()} 토큰 기준 · KV에 쓸 수 있는 공간 ${fB(kvB)} = 약 ${Math.floor(toks).toLocaleString()} 토큰`;
    const parts = [[Math.min(wg, vram), "가중치", "var(--ink)"], [Math.min(res, Math.max(0, vram - wg)), "예약", "var(--mut)"], [kvB, "KV", "var(--acc)"]];
    $("stk").innerHTML = parts.map(p => `<i style="width:${p[0] / vram * 100}%;background:${p[2]}"></i>`).join("");
    $("lg").innerHTML = parts.map(p => `<span style="margin-right:14px"><span style="display:inline-block;width:10px;height:10px;background:${p[2]};border-radius:2px;margin-right:5px"></span>${p[1]} ${fB(p[0])}</span>`).join("");
    $("nt").textContent = pl === "noexp" && m.E ? "전문가를 CPU RAM에 두면 GPU에는 attention과 LM head만 남아 KV 자리가 크게 늘어납니다. 대신 decode 때 전문가 계산은 CPU 대역폭에 묶입니다." : pl === "noexp" ? "이 모델은 MoE가 아니라서 '전부'와 같습니다." : pl === "half" ? "레이어 절반을 CPU로 보내면 KV 자리는 늘지만 decode 속도는 CPU 쪽 절반이 좌우합니다." : "VRAM은 6 GiB로 계산합니다. 예약은 CUDA 컨텍스트와 계산 버퍼 몫입니다. 4강 Lab에서 llama.cpp 로그의 compute buffer 크기와 nvidia-smi로 잰 값으로 바꿔 넣으세요.";
  };
  el.querySelectorAll("select,input").forEach(i => i.addEventListener("input", r));
  document.addEventListener("hwchange", r); r();
};

W.mountAll = root => { for (const el of root.querySelectorAll("[data-w]")) { if (el.dataset.mounted) continue; el.dataset.mounted = 1; const f = W[el.dataset.w]; if (f) { el.classList.add("w"); try { f(el); } catch (e) { el.textContent = "이 계산기를 띄우지 못했습니다: " + e.message; } } } };
}
