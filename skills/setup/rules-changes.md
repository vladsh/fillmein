# Changes to the ground rules

Set up uses this to update projects that have an older copy of `fillmein.md`.
For every change to that template: raise its `Rules version:` by one and add an entry here, newest first,
with what is new in plain words and the exact edit (the old text and the new text).

## 5
What is new: you can choose which model the helpers use. It stays Sonnet until you change it, so nothing about how Claude works changes.
Edits:
- Add the line `Helper model: sonnet` directly below the `How work runs:` line.
- In the "Planner and helpers" section, replace this:

      to a subagent with `model: sonnet`. Name

  with this:

      to a subagent. Set its `model` to the one on the `Helper model` line, or leave `model` out if that says `same as main session`. Name

- At the end of the same section, replace this:

      to `planner and helpers` or `one session`.

  with this:

      to `planner and helpers` or `one session`. If they ask for another helper model, change the `Helper model` line.

## 4
What is new: the catch-up command is now `/fillmein:catch-me-up`. The old name, `/fillmein:now`, no longer works. Nothing about how Claude works changes.
Edits:
- In step 2 of "After every finished step", replace this:

      point to `/fillmein:now`.

  with this:

      point to `/fillmein:catch-me-up`.

- At the end of the "Card format" section, replace this:

      use the `fillmein:now` skill.

  with this:

      use the `fillmein:catch-me-up` skill.

## 3
What is new: `/fillmein:catch-me-up` can find changes with no note even if the notes are kept out of Git, for example because the repository is public. Each note then names the saved version it belongs to. Nothing changes if your notes are saved in Git.
Edits:
- In "After every finished step", add this line directly below step 4:

      5. Only if there is a `Notes start:` line above: the notes are kept out of Git, so each card must name its versions. After saving one, add `Version: <its code>` to the card, with the code from `git rev-parse --short=10 HEAD`. If the card already has that line, add the new code after a comma.

- Only if there is no `Notes start:` line yet, Git ignores `docs/TO-CHECK.md` (`git check-ignore -q docs/TO-CHECK.md` succeeds) and there is at least one saved version: add the line `Notes start: <code>` directly below the `Status page:` line, with the code from `git rev-parse --short=10 HEAD`. Tell the owner that versions saved before this one are not checked.

## 2
What is new: you can save your own ideas with `/fillmein:todo`. Claude leaves them alone until you say so, and saves the list in Git with the other notes if you allow saving versions.
Edits:
- In step 4 of "After every finished step", replace this:

      `docs/STATUS-HISTORY.md`, the status page) are always included.

  with this:

      `docs/STATUS-HISTORY.md`, `docs/TODO.md`, the status page) are always included.

- At the end of the "Status page" section, add a blank line and then this line:

      Ideas in `docs/TODO.md` are the owner's, for later. Don't work on one, or move it to Next, until they say so.

## 1
What is new: the rules now carry a version number, so you can be told when a newer version exists. Nothing about how Claude works changes.
Edit: add the line `Rules version: 1` directly below the `How work runs:` line.
