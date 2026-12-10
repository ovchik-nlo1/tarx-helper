#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TARX="$ROOT_DIR/bin/tarx"
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

# shellcheck source=../lib/safe_paths.sh
. "$ROOT_DIR/lib/safe_paths.sh"

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

assert_eq() {
    expected=$1
    actual=$2
    label=$3
    if [ "$expected" != "$actual" ]; then
        fail "$label: expected [$expected], got [$actual]"
    fi
}

test_help() {
    "$TARX" --help | grep -q 'Usage: tarx' || fail 'help output'
}

test_safe_paths() {
    safe_member_path 'dir/file.txt' || fail 'safe nested path'
    if safe_member_path '../escape'; then
        fail 'parent path accepted'
    fi
    if safe_member_path '/etc/passwd'; then
        fail 'absolute path accepted'
    fi
    if safe_member_path 'a/../../b'; then
        fail 'embedded parent accepted'
    fi
}

test_roundtrip() {
    src="$WORK_DIR/src"
    out="$WORK_DIR/out"
    archive="$WORK_DIR/data.tar"
    mkdir -p "$src/nested"
    printf 'alpha\n' > "$src/a.txt"
    printf 'beta\n' > "$src/nested/b.txt"
    "$TARX" create "$archive" "$src"
    "$TARX" extract "$archive" "$out"
    assert_eq 'alpha' "$(cat "$out/a.txt")" 'extracted a'
    assert_eq 'beta' "$(cat "$out/nested/b.txt")" 'extracted b'
}

test_list() {
    archive="$WORK_DIR/list.tar"
    src="$WORK_DIR/list-src"
    mkdir -p "$src"
    printf 'one\n' > "$src/one.txt"
    "$TARX" create "$archive" "$src"
    listing=$("$TARX" list "$archive")
    printf '%s\n' "$listing" | grep -q 'one.txt' || fail 'list member'
}

test_help
test_safe_paths
test_roundtrip
test_list
printf 'ok\n'
