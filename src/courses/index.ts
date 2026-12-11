import type { Course } from "./types";
import mlSystems from "./ml-systems/course";
import backendDistributed from "./backend-distributed/course";

// Every course on the site, in the order the hub shows them.
export const courses: Course[] = [mlSystems, backendDistributed];

export function getCourse(slug: string): Course {
  const c = courses.find((x) => x.slug === slug);
  if (!c) throw new Error(`Unknown course: ${slug}`);
  return c;
}

export const site = {
  name: "skkil courses",
  tagline: "직접 만들며 배우는 대학원 수준의 과정들",
  description:
    "하나의 분야를 바닥에서부터 연구 수준까지 가르치는 과정 모음입니다. 각 과정은 주차별 강의, 실습, 프로젝트, 연구 빈칸으로 이루어집니다.",
  repo: "https://github.com/skkil/courses",
};
