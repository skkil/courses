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

export const collections = { lectures, pages };
