---
description: Set up catch-up notes in this project (a status page, a list of changes to check, and ground rules for Claude) without overwriting anything.
disable-model-invocation: true
---

# Set up catch-up

Project folder: `${CLAUDE_PROJECT_DIR}`
Templates: `${CLAUDE_SKILL_DIR}`

The owner may be a beginner. Use short, plain English and explain any word they might not know.
Never overwrite a file. Never change an existing `CLAUDE.md`, status page or `.gitignore` without a yes for that exact change.

**Cards:** ask the questions marked (card) with the `AskUserQuestion` tool, so the owner can click an answer. Use the labels given here and put the recommended choice first. If you don't have that tool, ask the same questions in plain text. A card that was closed or not answered is not a yes: ask in plain text and wait.
Before a card that asks for a yes, always write what the owner is agreeing to as a normal message, in full, in the same turn. Reading it yourself doesn't show it to them. Also put it in the `preview` of the yes option, because the card can cover the message.

## 1. Look first, change nothing
- If this is the home folder, or a folder holding several separate projects, ask which project and stop.
- List the root, `docs/` and `.claude/`, including hidden files. Match names whatever their letter case: on a Mac, writing `STATUS.md` destroys an existing `status.md`.
- Note what exists: code or an empty folder, `CLAUDE.md` (root or `.claude/`), `AGENTS.md`, rules files, a status page under any name, `docs/TO-CHECK.md`, `.gitignore`, README, and how to run and test the project.
- Git: run `git rev-parse --show-toplevel` (is this a repository, or a folder inside a bigger one?), then `git status --porcelain` and `git remote -v`. Remember whether there was any unsaved or staged work before you started.

If `.claude/rules/fillmein.md` exists, the project is already set up. Skip steps 2 to 7 and go to "Already set up".

## 2. Ask only what you can't find out
Ask 1 and 2 in plain text and wait for the answer, then show 3 and 4 together as one card. Without the card tool, ask all of them in one message.
1. What is this, and who is it for?
2. What will version one not do?
3. (card, header `Who works`) The main session uses the model you pick in Claude Code. Who should do the bigger jobs?
   - `One session (Recommended)`: the main session does everything, on the model you picked. Simple, good for small projects.
   - `Planner + Sonnet helpers`: the main session plans and checks on the model you picked. Helpers do the bigger jobs on Sonnet, which uses less of your Claude usage than Opus. Good for long runs.
   - `Planner + Opus helpers`: the same, but helpers always use Opus. Better at harder work, and uses more of your Claude usage.
   - `Planner + same model`: the same, but helpers use the model you picked, and follow it if you switch.
4. (card, header `Versions`) Use Git, which saves versions you can go back to, and may Claude save one after each finished step? If the folder is already in Git, including inside a bigger repository, ask only the second half.
   - `Yes, save versions (Recommended)`
   - `No`

Skip any question the files already answer. Don't ask about publishing or spending: the ground rules always require a yes. Say so when you show the plan.

## 3. Show the plan and wait for a yes
List each file as new, changed (show the exact lines) or left alone, and say whether a first version will be saved and which files go in it. Also raise these if they apply:
- An existing status page has no "Needs you" section: offer to add one.
- Existing instructions clash with the new ground rules (for example "ask before every commit", or "log finished work in the status page"): quote them and ask which wins.
- `docs/` is published as a website: the notes would be public. Ask before adding them there.

Write all of that as a message first. Only then ask for the yes with a card (header `Plan`) whose question names the files that will be added or changed: `Yes, do this` or `Change something`. Each change to an existing file and each clash is a question of its own on the card, never covered by the yes to the plan. Without the card tool, ask in text, then stop and wait. Do not create or change anything until the owner says yes. A no to one item drops only that item.

## 4. Add
Fill every `{{...}}` in the templates with real facts. Write "Not known yet" where there are none; never invent a run or test command.

