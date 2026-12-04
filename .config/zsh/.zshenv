#!/usr/bin/env zsh

#! ██████╗░░█████╗░  ███╗░░██╗░█████╗░████████╗  ███████╗██████╗░██╗████████╗
#! ██╔══██╗██╔══██╗  ████╗░██║██╔══██╗╚══██╔══╝  ██╔════╝██╔══██╗██║╚══██╔══╝
#! ██║░░██║██║░░██║  ██╔██╗██║██║░░██║░░░██║░░░  █████╗░░██║░░██║██║░░░██║░░░
#! ██║░░██║██║░░██║  ██║╚████║██║░░██║░░░██║░░░  ██╔══╝░░██║░░██║██║░░░██║░░░
#! ██████╔╝╚█████╔╝  ██║░╚███║╚█████╔╝░░░██║░░░  ███████╗██████╔╝██║░░░██║░░░
#! ╚═════╝░░╚════╝░  ╚═╝░░╚══╝░╚════╝░░░░╚═╝░░░  ╚══════╝╚═════╝░╚═╝░░░╚═╝░░░

# Cache de XDG_*_DIR: conf.d/hyde/env.zsh llama 8 veces a `xdg-user-dir`
# (~5-8 ms cada fork) en *cada* shell, incluidos los no interactivos.
# Generamos los valores una sola vez y los sourceamos (coste ~0 ms).
# Se regenera si falta el cache o si cambia ~/.config/user-dirs.dirs.
_xdg_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/xdg-user-dirs.zsh"
_xdg_src="${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs"
if [[ ! -r $_xdg_cache || ( -r $_xdg_src && $_xdg_cache -ot $_xdg_src ) ]]; then
  if (( $+commands[xdg-user-dir] )); then
    mkdir -p "${_xdg_cache:h}"
    {
      for _xdg_k in DESKTOP DOWNLOAD TEMPLATES PUBLICSHARE DOCUMENTS MUSIC PICTURES VIDEOS; do
        _xdg_val="$(xdg-user-dir $_xdg_k)"
        print -r -- "export XDG_${_xdg_k}_DIR=\${XDG_${_xdg_k}_DIR:-${(q)_xdg_val}}"
      done
    } >| "$_xdg_cache"
  fi
fi
[[ -r $_xdg_cache ]] && source "$_xdg_cache"
unset _xdg_cache _xdg_src _xdg_k _xdg_val

# Load all custom module files // Directories are ignored
# As Directories are ignored, we can store a bunch of boilerplate script in a ``./conf.d/custom-directory``
# then we can make an entry point script: `./conf.d/custom-directory.zsh`managing all the files in that directory

for file in "${ZDOTDIR:-$HOME/.config/zsh}/conf.d/"*.zsh; do
  [ -r "$file" ] && source "$file"
done

# HyDE en modo diferido hace `chmod -r ~/.config/zsh/.zshrc` para retrasar su
# lectura. Eso deja el archivo sin permiso de lectura en shells no interactivos
# (`zsh -c ...`), que nunca ejecutan zle-line-init. Restauramos el permiso aquí;
# .zshrc tiene una guarda para no ejecutarse dos veces.
[[ -e $ZDOTDIR/.zshrc && ! -r $ZDOTDIR/.zshrc ]] && chmod +r $ZDOTDIR/.zshrc 2>/dev/null
