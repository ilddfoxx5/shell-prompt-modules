#!/usr/bin/env bash
# Entry point for shell-prompt-modules. Source this file from ~/.bashrc.

# shellcheck source=lib/prompt.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/prompt.sh"

__prompt_setup
