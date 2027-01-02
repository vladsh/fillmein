# Fill Me In

Claude Code kept working while you were away. Fill Me In is a plugin that tells you what changed, what to test yourself, and what needs your decision.

## Example

You ask "what did I miss?" and get:

### Fill me in: Bookkeeper
**2 to test · 1 needs you**

#### What changed
- **Search:** finds dates the way you type them.
- **Reports:** the export button works.

#### Please test
> **1. Export a report** · *nobody has tested this*
> - **Do:** click Export on the reports page
> - **See:** a file opens with this month's numbers

> **2. Search by date** · *passed an automatic test*
> - **Do:** search for "Nov 4"
> - **See:** only matching rows remain

#### Needs you
- **Archived items:** should exports include them? **My pick:** leave them out, because most reports are about current work. **Risk:** low, you can add them later.

**Answer by number**, for example "1 works, 2 is wrong because..."

You reply: "2 works, 1 is wrong because the file is empty".

You answer in plain words. If something works, its note moves to your history. If it's wrong, Claude puts the fix at the top of the to-do list and keeps the note until you've checked it again. If newer work has replaced something you never tested, Claude leaves it out of the tests, tells you, and offers to move its note to your history.

Git shows what changed in the code. Fill Me In also tracks what you've checked, what nobody has tested, and which decisions are waiting for you.

## Install

At the prompt of a terminal session (Claude Code 2.1.275 or later):

    /plugin install fillmein --marketplace vladsh/claude-plugins

In the desktop app: click + next to the prompt box, then Plugins, Add marketplace with `vladsh/claude-plugins`, then Add plugin.

Then start a new session.

**Try it now:** type `/fillmein:catch-me-up` in any project that uses Git. It shows a summary from your Git history and adds no files.

**Set it up:** for notes on what to test, type `/fillmein:setup` in your project. You click to choose whether one session does everything or a planner hands work to helpers, and which model the helpers use. Then it shows you what it will add and waits for your yes.

## Use

After setup, work as usual. Claude writes a short note each time it finishes a step.

When you come back, type `/fillmein:catch-me-up`, or just ask "what did I miss?" or "what should I test?" New sessions also start with the project's status and the number of changes waiting for you.

To see only what's coming up, type `/fillmein:next`.

If you think of something while testing, save it for later:

    /fillmein:todo dark mode for reports

Claude adds it to your list and doesn't start on it. Type `/fillmein:todo` on its own to see the list, then `/fillmein:todo do 2` to move an idea to what's next, or `/fillmein:todo drop 3` to remove it. `/fillmein:next` then shows the moved idea with everything else that's next.

After a plugin update, run `/fillmein:setup` again to see if there are new rules. You can also run it any time to change who does the work, the helper model or saving versions. It keeps your settings and any rules you added.

## What it adds to your project

- `.claude/rules/fillmein.md`: the rules Claude follows in this project (see below)
- `docs/TO-CHECK.md`: changes you haven't checked yet
- `docs/STATUS.md`: where the project stands (if you already have a status page, it uses that)
- `docs/STATUS-HISTORY.md`: what you have checked, created when it's first needed
- `docs/TODO.md`: your ideas for later, created when you save the first one
- `CLAUDE.md` and `.gitignore`: created if missing. If you already have them, they only change with your yes.

These are ordinary text files. The plugin doesn't upload them without your yes. If you commit them and push to a public repository, they'll be public too.

The rules tell Claude to:

- write a note after each finished step
- save a Git commit after each finished step, only if you allow it during setup
- get your yes before it publishes, uploads, pushes or spends money
- add one basic test once there is something to run
- hand bigger jobs to helpers on the model you picked, only if you choose that during setup

## Limits

- Works with Claude Code only for now.
- It relies on the notes Claude writes. If your project uses Git, it also lists changes that have no note. Without Git, it can't tell when a note is missing.
- Works on Mac, Linux and Windows. On Windows, saving versions and listing changes that have no note need [Git for Windows](https://gitforwindows.org).
- Claude Code may still stop to ask your permission for some steps.

## Remove

    /plugin uninstall fillmein@vladsh

Then delete `.claude/rules/fillmein.md` from each project, because Claude keeps following it until you do. The other files are yours to keep or delete.

## License

MIT
