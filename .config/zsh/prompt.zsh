# Prompt propio (starship cacheado).
# Devolver 0 le dice a HyDE que este archivo ya cargó el prompt y que no
# cargue conf.d/hyde/prompt.zsh.

if (( $+commands[starship] )); then
    export STARSHIP_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/starship"
    export STARSHIP_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/starship/starship.toml"

    # `starship init zsh` genera ~15 ms de shell code estático. Cachearlo y
    # regenerarlo solo si starship cambia de versión (mtime del binario).
    _starship_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/starship.zsh"
    if [[ ! -s $_starship_cache || $_starship_cache -ot $commands[starship] ]]; then
        mkdir -p "${_starship_cache:h}"
        starship init zsh >| "$_starship_cache"
    fi
    source "$_starship_cache"
    unset _starship_cache
    return 0
fi

return 1
