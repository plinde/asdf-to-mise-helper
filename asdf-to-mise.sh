#!/usr/bin/env sh

# asdf-to-mise: Helper function to translate asdf commands to mise equivalents
# Source this file in your .zshrc or other shell configs
#
# Usage:
#   source asdf-to-mise.sh
#
# This defines an `asdf()` function that intercepts asdf commands and
# translates them to mise equivalents for smoother migration.
#
# Set ASDF_TO_MISE_QUIET=1 to suppress "mise equivalent:" output.

_asdf_to_mise_log() {
    [ -z "$ASDF_TO_MISE_QUIET" ] && echo "$1"
}

asdf() {
    cmd=$1
    shift

    case "$cmd" in
        list)
            _asdf_to_mise_log "mise equivalent: mise ls $*"
            mise ls "$@"
            ;;
        install)
            tool=$1
            version=$2
            _asdf_to_mise_log "mise equivalent: mise install ${tool}@${version}"
            mise install "${tool}@${version}"
            ;;
        set)
            # asdf set -u / --home → mise use -g (global/user scope)
            # asdf set <tool> <version> → mise use (local scope)
            if [ "$1" = "-u" ] || [ "$1" = "--home" ]; then
                shift
                tool=$1
                version=$2
                _asdf_to_mise_log "mise equivalent: mise use -g ${tool}@${version}"
                mise use -g "${tool}@${version}"
            else
                tool=$1
                version=$2
                _asdf_to_mise_log "mise equivalent: mise use ${tool}@${version}"
                mise use "${tool}@${version}"
            fi
            ;;
        global)
            # asdf global <tool> <version> → mise use -g (legacy command)
            tool=$1
            version=$2
            _asdf_to_mise_log "mise equivalent: mise use -g ${tool}@${version}"
            mise use -g "${tool}@${version}"
            ;;
        *)
            command asdf "$cmd" "$@"
            ;;
    esac
}
