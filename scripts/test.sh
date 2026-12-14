#!/usr/bin/env bash
# Runs every test suite and lint check in the repo; CI runs this same script.
# Keeps going after a failure so one run shows everything, then exits non-zero.
# Bash 3.2 compatible: macOS runs it with /bin/bash.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
failed=()

step() {
  local name=$1
  shift
  echo "== $name"
  if ! "$@"; then
    failed+=("$name")
  fi
}

run() {
  uv run --locked --project "$root" "$@"
}

# Tests import their sibling scripts, so each suite runs from its skill folder.
pytest_in() {
  (cd "$1" && run pytest -q -p no:cacheprovider tests)
}

for tests in plugins/*/skills/*/tests plugins/*/hooks/tests; do
  [ -d "$tests" ] || continue
  if ls "$tests"/test_*.py >/dev/null 2>&1; then
    step "${tests%/tests}" pytest_in "${tests%/tests}"
  fi
done

while IFS= read -r test; do
  step "$test" bash "$test"
done < <(find plugins -path '*/tests/test_*.sh' -type f | sort)

# references/ and fixtures/ hold saved snapshots, not live code.
shell_files() {
  git ls-files '*.sh' | grep -v -e '/references/' -e '/fixtures/'
}
shellcheck_all() {
  local files=()
  while IFS= read -r f; do files+=("$f"); done < <(shell_files)
  run shellcheck "${files[@]}"
}
step shellcheck shellcheck_all

step ruff run ruff check

if [ ${#failed[@]} -gt 0 ]; then
  echo
  echo "FAILED (${#failed[@]}):"
  printf '  %s\n' "${failed[@]}"
  exit 1
fi
echo
echo "All checks passed."
