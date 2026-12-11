import { defineCollection } from "astro:content";
import { glob } from "astro/loaders";
import { z } from "astro/zod";

// One Markdown file per lecture, under src/content/lectures/<course-slug>/.
// Planned lectures are files too, so the syllabus has one source of truth.
const lectures = defineCollection({
  loader: glob({ pattern: "**/*.md", base: "./src/content/lectures" }),
  schema: z.object({
    course: z.string(),
    week: z.number(),
    part: z.string(),
    title: z.string(),
    en: z.string().optional(),
    summary: z.string(),
    status: z.enum(["ready", "draft", "planned"]).default("planned"),
    topics: z.array(z.string()).default([]),
    projects: z.array(z.string()).default([]),
    lab: z.string().optional(),
    gap: z.string().optional(),
  }),
});

// Other pages of a course (projects, research, hardware...), one Markdown file each,
// under src/content/pages/<course-slug>/. `order` sets their place in the course tabs.
const pages = defineCollection({
  loader: glob({ pattern: "**/*.md", base: "./src/content/pages" }),
  schema: z.object({
    course: z.string(),
    title: z.string(),
    tab: z.string(),
    order: z.number(),
    summary: z.string().optional(),
    scripts: z.boolean().default(false),
    wide: z.boolean().default(false),
  }),
});

// Video-sized units of a week, under src/content/units/<course-slug>/wNN/<file>.md.
// A week that has units shows them as its lessons, lab problems and exercises,
// each on its own page at /<course>/wNN/<file>/. Weeks without units are unchanged.
const units = defineCollection({
  loader: glob({ pattern: "**/*.md", base: "./src/content/units" }),
  schema: z.object({
    course: z.string(),
    week: z.number(),
    kind: z.enum(["lesson", "lab", "exercise"]),
    order: z.number(),
    title: z.string(),
    minutes: z.number(),
    summary: z.string(),
    covers: z.array(z.string()).default([]),
    needs: z.array(z.string()).default([]),
    chapters: z.array(z.object({ t: z.string(), title: z.string() })).default([]),
    recap: z.array(z.string()).default([]),
    video: z.string().optional(),
  }),
});

export const collections = { lectures, pages, units };
