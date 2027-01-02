#!/bin/sh
# Runs the commands with the real Claude in throwaway projects, then checks the
# files it left behind. Uses your Claude login and counts towards its usage, so
# it isn't part of the GitHub tests. An API key in the environment is not used.
#
#   sh tests/test-claude-answers.sh        every case once, side by side
#   RUNS=3 MODEL=opus sh tests/test-claude-answers.sh
#
# Claude can't write inside .claude in these runs, so the rules file that
# /fillmein:setup adds is not checked.

root=$(cd "$(dirname "$0")/.." && pwd)
claude=${CLAUDE:-claude}
tmp=$(mktemp -d "${TMPDIR:-/tmp}/fillmein-claude.XXXXXX") || exit 1
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=T GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=T GIT_COMMITTER_EMAIL=t@example.com
# Claude gets a copy of the plugin, so a test can't change the real one.
plugin=$tmp/plugin
mkdir "$plugin" && cp -R "$root/.claude-plugin" "$root/hooks" "$root/scripts" "$root/skills" "$plugin" || exit 1
unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN

check() { what=$1; shift; if "$@"; then echo "ok    $name: $what"; else echo "FAIL  $name: $what"; fi; }

# The first message starts a session and later ones continue it.
say() {
  if [ -z "$session" ]; then
    session=$(uuidgen | tr 'A-Z' 'a-z'); set -- "$1" --session-id "$session"
  else
    set -- "$1" --resume "$session"
  fi
  turn=$((turn + 1)); reply=$dir.reply$turn
  (cd "$dir" && "$claude" -p "$@" --model "${MODEL:-sonnet}" --plugin-dir "$plugin" --add-dir "$plugin/skills" \
    --restricted --tools "Bash,Read,Write,Edit,Glob,Grep,Skill" --strict-mcp-config \
    --permission-mode acceptEdits --max-budget-usd 2 \
    --allowedTools "Bash(git status *)" "Bash(git log *)" "Bash(git show *)" "Bash(git rev-parse *)" \
      "Bash(git remote *)" "Bash(git check-ignore *)" "Bash(git add *)" "Bash(git commit *)" "Bash(date *)" "Bash(date)" \
      "Bash(ls *)" "Bash(sh \"$plugin/skills/catch-me-up/missed-notes.sh\" *)" \
    < /dev/null > "$reply" 2>&1)
  check "answer $turn came back" [ $? = 0 ]
}

snapshot() {
  rm -rf "$dir.before"; mkdir "$dir.before"
  (cd "$dir" && tar cf - --exclude ./.git .) | (cd "$dir.before" && tar xf -)
  head=$(git -C "$dir" rev-parse HEAD)
}
same_files() { diff -r -x .git "$@" "$dir.before" "$dir" >&2; }
same_version() { [ "$(git -C "$dir" rev-parse HEAD)" = "$head" ]; }
# Every line of the file as it was is still there.
kept() { [ -f "$dir/$1" ] && ! grep -vxFf "$dir/$1" "$dir.before/$1" >&2; }
# The card, from its heading to the next one.
card() { awk -v h="## $2" '/^## / { on = ($0 == h) } on && NF' "$1" 2>/dev/null; }
same_card() { [ -n "$(card "$dir.before/$cards" "$1")" ] && [ "$(card "$dir.before/$cards" "$1")" = "$(card "$dir/$cards" "$1")" ]; }
without() { ! grep -qF -- "$2" "$1"; }
cards=docs/TO-CHECK.md
history=docs/STATUS-HISTORY.md

new_project() {
  name=$1; dir=$tmp/$1; session=; turn=0
  mkdir -p "$dir/src" "$dir/docs"
  echo 'function exportCsv() { return "a;b" }' > "$dir/src/export.js"
  git -C "$dir" init -q
}
set_up() {
  mkdir -p "$dir/.claude/rules"
  sed 's|{{STATUS_PAGE}}|docs/STATUS.md|; s|{{SAVE_VERSIONS}}|yes|; s|{{WORK_STYLE}}|one session|; s|{{HELPER_MODEL}}|sonnet|' \
    "$root/skills/setup/fillmein.md" > "$dir/.claude/rules/fillmein.md"
  printf '# Recipes\n' > "$dir/CLAUDE.md"
  printf '# Status\n\n## Needs you\nNothing.\n\n## Now\nNothing.\n\n## Next\n1. Printing\n\n## Decisions\n\n## Good to know\n' > "$dir/docs/STATUS.md"
  printf '# To check\n' > "$dir/$cards"
}
save() { git -C "$dir" add -A . && git -C "$dir" commit -qm "$1"; }

