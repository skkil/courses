import { getCollection, type CollectionEntry } from "astro:content";
import { url } from "./url";

// Video-sized units (lessons, lab problems, exercises) that make up a week.
export type Unit = CollectionEntry<"units">;

export const unitWeek = (u: Unit) => u.id.split("/")[1];
export const unitId = (u: Unit) => u.id.split("/").pop()!;
export const unitHref = (u: Unit) => url(`${u.data.course}/${unitWeek(u)}/${unitId(u)}`);
export const unitKey = (u: Unit) => `${unitWeek(u)}/${unitId(u)}`;

export const kinds = [
  { key: "lesson", label: "Lesson", plural: "Lessons", blurb: "Short lessons, one idea each. Each lesson is one video." },
  { key: "lab", label: "Lab", plural: "Lab problems", blurb: "Hands-on problems on the course projects, with step-by-step instructions and a worked solution. One video per problem." },
  { key: "exercise", label: "Exercise", plural: "Exercises", blurb: "Pen-and-paper problems with fully worked solutions. One video per problem." },
] as const;
export const kindLabel: Record<string, string> = { lesson: "Lesson", lab: "Lab", exercise: "Exercise" };
const kindRank: Record<string, number> = { lesson: 0, lab: 1, exercise: 2 };

export const unitCode = (u: Unit) => `${kindLabel[u.data.kind]} ${u.data.week}.${u.data.order}`;
// Short number shown in lists: lessons 19.3, lab problems Lab 2, exercises Ex 4.
export const unitShort = (u: Unit) =>
  u.data.kind === "lesson" ? `${u.data.week}.${u.data.order}` : `${u.data.kind === "lab" ? "Lab" : "Ex"} ${u.data.order}`;
export const plural = (n: number, one: string, many: string) => `${n} ${n === 1 ? one : many}`;

let all: Unit[] | undefined;
async function allUnits(): Promise<Unit[]> {
  if (!all) {
    all = (await getCollection("units")).sort(
      (a, b) => a.data.week - b.data.week || kindRank[a.data.kind] - kindRank[b.data.kind] || a.data.order - b.data.order
    );
  }
  return all;
}

// Units of one week ("w19"), in course order: lessons, then lab problems, then exercises.
export async function weekUnits(course: string, week: string): Promise<Unit[]> {
  return (await allUnits()).filter((u) => u.data.course === course && unitWeek(u) === week);
}

export async function courseUnits(course: string): Promise<Unit[]> {
  return (await allUnits()).filter((u) => u.data.course === course);
}

export function fmtMinutes(m: number): string {
  if (m < 60) return `${m} min`;
  const h = Math.floor(m / 60), r = m % 60;
  return r ? `${h} h ${r} min` : `${h} h`;
}
