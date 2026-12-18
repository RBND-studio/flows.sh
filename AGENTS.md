# AGENTS.md

Instructions for coding agents working in this repository. Claude Code and other tools read it directly.

This repo is a read only mirror of the Flows website, docs and design system, synced from a private repo with the proprietary code (dashboard, API, workers) removed. Pull requests for the website and docs are welcome; see `CONTRIBUTING.md`. The Flows SDKs live in `RBND-studio/flows-sdk`.

## Layout

| Path | What |
| --- | --- |
| `apps/web` | The website at flows.sh: Next.js App Router, MDX content in `src/markdown/` (blog, changelog, glossary) |
| `apps/docs` | The docs at flows.sh/docs: Next.js with Fumadocs, pages in `src/content/` |
| `packages/ui`, `packages/icons` | Design system (Panda CSS, Radix, Storybook) and icon components |
| `packages/shared`, `packages/types`, `packages/telemetry` | Shared utilities, types and frontend telemetry |
| `examples/` | Standalone example apps (own pnpm workspace) |
| `skills/` | Agent skills for installing and using the Flows SDK |

## Working here

- Node 26 (`.nvmrc`) and pnpm (`npm install -g corepack && corepack enable pnpm`; Node 26 no longer bundles Corepack), then `pnpm install`. The lockfile is not mirrored, so versions may drift from production.
- `pnpm web dev` (port 6002), `pnpm docs dev`, `pnpm ui dev` (Storybook, port 6006).
- Docs pages: MDX with `title` and `description` frontmatter, listed in the folder's `meta.json` (which sets the sidebar order). Moving a page needs a redirect in `apps/docs/next.config.mjs`.
- UI: build with `ui` components and Panda tokens, never raw colour or spacing values. New icons: add the component, export it from `packages/icons/index.ts`, run `pnpm icons optimize`.
- Before you finish: `pnpm lint` (oxlint), `pnpm tsc`, `pnpm spellcheck`, `pnpm lint:md`, and open every page you changed in the dev server.
- Code style: TypeScript, oxfmt formatting (100 columns, 2 spaces, double quotes; `pnpm fmt <paths>` on the files you changed, not the whole repo), `import type` for types, kebab case file names, named exports.
- Comments are rare: add one only where a reader would otherwise get the code wrong (a non obvious reason, a constraint, a workaround). They describe the code as it is now, never how it changed; history belongs in the commit message.
- Copy: no em dashes, en dashes or hyphens as punctuation in prose; rewrite the sentence instead.
- Commits and PR titles follow Conventional Commits with a scope: `fix(web): ...`, `feat(docs): ...`.
