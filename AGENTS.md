# Dotfiles agent notes

macOS dotfiles managed by chezmoi in **symlink mode**: most files in `~` are symlinks into this repo, so editing either side edits the same file. Templates (`*.tmpl`, e.g. `dot_gitconfig.tmpl`, `.chezmoi.toml.tmpl`) render into real files: edit them here, then `chezmoi apply <target>`.

## Applying

Run `chezmoi diff` before `chezmoi apply`, and apply only the targets you changed (`chezmoi apply ~/.config/foo`). A full apply overwrites anything on this machine that drifted from the repo.

## What belongs in the repo

The repo is public and shared by a personal and a work laptop. Track configs that are the same on both. Keep per-machine state and secrets out, listed in `.chezmoiignore` (gh `hosts.yml`, fish `fish_variables`). Per-machine values (git name and email) come from `.chezmoi.toml.tmpl` prompts.

Any repo-only file (docs, hooks) needs a `.chezmoiignore` entry, or chezmoi copies it into `~`. Dotfiles at the repo root (`.githooks/`) are skipped automatically.

`~/.claude/settings.json` is merged, not symlinked: `dot_claude/modify_settings.json` overlays `.chezmoitemplates/claude-settings.json` onto the live file. Shared settings go in the base; work-only or per-machine keys stay in the live file and must never be added to the base.

claude-hud ignores a symlinked config (it opens it with `O_NOFOLLOW`), so `dot_claude/plugins/claude-hud/config.json.tmpl` stays a template to render as a real file.

## Packages and plugins

- New tool: add it to `dot_Brewfile`; `run_onchange_install-packages.sh.tmpl` reruns `brew bundle` when the Brewfile changes.
- New LSP server: add `dot_config/nvim/lsp/<name>.lua` (a `vim.lsp.Config` with `cmd`, `filetypes`, `root_markers`; the file's presence enables it) and its binary to `dot_Brewfile`, or for an npm package to `dot_local/share/nvim/lsp-servers/package.json` with version `*` (`typescript` stays `>=7`: its LSP mode starts there, and under `*` prettierd's peer range drags it down to 6; brew's node-based formulae pull in brew's node, which shadows the one from `n`), then `chezmoi apply ~/.config/nvim/lsp`. A brew or go server also goes into the `lsp-update` fish function, which updates them all. No mason, no nvim-lspconfig.
- `brew bundle cleanup --force` is intentional: both machines run the exact same software, anything installed goes into the Brewfile first. Don't suggest a per-machine Brewfile or dropping `--force`.
- Fish plugins are vendored fisher files (`fish_plugins` lists them). Install with `fisher install`, then `chezmoi add` the new files; after `fisher remove`, delete the plugin files from the repo too.

## Committing

Run `.githooks/pre-commit` (fish_indent, stylua, shellcheck) before committing. Write one commit per logical change with a descriptive imperative message.

`main` is protected: no direct pushes, changes land through a PR once the `lint` check (the same pre-commit script, in `.github/workflows/lint.yml`) passes. Merged branches are deleted on GitHub automatically.
