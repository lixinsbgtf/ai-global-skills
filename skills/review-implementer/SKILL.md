---
name: review-implementer
description: >-
  Coordinates two independent AI agents (Claude Code, Gemini CLI, Antigravity,
  or Codex) working together as Implementer and Reviewer across multiple rounds
  using a shared CURRENT_DOER.md turn-lock file and versioned artifacts.
  Activate whenever the user asks two agents to cross-review, iterate on, or
  collaborate on code, architecture plans, specs, or proposals over N rounds.
---

# Two-Agent Cowork Skill: `review-implementer`

Enables two separate AI coding agents (e.g., Antigravity + Claude Code, or Codex + Gemini CLI) running in the same workspace to collaborate cleanly as **Implementer** and **Reviewer** without stepping on each other's files.

---

## 1. Role Identification (Check First)

Determine your assigned role from the user's prompt or `CURRENT_DOER.md`:
- **`implementer`**: Authors baseline (`v0`) code/plan, evaluates review critiques in each round (`v1..vN`), applies accepted improvements, defends trade-offs with evidence, and writes `response_v{N}.md`.
- **`reviewer`**: Audits the latest implementation/diff or `v{N-1}` plan against requirements, categorizes findings by severity, and writes `review_v{N}.md`.

If the user has not specified which role you are:
- If no baseline or `CURRENT_DOER.md` exists yet and you were asked to build/plan first -> you are **`implementer`**.
- If a baseline already exists and you were asked to critique/review it -> you are **`reviewer`**.
- Otherwise, ask the user in one sentence: *"Should I act as the `implementer` or the `reviewer`?"*

---

## 2. Shared Workspace Layout & State File (`CURRENT_DOER.md`)

Check for `./CURRENT_DOER.md` (or `.cowork/CURRENT_DOER.md` if already present). If initializing a new session, run [init-cowork.sh](./scripts/init-cowork.sh) or create `./CURRENT_DOER.md` with this structure:

```markdown
# Cowork Turn Tracker (`CURRENT_DOER.md`)

## Live Turn State
- **MODE:** `review-implementer` (2-agent)
- **CURRENT_DOER:** `reviewer`          # `implementer` | `reviewer` | `completed`
- **CURRENT_ROUND:** `1`
- **MAX_ROUNDS:** `3`
- **ROLES:** `implementer=<agentA>`, `reviewer=<agentB>`
- **TARGET:** `<path to code module, git branch, or plans/plan_v{N}.md>`
- **LAST_UPDATED:** `<ISO-8601 timestamp>`

## Round Checklist
| Round | Reviewer Output | Implementer Response & Revision | Status |
| :---: | :--- | :--- | :---: |
| 0 | — | Baseline (`v0`) ready | [x] |
| 1 | `reviews/review_v1.md` | `reviews/response_v1.md` + `v1` update | [ ] |
| 2 | `reviews/review_v2.md` | `reviews/response_v2.md` + `v2` update | [ ] |
| 3 | `reviews/review_v3.md` | `reviews/response_v3.md` + `v3` update | [ ] |
```

### Strict Turn-Lock Rules
1. **Never act out of turn:** Read `CURRENT_DOER.md` before touching any file. If `CURRENT_DOER` is not your role (or is `completed`), stop and tell the user whose turn it currently is.
2. **Flip `CURRENT_DOER` LAST:** Write and verify all your deliverables for the round *before* updating `CURRENT_DOER.md`. Updating `CURRENT_DOER.md` is the atomic handoff signal to the other agent.

---

## 3. Turn Execution Procedures

### When `CURRENT_DOER == reviewer` (Round `N`)
1. Read requirements/context, the latest target artifact (`v{N-1}` plan or git diff/files), and `reviews/response_v{N-1}.md` (if `N > 1`).
2. Perform an independent, adversarial technical review checking:
   - Missing or partially met requirements, edge cases, security/compliance flaws, scalability bottlenecks, and broken schemas/code.
   - In Rounds `N > 1`: verify whether prior `BLOCKER`/`MAJOR` items were genuinely resolved or introduced regressions.
3. Write `reviews/review_v{N}.md` containing:
   - **`VERDICT:`** `CHANGES_REQUESTED` or `APPROVED`
   - Numbered findings (`[R{N}-1]`, `[R{N}-2]`, ...) tagged `[BLOCKER]`, `[MAJOR]`, `[MINOR]`, or `[NIT]`, each citing exact file/line references and a concrete recommendation.
4. Update `CURRENT_DOER.md` -> set `CURRENT_DOER: implementer` (or `completed` ONLY if `VERDICT == APPROVED` AND early exit is permitted; if the user requested a fixed `MAX_ROUNDS`, continue through all `MAX_ROUNDS`).

### When `CURRENT_DOER == implementer` (Round `N`)
1. Read `reviews/review_v{N}.md` thoroughly.
2. Evaluate every finding `[R{N}-k]` critically—**do not rubber-stamp flawed suggestions**:
   - `ACCEPTED`: Valid issue; implement the fix.
   - `MODIFIED`: Valid root concern, better solved via an alternative design (explain why).
   - `DEFENDED / REJECTED`: Reviewer suggestion violates a hard requirement, introduces regression, or adds unnecessary complexity (cite exact evidence).
3. Apply changes:
   - **For Plans / Docs:** Write `plans/<name>_v{N}.md` and sync the master document *(if `low-cost-doc-writer` is installed, delegate bulk Markdown generation to a low-cost subagent using your exact disposition brief)*.
   - **For Code:** Modify the target source files and run local build/lint checks.
4. Write `reviews/response_v{N}.md` mapping every `[R{N}-k]` to its disposition (`ACCEPTED` / `MODIFIED` / `DEFENDED`) and exact changed lines/files.
5. Update `CURRENT_DOER.md`:
   - Mark Round `N` `[x]`.
   - If `N < MAX_ROUNDS`: increment `CURRENT_ROUND` to `N + 1` and set `CURRENT_DOER: reviewer`.
   - If `N == MAX_ROUNDS`: set `CURRENT_DOER: completed`.
