#!/bin/sh
# In a set-up project, prints the status page and how many cards are waiting.
# Everywhere else, prints nothing. Plain sh: works with bash 3.2 and dash.
#
# The command in hooks.json is written to work in two shells, without an error in
# either. On Mac, Linux and Git Bash, its first line does nothing, and exec runs
# this script and never returns. Windows without Git Bash uses PowerShell, which
# reads everything from <# to #> as a comment and goes on to session-start.ps1.
# Change both scripts together.

project=${CLAUDE_PROJECT_DIR:-$PWD}
rules=$project/.claude/rules/fillmein.md
[ -f "$rules" ] || exit 0

status_path() {
  sed -n 's/^Status page:[[:space:]]*//p' "$rules" | head -n 1 |
    tr -d '\r`' | sed 's/[[:space:]]*$//'
}

# The number on the "Rules version:" line, or 0 if there is none.
rules_version() {
  version=$(sed -n 's/^Rules version:[[:space:]]*//p' "$1" 2>/dev/null | head -n 1 |
    tr -d '\r' | sed 's/[[:space:]]*$//')
  case $version in '' | *[!0-9]* | ??????*) version=0 ;; esac
  echo "$version"
}

# A card is a "## " heading outside code fences and HTML comments.
count_cards() {
  LC_ALL=C awk '
    NR == 1 { sub(/^\357\273\277/, "") }
    { sub(/\r$/, "") }
    comment { if (index($0, "-->")) comment = 0; next }
    fence != "" {
      line = $0; sub(/^ ? ? ?/, "", line); sub(/[ \t]+$/, "", line)
      if (index(line, fence) == 1) {
        gsub(substr(fence, 1, 1), "", line)
        if (line == "") fence = ""
      }
      next
    }
    /^ ? ? ?(```|~~~)/ {
      line = $0; sub(/^ +/, "", line)
      mark = substr(line, 1, 1); i = 1
      while (substr(line, i, 1) == mark) i++
      fence = substr(line, 1, i - 1)
      next
    }
    /^[ \t]*<!--/ { if (!index($0, "-->")) comment = 1; next }
    /^## / { n++ }
    END { print n + 0 }
  ' "$1"
}

# Whole lines only, up to 6,000 characters. UTF-8 continuation bytes are not counted.
first_part() {
  LC_ALL=C awk '
    {
      sub(/\r$/, "")
      line = $0
      total += length($0) - gsub(/[\200-\277]/, "", line) + 1
      if (total > 6000) exit
      print
    }
  ' "$1"
}

status=$(status_path)
# Only a file inside the project may be printed.
case $status in
  '' | /* | *\\* | [A-Za-z]:* | .. | ../* | */.. | */../*) status=docs/STATUS.md ;;
esac

echo "fillmein: notes for this project."
echo

if [ -f "$project/$status" ]; then
  size=$(LC_ALL=C tr -d '\r\200-\277' < "$project/$status" | wc -c)
  echo "Status page ($status):"
  echo
  if [ "$((size))" -le 6000 ]; then
    tr -d '\r' < "$project/$status"
    echo
  else
    first_part "$project/$status"
    echo
    echo "[Only the first part is shown. Read $status for the rest.]"
  fi
else
  echo "No status page found at $status."
fi
echo

cards=0
[ -f "$project/docs/TO-CHECK.md" ] && cards=$(count_cards "$project/docs/TO-CHECK.md")

case $cards in
  0) echo "No changes are waiting to be checked." ;;
  1) echo "1 change is waiting to be checked (docs/TO-CHECK.md)." ;;
  *) echo "$cards changes are waiting to be checked (docs/TO-CHECK.md)." ;;
esac
[ "$cards" = 0 ] ||
  echo "Mention this to the owner in one sentence and offer a catch-up (/fillmein:catch-me-up). Then do what they asked."

# The project has its own copy of the rules, which can fall behind the plugin's.
if [ "$(rules_version "$rules")" -lt "$(rules_version "$(dirname "$0")/../skills/setup/fillmein.md")" ]; then
  echo
  echo "This project's catch-up rules are older than the plugin's. Tell the owner in one sentence that typing /fillmein:setup shows what is new and changes nothing without their yes."
fi
exit 0
