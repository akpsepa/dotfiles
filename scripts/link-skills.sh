#!/usr/bin/env bash
# Share dotfiles/skills with every agent.
#   ~/.agents/skills -> dotfiles/skills   (Codex, Opencode, Pi)
#   ~/.claude/skills/<name> -> dotfiles/skills/<name>   (Claude Code, one link per skill,
#   because ~/.claude/skills also holds Claude-managed folders such as "synced")
# Safe to re-run: run it after adding or removing a skill.
set -euo pipefail

SKILLS="$(cd "$(dirname "$0")/../skills" && pwd)"
CLAUDE_DIR="$HOME/.claude/skills"

# Link $2 -> $1 unless $2 is a real folder or a symlink pointing outside dotfiles/skills.
link_skill() {
  local src="$1" target="$2" label="$3" dest
  if [ -L "$target" ]; then
    dest="$(readlink "$target")"
    if [ "$dest" != "$SKILLS" ] && [[ "$dest" != "$SKILLS/"* ]]; then
      echo "skipped $label: an existing link points to $dest" >&2
      return
    fi
  elif [ -e "$target" ]; then
    echo "skipped $label: a real folder already exists there" >&2
    return
  fi
  ln -sfn "$src" "$target"
  echo "linked $label"
}

# Codex, Opencode, Pi
mkdir -p "$HOME/.agents"
link_skill "$SKILLS" "$HOME/.agents/skills" "~/.agents/skills"

# Claude Code
mkdir -p "$CLAUDE_DIR"
for dir in "$SKILLS"/*/; do
  [ -f "$dir/SKILL.md" ] || continue
  name="$(basename "$dir")"
  link_skill "${dir%/}" "$CLAUDE_DIR/$name" "~/.claude/skills/$name"
done

# Remove Claude links to skills that were deleted from dotfiles
for link in "$CLAUDE_DIR"/*; do
  if [ -L "$link" ] && [[ "$(readlink "$link")" == "$SKILLS/"* ]] && [ ! -e "$link" ]; then
    rm "$link"
    echo "removed stale link ~/.claude/skills/$(basename "$link")"
  fi
done
