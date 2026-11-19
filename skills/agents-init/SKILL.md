---
name: agents-init
description: Set up a project so every coding agent (Claude Code, Codex, Opencode, Pi) shares one instructions file - AGENTS.md as the real file and CLAUDE.md as a symlink to it - and optionally a shared project skills folder. Use when the user starts or clones a project and wants agent instructions set up, asks to "init agents", "set up AGENTS.md", "link CLAUDE.md to AGENTS.md", or wants Claude and other agents to read the same project instructions, even if they don't name this skill.
---

# agents-init

Different agents read different instruction files: Claude Code reads `CLAUDE.md`, while Codex, Opencode and Pi read `AGENTS.md`.
Keeping two copies means they drift apart, so this skill makes `AGENTS.md` the single real file and `CLAUDE.md` a relative symlink to it.
Editing either name then updates every agent, and the relative link keeps working after the repo is pushed and cloned elsewhere.

## Workflow

### 1. Run the setup script

From the project root:

```bash
bash <this-skill-dir>/scripts/agents-init.sh
```

The script is safe to run first: it never overwrites or deletes content unless given a flag, and re-running it changes nothing that is already set up.
It prints one line per item (`CREATED`, `LINKED`, `OK`, `SKIPPED`, `ACTION NEEDED`) and exits with code 2 if something needs a decision.

Add `--skills` if the user wants project-level skills, or if the project already has a `.claude/skills/` or `.agents/skills/` folder.
That creates `.agents/skills/` (read by Codex, Opencode and Pi) with `.claude/skills` linked to it (read by Claude Code).
If neither applies, mention it as an option in your summary rather than adding it unasked.

### 2. Resolve anything marked ACTION NEEDED

These cases involve the user's existing content, so explain what you found and ask before acting:

- **CLAUDE.md has content, AGENTS.md is missing.** Re-run with `--adopt-claude`.
  This renames `CLAUDE.md` to `AGENTS.md` (with `git mv` when tracked, so history follows), appends the "Maintaining this file" section if missing, and creates the link.
- **Both files exist with different content.** Merge the useful parts of `CLAUDE.md` into `AGENTS.md` yourself, drop duplicates, show the user the result, then re-run with `--force-link` to replace `CLAUDE.md` with the link.
  Only use `--force-link` after the merge, because it deletes the old `CLAUDE.md`.
- **A symlink points somewhere unexpected**, or **`.claude/skills` is a real folder.** Describe it and let the user decide; these are usually deliberate setups.

### 3. Fill in the project notes

When the script created `AGENTS.md` from the template, it contains an empty "Project notes" section with an HTML comment explaining what belongs there.

- For an empty or brand-new project, leave the section empty and tell the user it is ready for notes.
  Inventing content for a project that has none yet only adds noise.
- For an existing codebase, look at the README, build files and scripts, and add only knowledge that almost every agent session needs and that the code does not already make obvious: deliberate decisions that should not be reverted, non-obvious commands, gotchas.
  Point to the authoritative file instead of copying its contents.
  A few precise lines are better than a long summary, because this file is loaded into every session.

Remove the HTML comment once real notes are in place.

### 4. Report

Summarize in a few lines: what was created or linked, anything skipped and why, and the `--skills` option if it was not used.
Do not commit unless the user asks; mention that `AGENTS.md`, `CLAUDE.md` (and `.agents/`, `.claude/skills` if created) are ready to commit.
Git stores the symlinks as links, so they work for anyone cloning on macOS or Linux.
