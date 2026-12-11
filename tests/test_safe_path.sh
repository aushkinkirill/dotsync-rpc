#!/usr/bin/env bash
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=lib/whitelist.sh
. "$ROOT_DIR/lib/whitelist.sh"

if safe_relative_path "../secret"; then
  printf 'FAIL: parent path accepted\n' >&2
  exit 1
fi

if ! safe_relative_path ".config/dotsync/profiles.yml"; then
  printf 'FAIL: normal path rejected\n' >&2
  exit 1
fi

if safe_relative_path "config//dotsync.yml"; then
  printf 'FAIL: doubled slash accepted\n' >&2
  exit 1
fi

printf 'ok\n'
