<script>
  /**
   * @typedef {import('../data/techs.js').Tech} Tech
   * @property {Tech} tech
   */
  let { tech } = $props();
</script>

<span
  class="tech-chip"
  style:--chip-bg={tech.bg ?? 'var(--surface-2)'}
  style:--chip-fg={tech.color ?? 'var(--text)'}
  style:--chip-border={tech.border ?? 'rgba(255,255,255,0.08)'}
>
  {#if tech.logo}
    <img
      class="tech-chip__logo"
      src={tech.logo}
      alt=""
      width="14"
      height="14"
      loading="lazy"
      decoding="async"
    />
  {/if}
  <span class="tech-chip__label">{tech.name}</span>
</span>

<style>
  .tech-chip {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 4px 10px 4px 6px;
    border-radius: 999px;
    background: var(--chip-bg, var(--surface-2));
    color: var(--chip-fg, var(--text));
    border: 1px solid var(--chip-border, var(--border));
    font-size: 12px;
    font-weight: 600;
    line-height: 1;
    white-space: nowrap;
    vertical-align: middle;
  }
  .tech-chip__logo {
    width: 14px;
    height: 14px;
    object-fit: contain;
    flex: 0 0 auto;
  }
  .tech-chip__label {
    line-height: 1;
  }
</style>