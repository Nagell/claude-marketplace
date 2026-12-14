#!/usr/bin/env bash
# Regression tests for ../safety-guards.sh.
# Run: bash plugins/base/hooks/tests/test_safety_guards.sh
# Each case pipes one command into the hook as Claude Code's PreToolUse JSON and
# checks the verdict:
#   block - exit 2 (command refused)
#   deny  - exit 0 with permissionDecision "deny" (push without a token)
#   allow - exit 0 without a deny
# Any other exit code (a crash) fails the case.
# The hook runs through its shebang, as Claude Code runs it, so on macOS this
# covers /bin/bash 3.2.
# Everything runs inside one temp folder with its own HOME and git repo; no real
# command from the cases is ever executed.
# shellcheck disable=SC2016,SC2088 # the cases are literal command text for the hook, never expanded here
set -uo pipefail

HOOK="$(cd "$(dirname "$0")/.." && pwd)/safety-guards.sh"
WORK=$(mktemp -d)
trap 'rm -r "$WORK"' EXIT
git -C "$WORK" init -q repo
cd "$WORK/repo" || exit 1

PASS=0 FAIL=0
# ALLOW is the SAFETY_GUARDS_ENV_WRITE_ALLOW value and CWD the session's working
# directory for the cases that follow; both are passed to the hook as Claude Code
# would (environment variable, "cwd" field).
ALLOW=""
CWD="$WORK/repo"
check() {
  local want=$1 cmd=$2 out rc got
  out=$(printf '%s' "$cmd" |
    python3 -c 'import json,sys; print(json.dumps({"tool_name": "Bash", "cwd": sys.argv[1], "tool_input": {"command": sys.stdin.read()}}))' "$CWD" |
    HOME="$WORK" SAFETY_GUARDS_ENV_WRITE_ALLOW="$ALLOW" "$HOOK" 2>/dev/null)
  rc=$?
  if [ "$rc" = 2 ]; then got=block
  elif [ "$rc" != 0 ]; then got="error (exit $rc)"
  elif [[ $out == *'"permissionDecision"'*'"deny"'* ]]; then got=deny
  else got=allow
  fi
  if [ "$got" = "$want" ]; then
    PASS=$((PASS + 1))
  else
    FAIL=$((FAIL + 1))
    printf 'FAIL want=%s got=%s: %s\n' "$want" "$got" "$cmd"
  fi
}

# rm -rf on home or root: blocked, whatever the username or flag form
check block 'rm -rf ~'
check block 'rm -rf ~/'
check block 'rm -rf ~/projects/old'
check block 'rm -fr ~/'
check block 'rm -r -f "$HOME"'
check block 'rm --recursive --force ${HOME}/x'
check block 'rm -rf /home/sam/'
check block 'rm -rf /home/nagel'
check block 'rm -rf /Users/sam/Documents'
check block 'rm -rf /'
check block 'rm -rf /*'
check block 'rm -rf /usr'
check block 'sudo rm -rf /etc'
check block 'cd /tmp && rm -rf ~/x'
check block 'bash -c "rm -rf ~"'
check block 'echo $(rm -rf /home/sam)'

# rm -rf elsewhere, or rm without both flags: allowed
check allow 'rm -rf /tmp/tmp.abc123'
check allow 'D=$(mktemp -d) && cd /home/sam/project && rm -rf "$D"'
check allow 'rm -rf node_modules dist'
check allow 'rm -r ~/x'
check allow 'rm -f ~/x.log'
check allow 'git commit -m "chore: stop using rm -rf ~/ in docs"'
check allow 'grep -rn "rm -rf /" docs'
check allow 'rm -rf'

# .env: writes blocked, reads and example files allowed
check block 'echo X=1 > .env'
check block 'printf "A=b\n" >> config/.env.local'
check block 'cp tmp .env'
check block 'mv new.env .env.production'
check block 'tee .env < tmp'
check block 'sed -i s/a/b/ .env'
check allow 'cat .env'
check allow 'grep KEY .env'
check allow 'cat .env.example'
check allow 'cp .env.example .env.sample'
check allow 'echo X=1 > .env.example'
check allow 'npm test > /dev/null && grep -r process.env src'
check allow 'cp .env backup.txt'

# .env exceptions from SAFETY_GUARDS_ENV_WRITE_ALLOW
ALLOW='~/wt-*/.env, ~/wt-*/.env.bak,/srv/qa/.env'
CWD="$WORK/wt-a"
check allow 'cp envs/awstest_7225.env .env'
check allow 'cp .env .env.bak'
check allow 'printf "A=b\n" >> .env'
check allow 'echo X=1 > ./sub/../.env'
check allow "cp x $WORK/wt-b/.env"
check allow 'cp x /srv/qa/.env'
check allow 'cp x .env.example'
check block 'cp x ../outside/.env'
check block 'cp x /srv/qa/../other/.env'
check block 'cp x /etc/app/.env'
check block 'cp x .env.local'
check block 'cp x $WT/.env'
check block 'cp x ~other/.env'
check block 'cp x ~/wt-*/.env'
check block 'SAFETY_GUARDS_ENV_WRITE_ALLOW=* cp x /etc/app/.env'
CWD="$WORK/repo"
check block 'cp x .env'
check allow "cd $WORK/wt-x && cp a .env"
check allow "cd $WORK/wt-x && printf 'A=b' >> .env"
check block 'cd /etc/app && cp a .env'
check block 'cd $WT && cp a .env'
check block "cd $WORK/wt-x/.. && cp a .env"
CWD=""
check block 'cp x .env'
check allow "cd $WORK/wt-x && cp a .env"
ALLOW='  ~/wt-*/.env ,  ~/wt-*/.env.bak , '
CWD="$WORK/wt-a"
check allow 'cp envs/awstest_7225.env .env'
check allow 'cp .env .env.bak'
check block 'cp x /srv/qa/.env'
ALLOW=""
check block 'cp envs/awstest_7225.env .env'
check block 'SAFETY_GUARDS_ENV_WRITE_ALLOW=* cp x .env'
check block "cd $WORK/wt-x && cp a .env"
check allow 'cp x .env.example'
CWD="$WORK/repo"

# Hardcoded secrets: still blocked
check block 'export API_KEY=abcdefghijklmnop1234'

# Push gate (unchanged): force push blocked, push without a token denied
check block 'git push --force origin main'
check block 'git push origin +main'
check deny 'git push origin main'
check deny 'git push'
check allow 'git commit -m "docs: explain git push"'

printf '%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" = 0 ]
