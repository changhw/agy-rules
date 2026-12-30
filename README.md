# agy-rules

Global rules and skills for the Antigravity CLI (`agy`), mirroring `~/.gemini/config/`.

## Structure

```text
.
├── deploy.sh                           # Deploy customizations to ~/.gemini/config/
└── config/
    ├── GEMINI.md                       # Global user instructions
    ├── rules/
    │   └── code-review-guardrails.md   # Always-on global rules
    └── skills/                         # Custom global skills (<skill-name>/SKILL.md)
        └── scientific-code-audit/
            └── SKILL.md                # Scientific PDE/FEM/Jacobian audit workflow
```

Optional files/directories placed under `config/` (`AGENTS.md`, `skills.json`, `plugins.json`, `plugins/<plugin-name>/`) are also deployed automatically if present.

## Deploy on a New Server

```bash
git clone git@github.com:changhw/agy-rules.git
cd agy-rules
./deploy.sh
```

### Options

```bash
./deploy.sh --dry-run            # Preview what will be deployed without making changes
./deploy.sh --symlink            # Symlink files/directories into ~/.gemini/config/
./deploy.sh --target /path/.gemini  # Deploy into a custom .gemini directory
./deploy.sh --no-backup          # Overwrite differing files without creating a backup
```

- **Safe by default**: Existing differing files are backed up under `~/.gemini/config/.backup-<timestamp>/` before overwriting, and identical files are left untouched.
- **Non-invasive**: Machine-local files (`config.json`, `settings.json`, `mcp_config.json`, OAuth tokens, conversation databases) are never modified.

## Adding New Rules or Skills

- **Rule**: Add a Markdown file under `config/rules/<name>.md` (with optional frontmatter such as `trigger: always_on`), commit, and re-run `./deploy.sh`.
- **Skill**: Add a directory `config/skills/<skill-name>/SKILL.md` (with YAML frontmatter `name` and `description`, plus optional `scripts/` or `references/`), commit, and re-run `./deploy.sh`.
