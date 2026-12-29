# skills

Agent skills by [@Cookiekira](https://github.com/Cookiekira), installable with the [`skills`](https://github.com/vercel-labs/skills) CLI.

```sh
npx skills add Cookiekira/skills            # pick from the list
npx skills add Cookiekira/skills -s cross-review -g # one skill, user-level
```

| Skill | What it does | Needs |
| --- | --- | --- |
| [`cross-review`](skills/cross-review) | Cuts a change to its smallest correct diff with an ablation study, then loops a reviewer on the other model family in an Amp subagent until it passes. | Amp, the `thermo-nuclear-code-quality-review` skill |
| [`flow-shot`](skills/flow-shot) | Stitches screenshots into one image with captioned panels, numbered click targets, and arrows showing the order of operations. Invoke with `/flow-shot`. | macOS, Python 3 with Pillow |

`flow-shot` is user-invoked (`disable-model-invocation: true`): the agent runs it only when you type its name.
