import type { Course } from "./types";
import mlSystems from "./ml-systems/course";
import backendDistributed from "./backend-distributed/course";
import computerArchitecture from "./computer-architecture/course";
import gameServers from "./game-servers/course";
import dbInternals from "./db-internals/course";
import calculus from "./calculus/course";

// Every course on the site, in the order the hub shows them.
export const courses: Course[] = [mlSystems, backendDistributed, computerArchitecture, gameServers, dbInternals, calculus];

export function getCourse(slug: string): Course {
  const c = courses.find((x) => x.slug === slug);
  if (!c) throw new Error(`Unknown course: ${slug}`);
  return c;
}

export const site = {
  name: "skkil courses",
  tagline: "Graduate-depth courses you learn by building",
  description:
    "Courses that take one field from first principles to the research frontier. Each course is weekly lectures, labs, long-running projects, problem sets and open research questions.",
  repo: "https://github.com/skkil/courses",
};
