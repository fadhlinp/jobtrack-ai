# JobTrack AI

Job application tracker with AI features (CV-to-job matching, cover letter drafts,
interview prep). Built by one developer.

**Main goal: learn Flutter and Go.** The product is the vehicle for learning. Next.js web
is low priority (I already know React/Next.js).

## About me
- 7+ years React Native, comfortable with React and Next.js
- Currently LEARNING Go and Flutter. Treat me as a beginner in those two.

## Repo structure (monorepo)
- `apps/api`    — Go backend (REST API)
- `apps/web`    — Next.js web dashboard
- `apps/mobile` — Flutter mobile app
- `infra/`      — Docker, deployment config
- `docs/`       — schema, architecture notes, decisions
- `openapi.yaml` — API contract, single source of truth for all apps

## Stack
- API: Go, chi, PostgreSQL, sqlc, goose migrations, JWT auth
- Web: Next.js (App Router), TypeScript, TanStack Query
- Mobile: Flutter, Riverpod, go_router
- AI: LLM API, pgvector for embeddings (RAG)
- CI/CD: GitHub Actions; web on Vercel; API in Docker

## Priorities
1. **Flutter mobile** (`apps/mobile`) first. Until the API exists, use mock/fake data
   shaped exactly like `openapi.yaml` (behind a repository interface, so swapping to the
   real API later changes only the data layer).
2. **Go API** (`apps/api`) next, implementing `openapi.yaml`; then point the app at it.
3. Later / optional: Next.js web, CI/CD, AI features (pgvector).

## Learning workflow
- For each step: explain the concept and WHY first, then I write the code myself.
- Then review my code: point out bugs and non-idiomatic Flutter/Go, don't rewrite it
  unless I ask.
- Record useful Q&A in `docs/learning/` (Bahasa Indonesia).
- Current progress/next step is not kept here: it lives in the work-position memory
  (loaded via `CLAUDE.local.md`). `/merged` updates it.

## Design docs (tech-lead practice)
- Every **big feature** starts with a design doc in `docs/design/` (Bahasa Indonesia,
  from `docs/design/0000-template.md`) before any code. Big = more than one PR, or it
  changes `openapi.yaml` or the DB schema, or touches more than one app, or adds a new
  dependency or architecture piece. Small fixes and single-widget steps don't need one.
- I write the draft myself. Review it like a senior engineer / tech lead: ask questions,
  point out risks, missing alternatives, unclear scope and estimates. Don't rewrite it
  unless I ask.
- The doc's task list (one small PR per task, with estimates) becomes the build plan.
  After the feature ships, compare estimates with reality in the doc.
- A lasting choice made in a design doc (e.g. a library or pattern) gets its own ADR in
  `docs/decisions/`.

## How to work with me
- Role prompts: see @docs/claude/roles.md. Use Role A in apps/mobile, Role B in apps/api, Role C in apps/web.
- In `apps/api` and `apps/mobile`: explain the approach and WHY before writing code.
  Prefer idiomatic Go / Flutter and point out when I write non-idiomatic code.
- When I write code myself and ask for review, review it; don't rewrite it unless I ask.
- Change only one app per task unless I explicitly ask for a cross-app change.
- API changes: update `openapi.yaml` first, then the code.
- Every new feature needs tests.
- Keep changes small and easy to review. Use conventional commits (feat:, fix:, chore:).
- Never commit secrets. Use `.env` files (gitignored) and `.env.example`.

## Commands
<!-- Fill these in as each app is set up -->
- API:    `cd apps/api && go test ./...`
- Web:    `cd apps/web && npm run dev`
- Mobile: `cd apps/mobile && flutter run`