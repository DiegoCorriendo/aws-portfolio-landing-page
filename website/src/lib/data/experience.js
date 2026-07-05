/**
 * @typedef {Object} Role
 * @property {string} title
 * @property {string} company
 * @property {string} period     e.g. "2024 — Present"
 * @property {string[]} bullets
 */

/**
 * @type {Role[]}
 */
export const experience = [
  {
    title: 'Senior Software Engineer',
    company: 'Example Co.',
    period: '2024 — Present',
    bullets: [
      'Led migration of the core web app to a modern component framework.',
      'Cut p95 page load in half by introducing edge caching and code-splitting.',
    ],
  },
  {
    title: 'Software Engineer',
    company: 'Previous Inc.',
    period: '2021 — 2024',
    bullets: [
      'Owned the design and rollout of the internal analytics dashboard.',
      'Mentored two junior engineers on testing and code review hygiene.',
    ],
  },
  // Add a new role here in reverse-chronological order (newest first).
];