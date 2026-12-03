# Cross-Agent Low-Cost Model Delegation Matrix

Reference details for routing documentation tasks across **Antigravity**, **Claude Code**, **Gemini CLI**, and **OpenAI Codex CLI**.

---

## 1. Model Tier Mapping by Platform

| Platform | Primary Frontier Model (Keep for Planning) | Standard Doc Model (Technical Docs, Specs, Summaries) | Ultra-Low-Cost Model (Changelogs, Formatting, Boilerplate) |
| :--- | :--- | :--- | :--- |
| **Antigravity** | Default / Pro / Carbon | `Model: "flash"` | `Model: "flash_lite"` |
| **Claude Code** | Opus / Sonnet | `model: "haiku"` | `model: "haiku"` |
| **Gemini CLI** | Gemini Pro | `gemini-2.5-flash` (or latest `*-flash`) | `gemini-2.5-flash-lite` (or `*-flash`) |
| **OpenAI Codex** | GPT-5 / o3 | `gpt-5-mini` (or `o4-mini`) | `gpt-5-mini` (low reasoning effort) |

---

## 2. Prompt Template for the Delegated Worker

Pass a compact prompt shaped like this to the subagent:

```markdown
[DIRECT_DOC_WORKER]
Write or update the requested documentation directly using file tools. Do NOT spawn subagents.

## Target File
- Path: /absolute/or/repo/path/docs/architecture.md
- Action: Create / Overwrite

## Source Files to Read First
- src/api/routes.ts
- docs/context.md

## Key Facts & Decisions from Session
- Bullet 1...
- Bullet 2...

## Required Sections & Format
1. Overview
2. Architecture Diagram (Mermaid flowchart)
3. Configuration Table
4. Usage Examples

When finished, reply ONLY with the saved file path, line count, and a 3-bullet summary of sections written.
```

---

## 3. Platform-Specific Notes

### Antigravity
- Prefer `define_subagent` (`Name: "doc-writer"`, `EnableWriteTools: true`, `EnableSubagentTools: false`) once per conversation, then reuse `invoke_subagent(TypeName: "doc-writer", Model: "flash", ...)`.
- Remember reactive wakeup: after calling `invoke_subagent`, stop calling dependent tools and let Antigravity wake you when the worker replies (unless you have independent parallel work).

### Claude Code
- If `~/.claude/agents/doc-writer.md` is installed, invoke `subagent_type: "doc-writer"`—its YAML frontmatter already pins `model: haiku`.
- Otherwise, pass `model: "haiku"` explicitly on the `Task` / `Agent` tool call.

### Gemini CLI
- If `~/.gemini/agents/doc_writer.md` is installed, invoke the `doc_writer` subagent tool so work runs in an isolated Flash context window.

### OpenAI Codex CLI
- If `~/.codex/agents/doc-writer.toml` is installed, delegate to the `doc-writer` agent role.
- If invoking via CLI non-interactively from a wrapper script, use:
  `codex exec -m gpt-5-mini --full-auto "<compact brief>"` (only within approved workspace directories).
