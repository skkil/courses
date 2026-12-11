import { getCollection, type CollectionEntry } from "astro:content";
import { url } from "./url";

export type Lecture = CollectionEntry<"lectures">;

export const lectureId = (l: Lecture) => l.id.split("/").pop()!;
export const lectureHref = (l: Lecture) => url(`${l.data.course}/${lectureId(l)}`);

export async function courseLectures(course: string): Promise<Lecture[]> {
  const all = await getCollection("lectures", (l) => l.data.course === course);
  return all.sort((a, b) => a.data.week - b.data.week);
}

export const statusLabel: Record<string, string> = { ready: "Published", draft: "Draft", planned: "In preparation" };
// Short labels for the project chips. A course may use any single-letter keys; R always means the research track.
export const projectLabel: Record<string, string> = new Proxy({ R: "Research" } as Record<string, string>, {
  get: (t, k: string) => t[k] ?? `Project ${k}`,
});
