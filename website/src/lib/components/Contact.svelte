<script>
  // Personalize these links when you adopt this scaffold.
  const email = 'you@example.com';
  const github = 'https://github.com/you';
  const linkedin = 'https://www.linkedin.com/in/you';

  // Default behavior: open a prefilled mailto. The backend stretch goal
  // (implementation-plan.html §15) replaces this with API Gateway + Lambda + SES.
  function submit(event) {
    event.preventDefault();
    const form = /** @type {HTMLFormElement} */ (event.currentTarget);
    const data = new FormData(form);
    const name = String(data.get('name') || '');
    const subject = encodeURIComponent(`Portfolio message from ${name}`);
    const body = encodeURIComponent(String(data.get('message') || ''));
    window.location.href = `mailto:${email}?subject=${subject}&body=${body}`;
  }
</script>

<section id="contact">
  <p class="eyebrow">Contact</p>
  <h2>Let's talk</h2>
  <p>Reach out by email, or use the form below — it opens your mail client prefilled.</p>

  <form class="contact" on:submit={submit}>
    <label>
      <span>Your name</span>
      <input type="text" name="name" required autocomplete="name" />
    </label>
    <label>
      <span>Message</span>
      <textarea name="message" rows="5" required></textarea>
    </label>
    <button class="btn btn--primary" type="submit">Send</button>
  </form>

  <ul class="links">
    <li><a href={`mailto:${email}`}>Email</a></li>
    <li><a href={github} target="_blank" rel="noopener">GitHub</a></li>
    <li><a href={linkedin} target="_blank" rel="noopener">LinkedIn</a></li>
  </ul>
</section>

<style>
  .contact {
    display: flex;
    flex-direction: column;
    gap: 12px;
    max-width: 520px;
    margin: 16px 0 24px;
  }
  .contact label { display: flex; flex-direction: column; gap: 4px; font-size: 13px; color: var(--muted); }
  .contact input, .contact textarea {
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 8px;
    color: var(--text);
    padding: 10px;
    font-family: inherit;
    font-size: 14px;
    resize: vertical;
  }
  .links { list-style: none; padding: 0; display: flex; gap: 14px; }
</style>