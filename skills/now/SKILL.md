---
description: Catch the project owner up on what changed since they last checked, what to test and in what order, and what needs their decision. Use for "catch me up", "what did I miss", "what changed since I last checked", "what should I test", and when they answer a test list ("1 and 2 work", "3 is wrong, ...").
---

# Catch me up

Files, in the project folder:
- `docs/TO-CHECK.md`: one card per change the owner has not checked. A card is a `## ` heading and its lines, outside comments and code blocks.
- The status page: the path on the `Status page:` line of `.claude/rules/catchmeup.md`.
- `docs/STATUS-HISTORY.md`: checked cards, newest first.

Use short, plain English. If the owner is answering a list you showed, go to "Their answers".

## Show the catch-up
Read every card and the status page.

**No cards, or no `docs/TO-CHECK.md`:** say so. If the project is not set up, say they can type `/catchmeup:setup`. Offer a one-off summary from Git history. If they accept, head it "Reconstructed from Git history, not from notes", treat nothing in it as tested or checked, and write no files. Still report anything under "Needs you".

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
| Nothing about a card | Leave it. |

Take the date from the `date` command. Then say in a line or two what moved and how many tests are left.
