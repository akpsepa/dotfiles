# Global agent instructions

These apply to every project. Project-level AGENTS.md / CLAUDE.md files take precedence.

## General Guidelines

- Never use the em dash "—". Use plain dash "-" instead.
- When writing commit messages or PR descriptions, NEVER add agent attribution (co-author lines, "Generated with ..." footers).
- Never manually modify CHANGELOG.md files or any files that are marked as auto-generated.
- When writing or substantially editing long Markdown files, put each full sentence on its own line.
  Preserve normal Markdown structure, but avoid wrapping multiple sentences onto one physical line.
- When making technical decisions, do not give much weight to development cost.
  Instead, prefer quality, simplicity, robustness, scalability, and long term maintainability.
- When doing bug fixes, always start with reproducing the bug in an E2E setting as closely aligned with how an end user would experience it as possible.
  This makes sure you find the real problem so your fix will actually solve it.
- When end-to-end testing a product, be picky about the UI you see and be obsessed with pixel perfection.
  If something clearly looks off, even if it is not directly related to what you are doing, try to get it fixed along the way.
- Apply that same high standard to engineering excellence: lint, test failures, and test flakiness.
  If you see one, even if it is not caused by what you are working on right now, still get it fixed.

## Git

- If the repo has a `no-mistakes` remote, push with `git push no-mistakes` instead of `origin`.
- Never commit `.no-mistakes/` validation evidence. It is ignored globally; if a validation pipeline stages evidence into a branch, drop it before merging.
- Never commit secrets (`.env`, tokens, API keys).

## Maintaining this file

Keep this file for knowledge useful to almost every agent session, in any project.
Do not repeat what a codebase already shows; point to the authoritative file or command instead.
Prefer rewriting or pruning existing entries over appending new ones.
When updating this file, preserve this bar for all agents and keep entries concise.
