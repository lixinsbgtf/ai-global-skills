---
name: review-implementer-tester
description: >-
  Coordinates three independent AI agents (Claude Code, Gemini CLI, Antigravity,
  or Codex) collaborating as Implementer, Tester, and Reviewer across multiple
  rounds via a shared CURRENT_DOER.md turn-lock state machine. Activate whenever
  the user asks three agents to cowork on building, testing/validating, and
  reviewing code, architecture plans, or specs.
---

# Three-Agent Cowork Skill: `review-implementer-tester`

Orchestrates three separate AI agents in the same workspace across a deterministic **3-stage quality ring** per round:

`implementer` $\rightarrow$ `tester` $\rightarrow$ `reviewer` $\rightarrow$ *(next round `implementer`, or `completed`)*

---

## 1. Role Identification & Separation of Duties

Confirm which of the 3 roles you hold from the user's prompt or `CURRENT_DOER.md`:

| Role | Owns | Forbidden From |
| :--- | :--- | :--- |
| **`implementer`** | Baseline (`v0`) + Round `v1..vN` code/plan revisions + `reviews/impl_response_v{N}.md` | Marking its own tests/reviews as passed or skipping `tester` |
| **`tester`** | Empirical validation, running/writing tests or dry-run simulations + `tests/test_report_v{N}.md` | Silently editing production code or main plan files to hide failures |
| **`reviewer`** | Architecture/code/test-coverage audit + `reviews/review_v{N}.md` + final `VERDICT` | Modifying implementation code directly instead of filing structured findings |

If your role is unclear from the prompt and `CURRENT_DOER.md`, ask the user in one sentence: *"Which role am I playing: `implementer`, `tester`, or `reviewer`?"*

---

## 2. Shared Turn-Lock State File (`CURRENT_DOER.md`)

Initialize `./CURRENT_DOER.md` (via [init-cowork.sh](./scripts/init-cowork.sh) `--mode 3-agent` or directly) with:

```markdown
# 3-Agent Cowork Tracker (`CURRENT_DOER.md`)

## Live Turn State
- **MODE:** `review-implementer-tester` (3-agent)
- **CURRENT_DOER:** `tester`             # `implementer` | `tester` | `reviewer` | `completed`
- **CURRENT_ROUND:** `1`
- **MAX_ROUNDS:** `3`
- **ROLES:** `implementer=<agentA>`, `tester=<agentB>`, `reviewer=<agentC>`
- **TARGET:** `<target code paths or plans/plan_v{N}.md>`
- **LAST_UPDATED:** `<ISO-8601 timestamp>`

## 3-Agent Round Checklist
| Round | 1. Implementer | 2. Tester (`tests/`) | 3. Reviewer (`reviews/`) | Done |
| :---: | :--- | :--- | :--- | :---: |
| 1 | `v0` / `impl_response_v0.md` | `tests/test_report_v1.md` | `reviews/review_v1.md` | [ ] |
| 2 | `v1` + `reviews/impl_response_v1.md` | `tests/test_report_v2.md` | `reviews/review_v2.md` | [ ] |
| 3 | `v2` + `reviews/impl_response_v2.md` | `tests/test_report_v3.md` | `reviews/review_v3.md` | [ ] |
| Final | `v3` + `reviews/impl_response_v3.md` (if needed) | `tests/test_report_final.md` | Sign-off | [ ] |
```

### Strict Turn-Lock Rules
1. **Check `CURRENT_DOER` first:** Never modify workspace files if `CURRENT_DOER` does not match your role.
2. **Atomic handoff:** Complete and verify all outputs for your stage *before* flipping `CURRENT_DOER` to the next role in the ring (`implementer -> tester -> reviewer -> implementer`).

---

## 3. Stage-by-Stage Execution Procedures

### Stage A: `CURRENT_DOER == implementer`
1. **Round 1 (`v0`):** Build the initial code implementation or baseline plan (`plans/<name>_v0.md`) and summarize key design choices in `reviews/impl_response_v0.md`.
2. **Subsequent Revisions (`v{N}`):** Read **both** `tests/test_report_v{N}.md` and `reviews/review_v{N}.md`:
   - Fix every reproducible test failure reported by `tester`.
   - Evaluate every `reviewer` finding (`[R{N}-k]`) as `ACCEPTED`, `MODIFIED`, or `DEFENDED` (with concrete technical justification).
   - Update code or generate `plans/<name>_v{N}.md` *(use `low-cost-doc-writer` if installed when generating large Markdown plans)* and document all dispositions in `reviews/impl_response_v{N}.md`.
3. Flip `CURRENT_DOER.md` -> `CURRENT_DOER: tester` (or `completed` if completing the final post-Round-`MAX_ROUNDS` polish with all tests passing).

### Stage B: `CURRENT_DOER == tester`
1. Inspect `implementer`'s latest changes/plan and any new test scenarios requested by `reviewer` in the previous round.
2. Execute empirical verification:
   - **For Code Projects:** Run existing unit/integration/e2e suites, write reproduction or edge-case tests (boundary inputs, auth/RBAC bypasses, concurrency, error handling), and capture exact command exit codes and stack traces.
   - **For Architecture / Specs / Bid Plans:** Perform requirement-by-requirement traceability checks against source specs, validate code/SQL/YAML/Mermaid syntax, trace failure-mode scenarios (e.g., network partition, unauthorized tenant access, schema drift), and flag untestable or contradictory claims.
3. Write `tests/test_report_v{N}.md` with:
   - **`TEST_STATUS:`** `PASS` | `PARTIAL` | `FAIL`
   - Executed checks table (`Check ID`, `Target`, `Command / Method`, `Result`, `Evidence / Log Snippet`)
   - Concrete reproduction steps for any `[T{N}-k]` failure.
4. Flip `CURRENT_DOER.md` -> `CURRENT_DOER: reviewer`.

### Stage C: `CURRENT_DOER == reviewer`
1. Read **both** `implementer`'s artifact/diff (`impl_response`) **and** `tester`'s `tests/test_report_v{N}.md`.
2. Audit two dimensions:
   - **Implementation Quality:** Correctness, security, compliance, performance, maintainability, and requirement fidelity.
   - **Test Sufficiency:** Did `tester` actually exercise critical failure paths and edge cases? List any missing test cases `[TC-REQ]` that `tester` must add next round.
3. Write `reviews/review_v{N}.md` with:
   - **`VERDICT:`** `CHANGES_REQUESTED` or `APPROVED`
   - Prioritized findings (`[R{N}-1]`, ...) tagged `[BLOCKER]`, `[MAJOR]`, `[MINOR]`, `[TEST-GAP]`.
4. Update `CURRENT_DOER.md`:
   - If `VERDICT == APPROVED` AND `TEST_STATUS == PASS` AND (`CURRENT_ROUND == MAX_ROUNDS` or early sign-off is allowed): set `CURRENT_DOER: completed`.
   - Otherwise: set `CURRENT_DOER: implementer` (and advance `CURRENT_ROUND` as appropriate so `implementer` addresses Round `N` feedback).
