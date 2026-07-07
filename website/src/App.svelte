<script>
  import Nav from './lib/sections/Nav.svelte';
  import Hero from './lib/sections/Hero.svelte';
  import About from './lib/sections/About.svelte';
  import Projects from './lib/sections/Projects.svelte';
  import Experience from './lib/sections/Experience.svelte';
  import Skills from './lib/sections/Skills.svelte';
  import Contact from './lib/sections/Contact.svelte';
  import Footer from './lib/sections/Footer.svelte';
</script>

<Nav />

<main class="container">
  <Hero />
  <About />
  <Projects />
  <Experience />
  <Skills />
  <Contact />
</main>

<Footer />