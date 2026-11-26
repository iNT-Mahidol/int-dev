---
paths:
  - "src/**"
  - "scripts/**"
  - "astro.config.mjs"
  - "vite.client.config.ts"
---

# WordPress Standalone Landing contract

`pnpm export:wp` (scripts/export-wp.mjs) writes `dist/wordpress/` for the WordPress theme and fails loudly when the contract breaks. The build tests pin it.

- Exactly one `css/styles.css` and one plain IIFE `js/main.js`. No `client:*` directives: interactive parts are `<div data-island="name" data-props='…'>` wrappers that `src/client/main.tsx` hydrates.
- No inline `<script>` or `<style>` in `<body>` (JSON-LD lives in `<head>`). No `style=""` attributes copied from the design artifact: use Tailwind classes or `global.css`.
- Language links carry `data-lang-link="th|en"`. Every asset is under `assets/` and every public URL starts with `import.meta.env.BASE_URL`.
- Fonts are self-hosted through `@fontsource/*` (the exporter copies them to `assets/fonts`). Never link Google Fonts or any other CDN.
- WordPress owns canonical, hreflang, Yoast, GA4 and cookie consent. We own title, description, og:image and the Event JSON-LD.
