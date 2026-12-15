#!/usr/bin/env bash
# Segment helpers for shell-prompt-modules.
# Every helper prints one short piece of the prompt and never changes directory.

__prompt_conf() {
    # __prompt_conf <section> <key> <fallback>
    local section="$1" key="$2" fallback="$3" value
    if [ -z "${PROMPT_CONFIG:-}" ] || [ ! -r "$PROMPT_CONFIG" ]; then
        printf '%s' "$fallback"
        return 0
    fi
    value=$(awk -v want="[$section]" -v key="$key" '
        $0 == want { inside = 1; next }
        /^\[/ { inside = 0 }
        inside && $1 == key {
            sub(/^[^=]*=[ ]*/, "")
            gsub(/^"|"$/, "")
            print
            exit
        }
    ' "$PROMPT_CONFIG" 2>/dev/null)
    printf '%s' "${value:-$fallback}"
}

__prompt_color() {
    local name="$1" text="$2" code
    code=$(__prompt_conf colors "$name" "")
    if [ -z "$code" ]; then
        printf '%s' "$text"
        return 0
    fi
    printf '\001\033[%sm\002%s\001\033[0m\002' "$code" "$text"
}

__prompt_user() {
    local name host
    name=${USER:-$(id -un 2>/dev/null || printf user)}
    host=$(hostname -s 2>/dev/null || printf host)
    __prompt_color user "$name@$host"
}

__prompt_cwd() {
    local shown
    case "$PWD" in
        "$HOME") shown="~" ;;
        "$HOME"/*) shown="~${PWD#"$HOME"}" ;;
        *) shown="$PWD" ;;
    esac
    __prompt_color cwd "$shown"
}

__prompt_git_branch() {
    git rev-parse --abbrev-ref HEAD 2>/dev/null
}

__prompt_git_dirty() {
    if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
        printf '*'
    fi
}

__prompt_git() {
    local branch limit dirty text
    branch=$(__prompt_git_branch) || return 0
    [ -n "$branch" ] || return 0
    if [ "$branch" = "HEAD" ]; then
        branch=$(git rev-parse --short HEAD 2>/dev/null) || return 0
    fi
    limit=$(__prompt_conf git max_branch_length 32)
    case "$limit" in
        '' | *[!0-9]*) limit=32 ;;
    esac
    if [ "${#branch}" -gt "$limit" ]; then
        branch="${branch:0:$((limit - 1))}~"
    fi
    dirty=""
    if [ "$(__prompt_conf git show_dirty true)" = "true" ]; then
        dirty=$(__prompt_git_dirty)
    fi
    text="git:$branch$dirty"
    __prompt_color git "$text"
}

__prompt_exit() {
    local status="$1"
    [ "$status" -ne 0 ] || return 0
    __prompt_color exit_fail "exit:$status"
}
