<script>
  import { onMount } from 'svelte';
  import { experience } from '../data/experience.js';
  import { techs } from '../data/techs.js';
  import TechChip from '../components/TechChip.svelte';

  let timelineEl;

  function initials(name) {
    return name
      .split(' ')
      .map((word) => word[0])
      .slice(0, 2)
      .join('')
      .toUpperCase();
  }

  function lookup(key) {
    return techs[key] ?? { name: key };
  }

  onMount(() => {
    const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (prefersReducedMotion || !timelineEl) return;

    const items = timelineEl.querySelectorAll('.timeline__item');
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            entry.target.classList.add('is-visible');
            observer.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.15, rootMargin: '0px 0px -40px 0px' }
    );

    items.forEach((item) => observer.observe(item));
    return () => observer.disconnect();
  });
</script>

<section id="experience">
  <p class="eyebrow">Experience</p>
  <h2>Where I've worked</h2>

  <ol class="timeline" role="list" bind:this={timelineEl}>
    {#each experience as role, i}
      <li class="timeline__item">
        <div class="timeline__badge" aria-hidden="true">
          {#if role.logo}
            <img src={role.logo} alt="" width="28" height="28" loading={i === 0 ? 'eager' : 'lazy'} />
          {:else}
            <span class="timeline__initials">{initials(role.company)}</span>
          {/if}
        </div>

        <div class="timeline__card">
          <div class="timeline__head">
            <span class="chip">{role.period}</span>
            {#if role.location}
              <span class="timeline__location">{role.location}</span>
            {/if}
          </div>
          <h3 class="timeline__title">{role.title}</h3>
          <p class="timeline__company">{role.company}</p>

          {#if role.techs?.length}
            <div class="timeline__techs">
              {#each role.techs as key}
                <TechChip tech={lookup(key)} />
              {/each}
            </div>
          {/if}

          <ul class="timeline__bullets">
            {#each role.bullets as bullet}
              <li>{bullet}</li>
            {/each}
          </ul>
          {#if role.logo && role.logoAlt}
            <span class="visually-hidden">{role.logoAlt}</span>
          {/if}
        </div>
      </li>
    {/each}
  </ol>
</section>

<style>
  .timeline {
    position: relative;
    list-style: none;
    padding: 0;
    margin: 32px 0 0;
  }

  .timeline::before {
    content: '';
    position: absolute;
    left: 50%;
    top: 0;
    bottom: 0;
    width: 2px;
    background: var(--border);
    transform: translateX(-50%);
  }

  .timeline__item {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 0;
    position: relative;
    margin-bottom: 28px;
    opacity: 0;
    transform: translateY(18px);
    transition: opacity 0.5s ease, transform 0.5s ease;
  }

  .timeline__item:last-child {
    margin-bottom: 0;
  }

  :global(.timeline__item.is-visible) {
    opacity: 1;
    transform: translateY(0);
  }

  .timeline__badge {
    position: absolute;
    left: 50%;
    top: 0;
    transform: translateX(-50%);
    width: 48px;
    height: 48px;
    border-radius: 50%;
    background: var(--surface);
    border: 2px solid var(--accent);
    display: grid;
    place-items: center;
    z-index: 1;
    box-shadow: 0 0 0 4px var(--bg);
    transition: border-color 0.2s ease, box-shadow 0.2s ease;
  }

  .timeline__badge:hover {
    border-color: var(--accent-2);
    box-shadow: 0 0 0 4px var(--bg), 0 0 16px rgba(78, 161, 255, 0.25);
  }

  .timeline__badge img {
    width: 28px;
    height: 28px;
    object-fit: contain;
    border-radius: 4px;
  }

  .timeline__initials {
    font-size: 15px;
    font-weight: 700;
    color: var(--accent);
    line-height: 1;
  }

  .timeline__card {
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    padding: 18px 20px;
    max-width: 380px;
  }

  .timeline__item:nth-child(odd) .timeline__card {
    grid-column: 1;
    justify-self: end;
    margin-right: 36px;
    text-align: left;
  }

  .timeline__item:nth-child(even) .timeline__card {
    grid-column: 2;
    justify-self: start;
    margin-left: 36px;
    text-align: left;
  }

  .timeline__head {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px 12px;
    margin-bottom: 10px;
  }

  .timeline__location {
    font-size: 13px;
    color: var(--muted);
  }

  .timeline__title {
    font-size: 19px;
    color: var(--accent-2);
    margin: 0 0 4px;
  }

  .timeline__company {
    color: var(--muted);
    font-size: 15px;
    margin: 0 0 12px;
  }

  .timeline__techs {
    display: flex;
    flex-wrap: wrap;
    gap: 6px;
    margin: 0 0 12px;
  }

  .timeline__bullets {
    padding-left: 18px;
    margin: 0;
  }

  .timeline__bullets li {
    margin: 6px 0;
    color: #cdd6e3;
  }

  .timeline__bullets li::marker {
    color: var(--accent);
  }

  .visually-hidden {
    position: absolute;
    width: 1px;
    height: 1px;
    padding: 0;
    margin: -1px;
    overflow: hidden;
    clip: rect(0, 0, 0, 0);
    white-space: nowrap;
    border: 0;
  }

  @media (max-width: 767px) {
    .timeline::before {
      left: 20px;
    }

    .timeline__item {
      grid-template-columns: 1fr;
      padding-left: 56px;
      margin-bottom: 24px;
    }

    .timeline__badge {
      left: 20px;
    }

    .timeline__item:nth-child(odd) .timeline__card,
    .timeline__item:nth-child(even) .timeline__card {
      grid-column: 1;
      justify-self: stretch;
      margin: 0;
      max-width: none;
    }

    .timeline__head {
      gap: 6px 10px;
    }

    .timeline__title {
      font-size: 18px;
    }
  }

  @media (prefers-reduced-motion: reduce) {
    .timeline__item {
      opacity: 1;
      transform: none;
      transition: none;
    }
  }
</style>