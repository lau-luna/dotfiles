    # fzf tab completion / key bindings (cacheado: no ejecutar fzf en cada shell)
    if command -v fzf &>/dev/null; then
        typeset _fzf_bin="${commands[fzf]}"
        typeset _fzf_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/fzf.zsh"
        if [[ ! -s $_fzf_cache || $_fzf_bin -nt $_fzf_cache ]]; then
            mkdir -p "${_fzf_cache:h}"
            fzf --zsh >| $_fzf_cache 2>/dev/null
        fi
        [[ -s $_fzf_cache ]] && source $_fzf_cache
        unset _fzf_bin _fzf_cache
    fi
