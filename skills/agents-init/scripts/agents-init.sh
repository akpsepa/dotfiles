#!/usr/bin/env bash
# Set up shared agent instructions in a project:
#   AGENTS.md            real file (Codex, Opencode, Pi read it)
#   CLAUDE.md -> AGENTS.md  relative symlink (Claude Code reads it)
# Optional (--skills):
#   .agents/skills/      project skills (Codex, Opencode, Pi)
#   .claude/skills -> ../.agents/skills  (Claude Code)
#
# Usage: agents-init.sh [--skills] [--adopt-claude] [--force-link] [project-dir]
#   --adopt-claude  CLAUDE.md has content and AGENTS.md is missing:
#                   rename CLAUDE.md to AGENTS.md (keeps its content), then link.
#   --force-link    Replace an existing CLAUDE.md file with the symlink.
#                   Only use after its content has been merged into AGENTS.md.
#
# Never overwrites anything without one of the flags above. Safe to re-run.
# Prints one status line per item: CREATED, LINKED, OK, SKIPPED, or ACTION NEEDED.
# Exits 2 if any item needs a decision.
set -euo pipefail

SKILLS=0 ADOPT=0 FORCE=0 DIR="."
for arg in "$@"; do
  case "$arg" in
    --skills) SKILLS=1 ;;
    --adopt-claude) ADOPT=1 ;;
    --force-link) FORCE=1 ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    -*) echo "unknown option: $arg" >&2; exit 64 ;;
    *) DIR="$arg" ;;
  esac
done

TEMPLATE="$(cd "$(dirname "$0")/../assets" && pwd)/AGENTS.template.md"
cd "$DIR"
NEEDS=0

in_git() { git ls-files --error-unmatch "$1" >/dev/null 2>&1; }

link_claude() {
  ln -sfn AGENTS.md CLAUDE.md
  echo "LINKED   CLAUDE.md -> AGENTS.md"
}

# --- AGENTS.md -----------------------------------------------------------
if [ -L AGENTS.md ]; then
  echo "SKIPPED  AGENTS.md is a symlink ($(readlink AGENTS.md)); leaving it alone"
elif [ -f AGENTS.md ]; then
  echo "OK       AGENTS.md exists"
elif [ -f CLAUDE.md ] && [ ! -L CLAUDE.md ] && [ -s CLAUDE.md ]; then
  if [ "$ADOPT" = 1 ]; then
    if in_git CLAUDE.md; then git mv CLAUDE.md AGENTS.md; else mv CLAUDE.md AGENTS.md; fi
    echo "CREATED  AGENTS.md from existing CLAUDE.md content"
    if ! grep -q '^## Maintaining this file' AGENTS.md; then
      { echo; sed -n '/^## Maintaining this file/,$p' "$TEMPLATE"; } >> AGENTS.md
      echo "CREATED  'Maintaining this file' section appended to AGENTS.md"
    fi
  else
    echo "ACTION NEEDED  CLAUDE.md has content but AGENTS.md is missing; re-run with --adopt-claude to move it into AGENTS.md"
    NEEDS=1
  fi
else
  cp "$TEMPLATE" AGENTS.md
  echo "CREATED  AGENTS.md from template"
fi

# --- CLAUDE.md -----------------------------------------------------------
if [ -f AGENTS.md ]; then
  if [ -L CLAUDE.md ]; then
    if [ "$(readlink CLAUDE.md)" = "AGENTS.md" ]; then
      echo "OK       CLAUDE.md -> AGENTS.md"
    else
      echo "ACTION NEEDED  CLAUDE.md is a symlink to $(readlink CLAUDE.md), not AGENTS.md"
      NEEDS=1
    fi
  elif [ ! -e CLAUDE.md ]; then
    link_claude
  elif [ -L AGENTS.md ]; then
    echo "ACTION NEEDED  CLAUDE.md is a real file and AGENTS.md is a symlink ($(readlink AGENTS.md)); make AGENTS.md the real file, then re-run"
    NEEDS=1
  elif [ ! -s CLAUDE.md ] || cmp -s CLAUDE.md AGENTS.md; then
    rm CLAUDE.md && link_claude
  elif [ "$FORCE" = 1 ]; then
    rm CLAUDE.md && link_claude
  else
    echo "ACTION NEEDED  CLAUDE.md and AGENTS.md both have different content; merge CLAUDE.md into AGENTS.md, then re-run with --force-link"
    NEEDS=1
  fi
fi

# --- project skills (optional) -------------------------------------------
if [ "$SKILLS" = 1 ]; then
  if [ -d .agents/skills ]; then
    echo "OK       .agents/skills exists"
  else
    mkdir -p .agents/skills && touch .agents/skills/.gitkeep
    echo "CREATED  .agents/skills/"
  fi
  if [ -L .claude/skills ]; then
    if [ "$(readlink .claude/skills)" = "../.agents/skills" ]; then
      echo "OK       .claude/skills -> ../.agents/skills"
    else
      echo "ACTION NEEDED  .claude/skills is a symlink to $(readlink .claude/skills)"
      NEEDS=1
    fi
  elif [ -d .claude/skills ]; then
    echo "ACTION NEEDED  .claude/skills is a real folder; move its skills into .agents/skills, remove it, and re-run"
    NEEDS=1
  else
    mkdir -p .claude && ln -s ../.agents/skills .claude/skills
    echo "LINKED   .claude/skills -> ../.agents/skills"
  fi
fi

exit $(( NEEDS ? 2 : 0 ))
