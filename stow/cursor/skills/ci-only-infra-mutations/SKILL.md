---
name: ci-only-infra-mutations
description: >-
  Hard guardrails: never run AlloyDB/Flyway DB migrations against shared
  development or production from a laptop or agent; never push Docker images to
  Artifact Registry (GAR) without the user's explicit confirmation in this turn.
  CI (GitHub Actions) is the only path for image pushes and DB migrations. Use
  whenever the agent considers flyway, gcloud run jobs execute flyway-*, docker
  push to *.pkg.dev, gcloud artifacts, Cloud Build image push, Deploy Seeder /
  Deploy Flyway workflows, or applying schema changes to AlloyDB on
  indie-app-development / indie-app-prod.
---

# CI-only infra mutations (AlloyDB + GAR)

**Shared `development` and `production` schema and container images are CI-owned.**
Agents and local shells must not mutate them. Violating this breaks other
engineers' in-flight work (Flyway checksum / version skew, wrong images on
Cloud Run).

## Hard bans (no exceptions without an explicit user override in this turn)

### 1. Database migrations — AlloyDB dev & prod

Do **not** do any of the following against `indie-app-development` or
`indie-app-prod` (or their AlloyDB clusters) unless the user explicitly says in
**this conversation turn** to run a migration outside CI (rare; prefer refusing
and pointing at CI):

- `gcloud run jobs execute flyway-migration` / `flyway-migration-*`
- `gcloud run jobs update/deploy` that changes the flyway job image or env and
  then executes it
- Building a local Flyway image and pointing the Cloud Run flyway job at it
- `flyway migrate` / `repair` / `baseline` aimed at shared AlloyDB
- AlloyDB Admin `executeSql` (or Studio / proxy `psql`) that runs DDL
  (`CREATE` / `ALTER` / `DROP` / `COMMENT ON` schema objects) or updates
  `flyway_schema_history`
- Applying an unmerged branch's `internal/db/migrations/V*.sql` to shared DEV
  or PROD "to unblock" prove-dev, seeding, or debugging

**Allowed without extra confirmation:**

- Writing or renumbering migration files in the git working tree
- Running Flyway / migrations against **local** Docker Postgres only
- Read-only SQL against shared AlloyDB when the user asked for investigation
  (`SELECT` / `\d` style) and no schema change
- Telling the user which **GitHub Actions** workflow to run after merge
  (`Build` → flyway deploy on `main`, or the documented Deploy Flyway path)

**Correct path:** merge (or land on `main`) → CI builds the flyway image and
runs the Cloud Run flyway job. Do not short-circuit that with a laptop push.

### 2. Docker image pushes to Artifact Registry (GAR)

Do **not** push images to `*.pkg.dev` (e.g.
`us-east1-docker.pkg.dev/indie-app-development/containers/...`) unless the
user **explicitly confirms in this turn** that you may push (exact intent:
push this image to GAR). Prefer refusing and using CI.

Banned without that confirmation:

- `docker push` to any `*.pkg.dev` host
- `gcloud artifacts docker` / `gcloud builds submit` that publishes an image
- Tagging a locally built image onto a Cloud Run job/service that effectively
  publishes agent-built bits as the shared env's runtime

**Allowed without confirmation:**

- `docker build` locally for local use only (no push)
- Editing Dockerfiles / workflows so **CI** will build and push on the next
  pipeline run
- Pulling images for local debugging

**Correct path:** push git commits; let `cibuild` / deploy workflows build and
push to GAR.

## If blocked on prove-dev or "need the migration on DEV"

1. Stop. Do not migrate or push images.
2. Fix migration version collisions in git (e.g. renumber onto a free `V###`
   after `origin/main`).
3. Open / update a PR; wait for merge (or ask the user to run the Deploy
   Flyway / Build workflow from the approved branch if that is team policy).
4. Only after CI has applied the migration, continue seeding or API prove-out.

## Quick refuse lines

- Migration: "I can't run Flyway/AlloyDB migrations on shared DEV/PROD from
  here — CI owns that. I'll land the SQL in git; merge triggers the flyway
  job."
- GAR push: "I can't push to Artifact Registry without your explicit OK this
  turn — CI should publish images. Say 'push this image to GAR' if you really
  want a one-off."
