import { defineConfig } from 'vite';
import { svelte } from '@sveltejs/vite-plugin-svelte';

// https://vitejs.dev/config/
export default defineConfig({
  plugins: [svelte()],
  // The whole portfolio is a single index.html + hashed assets. This pairs
  // cleanly with the CloudFront caching strategy (long cache for hashed
  // assets, 60s for the HTML shell) documented in implementation-plan.html
  // section 8. See also the CloudFront 404 -> index.html (200) fallback.
  //
  // `base` defaults to '/', which is correct for the AWS deployment (the
  // portfolio is served from the root of a CloudFront-backed custom domain).
  // The optional GitHub Pages mirror (see .github/workflows/deploy-pages.yml)
  // overrides this at build time via the CLI flag `vite build --base=/<repo>/`
  // so hashed assets resolve correctly when the site lives at a sub-path.
  // Nothing in the repo needs to be aware of which target we are building for.
  base: process.env.BASE_PATH || '/',
  build: {
    target: 'es2020',       // modern, small bundles
    sourcemap: false,       // keep the production payload tiny
    cssCodeSplit: true,
    assetsInlineLimit: 4096,
  },
});