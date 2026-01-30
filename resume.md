Load context from the most recent chat session in this project.

## 1. Find Session Index

Claude Code stores session metadata in `~/.claude/projects/`. The directory name is the project path with `/` replaced by `-`.

```bash
# Transform current directory to Claude's project directory format
PROJECT_DIR="$HOME/.claude/projects/-$(pwd | sed 's|^/||' | tr '/' '-')"
echo "Looking for sessions in: $PROJECT_DIR"

# Check if sessions-index.json exists
if [ -f "$PROJECT_DIR/sessions-index.json" ]; then
    cat "$PROJECT_DIR/sessions-index.json"
else
    echo "No session index found"
fi
```

If no session index exists, skip to Step 3 (Git State) and work from project state only.

## 2. Parse Session Context

From `sessions-index.json`, extract the most recent session (highest `modified` timestamp):
- **summary**: What the session was about (the intent)
- **firstPrompt**: What the user originally asked
- **modified**: When the session ended
- **messageCount**: How much work happened

This tells us what we were *trying* to do. Git tells us what *actually* happened.

## 3. Git State (Source of Truth)

Run these commands to understand the actual codebase state:

```bash
# Current branch
git branch --show-current 2>/dev/null || echo "Not a git repo"

# Uncommitted changes (IMPORTANT - may be work from last session)
git status --short 2>/dev/null

# Stashed work (often forgotten between sessions)
git stash list 2>/dev/null

# Recent commits (what was actually saved)
git log --oneline -5 2>/dev/null
```

**Highlight uncommitted work prominently.** This is likely unfinished work from the last session that was never committed.

## 4. Detect State Mismatch

Compare session context vs git reality:
- If session summary mentions work but git shows no recent commits → work may be uncommitted or lost
- If uncommitted changes exist → likely continuation of last session's work
- If stash exists → forgotten work that should be reviewed

## 5. Present Summary

Format the output clearly:

```
## Last Session
Summary: [from sessions-index.json]
When: [modified timestamp, human readable]
Messages: [messageCount]

## Current Git State
Branch: [branch name]
Last commit: [most recent commit message]

## Uncommitted Work ⚠️
[List any uncommitted files - this is likely work in progress]

## Stashed Work
[List any stashes - these are often forgotten]

## Ready to Continue
Based on [session intent] and [current state], suggested next steps:
- [actionable item based on uncommitted work or session context]
```

## 6. Offer to Continue

Ask: "Would you like to continue where we left off, or start fresh?"

## Key Principles

1. **Session = intent, Git = reality** - The session tells us what we wanted to do; git tells us what actually exists
2. **Uncommitted work is gold** - Always surface uncommitted changes prominently; this is likely the most relevant context
3. **Fail gracefully** - If no session index exists, just present git state
4. **Be actionable** - End with concrete next steps, not just a status dump
