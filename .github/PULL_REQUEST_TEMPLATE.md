## What and why

<!-- One or two sentences. Link the issue if there is one. -->

## Checklist

- [ ] `./scripts/validate-skills.sh` and `bats tests/*.bats` pass
- [ ] `./scripts/sync-docs.sh` run if a skill was added, renamed or re-described
- [ ] `VERSION` bumped (`./scripts/sync-version.sh <version>`) if the change is user-visible
- [ ] No personal info in the diff (paths, emails, names, credentials)
- [ ] Skill text names no tool that exists in only one CLI
