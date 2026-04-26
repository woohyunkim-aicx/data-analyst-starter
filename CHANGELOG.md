# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] — 2026-04-26

### Added — Harness elements from sister tooling

#### Runtime policies (`runtime/`)
- `RULES.md` — 10 hard feedback rules (KST timezone, divide-by-zero guard, p-hacking ban, definition agreement, PII strict, no guessing, notebook structure, etc.)
- `TRIGGERS.md` — workflow auto-trigger matrix (input data → action, analysis → action, SQL → action, learning → action, output → action, safety → action, memory → action) with priority order
- `PIPELINES.md` — 6 explicit agent chains (new analysis, A·B, large data, PII safety, Zeppelin import, learning mode)
- `CODING-STANDARDS.md` — analyst-specific naming, notebook cell structure, missing-data handling, SQL standards, period-over-period guards, viz standards
- `SKILL-PRIORITY.md` — process > implementation > analysis > output ordering rule

#### Memory 4-type system (`memory/`)
- `MEMORY.md` index with type taxonomy (user/feedback/project/reference) + save/recall policy
- `memory/feedback/` `memory/project/` `memory/reference/` directories with `.gitkeep`
- `/das-memory` command (list / add / recall / remove subcommands)

#### Pre-share guard
- `/pre-share` command — 7-point checklist before sharing analysis externally
- `skills/pre-share-checklist/SKILL.md` — PII / company secrets / masking verification / metric definition / data source / confounders / statistical safety
- Channel-specific extra guards (Slack, Notion, Confluence, email, public)

#### Model tier alignment with user policy
- `analysis-planner` agent: sonnet → **opus** (big-picture hypothesis tree work)
- `pii-sentinel` agent: haiku → **sonnet** (NO haiku per user global policy "stability > speed")
- All agents now have explicit `model:` declaration with rationale

### Changed
- `lib/apply-config.sh` — generated `PROFILE.md` now imports all 5 runtime policies + memory MEMORY.md
- `lib/detect.sh` `OUR_COMMANDS` array — added `das-memory`, `pre-share`
- `lib/detect.sh` `OUR_SKILLS` array — added `pre-share-checklist`
- `plugin.json` and `marketplace.json` description updated to reflect v0.2 scope

### Notes
- All v0.1 coexistence guarantees preserved (no external file modification, opt-in single-line CLAUDE.md import only, clean uninstall)
- Memory files (`memory/{feedback,project,reference}/*.md`) are user-specific — not committed (`.gitignore` updated)

---

## [0.1.0] — 2026-04-26

### Added — Initial release

#### Plugin scaffold
- `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` (marketplace-installable)
- `hooks/hooks.json` registering 3 PII guards

#### Slash commands (14)
- `/das-init` — main entry: env audit + 2-step interview + additive apply
- `/das-detect` — env audit only (CONFLICTS.md + IMPROVEMENT-PROPOSAL.md)
- `/das-uninstall` — clean removal with global-import line cleanup
- `/das-status` — current plugin state
- `/das-config` — change PII strength / DW priority / domain metrics
- `/sql-help` — SQL writing/debugging/optimization across BigQuery/Presto/Spark/Postgres
- `/eda` — CSV → EDA notebook (PII-scanned, Korean font preset)
- `/analysis-brief` — analysis 1-pager (8 sections)
- `/metric-agreement` — PM/analyst metric agreement template (NEW)
- `/notion-export` — convert results to Notion-compatible markdown
- `/slack-summary` — convert results to Slack message format
- `/zeppelin-import` — split Zeppelin `.json` notes into `.py` / `.sql`
- `/redash-fetch` — bring Redash queries into Claude Code (no API keys)
- `/pii-scan` — manual PII scan of files/CSV/SQL output

#### Subagents (5)
- `sql-mentor` (sonnet) — multi-dialect SQL with Korean teach mode
- `data-explainer` (sonnet) — friendly Korean code/library explanations
- `analysis-planner` (sonnet) — analysis topic planning using analyst frameworks
- `eda-runner` (sonnet) — EDA automation (code generation only, no auto-execution)
- `pii-sentinel` (haiku) — fast PII detection

#### Skills (14)
- DW dialects: `bigquery-patterns`, `presto-trino-patterns`, `spark-sql-patterns`
- Workflow: `pandas-eda`, `redash-zeppelin-bridge`
- Frameworks: `analyst-frameworks` (PM skills re-framed), `analysis-brief-template`
- Output formats: `notion-export-format`, `slack-summary-format`
- Safety: `pii-masking-rules` (Korean patterns + masking code)
- Domain: `delivery-domain-glossary` (filled at `/das-init`)
- **NEW**: `statistical-tests` — t-test, chi-square, A/B interpretation, 5 common pitfalls
- **NEW**: `large-data-patterns` — chunking / polars / duckdb / dask / parquet decision tree
- **NEW**: `metric-agreement-template` — PM-analyst metric alignment template

#### Hooks (3)
- `UserPromptSubmit` → block Korean PII in prompts (RRN, phone, credit card)
- `PreToolUse:Write|Edit` → block raw PII in files being written
- `PreToolUse:Bash` → block external transfer commands (curl/gh/aws/gcloud/scp) with PII payloads
- All hooks support `PII_OK.flag` session-scoped bypass

#### Library (read-only env audit + interview + apply)
- `lib/detect.sh` — bash 3.2+ compatible read-only audit, generates `CONFLICTS.md` + `IMPROVEMENT-PROPOSAL.md`
- `lib/interview.json` — 7-question template
- `lib/pii-patterns.json` — Korean PII regex catalog with severity + bypass spec
- `lib/apply-config.sh` — answers → `PROFILE.md`, opt-in single-line import to global `CLAUDE.md`

#### Documentation
- `README.md` (English) and `README-KR.md` (Korean)
- `INSTALL.md` (install/uninstall walkthrough)
- `CLAUDE.md` (plugin development guide)
- `docs/korean-pii-patterns.md` (PII regex reference + PIPA notes)
- `docs/dw-dialects.md` (BigQuery vs Presto vs Spark cheat sheet)
- `docs/workflow-recipes.md` (8 common end-to-end recipes)

### Coexistence guarantees
- Never modifies external files (one opt-in line in global `CLAUDE.md` only with explicit user yes)
- All slash commands use `das-` prefix or analyst-specific names to avoid collisions
- Subagent and skill names are unique vs popular plugins (verified: no overlap with `superpowers`, `harness-builder`, `sql-pro`)
- Clean uninstall via `/das-uninstall` removes plugin directory + opt-in import line

### Known limitations
- Hook system maturity varies by Claude Code version — verify with `/das-status`
- `detect.sh` uses simplified patterns for Bash 3.2 compatibility
- Korean PII regex is not exhaustive — add via `/das-config`
- Domain glossary is delivery-rider centric — other domains fill via `/das-init`