1. `CLAUDE.md`: if there is none, create it from the `project-claude.md` template. If there is one, add only the lines the owner said yes to.
2. Status page: if one exists, leave it where it is and use its path. Otherwise create `docs/STATUS.md`.
3. `docs/TO-CHECK.md`: create from the template. If it exists, leave it.
4. Git, if wanted: `git init` only if the folder is not already in a repository. Add `.gitignore` from the `gitignore` template; if one exists, add only the missing lines the owner said yes to.
5. Last, `.claude/rules/fillmein.md` from the `fillmein.md` template. Set the status page path (relative to the project folder), `How work runs` to `one session` or `planner and helpers`, `Helper model` to `sonnet`, `opus`, `same as main session` or another model the owner named (`sonnet` if they chose one session), and Save Git versions to `yes` or `no`: `yes` only if the owner said so and Git works here. If the project already keeps notes in other files, such as a list of finished work, add a line `Other notes: <path>, <path>` below `Status page:`, so changes to only those files aren't listed as missing a note. If Git ignores `docs/TO-CHECK.md` (`git check-ignore -q docs/TO-CHECK.md` succeeds) and there is at least one saved version, add a line `Notes start: <code>` below `Status page:`, with the code from `git rev-parse --short=10 HEAD`, so changes with no note can still be found. Claude Code may ask permission to write inside `.claude`; tell the owner it is safe to allow.

If the owner's answer to a clash changes how a rule should work, write that into `.claude/rules/fillmein.md`.

## 5. First version (only if the owner allowed saving versions)
- If an existing repository had unsaved or staged work before set up, commit nothing. Say why.
- Commit only files that set up created or changed.
- First check those files hold no passwords, keys or tokens and none is over 5 MB.
- `git add` each by name (never `.` or `-A`), then commit.
- If Git has no name or email set, tell the owner how to set them. Don't change Git settings yourself.
- If set up ran `git init` in a folder that already had files, those are not saved yet, and later steps will leave them out. After the first commit, ask as a separate question whether to save them now as a starting point, with the message `Starting point: files from before catch-up notes`. List them (by folder if many). On a clear yes, run the same checks, leave out and name any that fail, add by name and commit them separately.

## 6. Offer a backup, as a separate question
Only if Git is used and there is no remote: offer a private copy on GitHub. Without a clear yes to this question, create nothing and push nothing.
On yes, first check every file and past version that would be uploaded for secrets and huge files; if you find any, stop and say so. Then use `gh repo create <name> --private --source=. --remote=origin --push`. If `gh` is missing or not signed in, give the steps instead. Say which of their files the copy does not include.

## 7. Finish
Say in a few lines what was added. Tell them to start a new session so the ground rules load, then work as usual and type `/fillmein:catch-me-up` (or ask "what did I miss?") when they come back. If they chose a planner with helpers, add that they pick the main session's model themselves, and that a stronger one, such as Opus, suits the planner.

## Already set up
1. If the status page the rules name or `docs/TO-CHECK.md` is missing, say which and offer to add only that.
2. Compare the `Rules version:` line in the project's rules with the one in the `fillmein.md` template. No such line means version 0. If the project's is the same or newer, say the rules are up to date and go to item 10.
3. Read `rules-changes.md` in the templates folder. Take every entry newer than the project's version, oldest first. Work out each edit, but don't make it yet.
4. Show the owner what is new in plain words, then the exact lines that would change. If the text an entry replaces isn't there word for word, the owner's copy was changed: show both and ask which to keep. If a new rule clashes with one of their own, quote both and ask.
5. Once that message is written, ask with a card (header `New rules`): `Yes, update`, `Choose which` or `No`. Each changed text or clash from item 4 is a question of its own. Without the card tool, ask in text. Wait for a yes. A no to one item drops only that item.
6. Edit only those lines. Never rebuild the file from the template. The settings at the top and anything added for this project stay as they are.
7. Set `Rules version:` to the template's number, also if they said no to some items, so they aren't asked again. If they said no to everything, ask before changing even that line.
8. If `Save Git versions` is yes, and the rules file was already saved in Git with no unsaved changes before you started, commit only that file. Otherwise say it is not saved yet.
9. Say what changed, and that new sessions will use it.
10. Show the current `How work runs`, `Helper model` and `Save Git versions` settings in one line, then ask with a card (header `Settings`): `Keep these settings (Recommended)` or `Change them`. Without the card tool, say they can ask to change them, and stop.
11. On `Change them`, show questions 3 and 4 of step 2 as one card, marking the current choices with "(now)" in place of "(Recommended)". Their answer is the yes for these lines: edit only the setting lines that differ. If the rules have no `Helper model:` line because the owner said no to it, leave it out and offer only the choices that work without it. If they turn on saving versions and the folder is not in Git, ask before running `git init`. Then do items 8 and 9.
