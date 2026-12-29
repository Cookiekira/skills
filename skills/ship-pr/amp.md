# Amp

The reviewer runs as an Amp subagent through the `Task` tool, so it needs no terminal session and no bypass flag.

**Start.** Run `list_models` and pick the reviewer model: an OpenAI model when you are Claude, and a Claude model when you are not. Call `Task` with that model, mode `wait`, and round 1's `Read and follow <path>` as the prompt. Keep the subagent ID that the result ends with.

**Send and wait.** Call `Task` with that ID, mode `wait`, and `Read and follow <path>`. The same subagent keeps its earlier rounds in context. The round is done when `Task` returns.
