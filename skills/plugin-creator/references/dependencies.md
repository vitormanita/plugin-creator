# Plugin and runtime dependencies

## Declare plugins that are required

Use `dependencies` in `.claude-plugin/plugin.json` for another Claude Code plugin the workflow relies on. For a plugin from the same marketplace, use its name or an object with a tested SemVer range. Include `marketplace` for cross-marketplace dependencies. For example, these fields could appear alongside the plugin's own metadata.

```json
{
  "dependencies": [
    { "name": "review-tools", "version": "~2.1.0" },
    { "name": "work-items", "marketplace": "team-integrations", "version": "^1.2.0" }
  ]
}
```

- For automatic cross-marketplace resolution, add the dependency marketplace to `allowCrossMarketplaceDependenciesOn` in the root marketplace's `.claude-plugin/marketplace.json`. Another supported setup is for the user to install and enable the dependency at the same scope first. Confirm which one the target environment uses. Without either, a dependency declared in `plugin.json` is skipped at install and the plugin then fails to load.
- Local iteration can load both plugins with `claude --plugin-dir ./review-tools --plugin-dir ./my-plugin`. Local copies bypass version-constraint checking. Test a real marketplace install separately and inspect `claude plugin list` for the resolved version.
- Git-backed ranged dependencies resolve from release tags named `<plugin-name>--v<version>` in the repository the marketplace source points to. Create them with `claude plugin tag` from the plugin directory: it validates the plugin, checks that `plugin.json` and any enclosing marketplace entry agree on the version, requires a clean working tree, and refuses an existing tag. Run it with `--dry-run` first, then `--push` to send the tag to `origin` once the user approves. For other source types, verify the installed version satisfies the constraint at load time.
- If a dependency is optional, document what it adds and how the workflow behaves in its absence. Test a clean install with required dependencies, then check the missing or incompatible case on a disposable setup.

## Provide packages and executables

Inventory binaries, language runtimes, packages, and external services separately from Claude Code plugin dependencies. Document the versions, how they are installed, and which environment variables or setup steps they require. Check what Claude Code will install for the selected distribution route. For example, eligible Node dependencies can install for marketplace-cached plugins, so a `--plugin-dir` session may need a setup step. Put writable environments and caches in `${CLAUDE_PLUGIN_DATA}`. If runtime setup is required, make it safe to repeat and give a clear error if dependencies are missing.

Use the [dependency resolution and tagging guide](https://code.claude.com/docs/en/plugins/dependencies) and the [Node package loading rules](https://code.claude.com/docs/en/plugins/loading#node-js-package-dependencies).
