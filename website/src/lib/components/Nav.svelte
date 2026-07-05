<script>
  // Personalize the placeholders when you adopt this scaffold.
  const name = 'Your Name';
  const title = 'Software Engineer · Cloud & Web';

  const sections = [
    { id: 'about', label: 'About' },
    { id: 'projects', label: 'Projects' },
    { id: 'experience', label: 'Experience' },
    { id: 'skills', label: 'Skills' },
    { id: 'contact', label: 'Contact' },
  ];
</script>

<header class="nav">
  <div class="nav__brand">
    <a href="#top">{name}</a>
    <span class="nav__title">{title}</span>
  </div>
  <nav class="nav__links" aria-label="Section navigation">
    {#each sections as s}
      <a href="#{s.id}">{s.label}</a>
    {/each}
  </nav>
</header>

<style>
  .nav {
    position: sticky;
    top: 0;
    z-index: 10;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 14px 24px;
    background: rgba(11, 18, 32, 0.85);
    backdrop-filter: blur(8px);
    border-bottom: 1px solid var(--border);
  }
  .nav__brand { display: flex; align-items: baseline; gap: 12px; }
  .nav__brand a { color: var(--text); font-weight: 700; font-size: 18px; }
  .nav__title { color: var(--muted); font-size: 13px; }
  .nav__links { display: flex; gap: 16px; }
  .nav__links a { color: var(--muted); font-size: 14px; }
  .nav__links a:hover { color: var(--text); text-decoration: none; }

  @media (max-width: 640px) {
    .nav__title { display: none; }
    .nav__links { gap: 10px; }
    .nav__links a { font-size: 13px; }
  }
</style>