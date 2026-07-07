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
    title: 'Lead of Business Inteligence',
    company: 'Toyota Financial Services (StrateBI Business Solutions)',
    period: 'Marzo 2022 — Actualidad',
    location: 'Remote · Alcobendas, España',
    logo: '/logos/toyota-financial-services.svg',
    logoAlt: 'Toyota Financial Services. logo',
    techs: ['aws', 'terraform', 'snowflake', 'dbt', 'powerbi'],
    bullets: [
      'Migrar la plataforma de datos de la compañía desde tecnologías legacy on-premise a infraestructura Cloud en AWS (Pentaho + Vertica → Amazon Glue + DBT + Snowflake)',
      'Desarrollar la plataforma de datos de la compañía para unificar información desde los distintos sistemas de la organización en modelos listos para el consumo por los usuarios de negocio.',
      'Implementar prácticas de CI/CD en las distintas áreas para mejorar los tiempos de desarrollo y puesta en producción de los productos de datos.',
    ],
  },
  {
    title: 'Business Intelligence Consultant',
    company: 'Toyota Financial Services (StrateBI Business Solutions)',
    period: 'Mayo 2020 — Marzo 2022',
    location: 'Remote · Alcobendas, España',
    logo: '/logos/toyota-financial-services.svg',
    logoAlt: 'Toyota Financial Services logo',
    techs: ['pentaho', 'vertica', 'powerbi'],
    bullets: [
      'Implementar procesos ETL para consolidación de información en proyecto Datawarehouse regional.',
      'Proceso ETL para envío de información de la situación financiera de clientes al Banco de España (CIRBE).',
      'Diseñar de datos para consumo analítico (modelado de datos  → proceso ETL  → modelo analítico) según necesidades de distintos departamentos de la empresa para su posterior consumo en PowerBI.',
    ],
  },
    {
    title: 'Business Intelligence Consultant',
    company: 'StrateBI Business Solutions',
    period: 'Enero 2018 — Mayo 2020',
    location: 'Remote · Madrid, España',
    logo: '/logos/stratebi.svg',
    logoAlt: 'StrateBI Business Solutions logo',
    techs: ['pentaho', 'vertica', 'powerbi'],
    bullets: [
      'Implementar procesos ETL para consolidación de información en proyecto Datawarehouse regional.',
      'Proceso ETL para envío de información de la situación financiera de clientes al Banco de España (CIRBE).',
      'Diseñar de datos para consumo analítico (modelado de datos  → proceso ETL  → modelo analítico) según necesidades de distintos departamentos de la empresa para su posterior consumo en PowerBI.',
    ],
  },
];