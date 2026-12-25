#!/bin/bash

# This is sourced from ~/.bash_profile

# Omarchy (Arch Linux): its environment bootstrap (OMARCHY_PATH + PATH) has to
# run even in non-interactive shells, e.g. commands sent over ssh.
[ -r /usr/share/omarchy/default/bash/env-bootstrap ] && source /usr/share/omarchy/default/bash/env-bootstrap

# History settings must live in .bashrc too because many terminal integrations
# start non-login interactive shells that do not read .bash_profile.
# Only continue in interactive shells; skip for scripts/non-interactive runs.
case "$-" in
	*i*) ;;
	*) return ;;
esac

# Linux terminals open non-login interactive shells, which read only this
# file. Load .bash_profile from here once: it sources this file again at its
# end, with the marker set, so the rest runs exactly as in a login shell.
# macOS is left alone on purpose (every Ghostty tab / tmux pane is a login shell).
if [[ $OSTYPE == linux* ]] && [ -z "${__bash_profile_loaded:-}" ] && [ -r "$HOME/.bash_profile" ]; then
	source "$HOME/.bash_profile"
	return
fi

# Append to the bash history file, rather than overwriting it
shopt -s histappend
# Handle multi-line commands correctly in bash history
shopt -s lithist
# Append to history immediately
PROMPT_COMMAND="history -a; $PROMPT_COMMAND"

# uv installer's env shim (adds ~/.local/bin to PATH); absent on accounts without uv
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

export NVM_DIR="$HOME/.config/nvm"
# nvm: lazy-loaded (the real load costs ~150ms at every shell startup).
# The default version's bin dir goes straight on PATH so node/npm/npx work
# immediately; the `nvm` command itself loads the real nvm on first use.
if [ -s "$NVM_DIR/nvm.sh" ]; then
    if [ -r "$NVM_DIR/alias/default" ]; then
        _nvm_default=$(<"$NVM_DIR/alias/default")
        [ -d "$NVM_DIR/versions/node/v${_nvm_default#v}/bin" ] && \
            PATH="$NVM_DIR/versions/node/v${_nvm_default#v}/bin:$PATH"
        unset _nvm_default
    fi
    nvm() {
        unset -f nvm
        \. "$NVM_DIR/nvm.sh"
        [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
        nvm "$@"
    }
fi
