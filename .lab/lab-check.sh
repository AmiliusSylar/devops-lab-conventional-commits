#!/usr/bin/env bash
rc=0
for f in hooks/commit-msg changelog.sh; do
  if [ -f "$f" ] && bash -n "$f" 2>/dev/null; then echo "- ✅ $f exists and is valid bash"
  else echo "- ❌ $f is missing or has a syntax error"; rc=1; fi
done
if grep -qE "^(scope|subject)='TODO'" hooks/commit-msg 2>/dev/null; then echo "- ❌ hooks/commit-msg still has a TODO pattern (scope or subject)"; rc=1; else echo "- ✅ hooks/commit-msg has its patterns filled in"; fi
if grep -qE '^[[:space:]]*section "(BREAKING CHANGES|Bug Fixes)"' changelog.sh 2>/dev/null && [ "$(grep -cE '^[[:space:]]*section "(BREAKING CHANGES|Bug Fixes)"' changelog.sh)" -ge 2 ] && ! grep -qE "^[[:space:]]*section .*'TODO'" changelog.sh; then echo "- ✅ changelog.sh has its BREAKING CHANGES and Bug Fixes sections"
else echo "- ❌ changelog.sh: fill in the BREAKING CHANGES and Bug Fixes sections (remove the # in front of those lines)"; rc=1; fi
exit $rc
