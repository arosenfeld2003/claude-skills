Load context from the most recent chat session in this project.

Please follow this workflow:

## 1. Find the Session File

Use this simplified approach to avoid shell parsing issues:

```bash
# Step 1: Transform current directory path to Claude projects format
pwd | tr '/' '-' | tr '_' '-' | sed 's/^-//' > /tmp/claude_project_dir.txt

# Step 2: Construct the session directory path and find most recent session
echo "/Users/alexrosenfeld/.claude/projects/-$(cat /tmp/claude_project_dir.txt)" | xargs ls -t 2>/dev/null | grep -v agent | grep '\.jsonl$' | head -1 > /tmp/claude_session_file.txt

# Step 3: Get full path to session file
SESSION_FILE="/Users/alexrosenfeld/.claude/projects/-$(cat /tmp/claude_project_dir.txt)/$(cat /tmp/claude_session_file.txt)"
echo "$SESSION_FILE" > /tmp/claude_session_path.txt
```

**Important:** If any step fails (empty file, file not found), explain that no previous session was found for this project and skip the remaining steps.

## 2. Extract Session Context

Read the session file efficiently:

```bash
# Get the summary line (appears near the beginning)
grep '"type":"summary"' "$(cat /tmp/claude_session_path.txt)" | head -1

# Get the last 20 lines to see recent activity
tail -20 "$(cat /tmp/claude_session_path.txt)"
```

**Token-efficient approach:** Instead of parsing the entire JSON, just:
- Extract the summary field to understand the overall work
- Look at the last few lines to see the most recent activity
- Read any files mentioned in recent activity to understand current state

## 3. Understand Current State

Rather than trying to parse conversation history, check the current git state:

```bash
# What's the current branch?
git branch --show-current

# Any recent commits?
git log --oneline -5

# Any uncommitted changes?
git status --short
```

This gives you concrete, current state information that's more reliable than trying to reconstruct it from conversation logs.

## 4. Read Key Project Files

Based on the project type, read relevant files to understand context:
- Check for `README.md`, `dev_plan.txt`, or similar documentation
- Look at recently modified files: `ls -lt | head -10`
- Read test files to understand what's working

## 5. Summarize and Offer to Continue

Provide a concise summary covering:
- **Project**: What repository/project this is
- **Recent work**: Based on git history and file states (NOT reconstructed from chat logs)
- **Current state**: What files exist, what tests pass, what's uncommitted
- **Suggested next steps**: Based on dev plans or obvious TODOs in code

Ask: "Would you like to continue where we left off?"

## Key Principles

1. **Favor current state over chat history** - Git commits, file contents, and test results are more reliable than parsing conversation logs
2. **Be token-efficient** - Don't parse large JSON files line by line; use grep to extract specific fields
3. **Handle failures gracefully** - If session files aren't found, that's okay—just start fresh with current project state
4. **Stay in project directory** - All git commands assume you're in the right directory already

## Troubleshooting

If commands fail:
- **"No such file or directory"**: No previous session exists for this project, skip to analyzing current state
- **Empty grep results**: Session file exists but has no summary yet, just note this and focus on current state
- **Git errors**: Not in a git repository, skip git commands and just read project files

Be concise but capture the essential context.
