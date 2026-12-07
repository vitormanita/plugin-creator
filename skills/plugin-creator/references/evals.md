# Evaluate plugin behavior

Use native Claude Code plugin evals when a plugin is supposed to change what Claude does. Run component or script unit checks for deterministic code. The native runner uses cases under `evals/<case>/`, separate from the official skill-creator's `evals/evals.json` format. A normal eval run makes real model calls on the operator's Claude account.

## Write cases that can fail for the right reason

1. Keep the prompt close to what a user would actually type. For automatic triggering, leave the skill name out. Include one positive case, one nearby negative, and a failure or integration case when it covers a distinct risk. Define the expected file, tool call, or visible outcome for each case.
2. Run `claude plugin eval init` for an interactive start or `claude plugin eval init --bare <case-name>` for a case template. You can also write a `prompt.md` and `graders/*.md` in each case directory. Every case needs at least one grader. Use `case.yaml` with `schema_version: "1.1"` and `name` for fixture context or inline graders.
3. Use outcome graders such as `file_exists` and `regex` for observable artifacts, `tool_used` or `tool_order` for behavior, and an `llm` rubric for a short result that needs judgment. `file_exists` counts newly created files. For an edit, check content with `target: { source: file, path: <relative-path> }`. Grade automatic activation separately from output quality.

For example, `evals/summarize-release/prompt.md` can contain the following.

```markdown
---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---
Turn these merged changes into a short release note: CSV export, improved keyboard navigation, and a fix for empty searches.
```

Add an outcome grader and a separate `graders/skill-fired.md`. Replace `write-release-note` with the actual skill directory name.

```markdown
---
type: tool_used
tool: Skill
input_match: '"skill"\s*:\s*"(?:[\w-]+:)?write-release-note"'
---
```

In a two-arm run the runner normally shows this skill grader as an activation indicator. Check its verdict even if the outcome score passes. For a should-skip case, add `min: 0`, `max: 0`, and `arm: both` to the corresponding `tool_used` grader.

## Run and compare

Before running, tell the user what the run will spend and get their go-ahead. A suite makes about cases × runs agent runs per arm, two arms by default, plus three judge calls per `llm` grader per run. Add `--max-cost-usd` for a hard ceiling on the list-price estimate. Run these commands from the plugin root after reviewing the suite. Check the [runner requirements](https://code.claude.com/docs/en/plugin-evals#requirements) if the Eval command or authentication is unavailable.

```sh
claude plugin eval . --case summarize-release --runs 1 --ablation none --no-publish
claude plugin eval . --no-publish
```

The first command is a quick check. The second runs the full comparison with default repetitions. Check the with-plugin and without-plugin scores, activation, transcripts, and cost before deciding whether a change improved behavior. A high baseline can mean the task needs a more discriminating fixture. A missing activation with a strong baseline can also mean the task is too simple to need the plugin.

- Cases start in isolated workspaces. Use `context.add_dirs` for read-only case resources, or `context.scaffold_script` and `--scaffold` for an authored, reviewed setup script. Use suite- or case-level `mocks/<server>/<tool>.md` for repeatable MCP fixtures. Keep real servers off unless testing a trusted integration requires them.
- The first run in a directory asks the operator to trust it. When you run the command through the Bash tool, there is no terminal to answer, so an untrusted directory fails with exit 1 and a "not a trusted plugin directory" error. Add `--trust-plugin` only for a plugin the user wrote or explicitly trusts.
- To tune when a skill triggers, follow the trigger loop in [the skill-writing guide](skill-writing.md).
- `allowed_tools` limits the case. The operator must explicitly grant gated tools such as `Write` or `Bash` with `--allow-tools` when the suite needs them. Use the smallest grant that works. For noninteractive CI, use `--trust-plugin` only for suites you trust, pin the model and judge model where used, set a threshold, and keep the JSON and HTML results as local artifacts. Use `--no-publish` to keep the report out of shared services.

Use the [plugin eval guide](https://code.claude.com/docs/en/plugin-evals) for case and grader schemas, mocks, comparison rules, and CI flags.
