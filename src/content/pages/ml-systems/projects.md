---
course: "ml-systems"
title: "프로젝트"
tab: "프로젝트"
order: 1
summary: "이 과정은 두 개의 프로젝트를 끝까지 키웁니다. 매주 Lab이 둘 중 하나에 한 조각을 더하고, 연구 트랙이 둘을 잇습니다."
---

## 한눈에

<table class="tbl"><thead><tr><th></th><th>프로젝트 A · 실험대</th><th>프로젝트 B · 서빙 플랫폼</th></tr></thead><tbody>
<tr><td>목적</td><td>성능을 이해하고 측정한다</td><td>실제 사용자를 받는 서비스를 운영한다</td></tr>
<tr><td>저장소</td><td><code>mlsys-testbed</code></td><td><code>serving-platform</code></td></tr>
<tr><td>주 언어</td><td>C/C++, CUDA, Triton, Python(분석)</td><td>Go(게이트웨이), Python(모델 서버), Swift·Kotlin(클라이언트)</td></tr>
<tr><td>잘했다는 기준</td><td>숫자가 재현되고, 설명이 하드웨어 한계와 맞는다</td><td>배포가 자동이고, 장애와 과부하에서도 예측대로 동작한다</td></tr>
<tr><td>연구와의 관계</td><td>가설을 재는 곳</td><td>가설이 나오는 곳</td></tr>
</tbody></table>

## 프로젝트 A · 실험대

노트북에서 llama.cpp를 빌드하는 것으로 시작합니다. 한 번에 변수 하나만 바꾸고, 모든 숫자에 환경 기록을 붙이는 것이 규칙입니다.

```text
mlsys-testbed/
  env/          capture.sh: 측정마다 기계 상태 기록
  bench/        대역폭, GEMV, 커널, 스케줄러 실험 코드
  analysis/     결과를 그림과 표로 만드는 스크립트
  results/      날짜별 결과와 환경 기록
  notes/        machines.md, 연구 노트 사본
  third_party/  llama.cpp 등 (커밋 고정)
```

<table class="tbl"><thead><tr><th>주차</th><th>이정표</th></tr></thead><tbody>
<tr><td>1</td><td>llama.cpp 빌드, 첫 토큰과 llama-bench 기준선</td></tr>
<tr><td>2</td><td>바이트 산수로 예측한 tok/s와 실측 비교</td></tr>
<tr><td>3</td><td>GPU·CPU·PCIe 대역폭 측정, 내 하드웨어 값 교체</td></tr>
<tr><td>10</td><td>AVX2 GEMV 커널, 메모리 대역폭 대비 효율</td></tr>
<tr><td>15</td><td>CUDA GEMV 커널, 같은 기준으로 비교</td></tr>
<tr><td>20</td><td>GPU 공유 실험: 마감 작업과 배치 작업 동시 실행</td></tr>
<tr><td>33</td><td>서빙 시뮬레이터 보정과 트레이스 재생</td></tr>
</tbody></table>

## 프로젝트 B · 서빙 플랫폼

누구도 손으로 빌드한 엔진을 그대로 배포하지 않습니다. 프로젝트 B는 회사에서 실제로 운영할 만한 형태의 AI 서비스입니다. 여러 모델을 하나의 OpenAI 호환 API 뒤에 두고, 그 위에 실제로 쓸 앱을 하나 올립니다.

<div class="flow">
<div><b>클라이언트</b><small>웹, 맥, iOS, Android</small></div>
<div><b>게이트웨이 (Go)</b><small>인증, 쿼터, 큐, 라우팅, 스트리밍</small></div>
<div><b>모델 서버</b><small>vLLM, llama.cpp, 임베딩·비전 서버</small></div>
<div><b>인프라</b><small>컨테이너, CI/CD, 쿠버네티스, 오토스케일링</small></div>
<div class="hot"><b>관측</b><small>지표, 추적, 로그, 비용</small></div>
</div>

```text
serving-platform/
  gateway/      Go: OpenAI 호환 API, 인증·쿼터, 입장 제어, 라우팅
  models/       모델 서버 설정과 컨테이너 (LLM, 임베딩, 비전)
  app/          플랫폼 위의 실제 앱 (예: 문서 검색과 질의응답)
  clients/      웹, macOS·iOS(Swift), Android(Kotlin)
  deploy/       Docker Compose, Helm 차트, 오토스케일링 설정
  observability/ 대시보드, 경보, 부하 테스트 시나리오
  .github/      CI: 테스트, 이미지 빌드, 배포
```

<table class="tbl"><thead><tr><th>주차</th><th>이정표</th></tr></thead><tbody>
<tr><td>6</td><td>모델 서버 하나를 띄우고 API 계약 정하기</td></tr>
<tr><td>7</td><td>게이트웨이: 스트리밍, 인증, 쿼터, 입장 제어</td></tr>
<tr><td>8</td><td>컨테이너와 CI/CD, 한 명령으로 배포</td></tr>
<tr><td>9</td><td>지표·추적·로그, 부하 테스트로 한계 찾기</td></tr>
<tr><td>25</td><td>쿠버네티스, 오토스케일링, 콜드 스타트 줄이기</td></tr>
<tr><td>29</td><td>맥·iOS·Android 클라이언트와 온디바이스 모델</td></tr>
<tr><td>31</td><td>마무리: 장애 연습, 보안 점검, 운영 문서</td></tr>
</tbody></table>

<div class="lens"><h4>왜 두 개인가</h4><p style="margin:0">실험대는 단순하고 통제돼야 하고, 서비스는 견고하고 자동화돼야 합니다. 하나에 섞으면 실험은 잡음이 많아지고 서비스는 실험 코드로 지저분해집니다. 대신 B의 운영 지표(대기열 길이, GPU 이용률, 요청당 비용)가 A의 실험 질문이 되도록 이어 둡니다.</p></div>

## 연구 트랙

두 프로젝트에서 나온 관찰이 연구 질문이 됩니다. 후보 방향과 이정표는 [연구](../research/) 페이지에 있습니다.
