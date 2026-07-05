<script>
  import { skills } from '../data/skills.js';
  const groups = Object.entries(skills);
</script>

<section id="skills">
  <p class="eyebrow">Skills</p>
  <h2>Tools I reach for</h2>
  <div class="groups">
    {#each groups as [group, items]}
      <div class="group">
        <h3>{group}</h3>
        <div class="chips">
          {#each items as item}<span class="chip">{item}</span>{/each}
        </div>
      </div>
    {/each}
  </div>
</section>

<style>
  .groups {
    display: grid;
    gap: 16px;
    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
    margin-top: 12px;
  }
  .group h3 { margin-bottom: 8px; }
  .chips { display: flex; flex-wrap: wrap; }
</style>