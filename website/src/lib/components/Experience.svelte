<script>
  import { experience } from '../data/experience.js';
</script>

<section id="experience">
  <p class="eyebrow">Experience</p>
  <h2>Where I've worked</h2>
  <ol class="timeline">
    {#each experience as role}
      <li>
        <div class="role-header">
          <h3>{role.title} · {role.company}</h3>
          <span class="period">{role.period}</span>
        </div>
        <ul class="bullets">
          {#each role.bullets as b}
            <li>{b}</li>
          {/each}
        </ul>
      </li>
    {/each}
  </ol>
</section>

<style>
  .timeline { list-style: none; padding: 0; margin: 0; }
  .timeline li {
    padding: 14px 0;
    border-bottom: 1px dashed var(--border);
  }
  .role-header {
    display: flex;
    justify-content: space-between;
    flex-wrap: wrap;
    gap: 6px 16px;
    margin-bottom: 8px;
  }
  .period { color: var(--muted); font-size: 13px; }
  .bullets { padding-left: 20px; margin: 0; }
  .bullets li { margin: 4px 0; color: #cdd6e3; }
  .bullets li::marker { color: var(--accent); }
</style>