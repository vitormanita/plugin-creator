---
name: plugin-creator
description: Create, migrate, or improve Claude Code plugins. Use when someone wants to scaffold a plugin, package an existing .claude setup, add plugin components or dependencies, write plugin evals, prepare a release, or measure a plugin's context cost and usage. Use for a single skill when the user wants it packaged as a plugin.
argument-hint: "[plugin idea, directory, or change]"
---

# Plugin creator

Turn the request into a working Claude Code plugin or the requested change to an existing one. Start at the stage the user needs. Carry implementation through local verification whenever the workspace and tooling allow it.

## Understand the job

1. If the conversation already shows the workflow, such as "turn what we just did into a plugin", extract the steps, tools, inputs, outputs, and the user's corrections from it first, and have the user fill the gaps. Then inspect the target repo and its instructions. Look for an existing manifest, `.claude/` assets, marketplace metadata, and tests. Preserve public names, behavior, and conventions on existing plugins unless the request changes them.
2. Identify the audience, intended user action, what Claude should do, and one observable outcome. Infer routine details from the request and repo. Ask one focused question only if an unresolved choice materially changes the work, such as a required service or target app. For a plan-only request, stop after the design and verification plan.
3. If reach is unclear, start with a local Claude Code plugin in the workspace. A project-only workflow can live under `.claude/`. A plugin makes sense when the user wants a namespaced, reusable, or distributable bundle, even if it has one component.

## Choose and build the components

Prefer the fewest components that deliver the outcome. Use a skill for instructions Claude can load on demand, an agent for delegated work with its own context, a hook for behavior tied to a Claude Code event, and MCP to expose tools or data. Check whether an existing plugin can supply a component before copying or reimplementing it. Use [the component guide](references/components.md) for placement, config, migration, and less common components.

1. For a new workspace plugin, write `.claude-plugin/plugin.json` with a stable kebab-case name, a short description, and an initial SemVer such as `0.1.0`. Create only the directories and files the workflow uses. Keep component directories beside `.claude-plugin/` and use default locations where practical. `claude plugin init` scaffolds into the personal skills directory, so use it when the user wants that destination.
2. Implement the shortest complete user workflow. Write each skill with [the skill-writing guide](references/skill-writing.md): its description decides when Claude loads it, and long material belongs in files the skill reads on demand. For event hooks, test the event and matcher that should fire. For MCP, document how the service starts, how users configure it, and how to verify a tool call. Use plugin path variables for portable files and state.
3. If packaging existing `.claude/` files, copy the relevant pieces, update namespaced references, and plan a cutover for hooks so each event runs once. Keep the original setup available during verification. Apply removals only within the requested migration scope.
4. If the plugin requires another plugin, external packages, or executables, use [the dependency guide](references/dependencies.md). Test the dependency from the way users will install it when it has a version constraint.

## Validate and iterate

1. Run `claude plugin validate <plugin-dir>` and fix errors. Use `--strict` for releases where warnings should fail. Check the files each component references and any prerequisites validation cannot exercise.
2. Run `claude --plugin-dir <plugin-dir> plugin list` to check loading. In a session started with the same flag, try `/<plugin-name>:<skill-name>` or the affected component's real entry point. Reload edited components with `/reload-plugins`. Use the `/plugin` Errors tab, `/mcp`, or hook debug output when a component fails. Check changed behavior and the closest relevant case where it should stay inactive.
3. When model behavior is the feature, use [the eval guide](references/evals.md). Start with a realistic trigger, a nearby request that should skip the plugin, and a fixture-backed case for the most important integration if it has one. Eval runs are paid model calls on the user's account, so state the approximate run count and get the user's go-ahead before running a suite. Compare user outcomes with and without the plugin. Read grader failures and transcripts before changing the implementation, then rerun the cases that motivated the change. When a skill triggers too rarely or too often, tune its description with the trigger loop in the skill-writing guide.
4. Report exactly what passed. If you have no interactive session, account access, dependency, or compatible CLI, record the affected check as unverified. A loader listing proves discovery, and an invocation or eval tests behavior.

## Prepare distribution and measure

For sharing, updates, or submission, follow [the release and measurement guide](references/release.md). Build the release files and validate locally when requested. Make external changes such as pushing, adding a shared marketplace listing, or submitting to a directory with the user's authorization. Use the same guide to inspect context cost or usage when those are the question.

Close with the plugin path, the exact command or action to try it, the checks you ran, and any gap that affects use. Keep the handoff specific to the requested stage.

Resolve the reference links from this skill's own directory (`${CLAUDE_SKILL_DIR}`). The references link to the official Claude Code docs for version-sensitive details. Check those details against the user's installed CLI when adding newer or experimental features.
