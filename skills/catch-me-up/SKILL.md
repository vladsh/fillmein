---
description: Catch the project owner up on what changed since they last checked, what to test and in what order, and what needs their decision. Use for "fill me in", "catch me up", "what did I miss", "what changed since I last checked", "what should I test", and when they answer a test list ("1 and 2 work", "3 is wrong, ...").
---

# Fill me in

Files, in the project folder:
- `docs/TO-CHECK.md`: one card per change the owner has not checked. A card is a `## ` heading and its lines, outside comments and code blocks.
- The status page: the path on the `Status page:` line of `.claude/rules/fillmein.md`.
- `docs/STATUS-HISTORY.md`: checked cards, newest first.
- `docs/TODO.md`, if there is one: the owner's own ideas for later. Only count them.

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

Fit one screen. Use this layout, with its headings and bold text. The `>` lines make each test look like a card. No emoji or tables.

    ## Fill me in: <project name, from the title of `CLAUDE.md` if there is one>
    **<n> to test · <n> needs you · <n> broken · <n> with no note**

    ### What changed
    - **<area>:** <what is different now>

    ### Please test
    <where, once, if it is the same for all>

    > **1. <the card's heading>** · *<reason>*
    > - **Do:** <what to do>
    > - **See:** <what should happen>

    ### Needs you
    - **<the decision, in a few words>:** <what the choices are>. **My pick:** <one choice>, because <why>. **Risk:** <the main thing that could go wrong with it>.
    - **<something only the owner can do>:** <what to do>

    ### Can wait
    - **<the card's heading>:** <why>

    ### Outdated
    - **<the card's heading>:** replaced by <what replaced it>

    ### Changed, but no note
    - **<what it belongs to>:** <what changed>

    *<n> ideas saved for later: `/fillmein:todo`*

    **Answer by number**, for example "<an example that fits the numbers shown, such as 1 works, 2 is wrong because...>"

Leave a blank line between cards, so each has its own line down the side. Leave out a section with nothing in it, except "Needs you", which then says "Nothing". Leave out the last line if there are no tests.

**The line at the top:** `to test` counts every card that could be tested now, also those not shown, but not the outdated ones. `needs you` counts the lines under that heading. `broken` counts cards the owner reported wrong that are not fixed. `with no note` counts the changes listed under "Changed, but no note", one per line, but not a line saying something couldn't be checked. Leave out a part that is 0. If all are 0, write "Nothing needs you right now".

**What changed:** about 5 to 8 lines, grouped by area. Include work with nothing to test, briefly.

**Please test:** at most 5, numbered. One number per card. Keep `Do` and `See` to one short sentence each, for the main check only. If more are waiting, say how many. Leave out what the owner has already confirmed. Order them by reason, and show the first reason that is true:
1. *could lose data*, *moves real money* or *could expose private information*. Sums about money, as in a calculator, don't count
2. *nobody has tested this*: no automatic test or check has covered it
3. *check how it looks*
4. *passed an automatic test*: only if the card says so and that test is really there

**Needs you:** decisions and anything else waiting on the owner, one line each. Existing status pages may use other headings, such as "Waiting on the owner", "Blocked" or "Open questions", or leave a question inside another section. Look for those too. For a decision, give your pick and its main risk, each in a few words, based on the project's notes and files. Say so if the risk is low or can't be undone. Pick even if you aren't sure, and let the risk say what you don't know. Only if a wrong pick would be costly or hard to undo, and you don't know enough, write "**My pick:** none yet" and what you would need to know, and leave out the risk. Something only the owner can do, with nothing to choose, gets no pick. A pick is only advice: don't act on it or write it down as decided until the owner answers.

**Can wait:** cards that are not in a copy yet, are about to change (see Now and Next), or were reported wrong and are not fixed. One line each. These are never tests.

**Outdated:** cards whose whole change was replaced or removed by later work, so there is nothing left to test, such as a button that is gone or a release that a newer one replaced. Go only by a later card, the history or the project's files, and name what replaced it. These are never tests. If the change still exists, even in part, it is still a test: when only its steps are old, such as a renamed command, show steps that work now. Two cards about the same area are not a reason, and if you aren't sure, keep the test. A card the owner reported wrong is outdated only if the thing itself is gone. Always list them all by name, and offer to move them to the history as replaced, never checked.

**Changed, but no note:** what the check above found, one line each, in plain words, without numbers. Read the change itself (`git show --stat <version>`) if its title isn't clear. Leave out anything a card or `docs/STATUS-HISTORY.md` already covers. Group unsaved files by what they belong to, and say they may be the owner's own work or still in progress. If saved versions can't be checked, say so in one line. If that is because the notes are kept out of Git (`git check-ignore -q docs/TO-CHECK.md` succeeds), or because the version on the `Notes start:` line is gone, look at the `Rules version:` line in `.claude/rules/fillmein.md`. If it is missing or below 3, add that typing `/fillmein:setup` turns this check on, and don't offer to do it here: older rules don't tell Claude to name versions in its notes. If it is 3 or more, offer to set the `Notes start:` line below `Status page:` to the code from `git rev-parse --short=10 HEAD`, and say that versions saved before that one won't be checked. Otherwise offer to write the missing notes. If a version only touched another file the project keeps notes in, such as a list of finished work, leave it out and offer to add `Other notes: <path>` (commas between paths) below `Status page:` in `.claude/rules/fillmein.md`, so it isn't listed again. Change that file only on a yes.

**Ideas saved for later:** the list items in `docs/TODO.md` that are not ticked off. Give only the number, not the ideas. Leave out the line if there are none, and write "1 idea" for one. It doesn't count towards the line at the top.

**Offers:** if you have more than one, such as writing missing notes and moving outdated cards, put them all in one question at the very end, naming each, so a yes covers them all. Don't leave an offer only in the text above.

## Their answers
Numbers mean the test list as you last showed it, not the lists from `/fillmein:next` or `/fillmein:todo`. If that list is not in this conversation, or an answer is unclear, ask which items they mean. Change only the cards they spoke about. Never mark a card checked unless the owner said so. "All good" covers only the numbered tests shown, not the rest.

| The owner says | Do |
|---|---|
| It works | Copy the card word for word to the top of `docs/STATUS-HISTORY.md` (create it with a `# History` title), add `Checked by owner: <date> - works`, then remove it from `docs/TO-CHECK.md`. |
| It is wrong | Keep the card and add `Owner: <their words> (<date>)`. Put the fix first under Next on the status page, with their words. When a fix is done, update this card and drop that line. |
| "Seen, nothing to add" | Move to history, as above but with `Seen by owner: <date>`, only the cards that say `Nothing to test`. |
| Yes to moving outdated cards | Move to history, as above but with `Replaced: <date> - by <what replaced it>, never checked`, only the cards you listed under "Outdated". "All good" is not this yes. |
| Answers a decision | Move it from "Needs you" to "Decisions", with their reason. If they just agree with your pick, give your reason and say it was your pick. |
| Yes to writing missing notes | Add a card for each to `docs/TO-CHECK.md`, in the format in `.claude/rules/fillmein.md`, from what the change itself shows. Under `Not tested` write "Unknown, this note was written later". For a saved version add `Version: <its code>`, exactly as the check printed it, so it isn't listed again. |
| A change with no note is fine | Add it to the top of `docs/STATUS-HISTORY.md` (create it as above if missing) as a short card with its `Version:` line and `Seen by owner: <date>`. |
| Nothing about a card | Leave it. |

Take the date from the `date` command. Then say in a line or two what moved and how many tests are left.
