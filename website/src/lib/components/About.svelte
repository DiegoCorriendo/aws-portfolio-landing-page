<script>
  const about = `
I'm a software engineer who enjoys working across the stack — from accessible
UI components to the cloud infrastructure that delivers them. I care about
fast feedback loops, well-tested code, and documentation that's actually useful.

This site itself is a portfolio project: a Svelte + Vite single-page app
compiled in CI, deployed to Amazon S3 behind CloudFront, and provisioned
entirely with Terraform. Read more in ARCHITECTURE.md.
  `.trim();
</script>

<section id="about">
  <p class="eyebrow">About</p>
  <h2>A brief introduction</h2>
  <p>{about}</p>
</section>