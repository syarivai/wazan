#!/usr/bin/env bash
# Keeps AI instruction files small enough to be read in full every session.
# Budgets (bytes). Fail above the limit; warn above 80% of it.
set -euo pipefail
declare -A LIMIT=( ["AGENTS.md"]=24000 ["CLAUDE.md"]=6000 )
status=0
for f in "${!LIMIT[@]}"; do
  [ -f "$f" ] || continue
  size=$(wc -c < "$f")
  limit=${LIMIT[$f]}
  warn=$(( limit * 8 / 10 ))
  if   [ "$size" -gt "$limit" ]; then echo "FAIL  $f is ${size} bytes (limit ${limit})"; status=1
  elif [ "$size" -gt "$warn"  ]; then echo "WARN  $f is ${size} bytes (limit ${limit})"
  else                                echo "ok    $f is ${size} bytes (limit ${limit})"; fi
done
for f in .claude/agents/*.md; do
  [ -f "$f" ] || continue
  size=$(wc -c < "$f")
  if [ "$size" -gt 4000 ]; then echo "FAIL  $f is ${size} bytes (agents stay under 4000: link to docs/, don't restate it)"; status=1; fi
done
exit $status
