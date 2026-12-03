# Company Global AI Skills (`ai-global-skills`)

Unified, cross-platform global skills for **Claude Code**, **Gemini CLI**, **Google Antigravity**, and **OpenAI Codex CLI**.

---

## Included Global Skills

| Skill Name | Purpose | Agents Supported |
| :--- | :--- | :--- |
| **`low-cost-doc-writer`** | Routes documentation writing, formatting, and summarization (`*.md`, `README.md`, specs, changelogs, API docs) to a lower-cost subagent model (`flash` / `flash_lite`, `haiku`, `gpt-5-mini`) while keeping reasoning in the primary session. | Antigravity, Claude Code, Gemini CLI, Codex |
| **`review-implementer`** | **2-Agent Coworking Protocol:** Coordinates two independent agents as `implementer` ↔ `reviewer` across $N$ iterative rounds via a shared `CURRENT_DOER.md` atomic turn-lock file and versioned `v0..vN` reviews/responses. | Antigravity, Claude Code, Gemini CLI, Codex |
| **`review-implementer-tester`** | **3-Agent Coworking Protocol:** Coordinates three independent agents across a `implementer` → `tester` → `reviewer` quality ring per round via `CURRENT_DOER.md`, ensuring independent empirical testing before peer review. | Antigravity, Claude Code, Gemini CLI, Codex |

---

## 1-Command Company Global Install

Clone once and run `--symlink` so any future `git pull` updates **all skills across all 4 tools** automatically:

### macOS / Linux
```bash
git clone https://github.com/lixinsbgtf/ai-global-skills.git ~/.ai-global-skills
~/.ai-global-skills/scripts/install-global.sh --symlink --with-global-rules
```
*(Or use `--copy` instead of `--symlink` if installing from a zip or shared network drive.)*

### Windows (PowerShell)
```powershell
git clone https://github.com/lixinsbgtf/ai-global-skills.git "$HOME\.ai-global-skills"
& "$HOME\.ai-global-skills\scripts\install-global.ps1" -WithGlobalRules
```

---

## How to Use the Multi-Agent Cowork Skills

### Option A: 2-Agent (`review-implementer` — e.g., Antigravity + Claude Code)
1. **In Agent 1 (Implementer):**
   > *"Use `review-implementer` as `implementer` for 3 rounds to design/build X."*
2. **In Agent 2 (Reviewer):**
   > *"Use `review-implementer` as `reviewer`—check `CURRENT_DOER.md` and run your review round."*

### Option B: 3-Agent (`review-implementer-tester` — e.g., Antigravity + Codex + Claude Code)
1. **In Agent 1 (Implementer):**
   > *"Use `review-implementer-tester` as `implementer` for 3 rounds on feature X."*
2. **In Agent 2 (Tester):**
   > *"Use `review-implementer-tester` as `tester`—check `CURRENT_DOER.md`, run empirical tests, and write `tests/test_report_v1.md`."*
3. **In Agent 3 (Reviewer):**
   > *"Use `review-implementer-tester` as `reviewer`—audit both the implementation and `tests/test_report_v1.md`, write `reviews/review_v1.md`, and advance `CURRENT_DOER.md`."*

---

## Global Paths Configured Automatically

| Tool | Global Skills Directory | Companion Low-Cost Subagent |
| :--- | :--- | :--- |
| **Antigravity** | `~/.gemini/config/skills/<skill-name>/` | Runtime `define_subagent` + `invoke_subagent` (`flash` / `flash_lite`) |
| **Claude Code** | `~/.claude/skills/<skill-name>/` | `~/.claude/agents/doc-writer.md` (`haiku`) |
| **Gemini CLI** | `~/.gemini/skills/<skill-name>/` | `~/.gemini/agents/doc_writer.md` (`gemini-2.5-flash`) |
| **OpenAI Codex** | `~/.codex/skills/<skill-name>/` | `~/.codex/agents/doc-writer.toml` (`gpt-5-mini`) |
| **Universal** | `~/.agents/skills/<skill-name>/` | Cross-agent standard |
