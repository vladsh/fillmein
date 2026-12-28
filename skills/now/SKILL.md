---
description: Catch the project owner up on what changed since they last checked, what to test and in what order, and what needs their decision. Use for "fill me in", "catch me up", "what did I miss", "what changed since I last checked", "what should I test", and when they answer a test list ("1 and 2 work", "3 is wrong, ...").
---

# Fill me in

Files, in the project folder:
- `docs/TO-CHECK.md`: one card per change the owner has not checked. A card is a `## ` heading and its lines, outside comments and code blocks.
- The status page: the path on the `Status page:` line of `.claude/rules/fillmein.md`.
- `docs/STATUS-HISTORY.md`: checked cards, newest first.

Use short, plain English. If the owner is answering a list you showed, go to "Their answers".

## Is the project set up?
First look for `.claude/rules/fillmein.md` and `docs/TO-CHECK.md`, with your file tools, not a shell command. If either exists, go to "Show the catch-up".

If neither exists, the project is not set up. Give a summary from Git straight away, without asking first. Don't run `missed-notes.sh`, don't write any files, and don't mention cards, notes files or anything else that is missing. Use only simple Git commands that read, one per call, with no pipes, `;` or `&&`: `git log --stat -n 15`, `git status --short`, and `git show --stat <version>` if a title isn't clear. Then answer in this shape:

    **From your Git history** (this project has no notes yet, so I can't tell what's been tested)

    - <5 to 8 lines at most: what changed, newest first, grouped by area, in plain words>

    To get a list of what to test next time, type `/fillmein:setup`.

If there are unsaved files, add one line saying what they belong to, and that they may be the owner's own work or still in progress. Never say something was tested or checked. If the folder is not in Git, or nothing has been saved yet, say so in one line, then give the setup line. Stop here.

## Show the catch-up
Read every card and the status page. If `docs/TO-CHECK.md` exists, also look for changes with no note. This only reads:

    sh "${CLAUDE_SKILL_DIR}/missed-notes.sh" "${CLAUDE_PROJECT_DIR}"

Run it with the Bash tool. If there is no Bash tool or no `sh` (Windows without Git for Windows), skip it and carry on with the cards. Then under "Changed, but no note" say only that this couldn't be checked, because it needs Git for Windows. Never say there are none.

**No cards, or no `docs/TO-CHECK.md`:** say so. Offer a one-off summary from Git history. If they accept, head it "Reconstructed from Git history, not from notes", treat nothing in it as tested or checked, and write no files. Still report anything under "Needs you" and "Changed, but no note".

Check that the cards' claims hold up where that is quick (the file or app under `Where` exists; a test it says ran is really there). If you can't back a claim up, say so next to that item. Don't run the app or the tests unless asked.

Fit one screen, in this order:

**What changed**: about 5 to 8 lines, grouped by area. Include work with nothing to test, briefly.

**Please test**: at most 5, numbered. One number per card. Order them:
1. anything that could lose or damage data, money or private information
2. what no automatic test or check has covered
3. how things look

For each, give the card's heading, then the main check in at most two short sentences: what to do and what should happen. Say where once, above the list, if it is the same for all. If more are waiting, say how many.

Leave out what the owner has already confirmed.

**Can wait**: cards that are not in a copy yet, are about to change (see Now and Next), or were reported wrong and are not fixed. One line each, with the reason. These are never tests.

**Changed, but no note**: what the check above found, one line each, in plain words, without numbers. Read the change itself (`git show --stat <version>`) if its title isn't clear. Leave out anything a card or `docs/STATUS-HISTORY.md` already covers. Group unsaved files by what they belong to, and say they may be the owner's own work or still in progress. If nothing is left, leave this part out. If saved versions can't be checked, say so in one line. Otherwise offer to write the missing notes.

**Needs you**: decisions and anything else waiting on the owner, one line each, or "Nothing". Existing status pages may use other headings, such as "Waiting on the owner", "Blocked" or "Open questions", or leave a question inside another section. Look for those too.

End with: `Answer by number, for example "1 and 2 work, 3 is wrong because...".`

## Their answers
Numbers mean the list as you last showed it. If that list is not in this conversation, or an answer is unclear, ask which items they mean. Change only the cards they spoke about. Never mark a card checked unless the owner said so. "All good" covers only the numbered tests shown, not the rest.

| The owner says | Do |
|---|---|
| It works | Copy the card word for word to the top of `docs/STATUS-HISTORY.md` (create it with a `# History` title), add `Checked by owner: <date> - works`, then remove it from `docs/TO-CHECK.md`. |
| It is wrong | Keep the card and add `Owner: <their words> (<date>)`. Put the fix first under Next on the status page, with their words. When a fix is done, update this card and drop that line. |
| "Seen, nothing to add" | Move to history, as above but with `Seen by owner: <date>`, only the cards that say `Nothing to test`. |
| Answers a decision | Move it from "Needs you" to "Decisions", with their reason. |
| Yes to writing missing notes | Add a card for each to `docs/TO-CHECK.md`, in the format in `.claude/rules/fillmein.md`, from what the change itself shows. Under `Not tested` write "Unknown, this note was written later". For a saved version add `Version: <its code>`, exactly as the check printed it, so it isn't listed again. |
| A change with no note is fine | Add it to the top of `docs/STATUS-HISTORY.md` (create it as above if missing) as a short card with its `Version:` line and `Seen by owner: <date>`. |
| Nothing about a card | Leave it. |

Take the date from the `date` command. Then say in a line or two what moved and how many tests are left.
