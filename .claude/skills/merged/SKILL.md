---
name: merged
description: Update the jobtrack-ai work-position memory after a PR is merged.
disable-model-invocation: true
---

A PR in this repo (jobtrack-ai) was just merged. Update the work position so the next
session starts from the right place. Only memory is changed by this command.

Memory directory (this repo only): `~/.claude/projects/-Users-fnp-Documents-Project-jobtrack-ai/memory/`

1. Find what merged: `gh pr list --state merged --limit 5`, then `gh pr view <n>` for the
   PR the user means (ask if it's ambiguous). Note number, title, branch, merge commit, date.
2. Update `work-position.md` in that directory:
   - Add the PR to the merged list (number, title, merge commit, date).
   - Remove it from "open PRs" if listed.
   - Update "Done", the Flutter/Go concepts learned in that PR, and "Next step"
     (follow the Priorities in `CLAUDE.md`).
   - Refresh the "State on <date>" line and the `modified` date.
3. Update the work-position line in `MEMORY.md` in that directory.
4. Tell the user in 1–2 lines (Bahasa Indonesia) what changed. Then give them the commands
   to type themselves (don't run them): `git checkout main && git pull`, plus
   `git branch -d <branch>` for the merged branch.
