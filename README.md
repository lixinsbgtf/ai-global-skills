# Company Global Skill: `low-cost-doc-writer`

A unified, cross-platform AI skill package for **Claude Code**, **Gemini CLI**, **Google Antigravity**, and **OpenAI Codex CLI**.

Whenever an engineer asks an agent to create, update, format, or summarize documentation (`*.md`, `README.md`, specs, changelogs, API docs, runbooks), the primary frontier model prepares a short bullet brief and **delegates the actual prose writing to a lower-cost model** (`flash` / `flash_lite`, `haiku`, or `gpt-5-mini`).

---

## How Each Tool Executes It

| Tool | Global Skill Path | Companion Subagent | Low-Cost Model Used |
| :--- | :--- | :--- | :--- |
| **Antigravity** | `~/.gemini/config/skills/low-cost-doc-writer/` | Runtime `define_subagent` + `invoke_subagent` | `flash` or `flash_lite` |
| **Claude Code** | `~/.claude/skills/low-cost-doc-writer/` | `~/.claude/agents/doc-writer.md` | `haiku` |
| **Gemini CLI** | `~/.gemini/skills/low-cost-doc-writer/` | `~/.gemini/agents/doc_writer.md` | `gemini-2.5-flash` |
| **OpenAI Codex** | `~/.codex/skills/low-cost-doc-writer/` | `~/.codex/agents/doc-writer.toml` | `gpt-5-mini` (low effort) |
| **Universal** | `~/.agents/skills/low-cost-doc-writer/` | — | Cross-agent standard |

---

## 1-Command Company Rollout

Commit this `company-global-skills` folder to a shared internal Git repo (e.g., `company-ai-skills`) and have developers run the installer once on their workstation:

### macOS / Linux
```bash
chmod +x ./scripts/install-global.sh

# Recommended: install skill + subagent profiles + global always-on reminder rule
./scripts/install-global.sh --symlink --with-global-rules

# Or copy files instead of symlinking (best if installing from a shared drive / zip):
./scripts/install-global.sh --copy --with-global-rules
```

### Windows (PowerShell)
```powershell
.\scripts\install-global.ps1 -WithGlobalRules
```

---

## Optional: Per-Repo Workspace Installation (Zero Machine Setup)

If you also want a specific Git repository to enforce this automatically for contributors who haven't run the global installer yet, copy `skills/low-cost-doc-writer` into `.agents/skills/low-cost-doc-writer/` at the root of that repo and include `rules/doc-routing-rule.md` inside the repo's `AGENTS.md` / `CLAUDE.md` / `GEMINI.md`.

---

## Package Contents

- `skills/low-cost-doc-writer/SKILL.md` — Core progressive-disclosure skill compatible with all 4 tools, including anti-recursion guardrails (`[DIRECT_DOC_WORKER]`).
- `skills/low-cost-doc-writer/references/agent-delegation-matrix.md` — Detailed prompt handoff template and platform-specific model mappings.
- `agents/claude/doc-writer.md` — Claude Code subagent pinned to `haiku`.
- `agents/gemini/doc_writer.md` — Gemini CLI subagent pinned to `gemini-2.5-flash`.
- `agents/codex/doc-writer.toml` — Codex CLI worker role pinned to `gpt-5-mini`.
- `rules/doc-routing-rule.md` — Optional 2-bullet always-on policy snippet for global `GEMINI.md`, `CLAUDE.md`, and `AGENTS.md`.
- `scripts/install-global.sh` & `scripts/install-global.ps1` — Idempotent global installers for macOS, Linux, and Windows.
