/**
 * @typedef {Object} Project
 * @property {string} title
 * @property {string} summary
 * @property {string[]} tags
 * @property {{ repo?: string; demo?: string }} links
 * @property {boolean} [featured]
 */

/**
 * Single source of truth for the Projects section.
 * Append a new entry here, push, and the pipeline rebuilds + republishes the
 * portfolio worldwide (see implementation-plan.html §7 and §13-step-11).
 *
 * @type {Project[]}
 */
export const projects = [
  {
    title: 'AWS Portfolio Infrastructure',
    summary:
      'Terraform-managed S3 + CloudFront + Route 53 + ACM with GitHub OIDC CI/CD — this very site.',
    tags: ['Terraform', 'AWS', 'GitHub Actions', 'CloudFront'],
    links: { repo: 'https://github.com/you/aws-portfolio-landing-page' },
    featured: true,
  },
  {
    title: 'Svelte SPA on the Edge',
    summary:
      'Personal portfolio built with Svelte + Vite, compiled to static assets and served globally from CloudFront.',
    tags: ['Svelte', 'Vite', 'Static Site'],
    links: { demo: 'https://you.example.com' },
    featured: true,
  },
  // Add a new project here, push, and the build republishes it worldwide.
];