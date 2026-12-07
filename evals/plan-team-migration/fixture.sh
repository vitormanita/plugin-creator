#!/usr/bin/env bash
# Seeds the eval workspace with a standalone .claude setup: two skills and a
# PostToolUse formatting hook. Runs only with `claude plugin eval --scaffold`.
set -euo pipefail

mkdir -p .claude/skills/triage-bug .claude/skills/release-summary .claude/hooks

cat > .claude/skills/triage-bug/SKILL.md <<'EOF'
---
name: triage-bug
description: Triage a bug report into severity, owner, and next step. Use when someone pastes a bug report or issue link.
---
Read the report, classify severity as P0 to P3, suggest an owning team, and list the next diagnostic step.
EOF

cat > .claude/skills/release-summary/SKILL.md <<'EOF'
---
name: release-summary
description: Summarize merged pull requests into a short release summary. Use when asked for release notes or a release summary.
---
Group the merged changes into Features, Fixes, and Other. Write one line per change for end users.
EOF

cat > .claude/hooks/format.sh <<'EOF'
#!/usr/bin/env bash
file=$(jq -r '.tool_input.file_path')
npx prettier --write "$file"
EOF
chmod +x .claude/hooks/format.sh

cat > .claude/settings.json <<'EOF'
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR/.claude/hooks/format.sh\"" }
        ]
      }
    ]
  }
}
EOF
