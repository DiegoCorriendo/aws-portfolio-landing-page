<script>
  const year = new Date().getFullYear();
  const name = 'Your Name';
</script>

<footer class="footer">
  <div class="container footer__inner">
    <span>© {year} {name}. All rights reserved.</span>
    <span class="footer__meta">Built with Svelte + Vite · Hosted on AWS S3 + CloudFront</span>
  </div>
</footer>

<style>
  .footer {
    border-top: 1px solid var(--border);
    padding: 24px 0;
    color: var(--muted);
    font-size: 13px;
  }
  .footer__inner {
    display: flex;
    justify-content: space-between;
    flex-wrap: wrap;
    gap: 6px 16px;
  }
</style>