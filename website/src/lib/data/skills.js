/**
 * Grouped skill list rendered as chips by Skills.svelte.
 * Each top-level key is the group heading; each value is the list of chips.
 *
 * @type {Record<string, string[]>}
 */
export const skills = {
  Languages: ['TypeScript', 'JavaScript', 'Python', 'Go'],
  Frontend: ['Svelte', 'Vite', 'React', 'CSS', 'Accessibility'],
  Cloud: ['AWS', 'Terraform', 'GitHub Actions', 'Docker'],
  'Practices': ['Testing', 'CI/CD', 'Observability', 'Code Review'],
};