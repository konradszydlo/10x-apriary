# Apriary Summary

Automated MVP web application that generates concise summaries of beekeeping work from CSV imports and manual entries. Designed for small apiary owners to speed up logging and reviewing hive work by combining CSV ingestion, AI summarization (via OpenRouter), and simple CRUD with Supabase-backed authentication and storage.

## 10x Astro Starter

Project is build on Astro Starter. A modern, opinionated starter template for building fast, accessible, and AI-friendly web applications.

## Table of contents
- [Project name](#apriary-summary)
- [Project description](#apriary-summary)
- [Tech stack](#tech-stack)
- [Getting started locally](#getting-started-locally)
- [Available scripts](#available-scripts)
- [Project scope](#project-scope)
- [Project status](#project-status)
- [License](#license)

## Tech stack
- Frontend: Astro 5 (static + islands) with React 19 for interactive components
- Language: TypeScript 5
- Styling: Tailwind CSS 4, shadcn/ui components
- Backend: Supabase (Postgres + Auth + Row-Level Security)
- AI integration: OpenRouter.ai (economical mode for generation)
- CI / Hosting: GitHub Actions (recommended), DigitalOcean (Docker)

## Getting started locally

Prerequisites
- Node.js (18+) and npm (or yarn/pnpm)
- A Supabase project (for database + auth) or local Supabase instance
- OpenRouter API key (or other supported model key via OpenRouter)

Recommended environment variables (create a .env file)
- SUPABASE_URL — your Supabase project URL
- SUPABASE_ANON_KEY or SUPABASE_SERVICE_KEY — Supabase keys (use service key for migrations/private server tasks)
- OPENROUTER_API_KEY — API key for OpenRouter.ai
- (Optional) NODE_ENV, PORT, and other deployment vars

Quick start
1. Clone the repo
   git clone <repo-url>
   cd 10x-apriary

2. Install dependencies
 ```bash
   npm install
```

3. Create .env
   - Copy or create a .env file and set SUPABASE_URL, SUPABASE_KEY, OPENROUTER_API_KEY.
   - Note: .env.example is not provided in this repo — consider adding one.

4. Start development server
```bash
npm run dev
```
   - Opens an Astro dev server (default port displayed in console)

5. Build / Preview
   - Build: 
   ```bash
   npm run build
   ```
   - Preview production build:
   ```bash 
   npm run preview
   ```

Database & Supabase notes
- Create a Supabase project and set up tables for:
  - summaries (records with date, hive number, observation, special_feature, generated_by_ai flag, owner_id, etc.)
  - summary_events (generate, edit, accept, delete; store summary_id, user_id, timestamp)
  - users handled via Supabase Auth
- Enable Row-Level Security (RLS) and implement policies so users access only their rows (per PRD).
- Migrations: use supabase CLI or SQL migration flow — no migrations are included in this repository.

CSV import expectations
- UTF-8 encoding, separator `;`, includes header row.
- Each CSV row becomes one summary processed by AI (if valid).
- Observation field must be between 50 and 10,000 characters (trimmed) — invalid rows are ignored.

## Available scripts
Scripts from package.json:
- npm run dev — start Astro dev server
- npm run build — build for production
- npm run preview — preview production build locally
- npm run astro — run Astro CLI
- npm run lint — run ESLint over the repo
- npm run lint:fix — run ESLint with --fix
- npm run format — run Prettier to format files

## Project scope

In-scope (MVP)
- User authentication and account management (Supabase)
- CSV import with defined structure (UTF-8, `;`, header)
- Batch AI generation of summaries via OpenRouter (economic mode)
- Full CRUD for summaries (create manual, import/generate, read list, inline edit, delete)
- "Accept" action on summaries which logs acceptance events (summary_id, user_id, timestamp)
- Event logging for generate/edit/accept/delete to support metrics

Out of scope (for MVP)
- Import formats other than CSV (PDF, DOCX)
- Sharing summaries between users
- Soft-delete or versioning of summaries
- Advanced duplicate detection or automated retries
- Built-in advanced reporting/analytics UI
- Mobile native apps

## License

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

This project is licensed under the MIT License — see the `LICENSE` file for details.

## Additional resources & notes
- PRD and tech notes: see .ai/prd.md and .ai/tech-stack.md for detailed product requirements and stack rationale.
- Supabase docs: https://supabase.com/docs
- OpenRouter: https://openrouter.ai