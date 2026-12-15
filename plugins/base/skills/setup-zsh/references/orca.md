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

## Theme: Dimmed Graphite, Python Rich Syntax and TOML Rich Syntax

Three Orca plugins by the author of this skill, both content only (Orca loads them without an
approval prompt):

- [Dimmed Graphite](https://github.com/Nagell/dimmed-graphite): a neutral, soft-contrast dark
  app theme with one color for the whole window frame, Material code colors, an amber accent and
  a matching terminal theme.
- [Python Rich Syntax](https://github.com/Nagell/python-rich-syntax): VS Code's MagicPython
  grammar for `.py`, `.pyi` and `.pyw`, so functions, calls, parameters, attributes, `self` and
  built-ins get their own colors. Orca's built-in Python colors only know keywords, strings,
  numbers and comments.
- [TOML Rich Syntax](https://github.com/Nagell/toml-rich-syntax): the Even Better TOML grammar
  for `.toml`, `Cargo.lock`, `uv.lock` and `Pipfile`, so whole keys are colored, also with hyphens
  and dots (`requires-python`, `tool.ruff`). Orca's built-in TOML colors only the part after the
  last hyphen.

### Install

On WSL, Orca's CLI inside WSL refuses plugin installs ("Plugin installs are not available on
this runtime"), so call the Windows `orca.exe`. Run it from a Windows folder, or it complains
about the UNC working directory:

```bash
if grep -qi microsoft /proc/version; then
  WIN_LOCAL=$(wslpath "$(cmd.exe /c 'echo %LOCALAPPDATA%' 2>/dev/null | tr -d '\r')")
  ORCA="$WIN_LOCAL/Programs/orca/resources/bin/orca.exe"
  cd "$WIN_LOCAL"
else
  ORCA=orca
fi
"$ORCA" plugin list 2>/dev/null | grep -E 'dimmed-graphite|python-rich-syntax|toml-rich-syntax'
```

Install whichever is missing:

```bash
"$ORCA" plugin install https://github.com/Nagell/dimmed-graphite.git
"$ORCA" plugin install https://github.com/Nagell/python-rich-syntax.git
"$ORCA" plugin install https://github.com/Nagell/toml-rich-syntax.git
```

### Select it

Orca's CLI can't change appearance settings, so tell the user to open Settings → Appearance and:

- set **both** the dark app theme and the dark editor theme to Dimmed Graphite (two separate
  settings; with only the app theme, files keep Orca's built-in editor colors)
- set the terminal theme to Dimmed Graphite, optional
- set the left sidebar appearance back to the default: "Tinted" and "Match terminal" ignore the
  theme's colors, and the frame no longer matches

## Uninstall

Remove the `setup-zsh orca` block from `~/.zshrc` and delete `~/.local/state/orca-resume/`. Keep
the `setup-zsh resume` block if the herdr TUI or Herdr app still uses it. Remove the three plugins
under Settings → Plugins.
