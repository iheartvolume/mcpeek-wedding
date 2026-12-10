import { defineConfig } from "astro/config";
import { site as content } from "./src/content/site";

// The site is served from the custom domain at the root (no base path).
// public/CNAME holds the same domain so it stays in the published output.
export default defineConfig({
  site: `https://${content.domain}`,
  base: "/",
  trailingSlash: "ignore",
  build: { format: "directory" },
  devToolbar: { enabled: false },
});
