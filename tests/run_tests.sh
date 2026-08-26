#!/usr/bin/env bash
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
DOTSYNC="$ROOT_DIR/bin/dotsync"
CONFIG="$ROOT_DIR/config/dotsync.yml"
TMP_ROOT=$(mktemp -d)
trap 'rm -rf "$TMP_ROOT"' EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

assert_contains() {
  printf '%s\n' "$1" | grep -F -- "$2" >/dev/null || fail "missing: $2"
}

assert_file() {
  [ -f "$1" ] || fail "missing file: $1"
}

source_root="$TMP_ROOT/source"
target_root="$TMP_ROOT/target"
mkdir -p "$source_root/.config/dotsync" "$target_root"
printf 'export RPC_ENDPOINT=local\n' > "$source_root/.bashrc"
printf 'endpoint: local-devnet\n' > "$source_root/.config/dotsync/profiles.yml"

list_output=$("$DOTSYNC" --config "$CONFIG" list)
assert_contains "$list_output" ".bashrc"
assert_contains "$list_output" "default_profile: laptop"

profile_output=$("$DOTSYNC" --config "$CONFIG" profile)
assert_contains "$profile_output" "laptop -> local-devnet"

status_output=$("$DOTSYNC" --config "$CONFIG" status --source "$source_root" --target "$target_root")
assert_contains "$status_output" "new: .bashrc"

dry_output=$("$DOTSYNC" --config "$CONFIG" apply --source "$source_root" --target "$target_root" --dry-run)
assert_contains "$dry_output" "would copy: .bashrc"
[ ! -f "$target_root/.bashrc" ] || fail "dry run wrote a file"

apply_output=$("$DOTSYNC" --config "$CONFIG" apply --source "$source_root" --target "$target_root")
assert_contains "$apply_output" "copied: .bashrc"
assert_file "$target_root/.bashrc"
assert_file "$target_root/.config/dotsync/profiles.yml"

second_output=$("$DOTSYNC" --config "$CONFIG" status --source "$source_root" --target "$target_root")
if printf '%s\n' "$second_output" | grep -E '^(new|changed|missing):' >/dev/null; then
  fail "status should be clean after apply"
fi

printf 'ok\n'
