<script>
  const name = 'Your Name';
  const tagline = 'I build fast, reliable web apps and the cloud infrastructure that runs them.';
  const resumeHref = '/resume.pdf'; // drop a resume.pdf into website/public/
</script>

<section id="top" class="hero">
  <p class="eyebrow">Personal Portfolio</p>
  <h1>Hi, I'm {name}.</h1>
  <p class="lead">{tagline}</p>
  <div class="hero__cta">
    <a class="btn btn--primary" href="#projects">View my work</a>
    <a class="btn" href="#contact">Get in touch</a>
    {#if resumeHref}
      <a class="btn" href={resumeHref} target="_blank" rel="noopener">Download résumé</a>
    {/if}
  </div>
</section>

<style>
  .hero {
    padding: 96px 0 64px;
    border-top: none;
  }
  .lead {
    font-size: 20px;
    color: var(--muted);
    max-width: 640px;
  }
  .hero__cta {
    display: flex;
    flex-wrap: wrap;
    gap: 12px;
    margin-top: 24px;
  }
</style>