#!/usr/bin/env bash
active=$(hyprctl -j activewindow)
if [[ $(jq -r '.class' <<<"$active") == "Steam" ]]; then
    xdotool windowunmap $(xdotool getactivewindow)
    exit 0
fi

pid=$(jq -r '.pid' <<<"$active")
prop=$(jq -r '.address' <<<"$active")

# 1) graceful close: only closes that window (keeps other windows of the same app)
hyprctl dispatch 'hl.dsp.window.close({ window = "address:'"$prop"'" })'

# 2) if the window survives, force-kill it (and silence the open.sh fallback)
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
    sleep 0.1
    if ! hyprctl -j clients 2>/dev/null | jq -e --arg a "$prop" '.[] | select(.address == $a)' >/dev/null 2>&1; then
        exit 0
    fi
done

hyprctl dispatch 'hl.dsp.window.kill({ window = "address:'"$prop"'" })'
if [[ -n "$pid" && "$pid" =~ ^[0-9]+$ && "$pid" -gt 1 ]]; then
    killer=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
    for i in 1 2 3 4 5 6; do
        [[ -z "$killer" || "$killer" -le 1 ]] && break
        kcmd=$(tr '\0' ' ' < /proc/$killer/cmdline 2>/dev/null)
        if [[ "$kcmd" == *"open.sh"* ]]; then
            kill -9 "$killer" 2>/dev/null
            break
        fi
        killer=$(ps -o ppid= -p "$killer" 2>/dev/null | tr -d ' ')
    done
fi