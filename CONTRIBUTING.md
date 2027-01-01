# Contributing

Small, focused pull requests are easiest to review. `AGENTS.md` is the full guide; this is the short version.

## Before you start

A new skill should fill a gap that synthesizes across several sources, follows a non-obvious template, or persists information that would otherwise be lost across sessions. A skill that dresses up a single shell command is not worth the surface area. Open an issue first if you are unsure.

## Adding or changing a skill

1. Edit or create `plugin/skills/<name>/SKILL.md`. The description carries the triggers: a standalone first sentence, a "Use when ..." clause with quoted example phrases, and a "Not for ... (use X)" clause where it overlaps another skill.
2. Run `./scripts/sync-docs.sh` to regenerate the skill tables (never edit between the generated markers by hand).
3. Run `./scripts/validate-skills.sh` and `bats tests/*.bats`; shellcheck must be clean at `-S warning`.
4. Add `evals/trigger_set.json` (and `evals.json` where behaviour matters) for a new skill.
5. Keep Claude Code and Copilot CLI in step: manifest pairs, hook pairs, and no tool names that exist in only one CLI.

## Rules (CI checks the privacy and version ones)

- No personal information: home paths, usernames, emails, hostnames, credentials, or real employer, client or project names. Examples must be fictional.
- No `Co-Authored-By` trailers and no AI or tool references in commit messages.
- Versions live only in `VERSION`; the maintainer bumps it with `./scripts/sync-version.sh <version>` once per batch of user-visible changes, so leave it alone in an ordinary PR. Releases are signed tags made by the maintainer.

Security problems: see [SECURITY.md](./SECURITY.md).
