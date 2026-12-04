#!/usr/bin/env bash
if hyprctl clients | grep -Eq "class: (cava-vis|music-ctrl)"; then
    pkill -f "music-hud-sync.py" 2>/dev/null || true
    hyprctl dispatch 'hl.dsp.window.close({ window = "class:^(music-ctrl)$" })' >/dev/null 2>&1 || true
    hyprctl dispatch 'hl.dsp.window.close({ window = "class:^(cava-vis)$" })' >/dev/null 2>&1 || true
    sleep 0.08
    pkill -f "music-hud.sh" 2>/dev/null || true
    pkill -f "class cava-vis" 2>/dev/null || true
    pkill -f "class music-ctrl" 2>/dev/null || true
else
    pkill -f "music-hud-sync.py" 2>/dev/null || true
    pkill -f "music-hud.sh" 2>/dev/null || true

    alacritty --class music-ctrl \
      -o window.opacity=0.72 \
      -o font.size=9 \
      -o window.padding.x=12 \
      -o window.padding.y=3 -o font.offset.y=2 -o font.offset.y=2 \
      -e /home/sreyaas/.local/bin/music-hud.sh &

    alacritty --class cava-vis \
      -o window.opacity=0.72 \
      -o font.size=4 \
      -o window.padding.x=10 \
      -o window.padding.y=2 -o font.offset.y=2 \
      -e cava &

    /home/sreyaas/.local/bin/music-hud-sync.py &
fi
