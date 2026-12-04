#!/usr/bin/env bash

PRI=$'\e[38;2;195;193;255m'
TER=$'\e[38;2;234;185;210m'
TXT=$'\e[38;2;229;225;233m'
MUT=$'\e[38;2;146;143;154m'
RST=$'\e[0m'

cleanup() {
    printf '\e[?25h\e[?1000l\e[?1006l'
    stty echo icanon 2>/dev/null || true
}
trap cleanup EXIT INT TERM

printf '\e[?25l\e[?1000h\e[?1006h'
stty -echo -icanon time 0 min 0 2>/dev/null || true

render() {
    STATUS=$(playerctl status 2>/dev/null)
    if [ "$STATUS" = "Playing" ]; then
        ICON="󰏤"
    elif [ "$STATUS" = "Paused" ]; then
        ICON="󰐊"
    else
        printf "\r\e[2K%s󰎇  Nothing playing%s" "$MUT" "$RST"
        return
    fi

    TITLE=$(playerctl metadata xesam:title 2>/dev/null)
    ARTIST=$(playerctl metadata xesam:artist 2>/dev/null)

    if [ -n "$ARTIST" ] && [[ "$TITLE" != *"$ARTIST"* ]]; then
        META=$(printf "%s — %s" "$TITLE" "$ARTIST" | cut -c1-46)
    else
        META=$(printf "%s" "$TITLE" | cut -c1-46)
    fi

    printf "\r\e[2K%s󰒮   %s%s%s   󰒭   %s│   %s%s%s" \
        "$PRI" "$TER" "$ICON" "$PRI" "$MUT" "$TXT" "$META" "$RST"
}

while true; do
    render
    IFS= read -rsn1 -t 0.4 key
    case "$key" in
        " ") playerctl play-pause 2>/dev/null ;;
        "q"|"Q") exit 0 ;;
        $'\e')
            IFS= read -rsn2 -t 0.05 seq
            case "$seq" in
                "[D") playerctl previous 2>/dev/null ;;
                "[C") playerctl next 2>/dev/null ;;
                "[<")
                    IFS= read -rs -d 'M' mouse 2>/dev/null || true
                    btn="${mouse%%;*}"
                    rest="${mouse#*;}"
                    col="${rest%%;*}"
                    if [ "$btn" = "0" ] && [ -n "$col" ]; then
                        if [ "$col" -le 3 ]; then
                            playerctl previous 2>/dev/null
                        elif [ "$col" -le 7 ]; then
                            playerctl play-pause 2>/dev/null
                        elif [ "$col" -le 11 ]; then
                            playerctl next 2>/dev/null
                        fi
                    fi
                    ;;
            esac
            ;;
    esac
done
