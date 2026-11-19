#!/usr/bin/env bash
# Share dotfiles/skills with every agent.
#   ~/.agents/skills -> dotfiles/skills   (Codex, Opencode, Pi)
#   ~/.claude/skills/<name> -> dotfiles/skills/<name>   (Claude Code, one link per skill,
#   because ~/.claude/skills also holds Claude-managed folders such as "synced")
# Safe to re-run: run it after adding or removing a skill.
set -euo pipefail

SKILLS="$(cd "$(dirname "$0")/../skills" && pwd)"
CLAUDE_DIR="$HOME/.claude/skills"

# Codex, Opencode, Pi
mkdir -p "$HOME/.agents"
if [ -L "$HOME/.agents/skills" ] || [ ! -e "$HOME/.agents/skills" ]; then
  ln -sfn "$SKILLS" "$HOME/.agents/skills"
  echo "linked ~/.agents/skills"
else
  echo "skipped ~/.agents/skills: a real folder already exists there" >&2
fi

# Claude Code
mkdir -p "$CLAUDE_DIR"
for dir in "$SKILLS"/*/; do
  [ -f "$dir/SKILL.md" ] || continue
  name="$(basename "$dir")"
  target="$CLAUDE_DIR/$name"
  if [ -L "$target" ] || [ ! -e "$target" ]; then
    ln -sfn "${dir%/}" "$target"
    echo "linked ~/.claude/skills/$name"
  else
    echo "skipped ~/.claude/skills/$name: a real folder already exists there" >&2
  fi
done

# Remove Claude links to skills that were deleted from dotfiles
for link in "$CLAUDE_DIR"/*; do
  if [ -L "$link" ] && [[ "$(readlink "$link")" == "$SKILLS/"* ]] && [ ! -e "$link" ]; then
    rm "$link"
    echo "removed stale link ~/.claude/skills/$(basename "$link")"
  fi
done
