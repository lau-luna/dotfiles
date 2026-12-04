#  Startup 
# Commands to execute on startup (before the prompt is shown)
# Check if the interactive shell option is set
if [[ $- == *i* ]]; then
    # This is a good place to load graphic/ascii art, display system information, etc.
    if command -v pokego >/dev/null; then
        pokego --no-title -r 1,3,6
    elif command -v pokemon-colorscripts >/dev/null; then
        pokemon-colorscripts --no-title -r 1,3,6
    elif command -v fastfetch >/dev/null; then
        if do_render "image"; then
            # fastfetch --logo-type kitty
        fi
    fi
fi

#   Overrides 
# HYDE_ZSH_NO_PLUGINS=1 # Set to 1 to disable loading of oh-my-zsh plugins, useful if you want to use your zsh plugins system 
# unset HYDE_ZSH_PROMPT # Uncomment to unset/disable loading of prompts from HyDE and let you load your own prompts
# HyDE compara la fecha de ~/.config/zsh/.zcompdump con este valor (en horas).
# zsh no reescribe el dump solo porque sea viejo, así que al pasar las 24 h
# HyDE quedaba corriendo SIEMPRE un compinit completo (con compaudit, ~60 ms).
# Con un valor enorme usa siempre `compinit -C`, que es lo que ya hace
# oh-my-zsh después (él sí mantiene su propio dump al día). Resultado: arranque
# rápido y las completions nuevas las sigue detectando oh-my-zsh.
HYDE_ZSH_COMPINIT_CHECK=876000 # ~100 años -> siempre `compinit -C`
ZSH_DISABLE_COMPFIX=true       # Evita que oh-my-zsh recorra el fpath en cada shell (~40 ms)

# Carga oh-my-zsh/plugins después de mostrar el prompt. El prompt aparece
# ~150 ms antes; el primer comando paga ese coste una sola vez.
HYDE_ZSH_OMZ_DEFER=1

if [[ ${HYDE_ZSH_NO_PLUGINS} != "1" ]]; then
    #  OMZ Plugins 
    # manually add your oh-my-zsh plugins here
    plugins=()
fi
