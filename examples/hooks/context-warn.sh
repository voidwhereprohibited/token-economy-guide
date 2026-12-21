#!/usr/bin/env bash
# UserPromptSubmit hook: warns when the session transcript is getting big.
# Big transcript = every new message re-reads it all as cache reads.
limit_kb=400   # raise this if the warning comes too early
input=$(cat)
t=$(printf '%s' "$input" | python3 -c 'import json,sys;print(json.load(sys.stdin).get("transcript_path",""))')
[ -f "$t" ] || exit 0
kb=$(( $(wc -c < "$t") / 1024 ))
if [ "$kb" -gt "$limit_kb" ]; then
  echo "NOTE FOR ASSISTANT: tell the user: this session transcript is ${kb}KB. Write HANDOFF.md, then /clear to stop paying for old context."
fi
exit 0
