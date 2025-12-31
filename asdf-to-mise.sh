#!/usr/bin/env sh

# asdf-to-mise: Helper function to translate asdf commands to mise equivalents
# Source this file in your .zshrc or other shell configs
#
# Usage:
#   source asdf-to-mise.zsh
#
# This defines an `asdf()` function that intercepts asdf commands and
# translates them to mise equivalents for smoother migration.

asdf() {
    cmd=$1
    shift

    case "$cmd" in
        list)
            if [ "$#" -eq 0 ]; then
                mise ls
            else
                mise ls "$@"
            fi
            ;;
        install)
            tool=$1
            version=$2
            mise install "${tool}@${version}"
            ;;
        set)
            if [ "$1" = "-u" ]; then
                tool=$2
                version=$3
                mise use -g "${tool}@${version}"
            else
                tool=$1
                version=$2
                mise use "${tool}@${version}"
            fi
            ;;
        *)
            command asdf "$cmd" "$@"
            ;;
    esac
}
