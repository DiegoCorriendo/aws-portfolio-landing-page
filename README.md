# Personal Portfolio (Svelte + Vite on AWS, with a free GitHub Pages mirror)

A fast, globally distributed personal portfolio built as a
[Svelte](https://svelte.dev/) + [Vite](https://vitejs.dev/) single-page app,
compiled to static assets in CI and shipped worldwide through **Amazon S3 +
CloudFront** — provisioned with **Terraform** and deployed continuously by
**GitHub Actions** on every `git push`. The same source also builds to
**GitHub Pages** for a completely free, no-AWS, no-domain mirror.

**Two deployment paths from one source:**

| Path | Cost | Requires | Live URL | Best for |
|------|------|----------|----------|----------|
| **AWS** (S3 + CloudFront + Route 53 + ACM) | ~$0 – $1/month + domain reservation | AWS account + a registered domain on Route 53 | `https://you.example.com` | The AWS showcase — the actual point of this repo |
| **GitHub Pages** (free mirror) | $0 | A public GitHub repo | `https://<user>.github.io/<repo>/` | Instant live URL, or a permanent no-cost fallback |

Both paths build the **same** `website/` Svelte + Vite source — Vite's `base`
is set per-target so neither path's assets collide.

## Table of contents

- [Why this exists](#why-this-exists)
- [Stack at a glance](#stack-at-a-glance)
- [Repository layout](#repository-layout)
- [Choose your path](#choose-your-path)
- [Prerequisites (per path)](#prerequisites-per-path)
- [Local development (both paths)](#local-development-both-paths)
- [Path A: Deploy the AWS showcase stack](#path-a-deploy-the-aws-showcase-stack)
  - [A.1 Bootstrap the Terraform state backend (one time)](#a1-bootstrap-the-terraform-state-backend-one-time)
  - [A.2 Provision the infrastructure (Terraform apply)](#a2-provision-the-infrastructure-terraform-apply)
  - [A.3 Wire up GitHub Actions CI/CD (OIDC)](#a3-wire-up-github-actions-cicd-oidc)
  - [A.4 First deploy](#a4-first-deploy)
  - [A.5 Verify the live site](#a5-verify-the-live-site)
  - [A.6 Optional: local deploy from your laptop](#a6-optional-local-deploy-from-your-laptop)
- [Path B: Deploy the free GitHub Pages mirror](#path-b-deploy-the-free-github-pages-mirror)
- [Editing the portfolio content](#editing-the-portfolio-content)
- [Configuration reference (Terraform variables)](#configuration-reference-terraform-variables)
- [Terraform outputs reference](#terraform-outputs-reference)
- [Architecture overview](#architecture-overview)
- [Caching strategy](#caching-strategy)
- [Security model](#security-model)
- [Cost estimate](#cost-estimate)
- [Rollback](#rollback)
- [Troubleshooting / FAQ](#troubleshooting-faq)
- [Tear-down (destroy everything)](#tear-down-destroy-everything)
- [Lessons learned](#lessons-learned)
- [Contributing & license](#contributing-license)

## Why this exists

A personal portfolio is the perfect tiny project to demonstrate a *production-grade*
cloud delivery pipeline:
- a static SPA
- a global CDN
- infrastructure-as-code unig Terraform
- keyless CI/CD.

This repo is deliberately over-engineered for what it ships —
because the engineering *is* the portfolio piece. The free GitHub Pages mirror
exists so the site can be live in 5 minutes with zero cost or accounts, while the AWS stack remains the showcase you'd talk about in an interview.

## Stack at a glance

| Layer | Choice |
|-------|--------|
| **Frontend** | Svelte components bundled by Vite (no runtime shipped to the browser) |
| **Build** | `npm ci && npm run build` → `website/dist/` (hashed, minified) |
| **Origin (AWS)** | Amazon S3 (private, versioned, SSE-AES256) |
| **Edge (AWS)** | Amazon CloudFront (global, HTTP/2 + HTTP/3, OAC to S3) |
| **TLS (AWS)** | AWS Certificate Manager (free, auto-renewing, DNS-validated, us-east-1) |
| **DNS (AWS)** | Route 53 alias A + AAAA → CloudFront |
| **IaC (AWS)** | Terraform `~> 5.0` AWS provider, remote state in S3 |
| **CI/CD (AWS)** | GitHub Actions (OIDC, no long-lived AWS keys) |
| **Free mirror** | GitHub Pages (no AWS, no domain, automatic HTTPS) |
| **Observability** | CloudFront metrics → CloudWatch alarms → SNS email |
| **State** | S3 (versioned, encrypted; no DynamoDB lock — overkill for a single-dev stack) |

## Repository layout

```
aws-portfolio-landing-page/
├── website/                 # Svelte + Vite project (built to dist/ on every deploy)
│   ├── package.json
│   ├── vite.config.js       # base is env-driven so AWS + Pages both work
│   ├── svelte.config.js
│   ├── index.html           # Vite entry shell (relative favicon for portability)
│   ├── public/              # copied verbatim to dist/ (favicon.svg, robots.txt)
│   └── src/
│       ├── main.js
│       ├── App.svelte
│       └── lib/
│           ├── components/  # Hero, About, Skills, Experience, Projects, Contact, Nav, Footer
│           └── data/        # projects.js, experience.js, skills.js (typed via JSDoc)
├── infra/                   # Terraform stack that builds the AWS resources
│   ├── main.tf              #   composes the modules
│   ├── variables.tf
│   ├── outputs.tf
│   ├── versions.tf          #   remote state backend — edit after bootstrap
│   ├── terraform.tfvars.sample
│   └── modules/             #   s3_origin, acm_cert, cloudfront, route53, github_oidc
│   └── observability/      #   CloudFront logs + CloudWatch alarms + SNS
├── .github/workflows/
│   ├── deploy.yml           # build → S3 sync → CloudFront invalidate
│   ├── deploy-pages.yml     # opt-in free mirror to GitHub Pages
│   └── terraform-plan.yml   # PR plan comments
├── scripts/
│   ├── bootstrap-backend.sh # one-time remote-state bucket creator
│   └── deploy.sh            # local build + sync + invalidate helper
├── ARCHITECTURE.md
├── implementation-plan.html
└── README.md                # this file
```

## Choose your path

**You only need ONE of these to have a live portfolio.** You can also run both
in parallel (recommended — the AWS stack is the showcase, Pages is the free
permanent mirror).

- **Path A — AWS showcase.** Choose this if you want the Terraform / OIDC /
  CloudFront demo that *is* the point of this repo. Requires an AWS account and
  a registered domain with nameservers on Route 53. Costs near-zero at idle.
  → Skip to [Path A](#path-a-deploy-the-aws-showcase-stack).

- **Path B — Free GitHub Pages mirror.** Choose this if you want a live URL
  right now, with no accounts beyond GitHub and no domain. Also the right
  fallback if you ever let your AWS account lapse.
  → Skip to [Path B](#path-b-deploy-the-free-github-pages-mirror).

> **Tip:** Nothing about the two paths is mutually exclusive. The recommended
> setup is to enable *both* — Pages gives you an instant public URL _(useful
> before AWS is wired up or if you tear AWS down)_, and the AWS stack stays as
> the artifact you'd actually show an interviewer.

## Prerequisites (per path)

### Both paths
- **Node 20+ and npm** installed locally for `npm run dev` / `npm run build`.
- **Git** and a **GitHub repository** hosting this code _(you create the repo;
  the tooling doesn't)_
- Any modern browser to view the site.

### Path A (AWS) — additionally
- An **AWS account** with permission to create S3, CloudFront, ACM, Route 53,
  IAM, CloudWatch, and SNS resources.
- A **registered internet domain** (e.g. `example.com`) with its
  **nameservers pointing at a Route 53 hosted zone**. The hosted zone must
  exist *before* `terraform apply` — the ACM module looks it up to create the
  DNS validation records. Create this one-time and manually in Route 53.
- **Terraform `>= 1.5`** and the **AWS CLI v2** installed and configured.
- (For CI) A GitHub repo where you can add repository **secrets** and
  **variables**.

### Path B (GitHub Pages) — additionally
- A **public** GitHub repository _(Pages for private repos needs a paid plan)_.
- Permission to enable **Settings → Pages → Source: GitHub Actions** and to
  add a repository **variable**.

## Local development (both paths)

The site runs identically locally regardless of which deploy path you pick.

```bash
cd website
npm install        # or: npm ci for a reproducible install from package-lock.json
npm run dev        # → http://localhost:5173 (Vite HMR)
```

Edit a component under `website/src/lib/components/*.svelte` or the typed
content data under `website/src/lib/data/*.js`; the dev server reloads on
save. When you're happy:

```bash
npm run build       # → writes website/dist/ (hashed, minified)
npm run preview     # serve the production build locally to verify, default port 4173
```

> The local dev server always uses `base = '/'` (the Vite default). The deploy
> target's `base` only matters at `vite build` time, not during `vite dev`.

## Path A: Deploy the AWS showcase stack

This path provisions S3 + CloudFront + ACM + Route 53 + IAM with Terraform,
then deploys continuously via GitHub Actions using OIDC (no static AWS keys).

### A.1 Bootstrap the Terraform state backend (one time)

Terraform remote state needs an S3 bucket, but that bucket can't be created by
the same stack that stores state in it. So we bootstrap it once, with a tiny
separate stack that uses local state.

```bash
./scripts/bootstrap-backend.sh <your-globally-unique-tfstate-bucket> [us-east-1]
# example:
./scripts/bootstrap-backend.sh acme-diego-tfstate-2026 us-east-1
```

This script runs `terraform init && terraform apply` against a small
`infra-bootstrap/` stack that creates *only* a versioned, encrypted S3 bucket
for state storage. No DynamoDB lock table — for a single-dev project it's
unnecessary complexity.

> **The script requires an `infra-bootstrap/` directory** (not committed by
> default) containing a minimal Terraform stack exposing two variables:
> `state_bucket_name` (string) and `aws_region` (string), that creates one
> `aws_s3_bucket` with versioning + SSE enabled. If it doesn't exist in your
> checkout, create it as a 1-resource stack or, equivalently, create the
> state bucket by hand with the AWS CLI:
>
> ```bash
> aws s3api create-bucket --bucket <your-tfstate-bucket> --region us-east-1
> aws s3api put-bucket-versioning   --bucket <your-tfstate-bucket> \
>   --versioning-configuration Status=Enabled
> aws s3api put-bucket-encryption   --bucket <your-tfstate-bucket> \
>   --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
> aws s3api put-public-access-block --bucket <your-tfstate-bucket> \
>   --block-public-acls --ignore-public-acls --block-public-policy --restrict-public-buckets
> ```

Now edit `infra/versions.tf` and set the `bucket` field in the `backend "s3"`
block to the bucket name you just created. Leave `key`, `region`, and `encrypt`
as they are (or adjust `region` to match where you created the state bucket).

### A.2 Provision the infrastructure (Terraform apply)

```bash
cd infra
cp terraform.tfvars.sample terraform.tfvars   # then edit the values (see below)
terraform init
terraform plan                                 # review EVERY line of the diff
terraform apply                               # ~10 minutes (ACM DNS validation + CF deploy)
terraform output                              # note the values you'll put in GitHub secrets
```

**Edit `terraform.tfvars` before `plan`.** The values that *must* change:

| Variable | What to set it to |
|----------|-------------------|
| `project_name` | A short prefix for IAM role / OAC / policy names. Defaults to `campaign-landing-page`; rename to match your portfolio. |
| `github_repo` | `<owner>/<repo>` of the GitHub repo allowed to assume the deployer role via OIDC. **Must match your actual repo or OIDC will reject the assume-role.** |
| `github_branch` | Branch allowed to assume the role. Default `main`. |
| `root_domain_name` | The existing Route 53 hosted zone root (e.g. `example.com`). |
| `apex_record_name` | The hostname visitors actually type (e.g. `you.example.com` or `example.com`). |
| `bucket_name` | **Globally unique** S3 bucket name for the website origin. Add a random suffix. |

Optional variables: `enable_www_alias`, `subject_alternative_names`,
`logs_bucket_name`, `force_destroy_bucket`, `alert_email`. See the
[Configuration reference](#configuration-reference-terraform-variables).

> **Before `terraform apply`:** read every line of `terraform plan`. Pay extra
> attention to the S3 bucket name (must be globally unique — a collision fails
> the apply) and the Route 53 zone lookup (the zone *must* already exist, or
> the ACM module can't create validation records).

After `apply`, capture these outputs — they go into GitHub:

```bash
terraform output github_actions_role_arn    # → secret AWS_ROLE_ARN
terraform output s3_bucket_name             # → secret S3_BUCKET
terraform output cloudfront_distribution_id # → secret CF_DISTRIBUTION_ID
terraform output website_url                # the public URL, for your reference
```

### A.3 Wire up GitHub Actions CI/CD (OIDC)

The deploy workflow uses **OIDC** so GitHub never holds a long-lived AWS
secret. The IAM role created by Terraform trusts your GitHub repo via a
subject-condition; GitHub mints a short-lived token on each run and exchanges
it for AWS credentials scoped to one S3 bucket and one CloudFront distribution.

1. Create a GitHub repo and push this directory.
2. In the repo's **Settings → Secrets and variables → Actions → Secrets**, add:

   | Secret name | Value |
   |-------------|-------|
   | `AWS_REGION` | e.g. `us-east-1` |
   | `AWS_ROLE_ARN` | output `github_actions_role_arn` from `terraform output` |
   | `S3_BUCKET` | output `s3_bucket_name` from `terraform output` |
   | `CF_DISTRIBUTION_ID` | output `cloudfront_distribution_id` from `terraform output` |
   | `CF_DOMAIN` *(optional)* | your custom domain for the smoke test, e.g. `https://you.example.com` |

> **Make sure `github_repo` and `github_branch` in `terraform.tfvars` match the
> repo and branch you push to.** If they don't, the OIDC `sts:AssumeRoleWithWebIdentity`
> call fails with an `AccessDenied` and the workflow stops before any upload.

### A.4 First deploy

```bash
git push origin main
```

The `Deploy Portfolio` workflow (`.github/workflows/deploy.yml`) runs:

1. `actions/checkout@v4`
2. `actions/setup-node@v4` (Node 20, npm cache)
3. `npm ci`
4. `npm run build` (Vite emits hashed assets + `index.html` to `website/dist/`)
5. `aws-actions/configure-aws-credentials@v4` assumes the OIDC role
6. `aws s3 sync website/dist/ s3://…/ --delete` — hashed assets get
   `Cache-Control: public, max-age=31536000, immutable`
7. `aws s3 cp dist/index.html s3://…/index.html` — entry shell gets
   `Cache-Control: public, max-age=60`
8. `aws cloudfront create-invalidation --paths "/*"` and **wait** for completion
9. `curl -I` smoke test against `CF_DOMAIN` (or the CloudFront default domain)

Push-to-live latency is typically 2–3 minutes, dominated by the invalidation
wait; the Vite build for a portfolio is a few seconds.

### A.5 Verify the live site

```bash
curl -I https://you.<your-domain>
```

You should see `HTTP/2 200` with an `x-amz-cf-id` header from CloudFront.

Visiting the URL in a browser loads the SPA. Deep links you don't have a route
for are handled by the CloudFront custom error response (`404 → /index.html`
with status `200`) so client-side routing can take over.

### A.6 Optional: local deploy from your laptop

For iterating without waiting for a push, use the helper that mirrors exactly
what the workflow does:

```bash
./scripts/deploy.sh                       # build → S3 sync → CloudFront invalidate
./scripts/deploy.sh --skip-build          # deploy the existing website/dist/
./scripts/deploy.sh --skip-invalidation   # upload only, skip the ~1–3 min wait
```

It reads `terraform output` from `infra/` for the bucket name and distribution
ID, so run it from the repo root after `terraform apply` has succeeded at least
once. Requires the AWS CLI configured with a profile that has `s3:PutObject`,
`s3:DeleteObject`, and `cloudfront:CreateInvalidation` on the stack's resources.

## Path B: Deploy the free GitHub Pages mirror

This path needs **no AWS account and no domain**. It builds the same Svelte +
Vite source with a sub-path `base` so hashed assets resolve under
`https://<user>.github.io/<repo>/`, and adds a `dist/404.html` copy so deep
links fall back to the SPA (GitHub Pages has no server-side SPA fallback, unlike
CloudFront). The AWS stack (Path A), if enabled, keeps running in parallel as
the showcase.

**One-time setup:**

1. **Enable Pages on the repo.**
   Settings → Pages → Build and deployment → Source: **GitHub Actions**.

2. **Opt in to the Pages workflow.** It's gated on a repo variable so AWS-only
   forks don't try to deploy to Pages they never configured:
   Settings → Secrets and variables → Actions → **Variables** →
   New repository variable:
   - Name: `DEPLOY_PAGES`
   - Value: `true`

3. `git push origin main`.

The `Deploy to GitHub Pages` workflow
(`.github/workflows/deploy-pages.yml`) runs:

1. `actions/checkout@v4`
2. `actions/setup-node@v4` (Node 20, npm cache)
3. `npm ci`
4. `npm run build` with `BASE_PATH=/<repo>/` (Vite rewrites asset URLs to the
   sub-path)
5. `cp website/dist/index.html website/dist/404.html` (SPA deep-link fallback)
6. `actions/upload-pages-artifact` + `actions/deploy-pages`
7. `curl -I` smoke test against the printed Pages URL

The live URL is printed by the `Deploy to GitHub Pages` step and is also
visible under Settings → Pages. With a custom domain (optional, also free):
Settings → Pages → Custom domain → add a `CNAME`; GitHub issues and renews
HTTPS automatically.

> **Why the AWS build and the Pages build never collide.** `vite build`
> defaults `base` to `/` (correct for a root custom domain served by
> CloudFront), while the Pages workflow sets `BASE_PATH=/<repo>/` so hashed
> assets resolve under the repo sub-path. They write to the same
> `website/dist/` in **their own runner**, so neither poisons the other's
> deploy. The same source compiles to both, no code branches.

## Editing the portfolio content

All copy and content live in typed data files under `website/src/lib/data/`,
and presentational components under `website/src/lib/components/`. Edit a file,
`git push` (or `./scripts/deploy.sh`), and the pipeline republishes worldwide
within minutes (AWS) or seconds (Pages).

### Sections (components)
Each portfolio section is its own Svelte component in
`website/src/lib/components/`:

| File | Section |
|------|---------|
| `Hero.svelte` | Top of the page — name, tagline, call to action |
| `Nav.svelte` | Sticky nav bar |
| `About.svelte` | Bio / short intro |
| `Skills.svelte` | Skill chips / groups |
| `Experience.svelte` | Work history timeline |
| `Projects.svelte` | Project cards (driven by `data/projects.js`) |
| `Contact.svelte` | Contact links |
| `Footer.svelte` | Footer |

To change the layout or styling of a section, edit the matching `.svelte`
file directly.

### Content data (JSDoc-typed)
Three files hold the structured data so you don't have to touch components to
update content:

- **`website/src/lib/data/projects.js`** — `@type {Project[]}`. Each entry has
  `title`, `summary`, `tags`, `links` (`{ repo?, demo? }`), and an optional
  `featured` flag. Append an object to the array and push:

  ```js
  export const projects = [
    // …existing entries…
    {
      title: 'My new project',
      summary: 'One-sentence description of what it does and why it matters.',
      tags: ['TypeScript', 'PostgreSQL'],
      links: { repo: 'https://github.com/me/new-project', demo: 'https://demo.example.com' },
      featured: true,
    },
  ];
  ```

- **`website/src/lib/data/experience.js`** — work-history entries (role, company,
  dates, bullets). Same pattern: append an object and push.
- **`website/src/lib/data/skills.js`** — skill chips / categories.

Each file declares its JSDoc `@typedef` at the top, so editors with
`checkJs` (see `website/jsconfig.json`) will warn you if you miss a required
field or mistype a value.

### Static assets
Drop replacement files into `website/public/` — Vite copies the directory
verbatim to `dist/`:

- `favicon.svg` — the browser tab icon (referenced relative from `index.html`,
  so it works at both `/` and `/<repo>/`)
- `robots.txt` — crawler directives
- Any other static file (e.g. a resume PDF) — link to it from a component as
  `./<filename>` and it'll resolve correctly under both deploy paths

### Caching implication
Vite content-hashes every JS/CSS/font/image asset, so they cache for a year
safely (the hash changes when content changes). `index.html` is the single
non-hashed file, cached for 60s on AWS and re-deployed wholesale on Pages, so a
content edit shows within a minute of the deploy finishing. See
[Caching strategy](#caching-strategy) and `implementation-plan.html` §8.

## Configuration reference (Terraform variables)

All variables live in `infra/variables.tf`. Set them in `infra/terraform.tfvars`
(copy from `terraform.tfvars.sample`).

### Top-level

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `project_name` | `string` | `campaign-landing-page` | Prefix for IAM role / OAC / policy names. |
| `aws_region` | `string` | `us-east-1` | Region for S3 + CloudFront + IAM. ACM always lives in `us-east-1` (CloudFront hard requirement). |
| `github_repo` | `string` | `diego/aws-portfolio-landing-page` | `<owner>/<repo>` allowed to assume the deployer role via OIDC. **Must match your actual repo.** |
| `github_branch` | `string` | `main` | Branch allowed to assume the deployer role. |
| `tags` | `map(string)` | `{}` | Extra tags applied on top of the provider `default_tags`. |

### Domain / DNS

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `root_domain_name` | `string` | — *(required)* | Existing Route 53 hosted zone root (e.g. `example.com`). |
| `apex_record_name` | `string` | — *(required)* | DNS name visitors actually type (e.g. `you.example.com` or `example.com`). |
| `enable_www_alias` | `bool` | `true` | If `true`, also serve `www.<root>` via CloudFront. |
| `subject_alternative_names` | `list(string)` | `[]` | Additional SANs to include on the ACM certificate. |

### S3

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `bucket_name` | `string` | — *(required)* | Globally unique S3 bucket name for the website origin. |
| `logs_bucket_name` | `string` | `""` | Optional existing logs bucket. Empty → auto-creates `<bucket_name>-logs`. |
| `force_destroy_bucket` | `bool` | `true` | Allow `terraform destroy` to delete the bucket even when it has objects. Handy for a scratch/portfolio stack. |

### Observability

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `alert_email` | `string` | `""` | Email to receive CloudWatch alarm notifications. Empty → skip creating the SNS topic / alarms. |

The provider's `default_tags` (in `infra/versions.tf`) automatically tag every
resource with `Project`, `Environment = "prod"`, `ManagedBy = "terraform"`, and
`Repo`.

## Terraform outputs reference

After `terraform apply`, capture these for GitHub Secrets (Path A) and your
own reference:

| Output | Used for |
|--------|----------|
| `website_url` | Public HTTPS URL of the portfolio (for your reference / smoke test target). |
| `s3_bucket_name` | GitHub Secret `S3_BUCKET` (CI sync step). |
| `cloudfront_distribution_id` | GitHub Secret `CF_DISTRIBUTION_ID` (CI invalidation step). |
| `github_actions_role_arn` | GitHub Secret `AWS_ROLE_ARN` (OIDC assume-role target). |
| `cloudfront_domain_name` | CloudFront-assigned domain — useful before DNS is live. |
| `acm_certificate_arn` | The validated certificate ARN (informational). |

Read any value copy-paste-ready with `terraform output -raw <name>`.

## Architecture overview

```
# MermaidJS diagram, view in https://mermaid.live/

flowchart TD
    %% Subgraph: AWS Infrastructure (Frontend Hosting)
    subgraph AWS ["AWS Static Hosting Infrastructure"]
        R53["Route 53<br>(mydomain)"]
        CF["CloudFront<br>Edge Distribution"]
        OAC["Origin Access Control<br>(OAC) — signed reqs"]
        S3["Amazon S3 Bucket<br>(built assets, private)"]

        R53 -->|DNS A/AAAA alias| CF
        CF -->|HTTPS TLS via ACM| OAC
        OAC --> S3
    end

    %% Subgraph: CI/CD Pipeline
    subgraph CICD ["CI/CD Deployment Pipeline"]
        GH["GitHub Actions Runner<br>(npm ci ➔ build ➔ sync ➔ invalidate)"]
        IAM["IAM role (least priv.)<br>(s3:PutObject + cloudfront:CreateInval)"]
    end

    %% Cross-subgraph Connections
    GH <-->|aws s3 sync dist/| S3
    GH -->|OIDC assume role| IAM

    %% Styles and Themes
    style AWS fill:#f9f9f9,stroke:#333,stroke-width:1px,stroke-dasharray: 5 5
    style CICD fill:#f5f5f5,stroke:#333,stroke-width:1px,stroke-dasharray: 5 5
    style R53 fill:#FF9900,stroke:#fff,stroke-width:1px,color:#fff
    style CF fill:#FF9900,stroke:#fff,stroke-width:1px,color:#fff
    style S3 fill:#3F8624,stroke:#fff,stroke-width:1px,color:#fff
    style OAC fill:#2E2787,stroke:#fff,stroke-width:1px,color:#fff
    style GH fill:#24292e,stroke:#fff,stroke-width:1px,color:#fff
    style IAM fill:#DD344C,stroke:#fff,stroke-width:1px,color:#fff
```

**Request flow:**

1. Visitor hits `https://you.example.com`.
2. Route 53 returns a CloudFront edge IP via an A/AAAA alias record.
3. CloudFront terminates TLS using the ACM certificate.
4. Cache hit at the edge POP → returned synchronously.
5. Cache miss → CloudFront signs the request via OAC and fetches from S3 in-region.
6. The HTML shell loads the hashed Vite bundle, which hydrates the Svelte SPA.
7. Any 404 (deep link) falls back to `index.html` with status 200 so the SPA
   handles routing client-side.

See [`ARCHITECTURE.md`](./ARCHITECTURE.md) for the full topology, per-layer
choices, reliability, security, and the deploy flow narrative.

## Caching strategy

The strategy keeps payloads small, edits fast, and CDN bills near-zero. The
core insight: Vite content-hashes every asset, so they can be cached forever
and are automatically invalidated by *changing their filename*; only
`index.html` is non-hashed and needs a short TTL plus an invalidation.

| File | Cache-Control | Why |
|------|---------------|------|
| Hashed assets (`/assets/*.{js,css,woff2,…}`) | `public, max-age=31536000, immutable` | Filename changes on content change, so a 1-year cache is always safe. |
| `index.html` (the SPA shell) | `public, max-age=60` | Short TTL so content edits show fast; CI also issues a wildcard invalidation. |
| `404.html` (Pages mirror only) | served by Pages default | SPA deep-link fallback. |

On AWS, after every upload the workflow runs
`aws cloudfront create-invalidation --paths "/*"` and **waits** for completion,
so a new deploy is visible globally within ~5 minutes regardless of edge POP.
On Pages, each deploy replaces the entire artifact, so the same effect is
automatic.

See `implementation-plan.html` §8 for the per-file caching rationale.

## Security model

- **S3 is fully private.** Only CloudFront can read it, via a bucket policy
  that uses an `AWS:SourceArn` condition matching the distribution ARN — so
  multiple distributions can't accidentally share access.
- **TLS 1.2_2021 minimum**, viewer→origin HTTPS, HSTS preload, CSP, and
  `X-Frame-Options`. Svelte's single-bundle output makes a tight CSP trivial
  to write (only same-origin hashed scripts + the few external resources you
  explicitly allow, like fonts).
- **CI uses GitHub OIDC** → no long-lived AWS keys in any secret store. GitHub
  mints a short-lived token per run; IAM trusts only your specific repo + branch.
- **The IAM role is least-privilege**, scoped to exactly one bucket and one
  distribution: `s3:PutObject`, `s3:DeleteObject`, and
  `cloudfront:CreateInvalidation` on the resources Terraform created.
- **State is encrypted** at rest in S3 (SSE-AES256) and never printed in CI logs.
- **No secrets in the repo.** `terraform.tfvars` is gitignored; both AWS secrets
  (in GitHub Secrets) and the OIDC role trust are the only credentials involved.

## Cost estimate

Roughly linear in traffic, near-zero at idle. A typical month for a personal
portfolio (a few thousand visits) costs **well under $1** in CloudFront data
transfer + requests, plus a few cents for S3 storage and Route 53 queries.
ACM certificates are free. The biggest line item is usually CloudFront data
transfer to viewers.

Approximate monthly breakdown for low traffic:

| Component | Free tier / cost at low traffic |
|-----------|----------------------------------|
| S3 storage | ~$0.023/GB-month — a portfolio fits in <100 MB, so <$0.01 |
| S3 PUT/GET requests | $0.005 / 1,000 requests — negligible on a few deploys/month |
| CloudFront data transfer out | First 100 GB/month free (always-free tier, US/Canada edge) |
| CloudFront requests | $0.0075–$0.0125 / 10,000 requests — pennies |
| Route 53 queries | $0.40 per million queries |
| ACM | Free |
| CloudWatch / SNS | Free tier covers the few alarms + emails |

If you keep ACM, Route 53, and CloudFront in single-digit traffic ranges, your
monthly AWS bill will be **under $1**, often $0. The free Pages mirror costs
$0 forever.

See `implementation-plan.html` §11 for the per-component breakdown.

## Rollback

Three independent levels, in order of preference (all preserve the prior known-good state):

1. **`git revert <sha> && git push`** — CI re-builds and redeploys the old
   version. Slowest but cleanest; relies only on the pipeline.
2. **Restore a single S3 object version** — instant revert of just one object,
   useful if a single file is broken:
   ```bash
   aws s3api copy-object --bucket <bucket> --key index.html \
     --version-id <prior-version-id> --source-key index.html
   aws cloudfront create-invalidation --distribution-id <dist-id> --paths "/index.html"
   ```
   S3 versioning is on (configured by the `s3_origin` module).
3. **`terraform apply -replace=aws_cloudfront_distribution.website`** — recreate
   the CloudFront distribution (rare; only on a config mistake in the behavior).

For the Pages mirror, rollback is just `git revert && git push` — Pages
redeploys the artifact at the reverted commit.

## Troubleshooting / FAQ

**`terraform apply` fails on the S3 bucket with `BucketAlreadyExists`.**
S3 bucket names are globally unique across all of AWS. Change `bucket_name` in
`terraform.tfvars` to add a random suffix and re-apply.

**`terraform apply` hangs on `aws_acm_certificate_validation`.**
The ACM module creates DNS validation records in your Route 53 hosted zone. It
needs that zone to already exist *and* the domain's nameservers to point at
Route 53. Verify in the Route 53 console that the hosted zone exists and the
NS recordset matches your registrar's nameservers. ACM DNS validation can take
a few minutes to detect the record.

**CI workflow fails with `AccessDenied` on `sts:AssumeRoleWithWebIdentity`.**
The IAM role trust policy checks the GitHub repo + branch from the OIDC token.
Confirm `github_repo` and `github_branch` in `terraform.tfvars` exactly match
the repo you pushed to (`<owner>/<repo>`, lowercase, no `https://`). If you
change them, re-run `terraform apply` to update the trust policy.

**CI builds but the site shows old content.**
You hit the 60-second `index.html` edge cache. Either wait 60s, or check that
the invalidation step ran successfully (`aws cloudfront create-invalidation`
needs `cloudfront:CreateInvalidation`, which the IAM role does have). On
Pages, this doesn't apply — each deploy replaces the whole artifact.

**Hashed assets 404 on the Pages mirror.**
This happens if `vite build` was run without `BASE_PATH=/<repo>/`. The
`deploy-pages.yml` workflow sets it automatically; if you're building by hand
for Pages, run `BASE_PATH=/<repo>/ npm run build`. The AWS path never sets it
(`base` defaults to `/`).

**Deep links 404 on the Pages mirror.**
GitHub Pages has no server-side SPA fallback. The workflow copies
`dist/index.html` → `dist/404.html` to replicate the AWS 404→`index.html`
behavior. If you're deploying another way (e.g. via the `gh-pages` branch
manually), make sure that copy step happens. Alternatively, use a hash router
in the SPA.

**`./scripts/bootstrap-backend.sh` errors that `infra-bootstrap/` doesn't exist.**
See [A.1](#a1-bootstrap-the-terraform-state-backend-one-time) — either create
the tiny `infra-bootstrap/` stack (one `aws_s3_bucket` with versioning + SSE),
or create the state bucket directly with the AWS CLI commands shown there,
then set `bucket` in `infra/versions.tf`.

**Local `npm run dev` works but the production build looks different.**
Run `npm run build && npm run preview` — this serves the actual production
bundle locally (default port 4173), so you see exactly what each deploy path
will ship.

**Want to disable the free Pages mirror temporarily?**
Set the repo variable `DEPLOY_PAGES` to anything other than `true` (or delete
it). The workflow is gated on `vars.DEPLOY_PAGES == 'true'` and will skip.
The AWS path is unaffected.

## Tear-down (destroy everything)

### Tear down the AWS stack

```bash
cd infra
terraform destroy              # destroys every resource created by this stack
```

`force_destroy_bucket = true` (the default) lets Terraform delete the S3
origin even though it has objects. The CloudFront distribution is disabled
and deleted (takes ~10–15 minutes); the Route 53 records, ACM cert, IAM
role/policy, SNS topic, and alarms are all destroyed in the same plan.

To also destroy the remote-state bucket (one of the few resources not in the
main stack):

```bash
aws s3 rb s3://<your-tfstate-bucket> --force --versioning
# then manually delete versions, or empty the bucket first
```

### Tear down the Pages mirror

Set `DEPLOY_PAGES` != `true` (or delete it) to stop new deploys, and either
delete the repo's Pages deployment (Settings → Pages → unlpublish) or simply
leave it — Pages incurs no cost.

## Lessons learned

- **Svelte compiles away.** A framework that ships no runtime is the perfect
  match for an edge-cached portfolio: tiny first paint, and the few kilobytes
  you do ship are content-hashed by Vite so they cache forever.
- **One `index.html`, client-side routing.** A single shell means a dead-simple
  cache strategy (one short-TTL HTML + many immutable assets), and the
  CloudFront 404 → `index.html` 200 fallback keeps deep links working.
- **OAC over OAI.** Origin Access Control is the modern path; OAI is legacy.
  The bucket policy uses `AWS:SourceArn` so multiple distributions can't
  accidentally share access.
- **Place ACM in `us-east-1`.** A CloudFront hard requirement; the root
  `versions.tf` declares a dedicated `aws.us_east_1` provider alias, and the
  `acm_cert` module inherits it via `providers = { aws = aws.us_east_1 }`.
- **Don't long-cache `index.html`.** A portfolio changes occasionally, but when
  it does you want it to show fast; 60s TTL + wildcard invalidation is the
  right trade-off.
- **Bootstrap outside the backend.** The remote state bucket can't be created
  by the same stack that needs it. A tiny separate bootstrap stack with local
  state is the cleanest one-time answer.
- **GitHub OIDC > static keys.** No secret rotation, no leak risk, no
  `AWS_SECRET_ACCESS_KEY` sitting in the GitHub UI.
- **One source, two deploy targets.** Env-driven `base` in `vite.config.js`
  means the AWS and Pages builds share 100% of their source — no code forks,
  no diverging content files. The only difference is one environment variable
  at build time.