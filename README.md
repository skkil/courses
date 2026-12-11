# skkil courses

직접 만들며 배우는 대학원 수준의 과정들. 사이트: https://skkil.github.io/courses/

첫 과정은 **MLSYS 600 · ML 서빙 시스템: 바닥에서 연구까지**입니다.

## 구조

```text
src/
  courses/
    index.ts                과정 목록 (여기에 한 줄 추가하면 허브에 나타남)
    types.ts                과정 데이터의 형태
    ml-systems/course.ts    과정 정보: 부(part), 프로젝트, 읽을거리
  content/
    lectures/ml-systems/    주차별 강의, 한 파일에 한 주 (w00.md ...)
    pages/ml-systems/       과정의 다른 탭 (프로젝트, 연구, 내 하드웨어, 연구 노트)
  pages/                    라우트: 허브, 과정 개요, 강의 계획, 강의·페이지
  layouts/, styles/, lib/   공통 레이아웃, 스타일, 도우미
public/
  site.js                   모든 과정이 같이 쓰는 스크립트 (진도, 연구 노트, 복사 버튼)
  ml-systems/               이 과정만의 계산기 (data.js, widgets.js)
```

## 새 과정 추가하기

1. `src/courses/<slug>/course.ts`를 만들고 `src/courses/index.ts`의 `courses` 배열에 넣습니다.
2. `src/content/lectures/<slug>/w00.md`부터 주차 파일을 씁니다. 아직 쓰지 않은 주는 `status: "planned"`로 두면 강의 계획에 '준비 중'으로 나옵니다.
3. 필요하면 `src/content/pages/<slug>/`에 탭 페이지를 더합니다.

## 강의 파일 형식

앞머리(frontmatter)에 `course`, `week`, `part`, `title`, `summary`, `status`(`ready` | `draft` | `planned`), `topics`, `projects`, `lab`, `gap`을 씁니다. 본문은 Markdown이고, Lab·연구 빈칸·퀴즈 같은 상자는 HTML로 씁니다. HTML 덩어리 안에는 빈 줄을 두지 마세요(Markdown이 덩어리를 끊습니다).

## 로컬에서 보기

```bash
npm ci
npm run dev      # http://localhost:4321/courses/
npm run build    # dist/
```

`main`에 푸시하면 GitHub Actions가 빌드해서 GitHub Pages에 올립니다 (Settings → Pages → Source: GitHub Actions).
