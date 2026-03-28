# agent-standards

Shared agent rules and Claude compatibility templates for local repositories.

## Structure

- `templates/AGENTS.base.md`: shared base instructions
- `templates/.claude/rules.md`: shared code rules
- `templates/.claude/settings.json`: Claude settings template
- `templates/.claude/skills/*`: shared Claude skills
- `sync`: main sync entrypoint
- `scripts/sync-to-repo.sh`: compatibility wrapper around `./sync`
- `.sync-repos.local.txt`: local repo list for `sync-all` (gitignored)

## Usage

```bash
./sync a
```

This will sync into `../a` and register that absolute path in `.sync-repos.local.txt`.

To sync a repo by absolute or relative path:

```bash
./sync /path/to/repo
```

To sync every registered repo:

```bash
./sync all
```

Optional local file in each target repo:

- `AGENTS.local.md`: repository-specific instructions appended to generated `AGENTS.md`

Compatibility:

```bash
bash scripts/sync-to-repo.sh a
```

This behaves the same as `./sync a`.

## Notes

- `AGENTS.md` in target repositories is generated from `templates/AGENTS.base.md`
- Keep shared rules here, and keep repository-specific differences in `AGENTS.local.md`
- `.sync-repos.local.txt` is intentionally local-only
- repo names without `/` are resolved as sibling directories of this repo, for example `./sync a` -> `../a`
