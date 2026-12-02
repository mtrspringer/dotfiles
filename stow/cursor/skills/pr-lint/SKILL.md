---
name: pr-lint
description: >-
  Format Indie Health pull request titles to pass the shared pr-lint CI check
  (Conventional Commits + required scopes). Use when creating or editing a
  pull request with gh pr create / gh pr edit, when a PR title fails pr-lint,
  or when drafting a PR title for any indie-health/* repository.
---

# Indie Health PR title lint

Source of truth: [`indie-health/github-settings/.github/actions/pr-lint`](https://github.com/indie-health/github-settings/blob/main/.github/actions/pr-lint/action.yml) (`amannn/action-semantic-pull-request@v5`).

**Before** `gh pr create` or `gh pr edit --title`, validate the title against the rules below. Do not open the PR with a title that would fail.

## Required format

```text
type(scope): subject
```

| Part | Rule |
| --- | --- |
| `type` | One of: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert` |
| `scope` | **Required.** Exactly one of: `FLY-\d+`, `NDH-\d+`, `OPS-\d+`, `WDL-\d+`, or `deps` |
| `subject` | Imperative summary; **must not start with an uppercase letter** |

Examples that pass:

```text
feat(FLY-1806): add Homer and Wireshark investigation apps
fix(FLY-1714): correct rtpengine stats label cardinality
chore(deps): pin eve@sha256:abc1234 in overlays/dev
ci(FLY-1117): require pr-lint on gitops main
```

## Common agent failures (do not ship these)

| Bad title | Why it fails |
| --- | --- |
| `Add Homer GSM shells (FLY-1806)` | Missing `type(scope):` prefix |
| `feat: add Homer GSM shells` | Scope required |
| `feat(homer): add GSM shells` | Scope must be a ticket id or `deps` |
| `feat(FLY-1806): Add Homer GSM shells` | Subject starts with uppercase |
| `feat(FLY-1806): add Homer GSM shells.` | Prefer no trailing period (style; subjectPattern only bans leading caps) |

Put the Linear id in **`scope`**, not in a trailing `(FLY-…)` on the subject.

## Workflow

1. Infer `type` from the change (`feat` / `fix` / `chore` / …).
2. Infer `scope` from the ticket in the branch name, plan, or user message (`FLY-1234`). Use `deps` only for dependency / image-pin PRs with no ticket.
3. Write a lowercase-leading `subject` (e.g. `add …`, `fix …`, `pin …`).
4. Assemble `type(scope): subject` and use that exact string as `--title`.
5. If pr-lint already failed on an open PR, fix with:
   ```bash
   gh pr edit <n> --title 'type(scope): subject'
   ```

## Escapes (rare)

- Label `ignore-pr-lint` or `emergency` skips validation (do not use for normal work).
- Title prefixed with `[WIP]` is allowed while work-in-progress (`wip: true`).

## Optional Linear verify

Some workflows pass `verify: true` and check that `FLY|NDH|OPS|WDL-\d+` exists in Linear. Prefer a real ticket scope; do not invent ids.
