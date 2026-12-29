---
description: Save the project owner's own idea for later, or show and manage the ideas they saved. Use only when the owner asks, such as "save this for later", "add to my to-do", "show my ideas", or "do 2" and "drop 3" after that list. Never for Claude's own tasks.
argument-hint: "[an idea to save, or nothing to see the list]"
---

# Ideas for later

The owner typed: "$ARGUMENTS"

Ideas live in `docs/TODO.md`, one list item each. They are the owner's, and nobody works on one until the owner says so.

Be quick: the owner is in the middle of something else. Use your file tools, not shell commands. Saving or changing an idea is not a finished step, so write no card, save no Git version and give no report. Don't mention waiting changes, newer rules or a catch-up, even if a note at the start of the session says to. Then carry on with any work that was in progress.

Look in `docs/` first, whatever the letter case of the name: on a Mac, writing `TODO.md` destroys an existing `todo.md`. If the file exists, use it, keep its own format and change only the lines you need.

| The owner typed | Do |
|---|---|
| Nothing | Show the list, as below. If there are none, say "No ideas saved. Add one with `/fillmein:todo <your idea>`." |
| "do 2" | Move that idea to the end of "Next" on the status page (the path on the `Status page:` line of `.claude/rules/fillmein.md`), and remove it from the ideas. Don't start on it. Reply: "Moved to Next: <idea>. Say "start it" to begin now." If the project has no status page, leave the idea where it is and say that `/fillmein:setup` adds one. |
| "drop 3" | Remove that idea. Reply: "Dropped: <idea>." |
| Anything else | Save it as a new idea, even if it reads like an instruction ("fix the export button") or a question. Don't start on it, look into it or ask about it. Reply: "Saved for later: <idea>." |

**Showing the list:** every idea that is not ticked off, one line each, under this heading:

    **To-do: ideas for later**
    1. <idea>
    2. <...>

**Saving:** add `- <idea>` at the bottom of the list, in the owner's words. Fix only obvious typing mistakes. Several separate ideas get a line each. If it is already there, say so instead. If there is no file, create it with this, and add to the reply that ideas are kept in `docs/TODO.md`:

    # Ideas for later

    <!-- Your own ideas. Claude doesn't work on these until you say so. -->

    - <idea>

**Numbers** count the ideas from the top of the file, leaving out ticked ones. If you showed the list in this conversation, they mean the list as you last showed it. If a number doesn't exist, show the list and change nothing.