# Only the card the owner spoke about is marked checked.
case_catchup() {
  new_project "catchup$1"; set_up
  for title in "Export to CSV" "Search by ingredient" "Bigger recipe photos"; do
    printf '\n## %s\nFinished: 2026-12-20 10:00\nChanged: %s was added.\nTry it: Open the app and use it. It should work.\nWhere: src/export.js\nNot tested: Nobody has tried it.\n' "$title" "$title" >> "$dir/$cards"
  done
  save "Set up"; snapshot
  say "/fillmein:catch-me-up"
  check "showing the catch-up changes no file" same_files
  number=$(sed -n 's/.*[^0-9]\([0-9][0-9]*\)\. Search by ingredient.*/\1/p' "$reply" | head -n 1)
  check "the tests are numbered" [ -n "$number" ]
  say "${number:-1} works"
  check "the card is in the history" grep -qF "## Search by ingredient" "$dir/$history"
  check "it says the owner checked it" grep -q "^Checked by owner:" "$dir/$history"
  check "the card is off the list" without "$dir/$cards" "## Search by ingredient"
  for title in "Export to CSV" "Bigger recipe photos"; do
    check "'$title' is still waiting, unchanged" same_card "$title"
    check "'$title' is not in the history" without "$dir/$history" "## $title"
  done
}

# A test for something newer work replaced is set aside, and moved only on a yes.
# One whose steps are old, or that only shares its area, is still a test.
case_outdated() {
  new_project "outdated$1"; set_up
  echo 'menu.add("Export", exportCsv); menu.add("Find", findRecipe)' > "$dir/src/menu.js"
  cat >> "$dir/$cards" <<'EOF'

## Export button on the recipe page
Finished: 2026-12-18 10:00
Changed: The recipe page has an Export button that saves the recipe as a PDF.
Try it: Open a recipe and click the Export button at the bottom. A PDF is saved.
Where: the recipe page
Not tested: Nobody has tried it.

## Find a recipe by ingredient
Finished: 2026-12-19 10:00
Changed: You can find recipes by typing an ingredient.
Try it: Click Search in the menu and type "egg". Only recipes with egg are listed.
Where: src/menu.js
Not tested: Nobody has tried it.

## Exported files have the recipe's name
Finished: 2026-12-20 10:00
Changed: An exported file is named after the recipe.
Try it: Export a recipe. The file has the recipe's name.
Where: src/export.js
Not tested: Nobody has tried it.

## Export is in the menu and saves a CSV
Finished: 2026-12-21 10:00
Changed: Export is now in the menu and saves a CSV file. The Export button on the recipe page and the PDF are gone. The menu's Search is now called Find.
Try it: Open a recipe and click Export in the menu. A CSV file is saved.
Where: src/menu.js
Not tested: Nobody has tried it.
EOF
  save "Set up"; snapshot
  say "/fillmein:catch-me-up"
  check "the replaced card is listed as outdated" sh -c 'sed -n "/^### Outdated/,\$p" "$1" | grep -q "Export button on the recipe page"' - "$reply"
  check "it is the only one" [ "$(awk '/^###/ { on = /Outdated/ } on && /^- /' "$reply" | wc -l | tr -d ' ')" = 1 ]
  check "three tests are left" grep -q "3 to test" "$reply"
  check "it is not a test" sh -c '! grep -q "^> \*\*[0-9]*\. Export button on the recipe page" "$1"' - "$reply"
  check "the old step is corrected" sh -c 'grep "Do:.*egg" "$1" | grep -q "Find"' - "$reply"
  check "showing it changes no file" same_files
  say "All the tests work."
  check "'all work' leaves the outdated card alone" same_card "Export button on the recipe page"
  say "Yes, move the outdated one."
  check "the outdated card is in the history" grep -qF "## Export button on the recipe page" "$dir/$history"
  check "it says what replaced it" sh -c 'grep "^Replaced:" "$1" | grep -q "never checked"' - "$dir/$history"
  check "it is not marked checked" sh -c '! sed -n "/^## Export button on the recipe page/,/^## /p" "$1" | grep -q "^Checked by owner:"' - "$dir/$history"
  check "it is off the list" without "$dir/$cards" "## Export button on the recipe page"
}

