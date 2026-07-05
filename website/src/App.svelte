<script>
  import Nav from './lib/components/Nav.svelte';
  import Hero from './lib/components/Hero.svelte';
  import About from './lib/components/About.svelte';
  import Projects from './lib/components/Projects.svelte';
  import Experience from './lib/components/Experience.svelte';
  import Skills from './lib/components/Skills.svelte';
  import Contact from './lib/components/Contact.svelte';
  import Footer from './lib/components/Footer.svelte';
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