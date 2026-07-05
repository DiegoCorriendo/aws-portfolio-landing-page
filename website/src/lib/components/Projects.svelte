<script>
  import { projects } from '../data/projects.js';
  // Show featured projects first, then the rest.
  const ordered = [...projects].sort(
    (a, b) => Number(!!b.featured) - Number(!!a.featured)
  );
</script>

<section id="projects">
  <p class="eyebrow">Projects</p>
  <h2>Things I've built</h2>
  <p>A selection of projects — new ones are added to <code>src/lib/data/projects.js</code> and go live on the next <code>git push</code>.</p>

  <div class="grid">
    {#each ordered as p}
      <article class="card" class:featured={p.featured}>
        <h3>{p.title}</h3>
        <p>{p.summary}</p>
        <div class="tags">
          {#each p.tags as t}<span class="chip">{t}</span>{/each}
        </div>
        <div class="links">
          {#if p.links.repo}<a href={p.links.repo} target="_blank" rel="noopener">Source</a>{/if}
          {#if p.links.demo}<a href={p.links.demo} target="_blank" rel="noopener">Live demo</a>{/if}
        </div>
      </article>
    {/each}
  </div>
</section>

<style>
  .grid {
    display: grid;
    gap: 16px;
    grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
    margin-top: 16px;
  }
  .card {
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    padding: 18px;
    display: flex;
    flex-direction: column;
  }
  .card.featured { border-color: var(--accent); }
  .tags { margin: 6px 0 12px; }
  .links { display: flex; gap: 12px; margin-top: auto; }
  code {
    background: var(--surface-2);
    border: 1px solid var(--border);
    padding: 1px 6px;
    border-radius: 5px;
    color: var(--accent);
  }
</style>