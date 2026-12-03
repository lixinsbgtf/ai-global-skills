#!/usr/bin/env bash
set -euo pipefail

# Bootstrap CURRENT_DOER.md and folders for 2-agent or 3-agent coworking
# Usage:
#   init-cowork.sh [--mode 2-agent|3-agent] [--rounds 3] [--first-doer implementer|tester|reviewer] [--target "src/ or plans/"]

MODE="2-agent"
ROUNDS="3"
FIRST_DOER="implementer"
TARGET="."

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode) MODE="$2"; shift 2 ;;
    --rounds) ROUNDS="$2"; shift 2 ;;
    --first-doer) FIRST_DOER="$2"; shift 2 ;;
    --target) TARGET="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: $0 [--mode 2-agent|3-agent] [--rounds 3] [--first-doer implementer|tester|reviewer] [--target <path>]"
      exit 0
      ;;
    *) echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

NOW="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
mkdir -p reviews plans

if [[ "$MODE" == "3-agent" ]]; then
  mkdir -p tests
  cat > CURRENT_DOER.md <<EOF
# 3-Agent Cowork Tracker (\`CURRENT_DOER.md\`)

## Live Turn State
- **MODE:** \`review-implementer-tester\` (3-agent)
- **CURRENT_DOER:** \`$FIRST_DOER\`
- **CURRENT_ROUND:** \`1\`
- **MAX_ROUNDS:** \`$ROUNDS\`
- **ROLES:** \`implementer=TBD\`, \`tester=TBD\`, \`reviewer=TBD\`
- **TARGET:** \`$TARGET\`
- **LAST_UPDATED:** \`$NOW\`

## 3-Agent Round Checklist
| Round | 1. Implementer | 2. Tester (\`tests/\`) | 3. Reviewer (\`reviews/\`) | Done |
| :---: | :--- | :--- | :--- | :---: |
EOF
  for ((r=1; r<=ROUNDS; r++)); do
    prev=$((r-1))
    echo "| $r | \`v$prev\` / \`reviews/impl_response_v$prev.md\` | \`tests/test_report_v$r.md\` | \`reviews/review_v$r.md\` | [ ] |" >> CURRENT_DOER.md
  done
else
  cat > CURRENT_DOER.md <<EOF
# 2-Agent Cowork Tracker (\`CURRENT_DOER.md\`)

## Live Turn State
- **MODE:** \`review-implementer\` (2-agent)
- **CURRENT_DOER:** \`$FIRST_DOER\`
- **CURRENT_ROUND:** \`1\`
- **MAX_ROUNDS:** \`$ROUNDS\`
- **ROLES:** \`implementer=TBD\`, \`reviewer=TBD\`
- **TARGET:** \`$TARGET\`
- **LAST_UPDATED:** \`$NOW\`

## 2-Agent Round Checklist
| Round | Reviewer (\`reviews/\`) | Implementer (\`reviews/\` + Target) | Done |
| :---: | :--- | :--- | :---: |
| 0 | — | Baseline (\`v0\`) | [ ] |
EOF
  for ((r=1; r<=ROUNDS; r++)); do
    echo "| $r | \`reviews/review_v$r.md\` | \`reviews/response_v$r.md\` + \`v$r\` | [ ] |" >> CURRENT_DOER.md
  done
fi

echo "Initialized CURRENT_DOER.md ($MODE, $ROUNDS rounds, starting with '$FIRST_DOER')."
