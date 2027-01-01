#!/bin/sh
# Tests for skills/catch-me-up/missed-notes.sh, in throwaway Git projects.

root=$(cd "$(dirname "$0")/.." && pwd)
script=$root/skills/catch-me-up/missed-notes.sh
tmp=$(mktemp -d "${TMPDIR:-/tmp}/fillmein-test.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
passed=0
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=T GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=T GIT_COMMITTER_EMAIL=t@example.com

ok() { passed=$((passed + 1)); }
bad() { failed=$((failed + 1)); echo "FAIL [$shell] $1"; echo "$out" | sed 's/^/    /'; }
has() { case $out in *"$2"*) ok ;; *) bad "$1: missing '$2'" ;; esac; }
hasnt() { case $out in *"$2"*) bad "$1: should not contain '$2'" ;; *) ok ;; esac; }
save() { git -C "$dir" add -A . && git -C "$dir" commit -qm "$1"; }
run() {
  out=$("$shell" "$script" "$dir" 2>&1 < /dev/null)
  code=$?
  [ "$code" = 0 ] && ok || bad "exit code $code"
}
notes() {
  mkdir -p "$dir/docs" "$dir/.claude/rules"
  echo '# To check' > "$dir/docs/TO-CHECK.md"
  echo '# Status' > "$dir/docs/STATUS.md"
  echo 'Status page: docs/STATUS.md' > "$dir/.claude/rules/fillmein.md"
}

