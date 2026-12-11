---
course: "ml-systems"
title: "연구 트랙"
tab: "연구"
order: 2
summary: "목표는 클라우드 추론을 더 싸게 만드는 방법 하나를, 재현 가능한 결과와 함께 내놓는 것입니다. 이 페이지는 지금까지 확인한 지형도와 두 후보 방향, 그리고 쓸 도구를 모아 둡니다."
---

<div class="callout"><p style="margin:0"><b>이 페이지의 성격.</b> 2026년 12월 기준으로 각 논문의 초록 페이지를 열어 확인한 내용입니다. 이 분야는 몇 달 만에 바뀌므로, 32주차에 방향을 정하기 전에 같은 검색을 다시 합니다. 방법은 32주차 강의에 있습니다.</p></div>

## 비용은 어디서 새는가

클라우드 추론 비용은 대부분 GPU 시간입니다. 줄이는 길은 세 가지입니다.

1. **GPU 한 장이 더 많은 일을 하게:** 배칭, 양자화, 커널, 디코딩 가속. 3~4부의 주제이고, 가장 붐빕니다.
2. **놀고 있는 GPU를 줄이게:** 트래픽은 하루 중에도, 모델별로도 크게 출렁입니다. 피크에 맞춰 잡아 둔 GPU는 골짜기에서 놉니다. 5부의 주제입니다.
3. **싼 자원에 일을 옮기게:** 오래된 GPU, 스팟 인스턴스, CPU, 엣지 기기. 같은 품질 목표를 더 싼 자원으로 맞추는 배치 문제입니다.

이 과정의 두 후보 방향은 2번과 3번 사이에 있습니다.

## 지형도

