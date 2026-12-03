#!/usr/bin/env bash
trap '' HUP WINCH
printf "\033[?25l\033[?1000h"
trap 'printf "\033[?25h\033[?1000l"; exit 0' EXIT INT TERM

while true; do
    status=$(playerctl status 2>/dev/null || true)
    [ "$status" = "Playing" ] && icon="󰏤" || icon="󰐊"
    title=$(playerctl metadata xesam:title 2>/dev/null | cut -c1-32 || true)
    [ -z "$title" ] && title="Nothing playing"

    vis_len=$((15 + ${#title}))
    cols=$(tput cols 2>/dev/null || echo 68)
    [[ "$cols" =~ ^[0-9]+$ ]] && [ "$cols" -gt 0 ] || cols=68
    pad=$(( (cols - vis_len) / 2 ))
    [ "$pad" -lt 1 ] && pad=1

    printf "\r\033[2K%*s\033[38;2;200;191;255m󰒮   \033[1;38;2;236;184;206m%s\033[22;38;2;200;191;255m   󰒭  \033[38;2;147;143;153m│  \033[38;2;230;225;233m%s\033[0m" \
        "$pad" "" "$icon" "$title"

    if IFS= read -rsn1 -t 0.4 ch 2>/dev/null; then
        if [[ "$ch" == $'\033' ]]; then
            IFS= read -rsn2 -t 0.05 seq 2>/dev/null || true
            if [[ "$seq" == "[M" ]]; then
                LC_ALL=C IFS= read -rsn3 -t 0.05 pkt 2>/dev/null || true
                if [ "${#pkt}" -ge 3 ]; then
                    btn=$(( $(printf '%d' "'${pkt:0:1}") - 32 ))
                    x=$(( $(printf '%d' "'${pkt:1:1}") - 32 ))
                    case "$btn" in
                        0)
                           if [ "$x" -le $((pad + 3)) ]; then
                               playerctl previous 2>/dev/null || true
                           elif [ "$x" -ge $((pad + 7)) ] && [ "$x" -le $((pad + 11)) ]; then
                               playerctl next 2>/dev/null || true
                           else
                               playerctl play-pause 2>/dev/null || true
                           fi
                           ;;
                        2) playerctl next 2>/dev/null || true ;;
                        64) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ 2>/dev/null || true ;;
                        65) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- 2>/dev/null || true ;;
                    esac
                fi
            elif [[ "$seq" == "[D" ]]; then
                playerctl previous 2>/dev/null || true
            elif [[ "$seq" == "[C" ]]; then
                playerctl next 2>/dev/null || true
            fi
        elif [[ "$ch" == " " ]]; then
            playerctl play-pause 2>/dev/null || true
        elif [[ "$ch" == "n" ]]; then
            playerctl next 2>/dev/null || true
        elif [[ "$ch" == "p" ]]; then
            playerctl previous 2>/dev/null || true
        fi
    fi
done
