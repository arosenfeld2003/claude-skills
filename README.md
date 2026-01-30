# Claude Skills

Custom slash commands for [Claude Code](https://docs.anthropic.com/en/docs/claude-code).

## Skills

| Command | Description |
|---------|-------------|
| `/blog` | Create a blog post about the current session and open a PR to publish it |
| `/ralph` | Prepare a repository for the Ralph Wiggum autonomous development workflow |
| `/resume` | Load context from the most recent chat session in this project |

## Installation

Run the setup script to symlink skills to `~/.claude/commands/`:

```bash
./setup.sh
```

Or manually copy individual files:

```bash
cp ralph.md ~/.claude/commands/
```

## Creating New Skills

Skills are markdown files that provide instructions to Claude. Create a new `.md` file with:

1. A clear description of what the skill does (first line)
2. Step-by-step instructions for Claude to follow
3. Any `AskUserQuestion` prompts for gathering user input

Place the file in this repo and run `./setup.sh` to install it.

## References

- [Claude Code Custom Slash Commands](https://docs.anthropic.com/en/docs/claude-code/tutorials/custom-slash-commands)
- [Ralph Wiggum Methodology](https://ghuntley.com/ralph/)
