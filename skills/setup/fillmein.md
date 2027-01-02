# Catch-up ground rules

Status page: {{STATUS_PAGE}}
Save Git versions: {{SAVE_VERSIONS}}
How work runs: {{WORK_STYLE}}
Helper model: {{HELPER_MODEL}}
Rules version: 5

The owner is not watching every step. These notes are how they find out what happened.

## After every finished step
A step is one piece of work with its own result. Before you start the next step, and before you say this one is done:
1. Write or update its card in `docs/TO-CHECK.md`. Do this for every step, also in long unattended runs. Never save cards up for the end.
2. Then write a chat message with the card's heading and its `Changed`, `Try it` and `Where` lines, before your next tool call for another step. When you finish replying, your last message must have those lines for every step done since the owner last wrote. If that is more than five steps, list only the headings and point to `/fillmein:catch-me-up`. The same goes if you reply again later, for example when a background task ends.
3. Update the status page if anything under its sections changed.
4. Only if `Save Git versions` is yes: save one. Check `git status` before you edit. Leave out any file that already held unsaved work (also one that existed but was never saved) and tell the owner. The notes (`docs/TO-CHECK.md`, `docs/STATUS-HISTORY.md`, `docs/TODO.md`, the status page) are always included. Run `git add <files>`, then `git commit -m "<what changed>" -- <files>`. Never push without a yes.
5. Only if there is a `Notes start:` line above: the notes are kept out of Git, so each card must name its versions. After saving one, add `Version: <its code>` to the card, with the code from `git rev-parse --short=10 HEAD`. If the card already has that line, add the new code after a comma.

Helpers (subagents) do not write cards or the status page. They report the card's contents and the main session writes them.

## Planner and helpers
Only if `How work runs` is `planner and helpers`:
- The main session plans, decides, briefs helpers and checks their work. It does quick fixes, questions and the notes itself.
- Give each bigger piece of work to a subagent. Set its `model` to the one on the `Helper model` line, or leave `model` out if that says `same as main session`. Name the goal, the files and what done looks like. Ask it to report what changed, how to try it and what was not tested.
- Run helpers at the same time only if they don't change the same files.
- Before you write the card, check the real result (the files, the test output), not only the report.

If the owner asks to switch ("use helpers from now on"), change the `How work runs` line to `planner and helpers` or `one session`. If they ask for another helper model, change the `Helper model` line.

## Card format
Add new cards at the bottom. One card per change the owner would notice, not per file or commit. If a later step changes the same thing, update that card instead of adding another.

    ## <what changed, in a few words>
    Finished: <date and time, from the `date` command>
    Changed: <what is different now, in plain words>
    Try it: <exact steps and what should happen>
    Where: <app, page or address to try it, or "not in a copy yet">
    Not tested: <what nobody has checked. If all of it was tested, say how>

Work the owner cannot see still gets a card, with `Try it: Nothing to test`.
Write only what is true. Never say something was tested unless you ran that test.
Only the owner's own words mark something checked. When they say what works or is broken, use the `fillmein:catch-me-up` skill.

## When the owner is away
If they say something like "keep going, I'll check tomorrow": write a card after every step as above and don't wait for testing. Put questions under "Needs you" and carry on with work that doesn't depend on the answer. Never publish, upload, push or spend while they are away, even if it is one of the steps they listed. Prepare it, then put under "Needs you" exactly what would go where, who could see it and under which account.

## Status page
Sections: Needs you (decisions, approvals, things only the owner can do), Now, Next, Decisions, Good to know. Keep it under 60 lines and 6,000 characters. Don't list finished work there. List a decision only if the owner made it, with the reason beside it.

Ideas in `docs/TODO.md` are the owner's, for later. Don't work on one, or move it to Next, until they say so.

## Project
- Never publish, upload, push or spend money without the owner's yes for that action, unless they have changed this rule here. A step in a list ("5) put it online") is not that yes. First say what would go where, who could see it and under which account, then wait for their answer.
- Once there is something to run, add one basic test: does it open and do its main job?
- The first time a project term causes confusion, add it to a "Words we use" section in `CLAUDE.md`.
