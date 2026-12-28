#!/bin/sh
# Tests for scripts/session-start.sh and .ps1. Runs the hook under each shell found
# and checks that every one prints the same text. To insist on some of them:
# REQUIRE="pwsh powershell.exe" sh tests/test-session-start.sh

root=$(cd "$(dirname "$0")/.." && pwd)
hook=$root/scripts/session-start
tmp=$(mktemp -d "${TMPDIR:-/tmp}/fillmein-test.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
current=$(sed -n 's/^Rules version: //p' "$root/skills/setup/fillmein.md" | tr -d '\r')
passed=0
failed=0

ok() { passed=$((passed + 1)); }
bad() { failed=$((failed + 1)); echo "FAIL [$shell] $1"; }
has() { case $out in *"$2"*) ok ;; *) bad "$1: missing '$2'" ;; esac; }
hasnt() { case $out in *"$2"*) bad "$1: should not contain '$2'" ;; *) ok ;; esac; }

# A fresh set-up project in a path with spaces.
new_project() {
  dir="$tmp/my test project"
  rm -rf "$dir"
  mkdir -p "$dir/.claude/rules" "$dir/docs"
  printf '# Rules\n\nStatus page: docs/STATUS.md\nRules version: %s\n' "$current" > "$dir/.claude/rules/fillmein.md"
  printf '# Status\n\n## Now\nBuilding the thing.\n' > "$dir/docs/STATUS.md"
  printf '# To check\n' > "$dir/docs/TO-CHECK.md"
}
run() {
  case $shell in
    pwsh | powershell.exe)
      out=$(CLAUDE_PROJECT_DIR="$dir" "$shell" -NoProfile -ExecutionPolicy Bypass -File "$hook.ps1" 2>&1 < /dev/null) ;;
    *) out=$(CLAUDE_PROJECT_DIR="$dir" "$shell" "$hook.sh" 2>&1 < /dev/null) ;;
  esac
  code=$?
  [ "$code" = 0 ] && ok || bad "exit code $code"
  # The first shell's output is what the others must match.
  runs=$((runs + 1))
  if [ "$shell" = /bin/sh ]; then
    printf '%s' "$out" > "$tmp/run-$runs"
  else
    [ "$out" = "$(cat "$tmp/run-$runs")" ] && ok || bad "run $runs: not the same text as /bin/sh"
  fi
}

for shell in $REQUIRE; do
  command -v "$shell" > /dev/null || bad "not found"
done

for shell in /bin/sh /bin/bash /bin/dash pwsh powershell.exe; do
  command -v "$shell" > /dev/null || continue
  echo "Testing with $shell"
  runs=0

  new_project
  rm "$dir/.claude/rules/fillmein.md"
  run
  [ -z "$out" ] && ok || bad "not set up: should print nothing"

  new_project
  run
  has "no cards" "Building the thing."
  has "no cards" "No changes are waiting"
  hasnt "no cards" "offer a catch-up"

  new_project
  printf '\n## First\nTry it: x\n' >> "$dir/docs/TO-CHECK.md"
  run
  has "one card" "1 change is waiting"
  has "one card" "offer a catch-up"

  new_project
  cat >> "$dir/docs/TO-CHECK.md" <<'CARDS'

<!--
## In a comment
-->
<!-- ## In a one-line comment -->

## Real one
Changed: shows `<!--` in text

```
## In a fence
```

~~~~
~~~
## In a longer fence
~~~~

