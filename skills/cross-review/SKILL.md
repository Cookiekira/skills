---
name: cross-review
description: "Cut a change down to its smallest correct diff with an ablation study, then loop a reviewer on the other model family until it passes. Use when the user presses Review, asks for a cross-model review, or a Ship prompt asks for this skill."
---

# Cross-review

Review the thread's change against `origin/main`: committed, uncommitted, and untracked files.

## 1. Ablate

1. Commit any uncommitted changes, then record `git diff --stat origin/main...HEAD`.
2. Run the ablation study in [ablate.md](ablate.md) over `git diff origin/main...HEAD`.
3. Stop when every piece the diff adds has a keep or cut decision, each remaining guard and new abstraction names the caller or reachable state that needs it, and each remaining test in scope names the outcome only it protects. Validate with the repo's checks over every changed file, commit, and record the new diff stat and test-to-production line ratio.

## 2. Start the reviewer

Run `list_models` and pick the newest model of the other family: an OpenAI model when you are Claude, a Claude model when you are not. Start it with `Task`, mode `wait`, and round 1's `Read and follow <prompt path>` as the prompt. Keep the subagent ID the result ends with and use it for every later round, so the reviewer keeps its earlier rounds in context.

If that model cannot run, for example because its subscription needs reconnecting, stop and tell the user. Do not fall back to your own model family.

## 3. Run a round

1. Write `<scratchpad>/review-<n>-prompt.md` as described below. Keep the scratchpad outside tracked files.
2. Call `Task` with the reviewer's ID, mode `wait`, and `Read and follow <prompt path>`.
3. Read `<scratchpad>/review-<n>.md`. When the report for the current HEAD ends with `VERDICT: PASS`, go to step 4.
4. Weigh each finding as a peer's argument and own the call. Fix it, or decline it with a concrete reason: the ADR, ticket requirement, or user instruction it contradicts, or the cost that outweighs what it protects. Keep a declined finding declined unless the reviewer brings new evidence. If the reviewer repeats it across two rounds, stop and ask the user, stating both positions.
5. Ablate the fixes, validate, commit, and run the next round.

### The review prompt

Give the reviewer the checkout path, HEAD SHA, ticket number if any, and one paragraph on the design. After round 1, list the fix commit or the reason for declining each finding from the last round. Include these instructions:

1. Read the ticket with `gh issue view` if given a number. Load and follow the `thermo-nuclear-code-quality-review` skill, and apply the repo's `AGENTS.md` and `CODING_STANDARDS.md` if present.
2. Review `git diff origin/main...HEAD` and any untracked files. Judge each piece against `<skill dir>/ablate.md` and flag every piece it would cut. Leave the checkout untouched.
3. Write the report to `<scratchpad>/review-<n>.md` and end it with `VERDICT: PASS` or `VERDICT: FAIL`. Reply with the report path only.

## 4. Report

End with `Cross-review PASS for tree <git rev-parse HEAD^{tree}>`, so a later Ship can tell whether the content it ships is the content that passed. Also report the round count, the diff stat and test-to-production line ratio before and after ablation, declined findings with reasons, and out-of-scope findings left alone.
