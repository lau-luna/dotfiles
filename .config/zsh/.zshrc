# Add user configurations here
# For HyDE to not touch your beloved configurations,
# we added a config file for you to customize HyDE before loading zshrc
# Edit $ZDOTDIR/.user.zsh to customize HyDE before loading zshrc

# HyDE en modo diferido vuelve a sourcear este archivo tras el prompt.
# Evitamos la doble carga (PATH duplicado) solo si ocurre en el arranque;
# un `source ~/.zshrc` manual más tarde sí se ejecuta.
bindkey -v
ZVM_INIT_MODE=sourcing
if [[ -n $__HYDE_ZSHRC_SEC ]] && (( SECONDS - __HYDE_ZSHRC_SEC < 2 )); then
  return
fi
typeset -g __HYDE_ZSHRC_SEC=$SECONDS

#  Plugins 
# oh-my-zsh plugins are loaded  in $ZDOTDIR/.user.zsh file, see the file for more information

#  Aliases 
# Override aliases here in '$ZDOTDIR/.zshrc' (already set in .zshenv)

# # Helpful aliases

alias ls='eza --icons'
alias cat='bat'

alias c='clear'                                                        # clear terminal

alias v='nvim'
# alias l='eza -lh --icons=auto'                                         # long list
# alias ls='eza -1 --icons=auto'                                         # short list
# alias ll='eza -lha --icons=auto --sort=name --group-directories-first' # long list all
# alias ld='eza -lhD --icons=auto'                                       # long list dirs
# alias lt='eza --icons=auto --tree'                                     # list folder as tree
# alias un='$aurhelper -Rns'                                             # uninstall package
# alias up='$aurhelper -Syu'                                             # update system/package/aur
# alias pl='$aurhelper -Qs'                                              # list installed package
# alias pa='$aurhelper -Ss'                                              # list available package
# alias pc='$aurhelper -Sc'                                              # remove unused cache
# alias po='$aurhelper -Qtdq | $aurhelper -Rns -'                        # remove unused packages, also try > $aurhelper -Qqd | $aurhelper -Rsu --print -
# alias vc='code'                                                        # gui code editor
alias fastfetch='fastfetch --logo-type kitty'

# # Directory navigation shortcuts
# alias ..='cd ..'
# alias ...='cd ../..'
# alias .3='cd ../../..'
# alias .4='cd ../../../..'
# alias .5='cd ../../../../..'

# # Always mkdir a path (this doesn't inhibit functionality to make a single dir)
# alias mkdir='mkdir -p'

#  This is your file 
# Add your configurations here
# export EDITOR=nvim
export EDITOR=nvim

# ---- PYENV (rápido: sin `pyenv init`, solo shims) ----
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/shims:$PYENV_ROOT/bin:$PATH"
# ---------------

# ---- DENO / GHCUP (exports directos: sin sourcear scripts) ----
export PATH="$HOME/.deno/bin:$PATH"

# zsh-autosuggestions y zsh-syntax-highlighting ya los carga oh-my-zsh
# (plugins configurados por HyDE); no cargarlos dos veces.

# El prompt activo es starship (ver prompt.zsh); no cargamos p10k.

export MPD_HOST=localhost

export PATH="$HOME/.local/openjml:$PATH"
export PATH="$HOME/.ghcup/bin:$HOME/.cabal/bin:$PATH"

# unset -f command_not_found_handler # Uncomment to prevent searching for commands not found in package manager


# ---- SDKMAN (lazy: no bloquea el arranque) ----
export SDKMAN_DIR="$HOME/.sdkman"
# Java actual disponible sin cargar todo SDKMAN
[[ -d "$SDKMAN_DIR/candidates/java/current/bin" ]] && export PATH="$SDKMAN_DIR/candidates/java/current/bin:$PATH"
sdk() {
    unset -f sdk
    if [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then
        source "$SDKMAN_DIR/bin/sdkman-init.sh"
        sdk "$@"
    else
        print -u2 "SDKMAN no está instalado"
    fi
}




# # >>> conda initialize >>>
# # !! Contents within this block are managed by 'conda init' !!
# __conda_setup="$('/home/lau/miniconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
# if [ $? -eq 0 ]; then
#     eval "$__conda_setup"
# else
#     if [ -f "/home/lau/miniconda3/etc/profile.d/conda.sh" ]; then
#         . "/home/lau/miniconda3/etc/profile.d/conda.sh"
#     else
#         export PATH="/home/lau/miniconda3/bin:$PATH"
#     fi
# fi
# unset __conda_setup
# # <<< conda initialize <<<

export KEYTIMEOUT=1

# compinit ya lo carga HyDE en conf.d/hyde/terminal.zsh (_load_compinit)
# zoxide cacheado: `zoxide init` (~15 ms) solo se ejecuta al instalar/actualizar zoxide.
if (( $+commands[zoxide] )); then
  _zoxide_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zoxide.zsh"
  if [[ ! -s $_zoxide_cache || $_zoxide_cache -ot $commands[zoxide] ]]; then
    mkdir -p "${_zoxide_cache:h}"
    zoxide init zsh >| "$_zoxide_cache"
  fi
  source "$_zoxide_cache"
  unset _zoxide_cache
fi
# fzf ya se inicializa en conf.d/completions/fzf.zsh; no duplicar.


# fzf: cd con fuzzy (reemplaza a Alt+c)
bindkey -M viins '^f' fzf-cd-widget
bindkey -M vicmd 'f' fzf-cd-widget

# yazi: al salir con q, el shell queda en el directorio donde estabas
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

# widget: guarda lo que estabas escribiendo, abre yazi y lo restaura al volver
yazi-widget() {
  zle push-input
  BUFFER='y'
  zle accept-line
}
zle -N yazi-widget
bindkey -M viins '^o' yazi-widget
bindkey -M vicmd '^o' yazi-widget
bindkey -M vicmd 'y' yazi-widget
