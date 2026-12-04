#!/usr/bin/env bash

# Shared path checks for tarx.

is_absolute_path() {
    case "$1" in
        /*) return 0 ;;
        *) return 1 ;;
    esac
}

normalize_member() {
    printf '%s\n' "$1" | sed -e 's#^[.]/##' -e 's#//*#/#g' -e 's#/$##'
}

has_parent_segment() {
    case "/$1/" in
        */../*) return 0 ;;
        *) return 1 ;;
    esac
}

safe_member_path() {
    raw=$1
    if [ -z "$raw" ]; then
        return 1
    fi
    if is_absolute_path "$raw"; then
        return 1
    fi
    normalized=$(normalize_member "$raw")
    case "$normalized" in
        ''|.) return 0 ;;
        ..|../*|*/..|*/../*) return 1 ;;
    esac
    if has_parent_segment "$normalized"; then
        return 1
    fi
    return 0
}

absolute_path() {
    path=$1
    dir=$(dirname -- "$path")
    base=$(basename -- "$path")
    if ! dir_abs=$(CDPATH= cd -- "$dir" 2>/dev/null && pwd); then
        return 1
    fi
    printf '%s/%s\n' "${dir_abs%/}" "$base"
}

check_target_dir() {
    dir=$1
    if [ -z "$dir" ]; then
        return 1
    fi
    if [ -e "$dir" ] && [ ! -d "$dir" ]; then
        return 1
    fi
    return 0
}
