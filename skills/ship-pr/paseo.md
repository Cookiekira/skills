# Paseo

Load the `paseo` skill. A Paseo agent has its MCP tools. A Paseo terminal session, where `PASEO_AGENT_ID` is unset, has only the `paseo` CLI: use the CLI form given with each step.

## Workspace

Open the worktree as a Paseo workspace in your current project, and keep working in it yourself.

1. Find your workspace, the one whose `workspaceId` is `$PASEO_WORKSPACE_ID`, in `list_workspaces` (CLI: `paseo workspace ls --json`), and fetch `origin`.
2. Call `create_workspace` with these fields. `path` names the source checkout; a worktree path there registers a separate project.

   | Field | Value | CLI flag |
   | --- | --- | --- |
   | `isolation` | `worktree` | `--isolation` |
   | `mode` | `branch-off`, or `checkout-branch` with `branch` to reuse a branch | `--mode`, `--branch` |
   | `projectId` | Your workspace's `projectId` (CLI: `paseo project ls`) | `--project` |
   | `path` | Your workspace's `cwd` | `--path` |
   | `baseBranch` | `origin/main` | `--base` |
   | `branchName` | Ticket branch | `--new-branch` |
   | `worktreeSlug` | Ticket label | `--worktree-slug` |
   | `title` | Ticket title or short task description | `--title` |
   | `background` | `false` | `--no-background` |

   CLI: `paseo workspace create <flags> --json`.

3. Do steps 2–6 in the returned `cwd`, and start the reviewer in the returned `workspaceId`.

## Reviewer

The reviewer runs as a Paseo agent, so it opens as a tab in the implementing workspace where the user watches it.

1. Read the `<reviewer>-reviewer` profile from `agentProfiles` in `~/.paseo/config.json`; the CLI has no profile command.
2. Start it in the implementing workspace with round 1's `Read and follow <path>` as its prompt:
   - MCP: `create_agent` with `initialPrompt`.
   - CLI: `paseo run --no-wait --workspace <workspaceId> --title reviewer-<label> --provider <provider>/<model> --mode <modeId> --thinking <thinkingOptionId> "<prompt>"`, which prints the `agentId`.
3. Send later rounds to the same `agentId`: `send_agent_prompt`, or `paseo send <agentId> "<prompt>"`.
4. Wait for the round:
   - MCP: end the turn and wait for Paseo's completion notification.
   - CLI: run `paseo wait <agentId>` in the background and continue when it exits.
