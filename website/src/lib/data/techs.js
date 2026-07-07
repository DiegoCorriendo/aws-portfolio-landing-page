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
  aws: { name: 'AWS', logo: '/tech/aws.svg', bg: '#FF9900', color: '#1a1a1a' },
  dbt: { name: 'dbt', logo: '/tech/dbt.svg', bg: '#F76648', color: '#FFFFFF' }, 
  pentaho: { name: 'Pentaho', logo: '/tech/pentaho.svg', bg: '#CC0000', color: '#1a1a1a' }, 
  powerbi: { name: 'Power BI', logo: '/tech/powerbi.svg', bg: '#F2C811', color: '#1a1a1a' },
  snowflake: { name: 'Snowflake', logo: '/tech/snowflake.svg', bg: '#29B5E8', color: '#ffffff' },
  terraform: { name: 'Terraform', logo: '/tech/terraform.svg', bg: '#7B42BC', color: '#ffffff' },
  // Add more tools here. Keys are lowercased, no spaces.
}