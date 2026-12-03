#!/usr/bin/env bash
ART_RAW="/tmp/hyprlock-art-raw.jpg"
ART_OUT="/tmp/hyprlock-art.jpg"
LAST_URL="/tmp/hyprlock-art.url"

url=$(playerctl metadata mpris:artUrl 2>/dev/null)
if [ -z "$url" ]; then
    rm -f "$ART_RAW" "$ART_OUT" "$LAST_URL"
    exit 0
fi

if [ -f "$LAST_URL" ] && [ "$(cat "$LAST_URL")" = "$url" ] && [ -f "$ART_OUT" ]; then
    exit 0
fi

echo "$url" > "$LAST_URL"
if [[ "$url" == file://* ]]; then
    cp "${url#file://}" "$ART_RAW" 2>/dev/null
else
    curl -sL --max-time 3 "$url" -o "$ART_RAW" 2>/dev/null
fi

if command -v magick >/dev/null 2>&1; then
    magick "$ART_RAW" -gravity center -extent 1:1 "$ART_OUT" 2>/dev/null || cp "$ART_RAW" "$ART_OUT"
elif command -v convert >/dev/null 2>&1; then
    convert "$ART_RAW" -gravity center -extent 1:1 "$ART_OUT" 2>/dev/null || cp "$ART_RAW" "$ART_OUT"
elif command -v ffmpeg >/dev/null 2>&1; then
    ffmpeg -y -i "$ART_RAW" -vf "crop='min(iw,ih)':'min(iw,ih)'" -q:v 2 "$ART_OUT" >/dev/null 2>&1 || cp "$ART_RAW" "$ART_OUT"
else
    cp "$ART_RAW" "$ART_OUT"
fi
