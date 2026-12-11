// Shape every course in this site follows. Adding a course means:
// 1. a folder src/courses/<slug>/ with a course.ts exporting a Course,
// 2. a line in src/courses/index.ts,
// 3. lecture files in src/content/lectures/<slug>/.
export interface Part {
  key: string;
  title: string;
  en: string;
  blurb: string;
}

export interface Project {
  key: string;
  name: string;
  en: string;
  blurb: string;
  milestones: { week: number; text: string }[];
}

export interface Resource {
  title: string;
  href: string;
  kind: "course" | "book" | "video" | "blog" | "paper" | "docs" | "tool";
  note: string;
}

export interface Course {
  slug: string;
  code: string; // short course code shown in the hub, e.g. "MLSYS 600"
  title: string;
  en: string;
  tagline: string;
  description: string;
  level: string;
  language: string;
  status: "active" | "planned";
  prerequisites: string[];
  outcomes: string[];
  parts: Part[];
  projects: Project[];
  resources: Resource[];
  scripts: string[]; // files under public/<slug>/ loaded on lecture pages
  extraPages: { slug: string; label: string }[];
}