## Real two
### Not a card
CARDS
  run
  has "comments and fences" "2 changes are waiting"

  new_project
  rm "$dir/docs/TO-CHECK.md"
  run
  has "no card file" "No changes are waiting"

  new_project
  rm "$dir/docs/STATUS.md"
  run
  has "no status page" "No status page found at docs/STATUS.md."

  new_project
  printf 'Status page: `status.md`\r\n' > "$dir/.claude/rules/fillmein.md"
  printf '# Old page\r\nKept in the root.\r\n' > "$dir/status.md"
  printf '\357\273\277## One\r\nx\r\n\r\n```\r\n## no\r\n```\r\n## Two\r\n' > "$dir/docs/TO-CHECK.md"
  run
  has "windows line endings" "Kept in the root."
  has "windows line endings" "2 changes are waiting"
  hasnt "windows line endings" "$(printf '\r')"

  new_project
  echo "TOPSECRET" > "$tmp/outside.txt"
  for bad_path in "../outside.txt" "$tmp/outside.txt" '..\outside.txt' 'docs\..\..\outside.txt' "$(cygpath -m "$tmp" 2> /dev/null)/outside.txt"; do
    printf 'Status page: %s\n' "$bad_path" > "$dir/.claude/rules/fillmein.md"
    run
    hasnt "path outside project" "TOPSECRET"
  done

  # The same text from every shell, including emoji, a byte order mark and no last line end.
  new_project
  printf '\357\273\277# \320\226\320\266\n\n\360\237\230\200 caf\303\251  \n\nno line end' > "$dir/docs/STATUS.md"
  run
  has "non-English text" "$(printf '\360\237\230\200 caf\303\251')"

  # Rules version: a notice only when the project is behind the plugin.
  new_project
  run
  hasnt "same rules version" "/fillmein:setup"
  for old in '' 'Rules version: 0' 'Rules version: abc' 'Rules version:'; do
    printf 'Status page: docs/STATUS.md\n%s\n' "$old" > "$dir/.claude/rules/fillmein.md"
    run
    has "old rules '$old'" "/fillmein:setup"
  done
  printf 'Status page: docs/STATUS.md\r\nRules version: %s\r\n' "$current" > "$dir/.claude/rules/fillmein.md"
  run
  hasnt "same version, windows line endings" "/fillmein:setup"
  printf 'Status page: docs/STATUS.md\nRules version: 9999\n' > "$dir/.claude/rules/fillmein.md"
  run
  hasnt "newer rules version" "/fillmein:setup"

  # Long page: cut at a whole line, pointer to the file, under 10,000 characters.
  new_project
  awk 'BEGIN { for (i = 1; i <= 300; i++) printf "line %d of a long status page, padded out\n", i }' > "$dir/docs/STATUS.md"
  run
  has "long page" "line 1 of"
  hasnt "long page" "line 300 of"
  has "long page" "Read docs/STATUS.md for the rest."
  has "long page" "padded out

[Only"
  [ "$(printf '%s' "$out" | wc -c)" -lt 10000 ] && ok || bad "long page: over 10,000"

  # 4,000 two-byte characters is 8,000 bytes but under the limit.
  new_project
  awk 'BEGIN { for (i = 0; i < 100; i++) { for (j = 0; j < 40; j++) printf "\320\266"; print "" } print "THE END" }' > "$dir/docs/STATUS.md"
  run
  has "non-English under limit" "THE END"
  hasnt "non-English under limit" "Only the first part"

  new_project
  awk 'BEGIN { for (i = 0; i < 400; i++) { for (j = 0; j < 40; j++) printf "\320\266"; print "" } print "THE END" }' > "$dir/docs/STATUS.md"
  run
  has "non-English over limit" "Only the first part"
  hasnt "non-English over limit" "THE END"
  chars=$(printf '%s' "$out" | LC_ALL=C tr -d '\200-\277' | wc -c)
  [ "$((chars))" -lt 10000 ] && [ "$((chars))" -gt 5000 ] && ok || bad "non-English over limit: $chars characters"
done

# The template's version must have an entry at the top of the change list.
newest=$(sed -n 's/^## //p' "$root/skills/setup/rules-changes.md" | head -n 1 | tr -d '\r')
shell=files
[ -n "$current" ] && [ "$newest" = "$current" ] && ok || bad "template is version '$current', change list is at '$newest'"

echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
