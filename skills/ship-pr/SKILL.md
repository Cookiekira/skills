---
name: ship-pr
description: "Implement a ticket in its own worktree, cut the diff down with an ablation study, loop a cross-model thermo-nuclear review in Paseo or Amp until PASS, show UI screenshots, then open the PR."
disable-model-invocation: true
---

# Ship

Start in a worktree for the ticket or short task the user gave you. For a ticket, read it with `gh issue view <n>` and state its title.

## 1. Open the worktree

If this checkout is a linked worktree, go to step 2. Otherwise, open one below and do every later step in it.

Use `<ticket number>-<two-word slug>` as the label. For a short task, use a two to four word slug. Name the branch using the repo's convention.

- **Paseo.** If `PASEO_WORKSPACE_ID` is set, follow [Paseo workspace setup](paseo.md#workspace).
- **Other environments.** Run `<skill dir>/worktree.sh <label> <branch>` and enter the worktree it prints.

## 2. Implement

1. In a new worktree, run `<skill dir>/link-env.sh`, install dependencies with the repo's package manager, and run the generation steps the repo's CI runs before its checks.
2. Implement the ticket under the repo's `AGENTS.md`. Check the acceptance criteria, validate, and commit. To **validate**, run the repo's validation commands over every file the branch changes, committed or not, so callers and tests outside the latest edit run too. Judge a run by the pass/fail summary in its log, since a pipeline's exit status belongs to its last command. A flaky-test fix passes only after repeated runs, such as Playwright `--repeat-each 5`. When the branch changes what CI runs, run that command locally too.
3. When the branch already holds another agent's work, validate all of it before you build on it, and treat that agent's claims as unchecked.

## 3. Ablate

1. Record `git diff --stat origin/main...HEAD`, then run the ablation study in [ablate.md](ablate.md) over `git diff origin/main...HEAD`.
2. Stop when every piece the diff adds has a keep or cut decision, each remaining guard and new abstraction names the caller or reachable state that needs it, and each remaining test in scope names the outcome only it protects. Validate, commit, and record the new diff stat and test-to-production line ratio.

## 4. Review

### Start the reviewer

Start one unattended reviewer for the ticket with its bypass-approvals flag or mode. Use Codex when Claude implements and Claude when Codex implements. Keep the same reviewer for every round.

- **Paseo.** If `PASEO_WORKSPACE_ID` is set, follow [Paseo reviewer setup](paseo.md#reviewer).
- **Amp.** If `AMP_CURRENT_THREAD_ID` is set, follow [Amp reviewer setup](amp.md).

### Run a round

1. Write `<scratchpad>/review-<n>-prompt.md` using the instructions below.
2. Send only `Read and follow <prompt path>` and wait using the reviewer recipe.
3. Read `<scratchpad>/review-<n>.md`. Move to step 5 when the report for the current HEAD ends with `VERDICT: PASS`.
4. Weigh each finding as a peer's argument and own the call. Fix it, or decline it with a concrete reason: the ADR, ticket requirement, or user instruction it contradicts, or the cost that outweighs what it protects. Keep a declined finding declined unless the reviewer brings new evidence. If the reviewer repeats it across two rounds, pause the loop and ask the user, stating both positions.
5. Ablate any fixes, validate, commit, and run the next round.

### Write the review prompt

Give the reviewer the worktree path, HEAD SHA, ticket number if available, and one paragraph on the design. After round 1, list the fix commit or reason for declining each finding from the last round. Include these instructions for the reviewer.

1. Read the ticket with `gh issue view` if given a number. Load and follow the `thermo-nuclear-code-quality-review` skill, and apply `AGENTS.md` and `CODING_STANDARDS.md`.
2. Review `git diff origin/main...HEAD` and any untracked files. Judge each piece against `<skill dir>/ablate.md` and flag every one it would cut. Leave the checkout untouched.
3. Write the report to `<scratchpad>/review-<n>.md` and end it with `VERDICT: PASS` or `VERDICT: FAIL`. Reply with the report path only.

## 5. Show UI changes

Continue at step 6 if the diff changes no rendered UI.

1. Send the reviewer [the screenshot prompt](ui-shots.md) using the same send and wait steps as a review round.
2. Open every PNG the reviewer names with one `open` call. The user judges the shots; you read only the reviewer's reply, and re-send the prompt for any shot it names as missing.
3. For a retake after a fix, re-send the same prompt with "What changed" narrowed to the screens to retake.

## 6. Open the PR

1. Write the body with the `pr` skill, push the branch, and run `gh pr create`.
2. Run `gh pr checks --watch` and fix failures until CI passes. Checks take up to a minute to register, and until then the command exits at once with `no checks reported`; poll `gh pr checks` until it lists them, then watch.
3. Report the PR URL, review round count, diff stat and test-to-production line ratio before and after ablation, test file and case counts before and after when the branch removes tests, declined findings with reasons, and out-of-scope findings left alone.

Merge only when the user asks. To merge and release to production, follow the `deploy` skill.
