#!/usr/bin/env bash
# Runs redaction-audit.sh against the two fixture folders and checks the verdict.
#   tests/fixtures/leaky  must FAIL, exit 1, with 4 groups of hits
#   tests/fixtures/clean  must print CLEAN and exit 0
# Works on GNU and BSD tools. Run from anywhere: bash tests/redaction-audit.test.sh

set -uo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
AUDIT="$HERE/../skills/client-project-kickoff/redaction-audit.sh"
failed=0

check() { # name, expected, actual
  if [ "$2" = "$3" ]; then
    printf 'ok    %s\n' "$1"
  else
    printf 'FAIL  %s (expected %s, got %s)\n' "$1" "$2" "$3"
    failed=1
  fi
}

# The contract id is passed as a literal term, the way SKILL.md says to run it.
leaky=$(bash "$AUDIT" "$HERE/fixtures/leaky" "AC-2026-014")
code=$?
check "leaky: exit code" 1 "$code"
check "leaky: verdict is FAIL" 1 "$(printf '%s\n' "$leaky" | grep -c '^FAIL')"
check "leaky: 4 groups of hits" 4 "$(printf '%s\n' "$leaky" | grep -c -E '^[A-Z][^ ].*:$')"

clean=$(bash "$AUDIT" "$HERE/fixtures/clean" "AC-2026-014")
code=$?
check "clean: exit code" 0 "$code"
check "clean: verdict is CLEAN" 1 "$(printf '%s\n' "$clean" | grep -c '^CLEAN')"

bash "$AUDIT" >/dev/null 2>&1
check "no arguments: exit code" 2 "$?"

printf '\nLeaky output:\n%s\n' "$leaky"
exit "$failed"
