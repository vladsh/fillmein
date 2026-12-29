---
description: Print only what is next on this project's list. Use when the project owner asks to see it, such as "what's next on the list?" or "what's coming up?". Not for "continue", "go on" or a request to start work.
---

# What's next

A quick look, not a catch-up. Read with your file tools, change nothing, and print only what is described here: no introduction, summary, suggestions or closing question. Don't mention waiting changes, newer rules or a catch-up, even if a note at the start of the session says to.

1. The status page is the path on the `Status page:` line of `.claude/rules/fillmein.md`. If that rules file doesn't exist, say only: "This project has no list yet. Type `/fillmein:setup` to start one." Then stop.
2. Find the status page's "Next" section. An existing status page may call it something else, such as "Up next" or "Planned".
3. Count the ideas in `docs/TODO.md`, if it exists: its list items that are not ticked off.

Then print:

    **Next**
    1. <the item, in one short line>
    2. <...>

    *<n> ideas saved for later*

Keep the page's order and list every item. Shorten long ones, but keep dates and anything the item is waiting for. If there is nothing next, write "Nothing is next." in place of the list. Leave out the last line if there are no ideas, and write "1 idea" for one.

If the owner then says "start 1" or similar, the number means this list. That is a normal request to do the work.
