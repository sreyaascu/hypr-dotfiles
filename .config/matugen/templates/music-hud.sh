#!/usr/bin/env bash

PRI=$'\e[38;2;{{colors.primary.default.red}};{{colors.primary.default.green}};{{colors.primary.default.blue}}m'
TER=$'\e[38;2;{{colors.tertiary.default.red}};{{colors.tertiary.default.green}};{{colors.tertiary.default.blue}}m'
TXT=$'\e[38;2;{{colors.on_surface.default.red}};{{colors.on_surface.default.green}};{{colors.on_surface.default.blue}}m'
MUT=$'\e[38;2;{{colors.outline.default.red}};{{colors.outline.default.green}};{{colors.outline.default.blue}}m'
RST=$'\e[0m'

PAD_LEFT=0

cleanup() {
    printf '\e[?25h\e[?1000l\e[?1006l'
    stty echo icanon 2>/dev/null || true
}
trap cleanup EXIT INT TERM

printf '\e[?25l\e[?1000h\e[?1006h'
stty -echo -icanon time 0 min 0 2>/dev/null || true

render() {
    COLS=$(tput cols 2>/dev/null || echo 74)
    STATUS=$(playerctl status 2>/dev/null)
    if [ "$STATUS" = "Playing" ]; then
        ICON="󰐊"
    elif [ "$STATUS" = "Paused" ]; then
        ICON="󰏤"
    else
        PLAIN="󰎇  Nothing playing"
        PAD_LEFT=$(( (COLS - ${#PLAIN}) / 2 ))
        [ "$PAD_LEFT" -lt 0 ] && PAD_LEFT=0
        printf "\e[H\e[2J%*s%s%s%s" "$PAD_LEFT" "" "$MUT" "$PLAIN" "$RST"
        return
    fi

    TITLE=$(playerctl metadata xesam:title 2>/dev/null)
    ARTIST=$(playerctl metadata xesam:artist 2>/dev/null)

    MAX_META=$(( COLS - 26 ))
    [ "$MAX_META" -lt 16 ] && MAX_META=16

    if [ -n "$ARTIST" ] && [[ "$TITLE" != *"$ARTIST"* ]]; then
        META=$(printf "%s — %s" "$TITLE" "$ARTIST" | cut -c1-"$MAX_META")
    else
        META=$(printf "%s" "$TITLE" | cut -c1-"$MAX_META")
    fi

    # Visible display width: "󰒮   󰏤   󰒭   │   " (17 cols) + META length
    VIS_LEN=$(( 17 + ${#META} ))
    PAD_LEFT=$(( (COLS - VIS_LEN) / 2 ))
    [ "$PAD_LEFT" -lt 0 ] && PAD_LEFT=0

    printf "\e[H\e[2J%*s%s󰒮   %s%s%s   󰒭   %s│   %s%s%s" \
        "$PAD_LEFT" "" "$PRI" "$TER" "$ICON" "$PRI" "$MUT" "$TXT" "$META" "$RST"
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
                        rel=$(( col - PAD_LEFT ))
                        if [ "$rel" -ge 0 ] && [ "$rel" -le 3 ]; then
                            playerctl previous 2>/dev/null
                        elif [ "$rel" -ge 4 ] && [ "$rel" -le 7 ]; then
                            playerctl play-pause 2>/dev/null
                        elif [ "$rel" -ge 8 ] && [ "$rel" -le 11 ]; then
                            playerctl next 2>/dev/null
                        fi
                    fi
                    ;;
            esac
            ;;
    esac
done
