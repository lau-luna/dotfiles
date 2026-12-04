    # hydectl tab completion (cacheado: genera una vez, no en cada shell)
    if command -v hydectl &>/dev/null; then
        typeset _hydectl_bin="${commands[hydectl]}"
        typeset _hydectl_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/hydectl-completion.zsh"
        if [[ ! -s $_hydectl_cache || $_hydectl_bin -nt $_hydectl_cache ]]; then
            mkdir -p "${_hydectl_cache:h}"
            hydectl completion zsh >| $_hydectl_cache 2>/dev/null
        fi
        compdef _hydectl hydectl
        [[ -s $_hydectl_cache ]] && source $_hydectl_cache
        unset _hydectl_bin _hydectl_cache
    fi
