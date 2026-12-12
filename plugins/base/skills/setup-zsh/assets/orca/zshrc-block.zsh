# >>> setup-zsh orca >>>
# Orca terminals. Orca brings back tabs, splits and its agents after a restart by itself, but a
# pane's own program comes back as a fresh shell. ORCA_PANE_KEY (tab id:pane id) stays the same
# across Orca and WSL restarts, so the record the `setup-zsh resume` block wrote for this pane
# (nvim, btop, lazygit, mdv) is still there: the restored shell types `cd <folder> && <command>`
# once the line editor is up (p10k's instant prompt still owns the terminal during the first
# precmd); the leading space keeps it out of history. If the folder is gone, the shell says what
# it didn't reopen (zle -M, since the instant prompt forbids output here) and drops the record.
if [[ -o interactive && -n $ORCA_PANE_KEY ]]; then
  _orca_rec="${XDG_STATE_HOME:-$HOME/.local/state}/orca-resume/${ORCA_PANE_KEY//[^A-Za-z0-9._-]/_}"
  if [[ -f $_orca_rec ]]; then
    _orca_cmd=$(jq -r 'select(.argv | length > 0)
      | "cd \(.cwd | @sh) && \(.argv | map(@sh) | join(" "))"' "$_orca_rec" 2>/dev/null)
    _orca_dir=$(jq -r '.cwd // empty' "$_orca_rec" 2>/dev/null)
    autoload -Uz add-zle-hook-widget
    if [[ -n $_orca_cmd && ! -d $_orca_dir ]]; then
      rm -f "$_orca_rec"
      _orca_gone_msg="Not reopened, its folder is gone:$_orca_cmd"
      _orca_gone() {
        add-zle-hook-widget -d line-init _orca_gone
        zle -M "$_orca_gone_msg"
        unset _orca_gone_msg
      }
      add-zle-hook-widget line-init _orca_gone
    elif [[ -n $_orca_cmd ]]; then
      _orca_reopen_cmd=" $_orca_cmd"
      _orca_reopen() {
        add-zle-hook-widget -d line-init _orca_reopen
        BUFFER=$_orca_reopen_cmd
        unset _orca_reopen_cmd
        zle accept-line
      }
      add-zle-hook-widget line-init _orca_reopen
    else
      rm -f "$_orca_rec"  # unreadable record
    fi
  fi
  unset _orca_rec _orca_cmd _orca_dir
fi
# <<< setup-zsh orca <<<
