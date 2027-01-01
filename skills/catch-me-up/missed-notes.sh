#!/bin/sh
# Lists changes in Git that have no note: saved versions made without touching
# the notes, and unsaved files. Reads only. Plain sh, like session-start.sh.

cd "${1:-${CLAUDE_PROJECT_DIR:-$PWD}}" || exit 0
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Not in Git, so missed notes can't be looked for."
  exit 0
fi

rules=.claude/rules/fillmein.md
cards=docs/TO-CHECK.md
history=docs/STATUS-HISTORY.md
ideas=docs/todo.md # In any letter case
status=$(sed -n 's/^Status page:[[:space:]]*//p' "$rules" 2>/dev/null | head -n 1 |
  tr -d '\r`' | sed 's/^\.\///; s/[[:space:]]*$//')
# Git refuses to look at a path outside the project.
case $status in
  '' | /* | *\\* | [A-Za-z]:* | .. | ../* | */.. | */../*) status=docs/STATUS.md ;;
esac

# Other files the project keeps notes in, from "Other notes: <path>, <path>".
others=$(sed -n 's/^Other notes:[[:space:]]*//p' "$rules" 2>/dev/null | head -n 1 |
  tr -d '\r`' | tr ',' '\n' | sed 's/^[[:space:]]*//; s/^\.\///; s/[[:space:]]*$//' |
  while IFS= read -r path; do
    case $path in ('' | /* | *\\* | [A-Za-z]:* | .. | ../* | */.. | */../*) continue ;; esac
    printf '%s\n' "$path"
  done)

# At most 20 lines, then how many were left out.
short_list() { awk 'NR <= 20 { print } END { if (NR > 20) print "... and " NR - 20 " more" }'; }

# Notes begin with the version that first saved the card file.
start=$(git log --diff-filter=A --format=%H -- "$cards" 2>/dev/null | tail -n 1)
# Notes kept out of Git begin with the version on the "Notes start:" line.
given=
if ! git ls-files --error-unmatch -- "$cards" >/dev/null 2>&1; then
  given=$(sed -n 's/^Notes start:[[:space:]]*//p' "$rules" 2>/dev/null | head -n 1 |
    tr -d '\r`' | sed 's/[[:space:]]*$//')
fi
if [ -n "$given" ]; then
  case $given in
    *[!0-9a-f]*) start= ;;
    *) start=$(git rev-parse --verify --quiet "$given^{commit}") ;;
  esac
  [ -z "$start" ] || git merge-base --is-ancestor "$start" HEAD 2>/dev/null || start=
fi
if [ -n "$given" ] && [ -z "$start" ]; then
  echo "Saved versions: can't be checked, because the version on the \"Notes start:\" line of $rules isn't in this project's history."
elif [ -z "$start" ]; then
  echo "Saved versions: can't be checked, because $cards has never been saved in Git."
else
  # A version that only touches the notes or the rules is not a change to report.
  missed=$(git -c core.quotePath=false log --no-merges --relative --name-only --abbrev=10 \
      --date=short --format='@@%h %ad %s' "$start..HEAD" -- . |
    others=$others LC_ALL=C awk -v cards="$cards" -v hist="$history" -v status="$status" -v rules="$rules" -v ideas="$ideas" '
      BEGIN { n = split(ENVIRON["others"], list, "\n"); for (i = 1; i <= n; i++) other[list[i]] = 1 }
      function flush() { if (head != "" && work && !noted) print head }
      /^@@/ { flush(); head = substr($0, 3); work = noted = 0; next }
      $0 == "" { next }
      $0 == cards || $0 == hist { noted = 1; next }
      $0 == status || $0 == rules || tolower($0) == ideas || $0 in other { next }
      { work = 1 }
      END { flush() }
    ' |
    while IFS= read -r line; do
      # The opening bracket is needed by bash 3.2 inside $( ).
      case $line in (*' Starting point: files from before catch-up notes') continue ;; esac
      # A note written later names the version, which clears it from this list.
      grep -qF -- "${line%% *}" "$cards" "$history" 2>/dev/null || printf '%s\n' "$line"
    done)
  if [ -n "$missed" ]; then
    echo "Saved versions with no note:"
    printf '%s\n' "$missed" | short_list
  else
    echo "Saved versions with no note: none"
  fi
fi

set -- ":(exclude)$cards" ":(exclude)$history" ":(exclude)$status" ":(exclude)$rules" ":(exclude,icase)$ideas"
while IFS= read -r path; do
  [ -z "$path" ] || set -- "$@" ":(exclude,literal)$path"
done <<EOF
$others
EOF
unsaved=$(git -c core.quotePath=false -c status.relativePaths=true status --short -- . "$@")
echo
if [ -n "$unsaved" ]; then
  echo "Unsaved files:"
  printf '%s\n' "$unsaved" | short_list
else
  echo "Unsaved files: none"
fi
exit 0
