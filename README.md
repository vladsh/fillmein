# Fill Me In

A Claude Code plugin for people who leave Claude working and come back having forgotten what was built.

Ask "what did I miss?" and it tells you what changed, what you should test yourself, and which decisions are waiting for you.

## Example

```
What changed
- Search now finds dates the way you type them.
- The export button works on the reports page.

Please test
1. Search for "Nov 4". Only matching rows should remain.
2. Export a report. The file should open with this month's numbers.

Needs you
- Should exports include archived items?

Answer by number, for example "1 works, 2 is wrong because...".
```

You answer in plain words. If something works, its note moves to your history. If it's wrong, Claude puts the fix at the top of the to-do list and keeps the note until you've checked it again.

## Install

In Claude Code:

    /plugin marketplace add vladsh/fillmein
    /plugin install fillmein@afana-labs

Start a new session and type `/fillmein:setup` in your project. It shows you what it will add and waits for your yes.

## Use

After setup, work as usual. Claude writes a short note each time it finishes a step.

When you come back, type `/fillmein:now`, or just ask "what did I miss?" or "what should I test?" New sessions also start with the project's status and the number of changes waiting for you.

After a plugin update, run `/fillmein:setup` again to see if there are new rules. It keeps your settings and any rules you added.

## What it adds to your project

- `.claude/rules/fillmein.md`: the rules that make Claude write the notes
- `docs/TO-CHECK.md`: changes you haven't checked yet
- `docs/STATUS.md`: where the project stands (if you already have a status page, it uses that)
- `docs/STATUS-HISTORY.md`: what you have checked, created when it's first needed
- `CLAUDE.md` and `.gitignore`: created if missing. If you already have them, they only change with your yes.

These are ordinary text files, and the plugin doesn't send them anywhere.

## Limits

- Works with Claude Code only for now.
- It relies on the notes Claude writes. If your project uses Git, it also lists changes that have no note. Without Git, it can't tell when a note is missing.
- Made for Mac and Linux. Windows is untested.
- Claude Code may still stop to ask your permission for some steps.

## Remove

    /plugin uninstall fillmein@afana-labs

Then delete `.claude/rules/fillmein.md` from each project, because Claude keeps following it until you do. The other files are yours to keep or delete.

## License

MIT
