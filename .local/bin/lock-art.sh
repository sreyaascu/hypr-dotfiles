#!/usr/bin/env bash
ART_OUT="/tmp/hyprlock-art.jpg"
LAST_URL="/tmp/hyprlock-art.url"

url=$(playerctl metadata mpris:artUrl 2>/dev/null)
if [ -z "$url" ]; then
    rm -f "$ART_OUT" "$LAST_URL"
    exit 0
fi

if [ -f "$LAST_URL" ] && [ "$(cat "$LAST_URL")" = "$url" ] && [ -f "$ART_OUT" ]; then
    exit 0
fi

echo "$url" > "$LAST_URL"
if [[ "$url" == file://* ]]; then
    cp "${url#file://}" "$ART_OUT" 2>/dev/null
else
    curl -sL --max-time 3 "$url" -o "$ART_OUT" 2>/dev/null
fi
