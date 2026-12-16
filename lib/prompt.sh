#!/usr/bin/env bash
# Builds PS1 from the configured segments and installs the PROMPT_COMMAND hook.

__prompt_dir() {
    printf '%s' "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
}

# shellcheck source=lib/segments.sh
. "$(__prompt_dir)/segments.sh"

__prompt_load_segments() {
    local raw
    raw=$(__prompt_conf prompt segments 'user,cwd,git,exit')
    raw=$(printf '%s' "$raw" | tr -d '[]" ')
    IFS=',' read -r -a PROMPT_SEGMENTS <<<"$raw"
}

__prompt_segment() {
    local name="$1" status="$2"
    case "$name" in
        user) __prompt_user ;;
        cwd) __prompt_cwd ;;
        git) __prompt_git ;;
        exit) __prompt_exit "$status" ;;
        *) return 0 ;;
    esac
}

__prompt_render() {
    local status="$1" name piece sep out=""
    sep=$(__prompt_conf prompt separator ' ')
    for name in "${PROMPT_SEGMENTS[@]}"; do
        piece=$(__prompt_segment "$name" "$status")
        [ -n "$piece" ] || continue
        if [ -z "$out" ]; then
            out="$piece"
        else
            out="$out$sep$piece"
        fi
    done
    printf '%s ' "$out"
}

prompt_command() {
    local status=$?
    __prompt_render "$status"
    return "$status"
}

__prompt_setup() {
    PROMPT_CONFIG=${PROMPT_CONFIG:-"$(__prompt_dir)/../prompt.toml"}
    export PROMPT_CONFIG
    __prompt_load_segments
    PROMPT_COMMAND=prompt_command
}
