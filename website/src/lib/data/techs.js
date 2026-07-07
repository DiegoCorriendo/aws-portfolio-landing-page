/**
 * @typedef {Object} Tech
 * @property {string} name        Label shown in the chip
 * @property {string} [logo]      Path under /tech/... (square SVG preferred)
 * @property {string} [logoAlt]   Reserved; chip uses alt="" by default
 * @property {string} [bg]         Chip background color
 * @property {string} [color]     Label color
 * @property {string} [border]   Optional border color
 */

/**
 * Single source of truth for tool branding.
 * Add a new tool here, then reference its key from experience.js.
 *
 * Background colors are tuned for AA contrast at 12px/600 weight where needed.
 *
 * @typedef {Record<string, Tech>} TechRegistry
 */

/**
 * @type {TechRegistry}
 */
export const techs = {
  terraform: { name: 'Terraform', logo: '/tech/terraform.svg', bg: '#7B42BC', color: '#ffffff' },
  powerbi: { name: 'Power BI', logo: '/tech/powerbi.svg', bg: '#F2C811', color: '#1a1a1a' },
  aws: { name: 'AWS', logo: '/tech/aws.svg', bg: '#FF9900', color: '#1a1a1a' },
  react: { name: 'React', logo: '/tech/react.svg', bg: '#0E7BB8', color: '#ffffff' },
  go: { name: 'Go', logo: '/tech/go.svg', bg: '#0085A8', color: '#ffffff' },
  typescript: { name: 'TypeScript', logo: '/tech/typescript.svg', bg: '#3178C6', color: '#ffffff' },
  python: { name: 'Python', logo: '/tech/python.svg', bg: '#3776AB', color: '#ffffff' },
  docker: { name: 'Docker', logo: '/tech/docker.svg', bg: '#1A86C8', color: '#ffffff' },
  // Add more tools here. Keys are lowercased, no spaces.
};