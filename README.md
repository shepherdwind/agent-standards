# agent-standards

Shared agent rules and Claude compatibility templates for local repositories.

## Structure

- `templates/AGENTS.base.md`: shared base instructions
- `templates/.claude/rules.md`: Claude bridge file
- `templates/.claude/settings.json`: Claude settings template
- `templates/.claude/skills/*`: shared Claude skills
- `scripts/sync-to-repo.sh`: copy templates into a target repository

## Usage

```bash
bash scripts/sync-to-repo.sh /path/to/repo
```

Optional local file in each target repo:

- `AGENTS.local.md`: repository-specific instructions appended to generated `AGENTS.md`

## Notes

- `AGENTS.md` in target repositories is generated from `templates/AGENTS.base.md`
- Keep shared rules here, and keep repository-specific differences in `AGENTS.local.md`
