#!/usr/bin/env bash
if hyprctl clients | grep -q "class: cava-vis"; then
    hyprctl dispatch closewindow "class:^(cava-vis)$"
else
    alacritty --class cava-vis \
      -o window.opacity=0.68 \
      -o font.size=4 \
      -o window.padding.x=10 \
      -o window.padding.y=6 \
      -e cava &
fi
