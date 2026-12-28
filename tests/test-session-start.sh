#!/bin/sh
# Tests for scripts/session-start.sh. Runs the hook under each shell found.

root=$(cd "$(dirname "$0")/.." && pwd)
hook=$root/scripts/session-start.sh
tmp=$(mktemp -d "${TMPDIR:-/tmp}/catchmeup-test.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
current=$(sed -n 's/^Rules version: //p' "$root/skills/setup/catchmeup.md")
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
  printf '# Rules\n\nStatus page: docs/STATUS.md\nRules version: %s\n' "$current" > "$dir/.claude/rules/catchmeup.md"
  printf '# Status\n\n## Now\nBuilding the thing.\n' > "$dir/docs/STATUS.md"
  printf '# To check\n' > "$dir/docs/TO-CHECK.md"
}
run() {
  out=$(CLAUDE_PROJECT_DIR="$dir" "$shell" "$hook" 2>&1 < /dev/null)
  code=$?
  [ "$code" = 0 ] && ok || bad "exit code $code"
}

for shell in /bin/sh /bin/bash /bin/dash; do
  [ -x "$shell" ] || continue

  new_project
  rm "$dir/.claude/rules/catchmeup.md"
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
  printf 'Status page: `status.md`\r\n' > "$dir/.claude/rules/catchmeup.md"
  printf '# Old page\r\nKept in the root.\r\n' > "$dir/status.md"
  printf '\357\273\277## One\r\nx\r\n\r\n```\r\n## no\r\n```\r\n## Two\r\n' > "$dir/docs/TO-CHECK.md"
  run
  has "windows line endings" "Kept in the root."
  has "windows line endings" "2 changes are waiting"
  hasnt "windows line endings" "$(printf '\r')"

  new_project
  echo "TOPSECRET" > "$tmp/outside.txt"
  for bad_path in "../outside.txt" "$tmp/outside.txt"; do
    printf 'Status page: %s\n' "$bad_path" > "$dir/.claude/rules/catchmeup.md"
    run
    hasnt "path outside project" "TOPSECRET"
  done

  # Rules version: a notice only when the project is behind the plugin.
  new_project
  run
  hasnt "same rules version" "/catchmeup:setup"
  for old in '' 'Rules version: 0' 'Rules version: abc' 'Rules version:'; do
    printf 'Status page: docs/STATUS.md\n%s\n' "$old" > "$dir/.claude/rules/catchmeup.md"
    run
    has "old rules '$old'" "/catchmeup:setup"
  done
  printf 'Status page: docs/STATUS.md\r\nRules version: %s\r\n' "$current" > "$dir/.claude/rules/catchmeup.md"
  run
  hasnt "same version, windows line endings" "/catchmeup:setup"
  printf 'Status page: docs/STATUS.md\nRules version: 9999\n' > "$dir/.claude/rules/catchmeup.md"
  run
  hasnt "newer rules version" "/catchmeup:setup"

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
newest=$(sed -n 's/^## //p' "$root/skills/setup/rules-changes.md" | head -n 1)
shell=files
[ -n "$current" ] && [ "$newest" = "$current" ] && ok || bad "template is version '$current', change list is at '$newest'"

echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
