#!/bin/bash
# Setup script to install Claude skills
# Creates symlinks from this repo to ~/.claude/commands/

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$HOME/.claude/commands"

echo "Installing Claude skills..."

# Create target directory if it doesn't exist
mkdir -p "$TARGET_DIR"

# Find all .md files (excluding README)
for skill in "$SCRIPT_DIR"/*.md; do
    filename=$(basename "$skill")

    # Skip README
    if [ "$filename" = "README.md" ]; then
        continue
    fi

    target="$TARGET_DIR/$filename"

    # Remove existing file/symlink
    if [ -e "$target" ] || [ -L "$target" ]; then
        rm "$target"
    fi

    # Create symlink
    ln -s "$skill" "$target"
    echo "  Installed: $filename"
done

echo ""
echo "Done! Skills are now available as slash commands in Claude Code."
