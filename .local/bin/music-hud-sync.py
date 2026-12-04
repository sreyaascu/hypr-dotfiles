#!/usr/bin/env python3
import os, socket, json, time, sys

sig = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
rt = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
ctrl_sock = f"{rt}/hypr/{sig}/.socket.sock"

def hypr_cmd(cmd):
    try:
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
            s.connect(ctrl_sock)
            s.sendall(cmd.encode())
            chunks = []
            while True:
                data = s.recv(4096)
                if not data:
                    break
                chunks.append(data)
            return b"".join(chunks).decode(errors="ignore")
    except Exception:
        return ""

def get_clients():
    raw = hypr_cmd("j/clients")
    return json.loads(raw) if raw else []

def move_win(addr, x, y):
    hypr_cmd(f'dispatch hl.dsp.window.move({{ x = {x}, y = {y}, window = "address:{addr}" }})')

def move_ws(addr, ws):
    hypr_cmd(f'dispatch hl.dsp.window.move({{ workspace = {ws}, silent = true, window = "address:{addr}" }})')

for _ in range(40):
    clients = get_clients()
    if any(c.get("class") == "cava-vis" for c in clients) and any(c.get("class") == "music-ctrl" for c in clients):
        break
    time.sleep(0.05)

last_cava = None
last_ctrl = None

while True:
    clients = get_clients()
    cava = next((c for c in clients if c.get("class") == "cava-vis"), None)
    ctrl = next((c for c in clients if c.get("class") == "music-ctrl"), None)
    if not cava or not ctrl:
        sys.exit(0)

    cx, cy = cava["at"]
    cws = cava["workspace"]["id"]
    mx, my = ctrl["at"]
    mws = ctrl["workspace"]["id"]

    if last_cava is None:
        last_cava = (cx, cy, cws)
        last_ctrl = (mx, my, mws)
        time.sleep(0.016)
        continue

    cava_moved = (cx, cy, cws) != last_cava
    ctrl_moved = (mx, my, mws) != last_ctrl

    if cava_moved and not ctrl_moved:
        tx, ty, tws = cx, cy - 47, cws
        if mws != tws:
            move_ws(ctrl["address"], tws)
        move_win(ctrl["address"], tx, ty)
        last_cava = (cx, cy, cws)
        last_ctrl = (tx, ty, tws)
    elif ctrl_moved and not cava_moved:
        tx, ty, tws = mx, my + 47, mws
        if cws != tws:
            move_ws(cava["address"], tws)
        move_win(cava["address"], tx, ty)
        last_ctrl = (mx, my, mws)
        last_cava = (tx, ty, tws)

    time.sleep(0.016)
