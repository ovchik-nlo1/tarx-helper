#!/usr/bin/env bash

# Tar create, list, and extract operations.

list_members() {
    archive=$1
    tar -tf "$archive"
}

verify_archive() {
    archive=$1
    if [ ! -f "$archive" ]; then
        printf 'archive not found: %s\n' "$archive" >&2
        return 1
    fi
    if ! list_members "$archive" >/dev/null 2>&1; then
        printf 'not a readable tar archive: %s\n' "$archive" >&2
        return 1
    fi
    return 0
}

list_archive() {
    archive=$1
    if ! verify_archive "$archive"; then
        return 1
    fi
    list_members "$archive" | while IFS= read -r member; do
        if safe_member_path "$member"; then
            printf '%s\n' "$member"
        else
            printf 'unsafe member skipped: %s\n' "$member" >&2
        fi
    done
}

create_archive() {
    archive=$1
    source_dir=$2
    if [ ! -d "$source_dir" ]; then
        printf 'source directory not found: %s\n' "$source_dir" >&2
        return 1
    fi
    if ! archive_abs=$(absolute_path "$archive"); then
        printf 'archive directory not found: %s\n' "$archive" >&2
        return 1
    fi
    (
        cd -- "$source_dir" || exit 1
        tar -cf "$archive_abs" .
    )
}

extract_archive() {
    archive=$1
    target_dir=$2
    if ! archive_abs=$(absolute_path "$archive"); then
        printf 'archive not found: %s\n' "$archive" >&2
        return 1
    fi
    if ! verify_archive "$archive_abs"; then
        return 1
    fi
    if ! check_target_dir "$target_dir"; then
        printf 'invalid target directory: %s\n' "$target_dir" >&2
        return 1
    fi
    unsafe=0
    while IFS= read -r member; do
        if ! safe_member_path "$member"; then
            printf 'unsafe member rejected: %s\n' "$member" >&2
            unsafe=1
        fi
    done <<EOF
$(list_members "$archive_abs")
EOF
    if [ "$unsafe" -ne 0 ]; then
        return 1
    fi
    mkdir -p -- "$target_dir"
    (
        cd -- "$target_dir" || exit 1
        tar -xf "$archive_abs"
    )
}
