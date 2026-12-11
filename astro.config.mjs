// @ts-check
import { defineConfig } from "astro/config";

// GitHub Pages serves this repo at https://skkil.github.io/courses/.
// If you add a custom domain later, set `site` to it and `base` to "/".
export default defineConfig({
  site: "https://skkil.github.io",
  base: "/courses",
  trailingSlash: "always",
  build: { format: "directory" },
  markdown: { shikiConfig: { themes: { light: "github-light", dark: "github-dark" } } },
});
