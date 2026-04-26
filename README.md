# data-analyst-starter

[English](./README.md) | [한국어](./README-KR.md)

> Korean data analyst onboarding for Claude Code.
> Environment audit → 2-step interview → additive setup. **Never modifies your existing settings.**

![Version](https://img.shields.io/badge/version-0.1.0-blue) ![License](https://img.shields.io/badge/license-MIT-green) ![Korean PII](https://img.shields.io/badge/PII-Korean%20patterns-red)

A Claude Code plugin built for data analysts at Korean companies (delivery, e-commerce, finance, etc.) where:
- You handle PII like rider/customer phone, RRN (주민번호), email — and your company strictly forbids leaking those to external LLMs
- You work across BigQuery + Presto/Trino + Spark/Hive + Zeppelin + Redash + spreadsheets
- You want SQL/EDA help **and** Korean-friendly explanations because you are also learning code
- You are early in the analyst → senior analyst journey and need analysis-planning frameworks (hypothesis tree, OST, A/B design) — not just SQL autocomplete

---

## Why this plugin?

The default Claude Code experience assumes a software engineer working on TypeScript or Python on their own laptop. A Korean data analyst working on rider operations has a very different context:

- **PII risk is the dominant risk.** A single leaked phone column can become a security incident. This plugin enforces a 3-layer Korean PII guard (prompt + write + bash) by default.
- **Multiple SQL dialects daily.** BigQuery for product analytics, Presto/Athena for raw logs, Spark/Hive in Zeppelin. The plugin has dialect-aware skills and a Korean cheat sheet.
- **Analysis is half SQL, half thinking.** The hardest part is "what should I analyze and what does the result mean." This plugin packages PM frameworks (brainstorming, OST, A/B design, statistical-tests) re-framed for analysts.
- **Korean as the working language.** Code stays in English; explanations and analysis briefs are in Korean.

---

## What you get

| Type | Count | Examples |
|---|---|---|
| Slash commands | 16 | `/das-init`, `/das-memory`, `/sql-help`, `/eda`, `/analysis-brief`, `/metric-agreement`, `/pre-share`, `/notion-export`, `/slack-summary`, `/zeppelin-import`, `/redash-fetch`, `/pii-scan`, `/das-status`, `/das-config`, `/das-detect`, `/das-uninstall` |
| Subagents | 5 | `sql-mentor` (sonnet), `data-explainer` (sonnet), `analysis-planner` (**opus**), `eda-runner` (sonnet), `pii-sentinel` (sonnet — no haiku, stability first) |
| Skills | 15 | BigQuery / Presto / Spark / pandas / analyst-frameworks / 1-pager / Notion·Slack format / PII masking / delivery glossary / Redash-Zeppelin / statistical tests / large-data / metric agreement / **pre-share checklist** |
| Runtime policies | 5 | `RULES.md` (10 hard rules) / `TRIGGERS.md` (auto-trigger matrix) / `PIPELINES.md` (6 chains) / `CODING-STANDARDS.md` / `SKILL-PRIORITY.md` |
| Memory | 4-type | user (PROFILE.md) / feedback / project / reference + MEMORY.md index |
| Hooks | 3 | UserPromptSubmit + PreToolUse:Write\|Edit + PreToolUse:Bash (all PII guards) |

---

## Quick start

### 1. Install via marketplace (recommended)

```
/plugin marketplace add woohyunkim-aicx/data-analyst-starter
/plugin install data-analyst-starter
```

### 2. Or install locally for development

```bash
git clone https://github.com/woohyunkim-aicx/data-analyst-starter.git
/plugin marketplace add /absolute/path/to/data-analyst-starter
/plugin install data-analyst-starter
```

### 3. Initialize

After restarting Claude Code:

```
/das-init
```

You will go through 3 phases automatically:
1. **Environment audit** (read-only) — scans your `~/.claude/`, writes `CONFLICTS.md` + `IMPROVEMENT-PROPOSAL.md`
2. **Second interview** — 7 questions: DW priority, BI tool, output channel, PII strength, domain metrics, rider ID pattern, global import opt-in
3. **Additive apply** — answers go to `PROFILE.md` inside the plugin directory. Your global `~/.claude/CLAUDE.md` is never touched unless you explicitly say yes to a single-line import

---

## Common workflows

### SQL debugging in your dialect
```
/sql-help This GROUP BY is too slow: SELECT region, COUNT(*) FROM rides ...
```
→ Auto-detects dialect, friendly Korean explanation, optimization suggestions with before/after.

### CSV → EDA
```
/eda ~/Downloads/rides_april.csv
```
→ Runs PII scan first, generates pandas EDA notebook with Korean font setup, lists distributions and outliers — does **not** auto-execute.

### Analysis 1-pager (the analyst's PRD)
```
/analysis-brief Why did rider 7-day activation drop in April?
```
→ 8-section 1-pager: problem · context · 3 hypotheses · segments · metrics · data sources · methods · decisions.

### PM/analyst metric agreement (start of every analysis)
```
/metric-agreement active rider rate, match rate
```
→ Generates a metric definition document to align with PM **before** you write SQL. Prevents the "what does this number actually mean" debate after the analysis is done.

### A/B test interpretation (statistical-tests skill)
```
Help me interpret this A/B result: A converted 100/1000, B converted 120/1000
```
→ 2-proportion z-test + 95% CI for both groups + effect size + ship/no-ship framework.

### Big CSV that pandas chokes on (large-data-patterns skill)
```
This 8GB CSV crashes pandas. What should I do?
```
→ Decision tree: parquet conversion → polars / duckdb / chunking / dask, with code samples.

### Notion / Slack output
```
/notion-export <analysis text>
/slack-summary <analysis text>
```
→ Markdown that pastes cleanly into Notion or Slack, no API calls. You paste manually.

---

## PII guard (the most important feature)

Three layers, all on by default:

1. **UserPromptSubmit hook** — blocks prompts containing Korean PII (RRN, phone, credit card, email patterns)
2. **PreToolUse:Write/Edit hook** — blocks writing files with raw PII
3. **PreToolUse:Bash hook** — blocks `curl`, `gh`, `aws s3 cp`, `gcloud storage cp`, `scp`, `rsync` with PII-containing payloads

### Temporary bypass

For urgent analysis where the guard is breaking your flow:
```bash
touch PII_OK.flag    # in your working directory
```
- Downgrades blocks to warnings for that session only
- **Delete it after the session** — the plugin will remind you

### Manual scan

```
/pii-scan ~/Downloads/result.csv
```
Reports per-pattern hit counts and recommended masking code (pandas).

---

## Coexistence policy

This plugin **never** does any of the following:
- Modify your existing `~/.claude/settings.json`
- Modify any global `agents/` `skills/` `commands/` files
- Disable or remove other plugins

This plugin **only** does:
- Operate inside its own directory (`~/.claude/plugins/data-analyst-starter/`)
- (Opt-in) Append a single-line import to your global `CLAUDE.md` — only if you answer "yes" during `/das-init`

Uninstall is one command:
```
/das-uninstall
```
Removes the plugin directory and (if you opted in) cleans up the import line.

---

## Domain customization

The plugin ships with a **delivery rider operations** glossary as a starting example (built for the Korean delivery platform context). You can replace it for your domain:

1. Run `/das-init` and provide your domain metrics in plain Korean
2. They are written into `skills/delivery-domain-glossary/SKILL.md`
3. Subsequent analyses reference your definitions, not the defaults

For e-commerce, fintech, content platforms etc., open an issue with your domain — we may add specific starter glossaries.

---

## Architecture

```
data-analyst-starter/
├── .claude-plugin/
│   ├── plugin.json
│   └── marketplace.json
├── commands/                       # 14 slash commands
├── agents/                         # 5 subagents
├── skills/                         # 14 skills
│   ├── bigquery-patterns/
│   ├── presto-trino-patterns/
│   ├── spark-sql-patterns/
│   ├── pandas-eda/
│   ├── analyst-frameworks/         # PM skills re-framed for analysts
│   ├── analysis-brief-template/
│   ├── notion-export-format/
│   ├── slack-summary-format/
│   ├── pii-masking-rules/          # Korean PII regex + masking code
│   ├── delivery-domain-glossary/   # Filled by /das-init
│   ├── redash-zeppelin-bridge/
│   ├── statistical-tests/          # NEW: t-test, chi-square, A/B interpretation
│   ├── large-data-patterns/        # NEW: chunking, polars, duckdb, dask
│   └── metric-agreement-template/  # NEW: PM-analyst alignment template
├── hooks/
│   ├── hooks.json                  # 3 hook entries
│   ├── pii-prompt-guard.sh
│   ├── pii-write-guard.sh
│   └── pii-bash-guard.sh
├── lib/
│   ├── detect.sh                   # Read-only env audit
│   ├── interview.json              # 7-question template
│   ├── pii-patterns.json           # Korean PII regex catalog
│   └── apply-config.sh             # Answers → PROFILE.md
├── docs/
│   ├── korean-pii-patterns.md
│   ├── dw-dialects.md
│   └── workflow-recipes.md
├── README.md / README-KR.md
├── INSTALL.md
├── CHANGELOG.md
└── CLAUDE.md                       # Plugin development guide
```

---

## Limitations

- Hook system is evolving. Some Claude Code versions may not run hooks — verify with `/das-status`
- `detect.sh` is written for Bash 3.2+ (macOS default) but uses simplified patterns for portability
- Korean PII regex are not exhaustive. Add company-specific patterns via `/das-config`
- The plugin's domain glossary is delivery-rider centric. Other domains will need to fill `delivery-domain-glossary` with their own definitions

---

## Contributing

Open an issue or PR on GitHub. Especially welcome:
- Domain-specific glossaries (fintech, e-commerce, content platforms)
- Additional Korean PII patterns
- Localization to other languages with strict PII regimes (Japanese, EU GDPR contexts)
- Statistical test recipes for analysis types not yet covered

## License

MIT
