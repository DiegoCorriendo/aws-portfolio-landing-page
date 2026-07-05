import './app.css';
import { mount } from 'svelte';
import App from './App.svelte';

const target = document.getElementById('app');

if (!target) {
  throw new Error('Root #app element not found — check index.html.');
}

// Svelte 5 API: `mount` replaces the legacy `new App({ target })` constructor,
// which throws at runtime under Svelte 5. The app is compiled to a vanilla JS
// bundle by Vite at build time, so only the hashed bundle ships to the browser
// behind the CloudFront edge cache.
const app = mount(App, { target });

export default app;