for shell in /bin/sh /bin/bash /bin/dash; do
  [ -x "$shell" ] || continue
  dir="$tmp/my project"
  rm -rf "$dir" "$tmp/big"

  mkdir -p "$dir"
  run
  has "no git" "Not in Git"

  git -C "$dir" init -q
  echo a > "$dir/a"; save "Before set up"
  notes
  run
  has "notes never saved" "can't be checked"
  has "notes never saved" "Unsaved files: none"

  save "Set up"
  run
  has "just set up" "no note: none"
  hasnt "just set up" "Before set up"

  echo old > "$dir/old"; save "Starting point: files from before catch-up notes"
  echo b > "$dir/b"; echo '## B' >> "$dir/docs/TO-CHECK.md"; save "Noted change"
  echo x >> "$dir/docs/STATUS.md"; save "Status only"
  echo r >> "$dir/.claude/rules/fillmein.md"; save "Rules only"
  echo "- idea" > "$dir/docs/TODO.md"; save "Ideas only"
  echo h > "$dir/docs/STATUS-HISTORY.md"; echo c > "$dir/c"; save "Checked change"
  run
  has "all noted" "no note: none"

  echo d > "$dir/d é"; save "Forgotten change"
  echo s >> "$dir/docs/STATUS.md"; echo e > "$dir/e"; save "Forgotten with status"
  echo "- idea 2" >> "$dir/docs/TODO.md"; echo t > "$dir/t"; save "Forgotten with ideas"
  echo "- idea 3" >> "$dir/docs/TODO.md"
  run
  has "missed" "Forgotten change"
  has "missed" "Forgotten with status"
  has "missed" "Forgotten with ideas"
  hasnt "unsaved ideas" "TODO"
  for no in "Noted change" "Status only" "Rules only" "Ideas only" "Checked change" "Starting point"; do hasnt "missed" "$no"; done

  code=$(echo "$out" | sed -n 's/ .*Forgotten change$//p')
  printf '## Late\nVersion: %s\n' "$code" >> "$dir/docs/TO-CHECK.md"
  run
  hasnt "cleared by version" "Forgotten change"
  has "cleared by version" "Forgotten with status"
  has "cleared by version" "Unsaved files: none"

  echo new > "$dir/new file"
  run
  has "unsaved" "new file"
  hasnt "unsaved" "TO-CHECK"

  cp "$dir/.claude/rules/fillmein.md" "$tmp/rules"
  echo 'Status page: ../outside.md' > "$dir/.claude/rules/fillmein.md"
  run
  has "status page outside project" "new file"
  cp "$tmp/rules" "$dir/.claude/rules/fillmein.md"

  # Note files the project names itself, with a path Git would refuse among them.
  save "Late notes"
  echo 1 > "$dir/docs/DONE.md"; echo 1 > "$dir/my log.md"; save "Done list only"
  echo 2 >> "$dir/docs/DONE.md"; echo 2 > "$dir/f"; save "Forgotten with done list"
  echo 3 >> "$dir/docs/DONE.md"; echo 3 >> "$dir/my log.md"
  run
  has "other notes not named" "Done list only"
  has "other notes not named" "docs/DONE.md"
  printf 'Other notes: `docs/DONE.md`, ../outside.md, ./my log.md\r\n' >> "$dir/.claude/rules/fillmein.md"
  run
  hasnt "other notes" "Done list only"
  has "other notes" "Forgotten with done list"
  hasnt "other notes" "docs/DONE.md"
  hasnt "other notes" "my log.md"
  rm "$dir/docs/DONE.md" "$dir/my log.md"; save "Tidy"
  echo new > "$dir/another file"

  i=0; while [ $i -lt 25 ]; do echo > "$dir/many$i"; i=$((i + 1)); done
  run
  has "long list" "... and 6 more"

  # Notes kept out of Git: the rules say where to start, and notes name their version.
  dir="$tmp/private"
  rm -rf "$dir"; mkdir -p "$dir"; git -C "$dir" init -q
  printf '/docs/\n/.claude/\n' > "$dir/.gitignore"; save "Before private notes"
  start=$(git -C "$dir" rev-parse --short=10 HEAD)
  notes
  run
  has "private, no start" "can't be checked"
  echo "Notes start: $start" >> "$dir/.claude/rules/fillmein.md"
  run
  has "private, just set up" "no note: none"
  echo 1 > "$dir/1"; save "Private in cards"
  printf '## One\nVersion: %s\n' "$(git -C "$dir" rev-parse --short=10 HEAD)" >> "$dir/docs/TO-CHECK.md"
  echo 2 > "$dir/2"; save "Private in history"
  printf '## Two\nVersion: %s\n' "$(git -C "$dir" rev-parse --short=10 HEAD)" > "$dir/docs/STATUS-HISTORY.md"
  run
  has "private, all noted" "no note: none"
  echo 3 > "$dir/3"; save "Private forgotten"
  run
  has "private" "Private forgotten"
  for no in "Private in cards" "Private in history" "Before private notes"; do hasnt "private" "$no"; done
  has "private" "Unsaved files: none"

  # A start that is not in this branch's history, is not a version, or is an option.
  aside=$(git -C "$dir" commit-tree -m Aside "HEAD^{tree}")
  for bad_start in "$aside" 1234567890 HEAD --all ''; do
    printf 'Status page: docs/STATUS.md\nNotes start: %s\n' "$bad_start" > "$dir/.claude/rules/fillmein.md"
    run
    has "bad start '$bad_start'" "can't be checked"
    hasnt "bad start '$bad_start'" "Private forgotten"
    hasnt "bad start '$bad_start'" "fatal"
  done

  # Once the notes are saved in Git, that decides the start.
  : > "$dir/.gitignore"; save "Notes now saved"
  run
  has "notes saved later" "no note: none"

  # A project inside a bigger repository: work elsewhere is not reported.
  dir="$tmp/big/app"
  mkdir -p "$dir"; git -C "$tmp/big" init -q
  notes; save "Set up"
  echo o > "$tmp/big/other"; git -C "$tmp/big" add -A; git -C "$tmp/big" commit -qm "Other project"
  echo f > "$dir/f"; save "Forgotten in app"
  echo g > "$dir/g"; echo '## G' >> "$dir/docs/TO-CHECK.md"; save "Noted in app"
  echo u > "$tmp/big/unsaved-elsewhere"
  run
  has "subfolder" "Forgotten in app"
  hasnt "subfolder" "Other project"
  hasnt "subfolder" "Noted in app"
  hasnt "subfolder" "unsaved-elsewhere"
done

echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