<table class="tbl">
<thead><tr><th>영역</th><th>상태</th><th>대표 작업</th></tr></thead>
<tbody>
<tr><td>KV 인식 라우팅, prefill/decode 분리</td><td>붐빔</td><td>Mooncake (FAST '25), llm-d, NVIDIA Dynamo</td></tr>
<tr><td>다중 LoRA, 모델 다중화</td><td>붐빔</td><td>S-LoRA, dLoRA (OSDI '24)</td></tr>
<tr><td>콜드 스타트, 서버리스 추론</td><td>활발</td><td>ServerlessLLM (OSDI '24)</td></tr>
<tr><td>이기종·스팟 GPU 배치</td><td>활발</td><td><a href="https://arxiv.org/abs/2404.14527">Mélange</a>, <a href="https://arxiv.org/abs/2311.15566">SpotServe</a></td></tr>
<tr><td>GPU 한 장 안의 온라인·오프라인 동시 서빙</td><td>거의 풀림</td><td><a href="https://arxiv.org/abs/2410.01228">ConServe</a>, <a href="https://arxiv.org/abs/2504.03651">Echo</a>, <a href="https://arxiv.org/abs/2604.07874">Valve</a>(운영 GPU 8,054장, 이용률 34.6% 향상, 약 2,170장 절감)</td></tr>
<tr><td>마감 있는 작업과 일반 작업의 GPU 공유</td><td>활발, 틈 있음</td><td><a href="https://www.usenix.org/conference/osdi25/presentation/shen-weihang">XSched (OSDI '25)</a>, <a href="https://www.pdl.cmu.edu/PDL-FTP/BigLearning/lithos_sosp25_abs.shtml">LithOS (SOSP '25)</a>, <a href="https://arxiv.org/abs/2611.25091">Berth</a>, <a href="https://arxiv.org/abs/2611.01067">Ripple</a></td></tr>
<tr><td>VLA·로봇 정책 서빙</td><td>막 시작됨</td><td><a href="https://arxiv.org/abs/2506.07339">Real-Time Chunking</a>, <a href="https://arxiv.org/abs/2512.01031">VLASH</a>, <a href="https://arxiv.org/abs/2609.12075">Robion</a></td></tr>
</tbody>
</table>

## 방향 A · 지연 허용도를 아는 GPU 공유

**관찰.** 행동을 덩어리(action chunk)로 내보내는 로봇 정책은 다음 덩어리가 조금 늦어도 현재 덩어리를 계속 실행합니다. Real-Time Chunking 계열 연구는 이 지연을 정책 쪽에서 견디게 만듭니다. 그런데 GPU 공유 스케줄러(XSched, LithOS, Berth)는 마감 작업을 "가능한 한 빨리"로만 다룹니다.

**질문.** 스케줄러가 정책의 지연 허용치를 알고 그만큼만 지켜 준다면, 같은 GPU에 LLM 배치나 오프라인 작업을 얼마나 더 넣을 수 있나? 마감 놓침률은 그대로 두고.

**실험 환경.** 노트북 GPU 한 장, 작은 VLA나 그 연산을 흉내 낸 부하, llama.cpp나 vLLM 기반 배치 작업. 20주차 Lab이 출발점입니다.

**위험.** Ripple과 Robion이 가까이 있습니다. 둘이 다루지 않는 것, 예를 들어 허용치가 상황마다 바뀌는 경우를 찾아야 합니다.

## 방향 B · 플릿 단위 유휴 용량 수확

**관찰.** GPU 한 장 안에서 온라인 요청 사이에 오프라인 작업을 끼워 넣는 기법은 이미 운영 수준입니다(Valve). 하지만 오프라인 작업을 **어느 인스턴스에, 언제** 보낼지는 플릿 수준의 문제로 남아 있습니다. 같은 프리픽스를 가진 작업을 모으면 캐시 재사용이 늘고, 트래픽 골짜기를 예측하면 오토스케일러가 줄이려던 GPU를 대신 쓸 수 있습니다.

**질문.** 프리픽스 친화도, 일주기 트래픽, 오토스케일링 결정을 함께 고려하는 오프라인 작업 배치가, 인스턴스별로 따로 끼워 넣는 방식보다 GPU를 몇 장 더 아끼나? 온라인 지연 목표(SLO)는 그대로 두고.

**실험 환경.** 서빙 시뮬레이터를 노트북 실측으로 보정하고 공개 운영 트레이스를 재생합니다. 클러스터 없이 할 수 있고, 결과가 "GPU 몇 장"으로 나옵니다. 33주차가 출발점입니다.

**위험.** 시뮬레이션만으로는 약합니다. 핵심 배치 정책은 실제 엔진 두세 개로 한 번은 돌려 봐야 합니다. 작은 클라우드 GPU를 빌리는 일은 비용이 드니 그때 따로 정합니다.

<div class="lens"><h4>지금 기우는 쪽</h4><p style="margin:0">'클라우드 추론을 싸게'라는 목표에는 방향 B가 가장 직접 닿습니다. 방향 A는 노트북만으로 끝까지 갈 수 있다는 장점이 있습니다. 32주차에 연구 노트를 처음부터 읽고 정합니다.</p></div>

## 도구와 데이터

<ul class="reads">
<li><span class="tag">시뮬레이터</span><a href="https://github.com/microsoft/vidur">Vidur</a>: LLM 서빙 시뮬레이터. 작은 실측으로 연산 시간을 보정해 씁니다.</li>
<li><span class="tag">시뮬레이터</span><a href="https://arxiv.org/abs/2605.21312">Frontier</a>: 분리형 서빙과 MoE까지 다루는 최근 시뮬레이터.</li>
<li><span class="tag">트레이스</span><a href="https://github.com/Azure/AzurePublicDataset">Azure Public Dataset</a>: Azure LLM 추론 트레이스(도착 시각, 입력·출력 토큰 수).</li>
<li><span class="tag">트레이스</span><a href="https://github.com/HPMLL/BurstGPT">BurstGPT</a>: 몇 달 단위의 LLM 서비스 트레이스.</li>
<li><span class="tag">트레이스</span><a href="https://arxiv.org/abs/2608.13573">A Year in LLM Serving</a>: 공개 추론 플랫폼 1년치 트레이스와 분석.</li>
</ul>

## 이정표

<table class="tbl"><thead><tr><th>주차</th><th>할 일</th></tr></thead><tbody>
<tr><td>0주차</td><td>현장에서 겪은 불편을 연구 노트에 적기</td></tr>
<tr><td>매주</td><td>연구 빈칸 채우기: 가설, 관찰, 해 보고 싶은 실험</td></tr>
<tr><td>20주차</td><td>GPU 공유 실험(방향 A의 첫 측정)</td></tr>
<tr><td>26주차</td><td>비용 모델과 트레이스 분석(방향 B의 첫 측정)</td></tr>
<tr><td>32주차</td><td>방향 선택, 관련 연구 다시 검색, 연구 질문 한 문장</td></tr>
<tr><td>33~35주차</td><td>시뮬레이터와 트레이스, 프로토타입, 평가</td></tr>
<tr><td>36주차</td><td>워크숍 논문 초고와 공개 저장소</td></tr>
</tbody></table>
