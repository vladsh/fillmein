# catchmeup

A Claude Code plugin for people who leave Claude working and come back having forgotten what was built.
Ask "what did I miss?" and get what changed, what to test yourself and what needs your decision.

## Install

In Claude Code:

    /plugin marketplace add <owner>/<repo>
    /plugin install catchmeup@afana-labs

Then start a new session.

## Commands

- `/catchmeup:setup` adds the notes to a project. It shows what it will add and waits for your yes.
  It also asks whether one session should do everything, or plan the work and hand bigger jobs to Sonnet helpers.
  Run it again after a plugin update to see what is new in the rules. Your settings and your own rules stay.
- `/catchmeup:now` catches you up. You can also just ask "what should I test?" and answer by number: "1 and 2 work, 3 is wrong because...".

At the start of each session in a set-up project, Claude also gets the status page and the number of changes waiting,
and is told if the project's rules are older than the plugin's.

## What it adds to your project

- `.claude/rules/catchmeup.md`: the rules that make Claude write a note after each finished step
- `docs/TO-CHECK.md`: one note for each change you haven't checked
- `docs/STATUS.md`: where the project stands (an existing status page is used instead)
- `docs/STATUS-HISTORY.md`: what you have checked, created the first time it's needed
- `CLAUDE.md` and `.gitignore`: created if missing; existing ones are only changed with your yes

These are ordinary text files. The plugin itself sends nothing anywhere.

## Remove it

    /plugin uninstall catchmeup@afana-labs

Then, in each set-up project, delete `.claude/rules/catchmeup.md`. Until you do, Claude keeps following it.
The other files are yours to keep or delete.

## Limits

- Made for Mac and Linux. Windows is untested.
- It relies on what Claude wrote down. If the project uses Git, the catch-up also lists changes that have no note:
  versions saved since the notes were first saved, and unsaved files. Without Git, a missed note stays missed.
- Claude Code may still stop to ask your permission, for example before saving a Git version.

## License

MIT
