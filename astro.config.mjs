// @ts-check
import { defineConfig } from "astro/config";
import { satteri } from "@astrojs/markdown-satteri";
import { courseMath } from "./src/lib/math.mjs";

// GitHub Pages serves this repo at https://skkil.github.io/courses/.
// If you add a custom domain later, set `site` to it and `base` to "/".
export default defineConfig({
  site: "https://skkil.github.io",
  base: "/courses",
  trailingSlash: "always",
  build: { format: "directory" },
  markdown: {
    // Build-time KaTeX for courses that opt in (see src/lib/math.mjs); other courses are untouched.
    processor: satteri({ mdastPlugins: [courseMath] }),
    shikiConfig: { themes: { light: "github-light", dark: "github-dark" } },
  },
});
