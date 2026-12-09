# Roastnode Agent Guide

Roastnode is a private, self-hostable coffee tracking app for shared household workspaces. Treat `Workspace` as the ownership and authorization boundary.

This file is the short operating guide for coding agents. Durable product decisions live in `docs/`; keep this file compact and link to the relevant docs instead of copying slice-level detail here.

## Start Here

- Read `docs/README.md` for the documentation map.
- Read `docs/status.md` for what is built and what changed.
- Read the specific docs for the area you are touching before editing code.
- Update docs when a decision affects setup, architecture, data ownership, security, or deployment.

## Current Direction

- Build a Rails monolith with Hotwire, Turbo, Stimulus, Tailwind CSS, PostgreSQL, Active Storage, and Solid Queue.
- Prefer Rails-native, boring security patterns over custom cleverness.
- Store measurements in canonical metric units: grams, seconds, Celsius.
- Keep data private by default. Do not leak passwords, sessions, invite tokens, signed media URLs, raw private media URLs, environment variables, or infrastructure secrets.
- Recipe profiles are now an active private workspace area; see `docs/recipe-profiles.md` before changing recipe behavior.

## Working Rules

- Do not create a nested `roastnode/` app directory. The Rails app lives at the repository root.
- Keep current solo development on `main`. Do not create separate Git branches or worktrees unless the user explicitly asks to re-enable branching for a specific task.
- Commit often with descriptive commit messages, especially after finishing a request.
- Protect user changes. Do not revert unrelated local edits.
- Use `current_workspace`, `current_membership`, and `current_workspace_policy` from `ApplicationController` instead of ad hoc workspace lookups in controllers.
- Add authorization and workspace-isolation tests whenever adding workspace-scoped behavior.
- Public brew pages and public media must use curated `PublicBrewShare` snapshots and opaque public media handles. Public bean pages and selected bean media must use curated `PublicBeanShare` snapshots, selected bean-photo allowlists, and opaque public media handles. Public recipe pages and selected recipe media must use curated `PublicRecipeShare` snapshots, selected recipe-photo allowlists, and opaque public media handles. Public and private photo delivery should stream only safe raster image types. Do not expose private notes, raw media routes, signed Active Storage URLs, raw record/database IDs, raw attachment IDs, original filenames, raw share tokens in logs, user emails, invite/session/admin/export/backup/env data, or private costs. Separately entered, explicitly published bean-share prices are allowed; see `docs/public-bean-collections.md`.
- Owners and admins manage workspace settings and invite links. Members can write normal workspace data. Viewers are read-only.
- Workspace settings are singleton active-workspace routes and should not accept workspace IDs.
- Agents may automatically use the visual companion/in-app Browser for local visual checks without asking first.

## Product Docs By Area

- Workspace ownership, roles, invites, and active-workspace routing: `docs/workspace-core.md`
- Workspace settings, logo/banner, and currency: `docs/workspace-settings.md`
- Account labels, email placement, avatars, and public banners: `docs/account-privacy.md`
- Decimal parsing, comma-friendly measurement inputs, and user number/time formats: `docs/formatting.md`
- Espresso logging, bean/equipment basics, inventory, and last-brew defaults: `docs/coffee-core.md`
- Espresso cupping requests, first-access expiry, Guest feedback, public privacy, and backup lifecycle: `docs/cupping-requests.md`
- External/purchased coffee logging, comparison, sharing, and privacy: `docs/external-coffees.md`
- Recipe profiles, exact targets, snapshots, guided logging, and public recipe sharing: `docs/recipe-profiles.md`
- Brew form focus and hidden-field preferences: `docs/brew-form-preferences.md`
- Browser-local espresso draft recovery: `docs/brew-draft-recovery.md`
- Parallel espresso logs and exact grinder-use chronology: `docs/parallel-coffees.md`
- Brew corrections and inventory-safe update/delete helpers: `docs/brew-corrections.md`
- Bean lifecycle, deletion, inventory corrections, analytics, and Beanconqueror import: `docs/coffee-core.md`, `docs/bean-danger-zone.md`, `docs/inventory-adjustments.md`, `docs/bean-analytics.md`, `docs/beanconqueror-import.md`
- Hero Brew Card, brew detail cross-links, and mobile back-link behavior: `docs/brew-card.md`, `docs/navigation.md`
- Public brew sharing, public notes, affiliate links, password gates, and public media privacy: `docs/public-brew-sharing.md`
- Grouped public bean collections, ranking, bag linking, exclusions, and deliberate public prices: `docs/public-bean-collections.md`
- Public bean sharing, all-brew summaries, password gates, and selected bean-photo privacy: `docs/public-bean-sharing.md`
- Equipment, equipment events, and preparation tools: `docs/equipment-lifecycle.md`, `docs/equipment-events.md`, `docs/preparation-tools.md`
- Workspace analytics: `docs/statistics.md`
- Private media, thumbnails, crop/primary/remove routes, and media authorization: `docs/private-media.md`
- Workspace export and media ZIPs: `docs/workspace-export.md`
- Instance admin and instance backups: `docs/instance-admin.md`, `docs/backup-system.md`
- Demo data: `docs/demo-data.md`
- Typography and branding assets: `docs/typography.md`, `docs/branding.md`
- Local setup, ports, Docker Compose, and production notes: `docs/setup.md`, `docs/production-self-hosting.md`

## Local Development

- Prefer host port `3001` for the web server.
- Prefer host port `5433` for PostgreSQL because another local project owns `5432`.
- Docker Compose should run alongside other local projects without taking common host ports unnecessarily.
- The current Compose image is `postgres:17.12`; see `docs/setup.md` for setup commands.
- After finishing user-facing product changes, start the local development server so the user can check the result. Run `bin/dev` inside the `roastnode-dev` tmux session, and stop that session through tmux instead of leaving the server attached to a foreground agent command. Make sure other clients on the network can reach the server via DNS.
- Release tags are `vX.Y.Z`, with `X` up to 2 digits, `Y` up to 3 digits, and `Z` up to 4 digits. Unless User explicitly says this is a minor release, increment `Z` by 1 from the latest release tag, so `v0.9.9` is followed by `v0.9.10`.
- A request to deploy authorizes the release tag, public changelog, and deployment. For tag-only requests, ask the user to approve the changelog unless they already approved it or waived review. Summarize changes since the last release in the annotated tag, confirm that Gitea mirrored the tag to GitHub, and report the result.
