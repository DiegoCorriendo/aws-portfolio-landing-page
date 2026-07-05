<script>
  // Minimal Svelte 5 scaffold.
  // The real landing page (Nav, Hero, About, Projects, etc.) is added in a
  // later commit once the lib/components tree is in place.
  let version = $state('0.1.0');
</script>

<main class="container">
  <section>
    <p class="eyebrow">Scaffold</p>
    <h1>AWS Portfolio</h1>
    <p>
      Svelte + Vite scaffold running. The full landing page will be wired in
      once the component library is added.
    </p>
    <p>
      <a href="https://svelte.dev/docs/svelte/what-is-svelte">Svelte docs</a>
      &middot;
      <a href="https://vite.dev/guide/">Vite docs</a>
    </p>
    <p class="muted">v{version}</p>
  </section>
</main>

<style>
  .muted {
    color: var(--muted);
    font-size: 13px;
    margin-top: 24px;
  }
</style>