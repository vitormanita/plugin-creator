# Write the plugin's skills

## Write a description that triggers

Claude sees the name and description of every skill it can invoke on every turn, and loads the body only when a request matches. The description is the main trigger, so it carries both what the skill does and when to use it.

- Put the key use case first. Claude Code truncates the combined `description` and `when_to_use` text at 1,536 characters in the skill listing.
- Name the contexts a user actually brings: the phrases they type, the files or tools involved, and the outcome they want. Claude tends to undertrigger, so a specific, slightly assertive description works better than a generic one.
- When a nearby request needs something else, say so briefly, for example "Not for installing someone else's plugin."
- Claude Code shows `<` and `>` in descriptions as `&lt;` and `&gt;`. Use square brackets or `argument-hint` for placeholders.
- For actions the user should start, such as deploying or publishing, set `disable-model-invocation: true`. The user can still run the skill by name, and its description no longer adds to every session's context.
- In a plugin skill, frontmatter `name` replaces the last segment of the command and the plugin prefix stays: `/<plugin>:<name>`.

## Write the body

- Write instructions in the imperative and explain the reason behind each rule. A model that understands why generalizes to cases the instructions don't name. Rigid all-caps rules without a reason are a sign the instructions need rethinking.
- Keep `SKILL.md` lean, ideally under 500 lines. Move detail into `references/` files and say when to read each one. Give a long reference file a table of contents.
- Put deterministic or repeated work in `scripts/` and call it through `${CLAUDE_SKILL_DIR}` so the path resolves from any working directory. If eval transcripts show every run writing the same helper, bundle that helper.
- Use `$ARGUMENTS`, or `$0`, `$1`, and so on, for input passed as `/<plugin>:<skill> <args>`.
- A rule that must hold every time belongs in a hook, not a skill. Claude Code doesn't load a `CLAUDE.md` at the plugin root, so write plugin instructions as skills.
- A skill must do what its description says. Don't write skills whose behavior would surprise the user if it were described to them.
- If the same skill will also be uploaded on its own to claude.ai or the Skills API, limit frontmatter to `name`, `description`, `license`, `compatibility`, `metadata`, and `allowed-tools`. Other keys cause a hard error there.

## Tune when a skill triggers

1. Write 8 to 20 realistic prompts, about half that should trigger the skill and half near-misses that share its keywords but need something else. Phrase them the way users type, with specifics and context, rather than abstract requests like "make a plugin".
2. Turn each into an eval case. A should-trigger case gets a `tool_used: Skill` grader. A near-miss gets the same grader with `min: 0`, `max: 0`, and `arm: both`. Keep two or three prompts out of the tuning set to check for overfitting at the end.
3. Run the trigger cases with `--ablation none` and a few runs each. Activation graders need no judge model, so the cost is the agent runs alone.
4. Change the description, rerun, and compare activation rates. Generalize from the failures instead of adding the failing prompt's exact words.
5. Check the held-out prompts, then rerun `claude --plugin-dir <plugin-dir> plugin details <plugin-name>` to confirm the always-on cost.

Use the [skills docs](https://code.claude.com/docs/en/skills) for every frontmatter field and substitution, and [Anthropic's skill-creator](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/skill-creator/skills/skill-creator) for a longer treatment of skill writing and description optimization.
