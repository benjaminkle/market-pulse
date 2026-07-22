"""
Auto-clicker for MU Online (mobile) via BlueStacks + ADB.

Reads tap sequences from MangoF_buff_click.txt (same folder as this script) and
plays them back with `adb shell input tap`. The config file is re-read on every
run, so editing it (adding/reordering positions, adding new groups) takes effect
immediately without touching this script.

Usage:
    python mu_auto.py                      # list available groups
    python mu_auto.py Buff                 # run the "Buff" group, 1s between taps
    python mu_auto.py Buff --interval 0.5   # run with a custom interval (seconds)
    python mu_auto.py "Create team"
"""

import argparse
import re
import subprocess
import sys
import time
from pathlib import Path

CONFIG_FILE = Path(__file__).with_name("MangoF_buff_click.txt")
DEFAULT_INTERVAL = 1.0


def parse_config(path: Path):
    text = path.read_text(encoding="utf-8")
    lines = text.splitlines()

    settings = {}
    groups = {}
    current_group = None

    for raw_line in lines:
        line = raw_line.strip()
        if not line or line in ("{", "}"):
            continue

        kv = re.match(r"\{(\w+):\s*'([^']*)'\},?", line)
        if kv:
            settings[kv.group(1)] = kv.group(2)
            continue

        if line.startswith("#"):
            current_group = line[1:].strip()
            groups[current_group] = []
            continue

        point = re.match(r"(\d+)\s+(\d+)", line)
        if point and current_group is not None:
            x, y = int(point.group(1)), int(point.group(2))
            comment = ""
            comment_match = re.search(r"//\s*(.*)", line)
            if comment_match:
                comment = comment_match.group(1).strip()
            groups[current_group].append((x, y, comment))

    return settings, groups


def resolve_adb(settings):
    sdk_path = Path(settings["SDK_PLATFORM_TOOLS_PATH"])
    adb_exe = sdk_path / "adb.exe"
    if not adb_exe.exists():
        sys.exit(f"adb.exe not found at {adb_exe}")

    device_match = re.search(r"connect\s+(\S+)", settings["ADB_CONNECT"])
    if not device_match:
        sys.exit("Could not parse device address from ADB_CONNECT")
    device = device_match.group(1)

    return adb_exe, device


def connect(adb_exe: Path, device: str):
    result = subprocess.run(
        [str(adb_exe), "connect", device],
        capture_output=True, text=True
    )
    print(result.stdout.strip() or result.stderr.strip())


def tap(adb_exe: Path, device: str, x: int, y: int):
    subprocess.run(
        [str(adb_exe), "-s", device, "shell", "input", "tap", str(x), str(y)],
        check=True
    )


def run_group(adb_exe: Path, device: str, group_name: str, points, interval: float):
    print(f"Running '{group_name}' ({len(points)} taps, {interval}s interval)")
    for i, (x, y, comment) in enumerate(points):
        label = f" // {comment}" if comment else ""
        print(f"  tap {x} {y}{label}")
        tap(adb_exe, device, x, y)
        if i < len(points) - 1:
            time.sleep(interval)


def main():
    parser = argparse.ArgumentParser(description="MU Online auto-clicker via ADB")
    parser.add_argument("group", nargs="?", help="Group name to run (e.g. Buff)")
    parser.add_argument(
        "--interval", type=float, default=DEFAULT_INTERVAL,
        help=f"Seconds to wait between taps (default: {DEFAULT_INTERVAL})"
    )
    args = parser.parse_args()

    settings, groups = parse_config(CONFIG_FILE)
    adb_exe, device = resolve_adb(settings)

    if not args.group:
        print("Available groups:")
        for name, points in groups.items():
            print(f"  {name} ({len(points)} taps)")
        return

    if args.group not in groups:
        sys.exit(f"Unknown group '{args.group}'. Run with no arguments to list groups.")

    connect(adb_exe, device)
    run_group(adb_exe, device, args.group, groups[args.group], args.interval)


if __name__ == "__main__":
    main()
