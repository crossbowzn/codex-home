# Codex Home

Long-term sync repo for Codex skills, knowledge, prompts, and lightweight helper scripts.

This repo versions the **portable layer** of your Codex setup across multiple machines.
It is not a full backup of `~/.codex` or `~/.agents`.

## What Belongs Here

- custom skills you want Codex to use
- curated knowledge files you want to keep in sync
- prompts, workflows, and small helper scripts
- example configs and bootstrap notes

## What Should Not Be Committed

- tokens, session files, auth files
- caches, SQLite databases, logs
- machine-local state
- `.env` files with secrets
- generated previews and temporary outputs

## Layout

This repo is organized by long-term purpose, not by date:

```text
codex-home/
  skills/       # reusable Codex skills
  knowledge/    # durable notes mirrored into the repo
  topics/       # topic entrypoints and topic-specific maps
  index/        # repo-level navigation
  scripts/      # bootstrap and sync helpers
  config/       # non-secret config templates
  workspaces/   # optional active project folders
  archive/      # optional inactive material kept for reference
```

## Start Here

- `index/repos.md`
- `index/topics.md`
- `index/skills.md`

## Current Contents

- `skills/stocks-intelligence-mcp/`
- `skills/karpathy-guidelines/`
- `skills/lark-*` custom skills and workflow skills
- `knowledge/stock-intelligence/`
- `knowledge/karpathy-guidelines/`

## Install on a Machine

Run:

```bash
./scripts/install-links.sh
```

This creates symlinks from the repo into:

- `~/.agents/skills`

It does not overwrite your whole Codex home. It only links the skills stored in this repo.

## External Skills

This repo currently mirrors the custom skills found under `~/.agents/skills/`, including:

- `stocks-intelligence-mcp`
- `karpathy-guidelines`
- `lark-*` skills

That means the repo can serve as the canonical source for your reusable Codex skills across machines.

## Update Workflow

1. Edit files in this repo.
2. Re-run `./scripts/install-links.sh` if you add new skills.
3. Commit and push.
4. On another machine, pull and run the install script.

## Notes

- If you later want full dotfiles-style management, this repo can be migrated into `chezmoi`, `stow`, or another sync tool.
- Keep this repo private if your knowledge files contain sensitive trading notes or internal workflows.
- Prefer topic-based organization for durable assets and `workspaces/` for active task execution.
