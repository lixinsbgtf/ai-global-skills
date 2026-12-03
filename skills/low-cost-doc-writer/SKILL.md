---
name: low-cost-doc-writer
description: >-
  Routes documentation creation, updating, formatting, and summarization tasks
  to a lower-cost model subagent instead of consuming frontier model tokens.
  Activate this skill whenever the user asks to write, generate, update,
  summarize, or document content into Markdown (.md), READMEs, API docs,
  runbooks, specs, changelogs, or project documentation files.
---

# Low-Cost Documentation Writer Skill

Offload prose-heavy documentation generation and Markdown formatting to a lower-cost, high-speed model (`flash`, `flash_lite`, `haiku`, or `gpt-5-mini`) while keeping reasoning, verification, and architecture decisions in the primary session.

## 0. Anti-Recursion Guard (Check First)

If **any** of the following is true, **STOP delegating and write/edit the documentation directly**:
- Your prompt includes `[DIRECT_DOC_WORKER]` or assigns you the role `Documentation Writer` / `doc-writer` / `doc_writer`.
- Subagent/delegation tools are unavailable in your current environment.
- The change is trivial (≤ 15 lines edited in a single file, fixing typos, or answering in chat without writing a file).

---

## 1. Controller -> Low-Cost Worker Workflow

When a documentation task (> 15 lines or any new `.md` / doc file) is requested:

### Step 1: Assemble a Compact Handoff Brief (Do NOT Draft Full Prose)
Keep your own token output minimal. Prepare a structured brief containing:
1. **`[DIRECT_DOC_WORKER]` tag** (prevents worker recursion).
2. **Target File Path(s):** Absolute or repo-relative path(s) and mode (`create`, `overwrite`, or `edit`).
3. **Source Inputs:** Existing file paths for the worker to read directly, plus bullet-point facts/decisions from the current conversation that are not yet saved on disk.
4. **Structure & Style Constraints:** Target section headings, formatting rules (e.g., GitHub-flavored Markdown tables, Mermaid diagrams, clickable file links), and conciseness expectations.

### Step 2: Dispatch to Your Host Agent's Low-Cost Model
Use the native delegation mechanism matching your runtime environment (see [agent-delegation-matrix.md](./references/agent-delegation-matrix.md) for detailed examples):

* **Antigravity (`invoke_subagent` available):**
  1. Define a non-recursive writer once per conversation via `define_subagent`:
     - `Name`: `"doc-writer"`
     - `EnableWriteTools`: `true`
     - `EnableSubagentTools`: `false`
  2. Launch via `invoke_subagent`:
     - `TypeName`: `"doc-writer"` (or `"self"` if already configured, including `[DIRECT_DOC_WORKER]` in `Prompt`)
     - `Model`: `"flash"` for technical docs, specs, and research summaries; `"flash_lite"` for changelogs, boilerplate READMEs, or simple formatting
     - `Role`: `"Documentation Writer"`
     - `Prompt`: The compact handoff brief

* **Claude Code (`Agent` / `Task` tool available):**
  - Invoke the `doc-writer` subagent (installed at `~/.claude/agents/doc-writer.md`, pinned to `model: haiku`), **or** call the `Task` / `Agent` tool with `model: "haiku"` and pass the compact handoff brief.

* **Gemini CLI (subagent delegation available):**
  - Delegate to `doc_writer` (installed at `~/.gemini/agents/doc_writer.md`, pinned to a `flash` model) with the compact handoff brief.

* **OpenAI Codex CLI (Codex subagent / `codex exec` available):**
  - Delegate to the `doc-writer` worker profile (`~/.codex/agents/doc-writer.toml`, pinned to `gpt-5-mini`) or invoke a bounded worker using an economy/mini model (`gpt-5-mini` / `o4-mini`) with the compact handoff brief.

### Step 3: Verify Output
Once the low-cost worker completes:
1. Verify the target file exists and matches requested headings/constraints (check line count or skim structure rather than re-reading huge files end-to-end unless accuracy is high-stakes).
2. Report the completed file path(s) concisely to the user without repeating the full document in chat.
