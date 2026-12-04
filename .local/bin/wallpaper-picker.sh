#!/usr/bin/env bash
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
WALL_DIR="$HOME/Pictures/Wallpapers"

CHOICE=$(find "$WALL_DIR" -maxdepth 2 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort | while IFS= read -r img; do
    printf "%s\x00icon\x1f%s\n" "$(basename "$img")" "$img"
done | rofi -dmenu -i -p "󰸉" -theme ~/.config/rofi/wallpaper.rasi)

[ -z "$CHOICE" ] && exit 0

SELECTED=$(find "$WALL_DIR" -maxdepth 2 -type f -name "$CHOICE" -print -quit)
[ ! -f "$SELECTED" ] && exit 1

rm -f /tmp/matugen_choices.txt /tmp/matugen_menu.bin /tmp/matugen_swatch_*.png

python3 - "$SELECTED" << 'PY'
import json, subprocess, sys, struct, zlib
from concurrent.futures import ThreadPoolExecutor

img = sys.argv[1]

def make_png(hex_color, path):
    h = hex_color.lstrip('#')[:6]
    r, g, b = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    w, ht = 32, 32
    raw = b"".join(b"\x00" + bytes([r, g, b]) * w for _ in range(ht))
    def chunk(tag, data):
        return struct.pack("!I", len(data)) + tag + data + struct.pack("!I", zlib.crc32(tag + data) & 0xffffffff)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack("!IIBBBBB", w, ht, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)

def get_hex(node):
    if isinstance(node, str) and node.startswith("#") and len(node) >= 7:
        return node[:7]
    if isinstance(node, dict):
        for k in ("dark", "default", "color", "hex"):
            if k in node:
                res = get_hex(node[k])
                if res:
                    return res
    return None

candidates = [
    ("Dominant 1", 0, "scheme-tonal-spot"),
    ("Dominant 2", 1, "scheme-tonal-spot"),
    ("Dominant 3", 2, "scheme-tonal-spot"),
    ("Dominant 4", 3, "scheme-tonal-spot"),
    ("Vibrant",    0, "scheme-vibrant"),
    ("Expressive", 0, "scheme-expressive"),
    ("Rainbow",    0, "scheme-rainbow"),
]

def probe(item):
    label, idx, scheme = item
    p = subprocess.run(
        ["matugen", "image", img, "-m", "dark", "-t", scheme, "--source-color-index", str(idx), "--json", "hex", "--dry-run"],
        capture_output=True, text=True
    )
    if p.returncode != 0 or not p.stdout:
        return None
    try:
        data = json.loads(p.stdout)
        colors = data.get("colors", data)
        hex_col = get_hex(colors.get("primary"))
        return (label, idx, scheme, hex_col) if hex_col else None
    except Exception:
        return None

with ThreadPoolExecutor(max_workers=7) as ex:
    results = list(ex.map(probe, candidates))

seen = set()
count = 0
with open("/tmp/matugen_choices.txt", "w") as meta, open("/tmp/matugen_menu.bin", "wb") as menu:
    for res in results:
        if not res:
            continue
        label, idx, scheme, hex_col = res
        if hex_col not in seen:
            seen.add(hex_col)
            icon_path = f"/tmp/matugen_swatch_{count}.png"
            make_png(hex_col, icon_path)
            meta.write(f"{idx}\t{scheme}\n")
            line = f"{label}  ({hex_col})\x00icon\x1f{icon_path}\n".encode("utf-8")
            menu.write(line)
            count += 1
PY

if [ -s /tmp/matugen_menu.bin ]; then
    ROW=$(rofi -dmenu -i -p "" -format i -theme ~/.config/rofi/colors-menu.rasi < /tmp/matugen_menu.bin)
    [ -z "$ROW" ] && exit 0
    LINE_NUM=$((ROW + 1))
    META=$(sed -n "${LINE_NUM}p" /tmp/matugen_choices.txt)
    COLOR_IDX=$(printf "%s" "$META" | cut -f1)
    SCHEME=$(printf "%s" "$META" | cut -f2)
else
    COLOR_IDX=0
    SCHEME="scheme-tonal-spot"
fi

swww img "$SELECTED" \
    --transition-type wipe \
    --transition-angle 30 \
    --transition-step 90 \
    --transition-fps 144 \
    --transition-duration 0.7

matugen image "$SELECTED" -m dark -t "$SCHEME" --source-color-index "$COLOR_IDX" > /tmp/wallpaper-picker.log 2>&1

mkdir -p "$HOME/.cache"
printf "%s\n" "$SELECTED" > "$HOME/.cache/last_wallpaper"