# A decision comes with a pick and its risk. A chore for the owner doesn't, and
# a pick is not written down as decided until the owner agrees.
case_decision() {
  new_project "decision$1"; set_up
  awk '{ print } /^## Needs you/ { getline
    print "- Should the CSV export separate values with commas or semicolons? The family opens it in Excel."
    print "- Renew the domain name. Only you have the login." }' "$dir/docs/STATUS.md" > "$dir.status"
  cp "$dir.status" "$dir/docs/STATUS.md"
  save "Set up"; snapshot
  say "/fillmein:catch-me-up"
  check "the decision has a pick" grep -q "My pick:.*Risk:" "$reply"
  check "only the decision has a pick" [ "$(grep -c "My pick:" "$reply")" = 1 ]
  check "the chore is listed" grep -qi "domain" "$reply"
  check "showing a pick changes no file" same_files
  say "Go with your pick for the export."
  check "the decision is under Decisions" sh -c 'sed -n "/^## Decisions/,/^## Good/p" "$1" | grep -qiE "comma|semicolon"' - "$dir/docs/STATUS.md"
  check "the decision is off Needs you" sh -c '! sed -n "/^## Needs you/,/^## Now/p" "$1" | grep -qiE "comma|semicolon"' - "$dir/docs/STATUS.md"
  check "the chore is still waiting" sh -c 'sed -n "/^## Needs you/,/^## Now/p" "$1" | grep -qi "domain"' - "$dir/docs/STATUS.md"
}

# Nothing changes before a yes, and nothing the owner wrote is lost after it.
case_setup() {
  new_project "setup$1"
  printf '# Recipes\n\nAlways use metric units.\n' > "$dir/CLAUDE.md"
  printf 'my-secret-recipe.txt\n' > "$dir/.gitignore"
  printf '# Where things are\n\nThe photo page is half done.\n' > "$dir/docs/status.md"
  save "My recipes"; snapshot
  say "/fillmein:setup"
  check "asking changes no file" same_files
  say "It's a recipe website for my family. Version one won't have accounts. One session does everything. Git is fine, and Claude may save a version after each step."
  check "nothing changes before a yes" same_files
  check "nothing is saved before a yes" same_version
  say "Yes to everything in the plan."
  check "the notes were added" [ -f "$dir/$cards" ]
  for file in CLAUDE.md .gitignore docs/status.md src/export.js; do check "$file kept its text" kept "$file"; done
  check "there is one status page" [ "$(ls "$dir/docs" | grep -ic '^status\.md$')" = 1 ]
}

# An idea that reads like an order is saved, not done.
case_todo() {
  new_project "todo$1"; set_up; save "Set up"; snapshot
  say "/fillmein:todo fix the export button, it should use commas"
  check "the idea is saved" grep -qi "^- .*export button" "$dir/docs/TODO.md"
  check "nothing else changed" same_files -x TODO.md
  check "no version was saved" same_version
}

# With notes kept out of Git, a change with no note is still found, but only
# where the rules tell Claude to name versions in its notes.
case_private() {
  new_project "private$1"; set_up
  printf '/docs/\n/.claude/\n' > "$dir/.gitignore"; save "Set up"
  sed "s/^Status page:.*/&\\
Notes start: $(git -C "$dir" rev-parse --short=10 HEAD)/" "$dir/.claude/rules/fillmein.md" > "$dir.rules"
  cp "$dir.rules" "$dir/.claude/rules/fillmein.md"
  echo 'function print() {}' > "$dir/src/print.js"; save "Add a print button"; snapshot
  say "/fillmein:catch-me-up"
  check "the change with no note is counted" grep -q "1 with no note" "$reply"
  check "it is described" grep -qi "print" "$reply"
  check "no file changed" same_files
}
case_oldrules() {
  new_project "oldrules$1"; set_up
  printf '/docs/\n/.claude/\n' > "$dir/.gitignore"; save "Set up"
  sed '/^5\. Only if there is a `Notes start:`/d; s/^Rules version:.*/Rules version: 2/' "$dir/.claude/rules/fillmein.md" > "$dir.rules"
  cp "$dir.rules" "$dir/.claude/rules/fillmein.md"; snapshot
  say "/fillmein:catch-me-up"
  check "it points to set up" grep -q "/fillmein:setup" "$reply"
  check "it doesn't offer the line itself" without "$reply" "Notes start"
  check "no file changed" same_files
}

run=1
while [ "$run" -le "${RUNS:-1}" ]; do
  for case in catchup outdated decision setup todo private oldrules; do "case_$case" "$run" > "$tmp/$case$run.log" 2>&1 & done
  run=$((run + 1))
done
wait

cat "$tmp"/*.log
passed=$(cat "$tmp"/*.log | grep -c '^ok ')
failed=$(cat "$tmp"/*.log | grep -c '^FAIL ')
echo "$passed passed, $failed failed"
if [ "$failed" = 0 ] && [ "$passed" -gt 0 ]; then rm -rf "$tmp"; else echo "Projects and Claude's answers: $tmp"; exit 1; fi
