import type { Course } from "../types";

const course: Course = {
  slug: "ml-systems",
  code: "MLSYS 600",
  title: "ML 서빙 시스템: 바닥에서 연구까지",
  en: "ML Serving Systems: From First Principles to Research",
  tagline: "모델이 토큰과 행동을 만드는 원리에서 시작해, 클라우드 서빙을 더 싸게 만드는 연구까지 가는 과정입니다.",
  description:
    "백엔드 서버 개발자를 위한 ML 시스템 과정입니다. 노트북 한 대에서 llama.cpp를 돌리는 것으로 시작해 CPU·GPU 성능, 서빙 엔진 내부, 프로덕션 배포, 클러스터와 클라우드 비용, 실시간·로봇·온디바이스 서빙으로 넓혀 갑니다. 매주 강의는 두 프로젝트 중 하나에 실습으로 이어지고, 강의마다 연구 공백(빈칸)을 남겨 마지막 연구 프로젝트로 모읍니다.",
  level: "학부 3학년 수준에서 시작해 대학원 연구 수준까지",
  language: "한국어 설명, 기술 용어는 영어",
  status: "active",
  prerequisites: [
    "C/C++ 또는 Go, Python 중 하나로 백엔드 코드를 써 본 경험",
    "리눅스 셸과 git",
    "선형대수의 행렬 곱 정도 (나머지는 강의에서 다룹니다)",
  ],
  outcomes: [
    "토큰 하나, 요청 하나가 어떤 하드웨어 자원을 얼마나 쓰는지 숫자로 설명하고 측정한다.",
    "llama.cpp, vLLM, SGLang 같은 엔진의 내부(배칭, KV 메모리, 커널)를 읽고 고친다.",
    "AI 모델 위에 인증, 쿼터, 관측, 배포 자동화, 오토스케일링을 갖춘 프로덕션 서비스를 만든다.",
    "LLM이 아닌 모델(비전, 임베딩, VLA)과 실시간 요구가 있는 시스템을 같은 틀로 설계한다.",
    "클라우드 서빙 비용을 줄이는 연구 질문을 세우고, 시뮬레이터·트레이스·실측으로 검증해 논문으로 쓴다.",
  ],
  parts: [
    { key: "P0", title: "오리엔테이션", en: "Orientation", blurb: "과정 지도, 두 프로젝트, 연구 방향을 정합니다." },
    { key: "P1", title: "기초", en: "Foundations", blurb: "모델이 어떻게 계산되는지, 그 계산이 어떤 하드웨어 자원을 쓰는지 숫자로 익힙니다." },
    { key: "P2", title: "첫 프로덕션 서비스", en: "Your First Production Service", blurb: "모델 엔진 앞에 진짜 서비스를 세웁니다. 프로젝트 B가 여기서 시작합니다." },
    { key: "P3", title: "한 대의 머신 깊이 파기", en: "Single-Node Performance", blurb: "CPU SIMD, 스레드, 양자화, 오프로딩, CUDA까지 한 대에서 끝까지 짜냅니다." },
    { key: "P4", title: "서빙 엔진 내부", en: "Inside the Serving Engine", blurb: "배칭, KV 메모리, 디코딩 가속, GPU 공유로 처리량과 지연을 함께 다룹니다." },
    { key: "P5", title: "클러스터와 클라우드", en: "Clusters and the Cloud", blurb: "분산 시스템, 병렬화, 분리형 서빙, 라우팅, 오토스케일링, 비용 공학." },
    { key: "P6", title: "실시간, 로봇, 엣지", en: "Real-Time, Robotics, Edge", blurb: "마감 시간이 있는 추론, VLA 로봇 서빙, 맥·모바일 온디바이스, 신뢰성." },
    { key: "P7", title: "프로덕션 캡스톤", en: "Production Capstone", blurb: "프로젝트 B를 실제로 운영 가능한 상태로 마무리합니다." },
    { key: "P8", title: "연구", en: "Research", blurb: "빈칸들을 하나의 연구 질문으로 묶고, 평가하고, 논문으로 씁니다." },
  ],
  projects: [
    {
      key: "A",
      name: "프로젝트 A · 실험대",
      en: "Project A · Testbed",
      blurb:
        "노트북에서 llama.cpp를 빌드하는 것으로 시작하는 측정·실험용 코드베이스입니다. 강의마다 측정 도구, 커널, 스케줄러가 하나씩 붙고, 나중에는 시뮬레이터를 보정하고 연구 프로토타입을 올리는 자리가 됩니다.",
      milestones: [
        { week: 1, text: "llama.cpp를 CUDA로 빌드하고 첫 토큰을 만든다" },
        { week: 2, text: "llama-bench로 decode/prefill 상한 대비 실측을 잰다" },
        { week: 3, text: "메모리·PCIe 대역폭을 직접 재서 hw_profile.json을 만든다" },
        { week: 10, text: "AVX2 GEMV 커널을 직접 쓰고 llama.cpp와 비교한다" },
        { week: 15, text: "CUDA GEMV 커널로 대역폭 상한의 80%에 도전한다" },
        { week: 20, text: "같은 GPU에 두 종류의 작업을 올리고 간섭을 잰다" },
        { week: 33, text: "실측으로 서빙 시뮬레이터를 보정한다" },
      ],
    },
    {
      key: "B",
      name: "프로젝트 B · 서빙 플랫폼",
      en: "Project B · Serving Platform",
      blurb:
        "누구도 손으로 빌드한 llama.cpp를 그대로 배포하지 않습니다. 프로젝트 B는 여러 모델(LLM, 임베딩, 비전)을 OpenAI 호환 API로 내보내는 플랫폼과, 그 위에서 도는 실제 앱입니다. 게이트웨이, 인증과 쿼터, 큐, 컨테이너와 CI/CD, 관측, 오토스케일링, 맥과 iOS·Android 클라이언트까지 만듭니다.",
      milestones: [
        { week: 6, text: "엔진 앞에 스트리밍 API 서버를 세운다" },
        { week: 7, text: "인증, 쿼터, 큐, 취소가 되는 게이트웨이" },
        { week: 8, text: "컨테이너 이미지와 CI/CD, 모델 아티팩트 관리" },
        { week: 9, text: "메트릭·트레이스 대시보드와 부하 테스트" },
        { week: 25, text: "쿠버네티스에 올리고 부하에 따라 늘고 준다" },
        { week: 29, text: "맥과 휴대폰에서 도는 모델과 연결한다" },
        { week: 31, text: "카나리 배포, 장애 훈련, 비용 대시보드로 마무리" },
      ],
    },
    {
      key: "R",
      name: "연구 트랙",
      en: "Research Track",
      blurb:
        "강의마다 남긴 빈칸을 모아 하나의 연구 질문으로 좁힙니다. 지금 가장 유력한 두 방향은 '플릿 단위 유휴 용량 수확'과 '지연 허용도를 아는 GPU 공유'입니다. 32주차에 다시 점검하고 하나를 고릅니다.",
      milestones: [
        { week: 0, text: "연구 방향 후보와 관련 연구 지도" },
        { week: 20, text: "GPU 공유 실험에서 첫 데이터" },
        { week: 26, text: "비용 모델과 트레이스 분석" },
        { week: 32, text: "연구 질문 확정과 novelty 재점검" },
        { week: 36, text: "워크숍 논문 초고와 공개 아티팩트" },
      ],
    },
  ],
  resources: [
    { title: "CMU 15-779 Advanced Topics in ML Systems (LLM Edition)", href: "https://www.cs.cmu.edu/~zhihaoj2/15-779/", kind: "course", note: "LLM 시스템 대학원 강의. 슬라이드와 논문 목록이 좋습니다." },
    { title: "CMU 11-868 LLM Systems", href: "https://llmsystem.github.io/llmsystem2026spring", kind: "course", note: "학부·대학원 혼합. 과제가 실전적입니다." },
    { title: "Stanford CS336 Language Modeling from Scratch", href: "https://cs336.stanford.edu/spring2025", kind: "course", note: "모델을 직접 만들며 시스템 감각을 기릅니다." },
    { title: "How to Scale Your Model (JAX scaling book)", href: "https://jax-ml.github.io/scaling-book/roofline/", kind: "book", note: "roofline과 병렬화를 가장 명확하게 설명하는 무료 책." },
    { title: "BentoML LLM Inference Handbook", href: "https://bentoml.com/llm", kind: "book", note: "서빙 용어와 지표를 실무 관점에서 정리." },
    { title: "Computer Systems: A Programmer's Perspective", href: "https://csapp.cs.cmu.edu/", kind: "book", note: "메모리 계층, 링킹, 동시성의 바탕." },
    { title: "Modal GPU Glossary", href: "https://modal.com/gpu-glossary", kind: "docs", note: "GPU 용어 사전. 막히면 여기부터." },
    { title: "Inside vLLM (Aleksa Gordić)", href: "https://www.aleksagordic.com/blog/vllm", kind: "blog", note: "vLLM 엔진 구조를 한 글로." },
    { title: "GPU MODE", href: "https://www.youtube.com/@GPUMODE", kind: "video", note: "CUDA·Triton 커널 강연 모음." },
    { title: "llama.cpp", href: "https://github.com/ggml-org/llama.cpp", kind: "tool", note: "프로젝트 A의 출발점." },
    { title: "Vidur: LLM 서빙 시뮬레이터", href: "https://github.com/microsoft/vidur", kind: "tool", note: "클러스터 없이 스케줄링 정책을 실험합니다." },
    { title: "Azure Public Dataset (LLM 추론 트레이스)", href: "https://github.com/Azure/AzurePublicDataset", kind: "tool", note: "실제 요청 도착 패턴. 연구 평가용." },
  ],
  scripts: ["data.js", "widgets.js"],
  extraPages: [
    { slug: "hardware", label: "내 하드웨어" },
    { slug: "notes", label: "연구 노트" },
  ],
};

export default course;
