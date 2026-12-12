# Orca setup

Orca restores its own tabs, splits and agent sessions (Claude Code, Codex)
after a restart, so it needs no agent-resume helper. What it doesn't bring back is a program
started in a plain terminal pane: the pane comes back as a fresh shell. Two zsh blocks close
that gap for nvim, btop, lazygit and mdv:

- `setup-zsh resume` (shared with the herdr TUI and Herdr app) records the folder and command
  while one of them runs, in `~/.local/state/orca-resume/<pane>`. `<pane>` is
  `ORCA_PANE_KEY` (tab id:pane id), which Orca keeps across Orca and WSL restarts.
- `setup-zsh orca` runs in the shell Orca starts in that pane after a restart and types
  `cd <folder> && <command>` for it.

The record survives only when the program was ended by the restart (SIGTERM or SIGHUP). Quitting
the program normally removes it. In Orca, put a workspace to Sleep rather than closing it, or
Orca forgets the pane and its key.

## 1. Check what is there

```bash
[ -n "$ORCA_PANE_KEY" ] && echo "inside an Orca terminal" || echo "not an Orca terminal (fine; the blocks only act inside one)"
grep -q '# >>> setup-zsh resume >>>' ~/.zshrc && { grep -q ORCA_PANE_KEY ~/.zshrc && echo "resume block: OK" || echo "resume block: OUTDATED"; } || echo "resume block: MISSING"
grep -q '# >>> setup-zsh orca >>>' ~/.zshrc && echo "orca block: OK" || echo "orca block: MISSING"
```

## 2. zsh blocks

Back up `~/.zshrc` first (`cp ~/.zshrc ~/.zshrc.bak-$(date +%Y%m%d-%H%M%S)`).

- Resume block **MISSING**: read `<this-skill-dir>/assets/zshrc/resume.zsh` and use the Edit tool
  to append it at the end of `~/.zshrc`. **OUTDATED**: replace everything between the
  `setup-zsh resume` markers with the asset.
- Orca block **MISSING**: read `<this-skill-dir>/assets/orca/zshrc-block.zsh` and insert it right
  after the `# <<< setup-zsh resume <<<` line.

## 3. nvim

If LazyVim with this skill's `resume.lua` is set up (Step 16), the update check in Step 16 covers
it: the current `resume.lua` also writes the Orca record, so nvim reopens the files open at the
restart, not only those on its command line.

## 4. Verify

`zsh -n ~/.zshrc` must print nothing. Then, in an Orca terminal: `exec zsh`, run `nvim` on a file
and check that `~/.local/state/orca-resume/` holds a file for the pane; quit nvim and check that
it is gone. A full test is a restart: open nvim, put the workspace to Sleep, quit Orca, run
`wsl --shutdown` on WSL, open Orca again and wake the workspace.

## Uninstall

Remove the `setup-zsh orca` block from `~/.zshrc` and delete `~/.local/state/orca-resume/`. Keep
the `setup-zsh resume` block if the herdr TUI or Herdr app still uses it.
