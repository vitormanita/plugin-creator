# Components and local loading

## Use the default layout

| Need | Component and location | How to exercise it |
| --- | --- | --- |
| Teach Claude a repeatable workflow | `skills/<name>/SKILL.md` with `name` and `description` frontmatter. Add `disable-model-invocation: true` for actions only the user should start | Invoke `/<plugin>:<name>` and try a real request that should select it. See [the skill-writing guide](skill-writing.md) |
| Preserve an existing slash command | `commands/<name>.md` | Invoke its namespaced command. Prefer a skill for new work |
| Delegate a specialized task | `agents/<name>.md` with agent frontmatter | Ask Claude to delegate to `<plugin>:<name>` and inspect the result |
| Run logic on a known event | `hooks/hooks.json` with a top-level `hooks` object | Trigger a matching event and a nearby non-matching event |
| Expose tools or data | `.mcp.json` at the plugin root, or `mcpServers` in the manifest | Check `/mcp`, then call a representative tool with test data |
| Connect a language server | `.lsp.json` with a map of server definitions and an `extensionToLanguage` mapping | Open a matching file and exercise a diagnostic or navigation request |
| Provide a CLI executable | An executable under `bin/` | Call it through the Bash tool from a different working directory |
| Customize appearance or response style | `themes/<slug>.json` or `output-styles/<name>.md` | Select the theme or style in the interactive picker |
| Draw in Claude Code's interface, add an instant command, or step into tool calls from inside Claude Code | A mod: a JavaScript or TypeScript module listed under `modules` in `hooks/hooks.json` | Load it with `--plugin-dir` in an interactive session and run `claude plugin test` for its tests. Hooks run in `claude -p` and evals, but nothing it draws appears there |
| Observe a live event stream, receive external messages, or orchestrate agents | `monitors/monitors.json`, a `channels` manifest entry tied to an MCP server, or `workflows/<name>.js`, respectively | Check the required feature and version, then exercise the actual interactive entry point |

A local plugin can load with no manifest, but write one for a stable name and release metadata. Manifest component paths are relative to the plugin root and begin with `./`. Prefer default paths. Some manifest keys add to default discovery, while others replace it. Check the individual key before mixing them. Check the app support table for Cowork or claude.ai, where component availability differs and a top-level `bin/` prevents installation.

## Handle paths, configuration, and execution

- `${CLAUDE_PLUGIN_ROOT}` is the installed bundle. Read packaged files from there. Use `${CLAUDE_PLUGIN_DATA}` for persistent local state that should survive updates and `${CLAUDE_PROJECT_DIR}` when you mean the user's project. Quote paths in shell command strings or use the documented `command` plus `args` form where supported. Test a path with spaces. Include runtime assets inside the plugin root because marketplace installation can copy the plugin into a cache.
- Plugin hooks register at load time and can fire independently of skills. Make matchers as specific as the event permits. Feed representative event JSON to a script in a scratch directory, then confirm the real event fires the hook and respects its documented output and exit contract. A matcher for a tool from the plugin's own MCP server uses `mcp__plugin_<plugin>_<server>__<tool>`.
- Decide whether an MCP server is local or remote. For local startup, verify the executable and arguments on the target OS. For a remote server, verify the declared transport and auth with a test account. CLI validation and an `/mcp` connection are separate from a successful tool call.
- Declare installation options in `userConfig`. Use `sensitive: true` for secrets where the schema supports it. Use `${user_config.<key>}` only in supported configuration fields. For hooks, read `CLAUDE_PLUGIN_OPTION_<KEY>` from the environment. Keep secrets out of skill instructions, arguments exposed to other processes, fixtures, and logs. A local `--plugin-dir` session may require `/plugin configure <plugin-name>` to open the form.
- LSP validation requires loading the plugin because `claude plugin validate` does not validate `.lsp.json` contents. Check the server binary on `PATH` and examine `/plugin` Errors for bad config or extension conflicts.

## Migrate a `.claude/` setup

Copy only the skills, commands, agents, and configs the plugin owns. Put hooks from the `hooks` object in `.claude/settings.json` or `.claude/settings.local.json` into `hooks/hooks.json`. Extract portable MCP server definitions into the plugin and parameterize any machine-specific values. Update callers and documentation that depend on unqualified skill or agent names. To test hooks, use a workspace without the original hooks enabled or otherwise isolate the duplicate configuration. Confirm the packaged workflow before removing the copies it replaces.

Use the [creation and migration guide](https://code.claude.com/docs/en/plugins/create), [component examples](https://code.claude.com/docs/en/plugins/components), [mods overview](https://code.claude.com/docs/en/plugins/mods/overview), [manifest field and path reference](https://code.claude.com/docs/en/plugins/manifest-reference), and [app support table](https://claude.com/docs/plugins/platform-support#compare-component-support-by-app).
