#!/usr/bin/env bats
#
# Regression tests for nix-impure-env.
#
# The binary under test is taken from $NIX_IMPURE_ENV_BIN if set (as it is in
# the Nix checkPhase, pointing at the built package); otherwise it falls back to
# the script sitting next to this test directory, so the suite can be run
# directly from a dev shell (`bats tests/`).
#
# `check_prerequisites` runs `nix config show` and emits warnings to stderr when
# the user isn't trusted or the feature isn't enabled. Those warnings are
# non-fatal and never affect stdout or the exit code, so the tests assert only
# on stdout and file contents, deliberately ignoring stderr.

setup() {
  if [[ -z "${NIX_IMPURE_ENV_BIN:-}" ]]; then
    NIX_IMPURE_ENV_BIN="${BATS_TEST_DIRNAME}/../bin/nix-impure-env"
  fi
  BIN="$NIX_IMPURE_ENV_BIN"

  START="# BEGIN nix-impure-env: do not edit!"
  END="# END nix-impure-env"

  CONF="${BATS_TEST_TMPDIR}/nix.conf"
}

# Run the binary with the given args, feeding $1 on stdin. Captures stdout only
# (stderr is discarded, since prerequisite warnings are expected noise).
run_stdin() {
  local input="$1"
  shift
  run bash -c 'printf "%s" "$1" | "$2" "${@:3}" 2>/dev/null' _ "$input" "$BIN" "$@"
}

# ---------------------------------------------------------------------------
# Input parsing: dotenv
# ---------------------------------------------------------------------------

@test "dotenv: simple assignment" {
  run_stdin $'A=1\nB=2\n'
  [ "$status" -eq 0 ]
  [ "${lines[0]}" = "extra-impure-env = A=1" ]
  [ "${lines[1]}" = "extra-impure-env = B=2" ]
}

@test "dotenv: export prefix is treated as a normal assignment" {
  run_stdin $'export A=1\n'
  [ "$status" -eq 0 ]
  [ "$output" = "extra-impure-env = A=1" ]
}

@test "dotenv: full-line comment is ignored" {
  run_stdin $'# just a comment\nA=1\n'
  [ "$status" -eq 0 ]
  [ "$output" = "extra-impure-env = A=1" ]
}

@test "dotenv: inline comment is stripped" {
  run_stdin $'A=1 # trailing comment\n'
  [ "$status" -eq 0 ]
  [ "$output" = "extra-impure-env = A=1" ]
}

@test "dotenv: '#' inside quotes is preserved" {
  run_stdin $'A="x#y"\n'
  [ "$status" -eq 0 ]
  [ "$output" = "extra-impure-env = A=x#y" ]
}

@test "dotenv: value with slashes, plus, and equals is preserved" {
  run_stdin $'A=NEWKEY/with+special=chars\n'
  [ "$status" -eq 0 ]
  [ "$output" = "extra-impure-env = A=NEWKEY/with+special=chars" ]
}

@test "dotenv: value containing whitespace is skipped" {
  run_stdin $'GOOD=ok\nBAD=has space\n'
  [ "$status" -eq 0 ]
  [ "$output" = "extra-impure-env = GOOD=ok" ]
}

@test "dotenv: a warning is emitted for a skipped whitespace value" {
  # Here we DO want stderr, so run the binary directly.
  run bash -c 'printf "BAD=has space\n" | "$1" 2>&1 1>/dev/null' _ "$BIN"
  [[ "$output" == *"BAD"* ]]
  [[ "$output" == *"whitespace"* ]]
}

# ---------------------------------------------------------------------------
# Input parsing: JSON
# ---------------------------------------------------------------------------

@test "json: valid flat object is converted" {
  run_stdin '{"A":"1","B":"2"}' -j
  [ "$status" -eq 0 ]
  [ "${lines[0]}" = "extra-impure-env = A=1" ]
  [ "${lines[1]}" = "extra-impure-env = B=2" ]
}

@test "json: array input is rejected" {
  run_stdin '[1,2,3]' -j
  [ "$status" -eq 1 ]
}

@test "json: scalar input is rejected" {
  run_stdin '"just a string"' -j
  [ "$status" -eq 1 ]
}

@test "json: invalid JSON is rejected" {
  run_stdin 'not json at all' -j
  [ "$status" -eq 1 ]
}

# ---------------------------------------------------------------------------
# Input source: files
# ---------------------------------------------------------------------------

@test "file: dotenv read from -f" {
  local f="${BATS_TEST_TMPDIR}/in.env"
  printf 'export A=1\nB=2\n' >"$f"
  # stderr is suppressed: bats `run` captures stdout+stderr combined, and
  # check_prerequisites may warn to stderr (e.g. in a build sandbox).
  run bash -c '"$1" -f "$2" 2>/dev/null' _ "$BIN" "$f"
  [ "$status" -eq 0 ]
  [ "${lines[0]}" = "extra-impure-env = A=1" ]
  [ "${lines[1]}" = "extra-impure-env = B=2" ]
}

@test "file: JSON read from -f with -j" {
  local f="${BATS_TEST_TMPDIR}/in.json"
  printf '{"A":"1"}' >"$f"
  run bash -c '"$1" -j -f "$2" 2>/dev/null' _ "$BIN" "$f"
  [ "$status" -eq 0 ]
  [ "$output" = "extra-impure-env = A=1" ]
}

