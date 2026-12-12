// Math for courses that opt in (today: calculus). Rendered at build time with KaTeX,
// so pages need no math JavaScript. Only Markdown files under a listed course's content
// folders are touched, so other courses (which use "$" and "$$" as plain text) are unchanged.
//
// This is a Sätteri mdast plugin (Astro 7's default Markdown processor), wired in
// astro.config.mjs through `markdown.processor: satteri({ mdastPlugins: [courseMath] })`.
//
// Syntax in Markdown:
//   inline:   `$\int_0^1 x^2\,dx$`        (an inline code span that starts and ends with $)
//   display:  ```math  ...  ```           (a fenced block with the language "math")
//   in raw HTML boxes: <code>$x^2$</code> (escape < > & as &lt; &gt; &amp;)
// A typo in the TeX fails the build with the file name, so mistakes never reach the site.
import katex from "katex";
import { fileURLToPath } from "node:url";

const MATH_COURSES = ["calculus"];
// Served from public/calculus/, under the site base "/courses".
const CSS_HREFS = ["/courses/calculus/katex/katex.min.css", "/courses/calculus/math.css"];

function inScope(fileURL) {
  if (!fileURL) return false;
  const p = fileURLToPath(fileURL).replaceAll("\\", "/");
  return MATH_COURSES.some((c) => ["lectures", "pages", "units"].some((k) => p.includes(`/content/${k}/${c}/`)));
}

function tex(src, displayMode, where) {
  try {
    return katex.renderToString(src, { displayMode, throwOnError: true, output: "htmlAndMathml", strict: "warn" });
  } catch (e) {
    throw new Error(`KaTeX error in ${where}: ${e.message}\n  in: ${src}`);
  }
}

const decode = (s) =>
  s.replaceAll("&lt;", "<").replaceAll("&gt;", ">").replaceAll("&quot;", '"').replaceAll("&#39;", "'").replaceAll("&amp;", "&");

// A plugin factory: Sätteri calls it once per document and leaves it out when it returns null.
export function courseMath({ fileURL }) {
  if (!inScope(fileURL)) return null;
  const where = fileURLToPath(fileURL);
  return {
    name: "course-math",
    inlineCode(node, ctx) {
      const v = node.value;
      if (v.length > 2 && v.startsWith("$") && v.endsWith("$")) {
        ctx.replaceNode(node, { type: "html", value: tex(v.slice(1, -1), false, where) });
      }
    },
    code(node, ctx) {
      if (node.lang === "math") {
        ctx.replaceNode(node, { type: "html", value: `<div class="math-display">${tex(node.value, true, where)}</div>` });
      }
    },
    html(node, ctx) {
      if (node.value.includes("<code>$")) {
        const value = node.value.replace(/<code>\$([^<]+?)\$<\/code>/g, (_, s) => tex(decode(s), false, where));
        ctx.replaceNode(node, { type: "html", value });
      }
    },
    after(root, ctx) {
      ctx.prependChild(root, { type: "html", value: CSS_HREFS.map((h) => `<link rel="stylesheet" href="${h}">`).join("") });
    },
  };
}
