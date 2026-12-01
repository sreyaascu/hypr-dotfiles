#!/usr/bin/env bash
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

notify-send -t 2000 "Wi-Fi" "Scanning networks..."

# List unique SSIDs with signal & security icons
WIFI_LIST=$(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan yes | awk -F: '
$4 != "" && !seen[$4]++ {
    icon = ($1 == "*") ? " " : " "
    lock = ($3 != "" && $3 != "--") ? " " : ""
    printf "%s%s  (%s%%)%s\n", icon, $4, $2, lock
}')

WIFI_STATE=$(nmcli -fields WIFI g | tail -n 1 | tr -d ' ')
if [ "$WIFI_STATE" = "enabled" ]; then
    TOGGLE="󰖪  Disable Wi-Fi"
else
    TOGGLE="󰖩  Enable Wi-Fi"
fi

CHOSEN=$(printf "%s\n%s" "$TOGGLE" "$WIFI_LIST" | rofi -dmenu -i -p "" -theme ~/.config/rofi/power.rasi)
[ -z "$CHOSEN" ] && exit 0

if [[ "$CHOSEN" == *"Enable Wi-Fi"* ]]; then
    nmcli radio wifi on && notify-send "Wi-Fi" "Wi-Fi enabled"
    exit 0
elif [[ "$CHOSEN" == *"Disable Wi-Fi"* ]]; then
    nmcli radio wifi off && notify-send "Wi-Fi" "Wi-Fi disabled"
    exit 0
fi

# Extract clean SSID
SSID=$(printf "%s" "$CHOSEN" | sed -E 's/^( | )//; s/  \([0-9]+%\)( )?$//')

# Connect directly if saved profile exists, otherwise prompt for password
if nmcli -g NAME connection show | grep -Fxq "$SSID"; then
    if nmcli connection up id "$SSID"; then
        notify-send "Wi-Fi Connected" "Connected to $SSID"
    else
        notify-send "Wi-Fi Error" "Failed to connect to $SSID"
    fi
else
    PASS=$(rofi -dmenu -password -p " Password" -theme ~/.config/rofi/power.rasi)
    [ -z "$PASS" ] && exit 0
    if nmcli device wifi connect "$SSID" password "$PASS"; then
        notify-send "Wi-Fi Connected" "Connected to $SSID"
    else
        notify-send "Wi-Fi Error" "Wrong password or connection failed"
    fi
fi
