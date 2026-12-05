#!/usr/bin/env bash
# Prints the next version number, from the last tag and the commits after it.
# Usage: ./next-version.sh [path to a repository]     (default: sandbox/clippy)
set -euo pipefail
repo="${1:-$(dirname "$0")/sandbox/clippy}"

# Done for you: the last tag (for example v1.2.0) split into three numbers.
last=$(git -C "$repo" describe --tags --abbrev=0)
ver=${last#v}                              # v1.2.0 -> 1.2.0
IFS=. read -r MA MI PA <<< "$ver"          # MA=1  MI=2  PA=0   (major, minor, patch)

# Done for you: the FULL message of every commit since the tag (%B = subject AND body),
# so a "BREAKING CHANGE:" footer in a body is visible too.
msgs=$(git -C "$repo" log "$last"..HEAD --format='%B')

# The rules, from the most important to the least. The first one that matches wins.
#   grep -qE 'regex' <<< "$msgs"   is true when at least one line of the messages matches.
if grep -qE '(!:|BREAKING CHANGE:)' <<< "$msgs"; then
  # TODO 1: replace "false" above with a grep that finds a breaking change:
  #         a line like "feat(stats)!: ..." (a ! before the colon) OR a line containing "BREAKING CHANGE:".
  #         A regex can say "this OR that" with (this|that).
  echo "$((MA+1)).0.0"
elif grep -qE '^feat(\(|:)' <<< "$msgs"; then
  # TODO 2: replace "false" above with a grep that finds a line starting with feat: or feat(
  echo "TODO"   # TODO 3: the new minor version. Look at the major line above and at the patch line below.
elif grep -qE '^fix(\(|:)' <<< "$msgs"; then
  # Example (done for you): a line starting with "fix:" or "fix(" means a patch release.
  echo "$MA.$MI.$((PA+1))"
else
  # Only docs, chore and the like: no release needed, the version stays the same.
  echo "$ver"
fi
