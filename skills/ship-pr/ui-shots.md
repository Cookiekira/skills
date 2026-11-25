# UI screenshot prompt

Write this prompt to `<scratchpad>/ui-shots-prompt.md` and send the reviewer `Read and follow <that path>`. Fill in the placeholders.

---

Take screenshots of the UI change in `<worktree>` on branch `<branch>`. This is not a code review; the caller is waiting, so edit this worktree in place and restore it to a clean `HEAD` before replying.

**What changed:** <for each changed screen: its route, the state that shows the change (loading, after a click, after creating a record), and what should look different>.

1. **Harness.** Drive a real browser through the app's own browser test harness. Find it from the app's e2e README; it runs against synthetic data and fake external services. If `<scratchpad>/ui-shots-harness.patch` exists, apply it with `git apply` and adjust it only where this round's screens differ. Otherwise, seed the records the changed state needs and add one temporary spec that captures the shots. Where a fake fails by default, make it return realistic sample data that reaches the changed state. Delay a fake to capture a loading state. Wait for the changed element to be visible before each capture.
2. **Shots.** Save PNGs to `<scratchpad>/ui-shots/`, named `<pr-or-topic>-<screen>.png`. Crop to the element when the change is small, and capture the full page when the change is about placement.
3. **Save and restore.** Save the harness changes for retakes and leave the worktree clean: `git add -A && git diff --cached > <scratchpad>/ui-shots-harness.patch && git reset -q && git apply -R <scratchpad>/ui-shots-harness.patch`. Done when `git status --short` is empty.

Reply with one line per shot: its path and what it shows. Name any shot you could not take, and why. The caller opens the files, so leave them unopened.
