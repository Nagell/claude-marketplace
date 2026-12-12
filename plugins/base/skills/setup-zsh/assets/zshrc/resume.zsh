# >>> setup-zsh resume >>>
# Programs that come back after a herdr (TUI) server restart, a Herdr app reboot or an Orca
# restart. Each runs
# through _resumable, which records the folder and the exact command while it runs and removes
# the record once it ends with the shell still alive, however it was quit. A restart or reboot
# ends the shell too, so the record stays for the restore:
# - Herdr app (HC_TERMINAL_ID): a `cmd-resume` label on the terminal, read by the
#   `setup-zsh herdr-app` block in the restored shell.
# - herdr TUI (HERDR_PANE_ID): a JSON file per pane under ~/.local/state/mdv-restore/, read by
#   the mdv-restore herdr plugin when the server starts.
# - Orca (ORCA_PANE_KEY, kept across restarts): a JSON file per pane under
#   ~/.local/state/orca-resume/, read by the `setup-zsh orca` block in the restored shell.
# SETUP_ZSH_RESUME tells the program it was started this way; nvim uses it to keep the record
# in step with the files it has open (~/.config/nvim/lua/config/resume.lua).
# To make another program resumable, add its name to the list below.
if [[ -o interactive && ( -n $HC_TERMINAL_ID || -n $HERDR_PANE_ID || -n $ORCA_PANE_KEY ) ]]; then
  _resume_record() {  # _resume_record '<json>' writes the record; no argument removes it
    if [[ -n $HC_TERMINAL_ID ]]; then
      hc label "$HC_TERMINAL_ID" "cmd-resume=$1" &>/dev/null
    else
      local f
      if [[ -n $ORCA_PANE_KEY ]]; then
        f="${XDG_STATE_HOME:-$HOME/.local/state}/orca-resume/${ORCA_PANE_KEY//[^A-Za-z0-9._-]/_}"
      else
        f="${XDG_STATE_HOME:-$HOME/.local/state}/mdv-restore/${HERDR_SOCKET_PATH//[^A-Za-z0-9._-]/_}/${HERDR_PANE_ID//\//_}"
      fi
      if [[ -n $1 ]]; then mkdir -p "${f:h}" && print -r -- "$1" >| "$f"; else rm -f "$f"; fi
    fi
  }
  _resumable() {
    # Only when reading from the terminal: `some-command | mdv` has nothing to reopen.
    # The arguments reach jq NUL-separated on stdin; on its command line jq would take
    # the program's own options (`nvim -c ...`) as its own.
    [[ -t 0 ]] && _resume_record "$(printf '%s\0' "$@" \
      | jq -Rsc --arg cwd "$PWD" '{cwd: $cwd, argv: (split("\u0000") | if .[-1] == "" then .[:-1] else . end)}')"
    # A macOS reboot sends SIGTERM to every process. The program quits on it, but an
    # interactive zsh ignores it and would go on to remove the record the restore needs.
    # The program can die before the shell's own SIGTERM arrives, so a failed exit (nvim
    # exits 1 on SIGTERM) waits half a second for it; a normal quit exits 0 and never waits.
    # A terminal that goes away under the shell (Orca quitting, `wsl --shutdown`) sends SIGHUP
    # instead, which counts the same.
    setopt localtraps
    local stopping=0
    trap 'stopping=1' TERM HUP
    SETUP_ZSH_RESUME=1 command "$@"
    local rc=$?
    (( rc )) && zmodload zsh/zselect && zselect -t 50
    (( stopping )) || _resume_record
    return $rc
  }
  for _resume_cmd in nvim btop lazygit mdv; do
    eval "$_resume_cmd() { _resumable $_resume_cmd \"\$@\" }"
  done
  unset _resume_cmd
fi
# <<< setup-zsh resume <<<
