import { getCollection, type CollectionEntry } from "astro:content";
import { url } from "./url";

export type Lecture = CollectionEntry<"lectures">;

export const lectureId = (l: Lecture) => l.id.split("/").pop()!;
export const lectureHref = (l: Lecture) => url(`${l.data.course}/${lectureId(l)}`);

export async function courseLectures(course: string): Promise<Lecture[]> {
  const all = await getCollection("lectures", (l) => l.data.course === course);
  return all.sort((a, b) => a.data.week - b.data.week);
}

export const statusLabel: Record<string, string> = { ready: "공개", draft: "초안", planned: "준비 중" };
export const projectLabel: Record<string, string> = { A: "프로젝트 A", B: "프로젝트 B", R: "연구" };
