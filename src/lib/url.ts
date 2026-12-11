// Joins a site-relative path onto the configured base ("/courses/").
export function url(path = ""): string {
  const base = import.meta.env.BASE_URL.replace(/\/+$/, "");
  const p = path.replace(/^\/+/, "");
  if (!p) return base + "/";
  const withSlash = /\.[a-z0-9]+$/i.test(p) || p.includes("#") || p.endsWith("/") ? p : p + "/";
  return `${base}/${withSlash}`;
}
