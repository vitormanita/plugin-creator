# Distribute a plugin and measure its use

## Choose the distribution route

| Audience | Route | How updates arrive |
| --- | --- | --- |
| Personal trial or a small handoff | Share a checkout or ZIP and load it with `claude --plugin-dir <path>` | Users pull or download a new copy |
| Team or community | List the plugin in a Git-hosted marketplace | Users run `claude plugin update <plugin>@<marketplace>` or opt into marketplace auto-update |
| Anthropic directory users | Submit from the developer portal. Needs the plugin in a GitHub repository and a paid claude.ai plan | Follow the directory's version and review process |

## Prepare and exercise the release

1. Treat the kebab-case `name` as permanent, because users install and configure the plugin as `name@marketplace` and a rename strands existing installs. Set `displayName` for a friendlier label. If a rename is unavoidable, add a `renames` entry to the marketplace file. Write a README covering installation, first use, prerequisites, setup, and any runtime side effects. For a marketplace, include the one-step install line `/plugin install <name> --marketplace <owner>/<repo>`, which needs Claude Code v2.1.275 or later. Add accurate author, repository, homepage, and `license` metadata, plus a `LICENSE` file. Choose a versioning strategy. If `version` is set, bump it on each release so marketplace users receive the update. If other plugins declare version ranges against yours, tag each release with `claude plugin tag` as the [tagging rules](dependencies.md#declare-plugins-that-are-required) describe.
2. Run `claude plugin validate --strict <plugin-dir>` and smoke-test the release copy. When intentionally using Git SHA versioning without a manifest `version`, use normal validation for that missing-version warning. Check component behavior, packaged assets, instructions, and the eval suite if there is one. For ZIPs, verify the manifest at the archive root and try loading the final archive.
3. For a marketplace, use its `.claude-plugin/marketplace.json` catalog and keep the entry name aligned with `plugin.json`. A single-plugin repository can use `"source": "./"`. Validate the marketplace. Test add, install, and update in a disposable Claude Code configuration or equivalent test environment. Keep user scopes and real marketplace settings out of a disposable test.

```sh
claude plugin marketplace add ./path-to-marketplace
claude plugin install my-plugin@my-marketplace
claude plugin update my-plugin@my-marketplace
```

4. For directory submission, check the target app's component support, run the documented directory checks, and use the developer portal at `claude.ai/directory/manage`. Run `claude plugin validate <plugin-dir> --strict --profile directory`, which fails on problems the directory refuses, such as a missing license. The directory also expects an icon: a square PNG or JPEG of 512 to 2048 px under 2 MB at `.claude-plugin/icon.png` or set in `icon`. It becomes the listing icon only at the first save or submission, so have the user supply a final one rather than generating a placeholder. On Pro, Max, and Ultra the user submits from their own account. On Team and Enterprise, an Owner submits, or an Enterprise member with the Directory permission. The portal runs additional checks, a safety scan, and a policy review. Review the current submission route before making external changes.

Use the [publishing guide](https://code.claude.com/docs/en/plugins/publish), [marketplace reference](https://code.claude.com/docs/en/plugins/marketplace-reference), and [directory submission checklist](https://claude.com/docs/plugins/pre-submission-checklist).

## Measure context cost and usage

For a local plugin, run `claude --plugin-dir ./my-plugin plugin details my-plugin` in the shell. Record the component inventory, projected always-on tokens, and invocation estimates. These projections cover different things from actual usage and exclude costs such as dynamic MCP tool schemas. Compare on the same CLI and model setup after an edit. Shorten descriptions only where they still match intended prompts and retest activation. Move long instructions and examples into skill references Claude reads on demand.

For actual local usage, use `/skill-doctor` for skill invocations, `/plugin` for last-used information where available, `/doctor` for unused plugins, and `/usage` for supported plans. Treat a missing last-used flag in a locally loaded plugin as inconclusive. For organization-wide measurement, use configured OpenTelemetry or, on the Enterprise plan, the Analytics API with a `read:analytics` key. `claude_code.plugin_installed` counts installs, `claude_code.plugin_loaded` records enabled plugin loads, and `claude_code.skill_activated` records skill activation. Choose the event that matches the question.

OpenTelemetry reports real names only for official-marketplace plugins. For every other plugin, including one from the organization's own marketplace, `plugin_loaded` reports `third-party` as the plugin and marketplace name, and `plugin_installed` and `skill_activated` omit them, with `skill.name` set to `custom_skill`. Set `OTEL_LOG_TOOL_DETAILS=1` on the exporting machines to get real names, or count distinct plugins with `plugin_id_hash`. The Analytics API groups unnamed plugins into one `third-party` row. Authors have no general feed of individual users' usage from Claude Code, so use the directory's reporting where available for a directory listing.

Use the [cost and usage guide](https://code.claude.com/docs/en/plugins/measure) for counter coverage and caveats.
