# Plugin creator for Claude Code

Plugin Creator turns a plugin idea or an existing `.claude/` setup into a Claude Code plugin. It helps choose components, writes the files, and checks whether Claude Code loads them. It also guides you through plugin evals, dependency resolution, distribution, and usage measurement when those apply.

## Install

Inside a Claude Code session (v2.1.275 or later), add the marketplace and install in one step:

```text
/plugin install plugin-creator --marketplace vitormanita/plugin-creator
```

Or from your shell:

```sh
claude plugin marketplace add vitormanita/plugin-creator
claude plugin install plugin-creator@vitormanita-plugins
```

If the repository is private, your git credentials need read access to it. To get new versions, run `claude plugin update plugin-creator@vitormanita-plugins` or turn on auto-update for the marketplace in `/plugin`.

To try it for one session without installing, clone the repository and load the folder:

```sh
git clone https://github.com/vitormanita/plugin-creator.git
claude --plugin-dir ./plugin-creator
```

## Use it

Give the skill a task in a session:

```text
/plugin-creator:plugin-creator Package our existing .claude skills and formatting hook as a plugin for the team. Keep the current commands working during migration and prepare a local smoke test.
```

The plugin contains one skill. Claude also selects it from a natural-language request about creating or maintaining a plugin.

## How it relates to Anthropic's plugins

- [skill-creator](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/skill-creator/skills/skill-creator) inspired the workflow: capture intent, write a draft, test with and without the change, and iterate. Plugin Creator applies that cycle to whole plugins and uses the native `claude plugin eval` runner instead of skill-creator's `evals/evals.json` format.
- [plugin-dev](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/plugin-dev) has detailed skills for writing individual components. Plugin Creator focuses on the end-to-end path: choosing components, migrating a `.claude/` setup, evals with a no-plugin baseline, dependencies, release, and measurement.

## Run the included eval cases

From the plugin root, validate the files and run a short smoke suite. The suite makes real model calls on your Claude credentials. The scaffold case needs `Write` inside a temporary eval workspace. `--scaffold` runs `evals/plan-team-migration/fixture.sh` as you to create the case's fixture files, so read it first. The report stays local.

```sh
claude plugin validate . --strict
claude plugin eval . --allow-tools Write --scaffold --runs 1 --no-publish
```

Omit `--runs 1` for the default three runs per arm. In CI or another non-interactive shell, add `--trust-plugin`. See the [Claude Code plugin eval docs](https://code.claude.com/docs/en/plugin-evals) for requirements and report interpretation.

## License

Apache License 2.0. See [LICENSE](LICENSE).
