# data-analyst-starter — Plugin Development Guide

This file is for **plugin maintainers**, not end users. End users read `README.md` / `README-KR.md`.

## Project type

Pure-markdown + bash + JSON Claude Code plugin. **No npm install. No build step.** Runs as-is from any directory once registered as a marketplace.

## Stack

- Markdown (skills, agents, commands)
- JSON (`plugin.json`, `marketplace.json`, `hooks.json`, `interview.json`, `pii-patterns.json`)
- Bash 3.2+ (hooks, lib scripts) — must run on macOS default Bash
- Python 3.6+ (only used by `apply-config.sh` for JSON parsing — sub-process, not a dependency)

## Repository layout

See `README.md` "Architecture" section for the canonical map. Quick reference:

- `commands/` — 14 slash commands (5 das- meta + 9 analyst workflow)
- `agents/` — 5 subagents (4 sonnet + 1 haiku)
- `skills/` — 14 skills, each in `skills/<name>/SKILL.md`
- `hooks/` — 3 PII guard scripts + `hooks.json` registry
- `lib/` — env audit, interview template, PII patterns, apply script
- `docs/` — supplementary references for users

## Hard constraints (do not violate)

1. **Additive only.** Never modify files outside the plugin directory, with the single exception of an opt-in line in `~/.claude/CLAUDE.md` (only on explicit user yes during `/das-init`).
2. **Read-only audit.** `lib/detect.sh` MUST NOT write anywhere outside `${CLAUDE_PLUGIN_ROOT}/`.
3. **Clean uninstall.** Anything the plugin adds outside its directory must be removable via `/das-uninstall`.
4. **PII guards always on.** PII hook scripts are non-negotiable — they protect users from accidental leaks. Bypass is `PII_OK.flag`, not configuration.
5. **Korean as the working language for users.** All user-facing text (command descriptions, agent prompts, README-KR.md) is Korean. Code identifiers, JSON keys, file paths stay English.
6. **Bash 3.2 compatibility.** macOS default is Bash 3.2. Avoid `mapfile`, associative arrays where possible, `[[ -v ]]`, and other Bash 4+ features.

## Coding conventions

### Slash commands

- File: `commands/<name>.md`
- Frontmatter: `description` (one sentence) + optional `argument-hint`
- Body: numbered procedure the LLM follows. Reference skills/agents by name.
- All names use `das-` prefix or analyst-specific term (sql-help, eda, analysis-brief etc.) — never collide with popular plugins.

### Agents

- File: `agents/<name>.md`
- Frontmatter: `name`, `description`, `model: sonnet|haiku`, `tools: <comma-separated>`
- Use `sonnet` for analysis/explanation, `haiku` only for fast pattern-matching (e.g. `pii-sentinel`)
- Body: persona + behavior rules. Avoid embedded code blocks > 30 lines (move to skills).

### Skills

- Directory: `skills/<name>/SKILL.md`
- Frontmatter: `name` (matches dir), `description` (one sentence — used by Claude to decide relevance)
- Body: reference material. Tables, code samples, decision trees.
- Skill > 500 lines = split into multiple skills

### Hooks

- File: `hooks/<purpose>.sh`, executable (`chmod +x`)
- Read JSON from stdin via `python3` sub-shell (not `jq` — not always installed)
- Exit 0 = pass, exit 2 = block (stderr shown to user)
- Always honor `PII_OK.flag` bypass

### JSON files

- 2-space indent
- Trailing newline
- Validate with `python3 -c "import json; json.load(open('<file>'))"` before commit

## Adding a new feature

### Adding a skill

```bash
mkdir -p skills/<name>
cat > skills/<name>/SKILL.md <<EOF
---
name: <name>
description: <one sentence>
---

# <Title>

...
EOF
```
Update `lib/detect.sh` `OUR_SKILLS=(...)` array to include new name. Update `README.md` and `README-KR.md` skill count.

### Adding a slash command

```bash
cat > commands/<name>.md <<EOF
---
description: <one sentence>
argument-hint: [optional hint]
---

# /<name>

...
EOF
```
Update `lib/detect.sh` `OUR_COMMANDS=(...)`. Update README counts.

### Adding a subagent

Same pattern. Use `sonnet` unless cost/latency clearly demands `haiku`. Update `lib/detect.sh` `OUR_AGENTS=(...)`.

### Adding a PII pattern

Edit `lib/pii-patterns.json`. Then add corresponding `grep -qE` line in:
- `hooks/pii-prompt-guard.sh`
- `hooks/pii-write-guard.sh`
- `hooks/pii-bash-guard.sh`

Update `docs/korean-pii-patterns.md` reference doc.

## Local development testing

```bash
# 1. Validate plugin scaffold
python3 -c "import json; json.load(open('.claude-plugin/plugin.json'))"
python3 -c "import json; json.load(open('.claude-plugin/marketplace.json'))"
python3 -c "import json; json.load(open('hooks/hooks.json'))"

# 2. Run env detect against a mock ~/.claude
MOCK=$(mktemp -d)
mkdir -p "$MOCK"/{agents,skills,commands,plugins}
echo "# mock" > "$MOCK/CLAUDE.md"
echo '{}' > "$MOCK/settings.json"
CLAUDE_HOME="$MOCK" CLAUDE_PLUGIN_ROOT="$PWD" bash lib/detect.sh
cat CONFLICTS.md
rm -rf "$MOCK" CONFLICTS.md IMPROVEMENT-PROPOSAL.md

# 3. Test PII hooks manually
echo '{"prompt":"010-1234-5678 test","cwd":"'"$PWD"'"}' | bash hooks/pii-prompt-guard.sh
# Expect: exit 2, stderr message about phone block

# 4. Test bypass
touch PII_OK.flag
echo '{"prompt":"010-1234-5678 test","cwd":"'"$PWD"'"}' | bash hooks/pii-prompt-guard.sh
# Expect: exit 0, warning message
rm PII_OK.flag

# 5. Real install in another machine
/plugin marketplace add /absolute/path/to/data-analyst-starter
/plugin install data-analyst-starter
# Restart Claude Code
/das-status
/das-init
```

## Release checklist

- [ ] All JSON validated
- [ ] All hook scripts executable (`chmod +x hooks/*.sh lib/*.sh`)
- [ ] `detect.sh` `OUR_*` arrays match actual filenames
- [ ] README.md and README-KR.md skill/command counts match
- [ ] CHANGELOG.md updated with version + date
- [ ] `plugin.json` version bumped
- [ ] `marketplace.json` version matches
- [ ] git tag matches version (e.g. `v0.1.0`)
- [ ] Tested install on a fresh machine

## Open work / TODO

- [ ] End-to-end test on a fresh dev environment with no prior plugins
- [ ] End-to-end test alongside `harness-builder` (sister plugin) — verify no conflict
- [ ] Add LICENSE file (MIT)
- [ ] Add CONTRIBUTING.md
- [ ] Marketplace submission
- [ ] Demo terminal GIF for README
- [ ] Domain glossary starter packs (fintech, e-commerce, content)

## Sister plugins

- `harness-builder` (`woohyunkim-aicx/harness-builder`) — generic project harness setup. Different scope: harness-builder works on a project; data-analyst-starter works on a user profile. They do **not** conflict — both can be installed simultaneously.