# ---------------------------------------------------------------------------
# Managed block: append and update
# ---------------------------------------------------------------------------

@test "block: append to a non-empty file preserves existing content" {
  printf 'setting = a\n' >"$CONF"
  printf 'A=1\n' | "$BIN" -c "$CONF" 2>/dev/null
  local expected
  expected="$(printf 'setting = a\n%s\nextra-impure-env = A=1\n%s\n' "$START" "$END")"
  [ "$(cat "$CONF")" = "$expected" ]
}

@test "block: append to an empty file" {
  : >"$CONF"
  printf 'A=1\n' | "$BIN" -c "$CONF" 2>/dev/null
  local expected
  expected="$(printf '%s\nextra-impure-env = A=1\n%s\n' "$START" "$END")"
  [ "$(cat "$CONF")" = "$expected" ]
}

@test "block: append to a file with no trailing newline keeps the marker on its own line" {
  printf 'setting = a' >"$CONF"  # no trailing newline
  printf 'A=1\n' | "$BIN" -c "$CONF" 2>/dev/null
  # The BEGIN marker must be a line of its own, not fused onto 'setting = a'.
  run grep -cxF "$START" "$CONF"
  [ "$output" -eq 1 ]
  [ "$(head -n1 "$CONF")" = "setting = a" ]
}

@test "block: update in place preserves surrounding lines" {
  printf 'before = 1\n%s\nextra-impure-env = A=old\n%s\nafter = 2\n' \
    "$START" "$END" >"$CONF"
  printf 'A=new\n' | "$BIN" -c "$CONF" 2>/dev/null
  local expected
  expected="$(printf 'before = 1\n%s\nextra-impure-env = A=new\n%s\nafter = 2\n' \
    "$START" "$END")"
  [ "$(cat "$CONF")" = "$expected" ]
}

@test "block: update when block starts on line 1 (head -n 0 regression)" {
  # An empty file yields a block at line 1; a subsequent update must not fail.
  printf 'A=1\n' | "$BIN" -c "$CONF" 2>/dev/null
  printf 'A=2\nB=3\n' | "$BIN" -c "$CONF" 2>/dev/null
  local expected
  expected="$(printf '%s\nextra-impure-env = A=2\nextra-impure-env = B=3\n%s\n' \
    "$START" "$END")"
  [ "$(cat "$CONF")" = "$expected" ]
}

@test "block: empty input produces just the markers" {
  : >"$CONF"
  printf '' | "$BIN" -c "$CONF" 2>/dev/null
  local expected
  expected="$(printf '%s\n%s\n' "$START" "$END")"
  [ "$(cat "$CONF")" = "$expected" ]
}

# ---------------------------------------------------------------------------
# Managed block: malformed markers (all rejected with exit 1)
# ---------------------------------------------------------------------------

@test "malformed: missing END marker is rejected" {
  printf '%s\nextra-impure-env = A=1\n' "$START" >"$CONF"
  run bash -c 'printf "A=1\n" | "$1" -c "$2" 2>/dev/null' _ "$BIN" "$CONF"
  [ "$status" -eq 1 ]
}

@test "malformed: two blocks are rejected" {
  printf '%s\n%s\nx = 1\n%s\n%s\n' "$START" "$END" "$START" "$END" >"$CONF"
  run bash -c 'printf "A=1\n" | "$1" -c "$2" 2>/dev/null' _ "$BIN" "$CONF"
  [ "$status" -eq 1 ]
}

@test "malformed: END before BEGIN is rejected" {
  printf '%s\nx\n%s\n' "$END" "$START" >"$CONF"
  run bash -c 'printf "A=1\n" | "$1" -c "$2" 2>/dev/null' _ "$BIN" "$CONF"
  [ "$status" -eq 1 ]
}

@test "malformed: a rejected file is left unchanged" {
  printf '%s\nextra-impure-env = A=1\n' "$START" >"$CONF"  # missing END
  local before
  before="$(cat "$CONF")"
  run bash -c 'printf "A=9\n" | "$1" -c "$2" 2>/dev/null' _ "$BIN" "$CONF"
  [ "$status" -eq 1 ]
  [ "$(cat "$CONF")" = "$before" ]
}

# ---------------------------------------------------------------------------
# Output and flags
# ---------------------------------------------------------------------------

@test "output: settings go to stdout when -c is absent" {
  run_stdin $'A=1\n'
  [ "$status" -eq 0 ]
  [ "$output" = "extra-impure-env = A=1" ]
}

@test "verbose: no log_info on stderr without -v" {
  : >"$CONF"
  # Capture only stderr; it must contain no "Appending"/"Updating" line.
  run bash -c 'printf "A=1\n" | "$1" -c "$2" 2>&1 1>/dev/null' _ "$BIN" "$CONF"
  [[ "$output" != *"Appending"* ]]
  [[ "$output" != *"Updating"* ]]
}

@test "verbose: log_info appears on stderr with -v" {
  : >"$CONF"
  run bash -c 'printf "A=1\n" | "$1" -v -c "$2" 2>&1 1>/dev/null' _ "$BIN" "$CONF"
  [[ "$output" == *"Appending"* ]]
}

@test "help: --help-all exits 0" {
  run "$BIN" --help-all
  [ "$status" -eq 0 ]
  [[ "$output" == *"Managed block:"* ]]
}
