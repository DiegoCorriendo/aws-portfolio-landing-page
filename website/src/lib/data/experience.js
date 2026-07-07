/**
 * @typedef {Object} Role
 * @property {string} title
 * @property {string} company
 * @property {string} period     e.g. "2024 — Present"
 * @property {string[]} bullets
 * @property {string} [logo]     path to company logo in /public/logos
 * @property {string} [logoAlt]  descriptive alt text, e.g. "Example Co. logo"
 * @property {string} [location] optional, e.g. "Remote · Madrid"
 * @property {string[]} [techs]  keys into the techs registry, e.g. ['terraform','powerbi']
 */

/**
 * @type {Role[]}
 */
export const experience = [
  {
    title: 'Senior Software Engineer',
    company: 'Example Co.',
    period: '2024 — Present',
    location: 'Remote · Madrid',
    logo: '/logos/example-co.svg',
    logoAlt: 'Example Co. logo',
    techs: ['terraform', 'aws', 'typescript'],
    bullets: [
      'Led migration of the core web app to a modern component framework.',
      'Cut p95 page load in half by introducing edge caching and code-splitting.',
    ],
  },
  {
    title: 'Software Engineer',
    company: 'Previous Inc.',
    period: '2021 — 2024',
    location: 'Remote · Barcelona',
    logo: '/logos/previous-inc.svg',
    logoAlt: 'Previous Inc. logo',
    techs: ['powerbi', 'python', 'react'],
    bullets: [
      'Owned the design and rollout of the internal analytics dashboard.',
      'Mentored two junior engineers on testing and code review hygiene.',
    ],
  },
  // Add a new role here in reverse-chronological order (newest first).
];