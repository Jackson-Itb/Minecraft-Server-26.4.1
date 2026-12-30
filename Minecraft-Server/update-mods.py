#!/usr/bin/env python3
"""
Simple Modrinth-based mod updater for Fabric servers.
Reads mods.json, downloads latest compatible versions into mods/.
Backs up existing jars. Run when server is stopped.

Usage:
  python3 update-mods.py
  # or with custom path
  python3 update-mods.py --mods-dir ./mods --config ./mods.json
"""

import json
import os
import shutil
import sys
import urllib.request
import urllib.parse
from pathlib import Path
from datetime import datetime

MODRINTH_API = "https://api.modrinth.com/v2"

def load_config(path="mods.json"):
    with open(path) as f:
        return json.load(f)

def get_latest_version(slug, mc_version, loader="fabric"):
    url = f"{MODRINTH_API}/project/{slug}/version?loaders=[\"{loader}\"]&game_versions=[\"{mc_version}\"]"
    try:
        with urllib.request.urlopen(url) as resp:
            versions = json.loads(resp.read().decode())
        if not versions:
            return None
        # Prefer release, then newest
        releases = [v for v in versions if v.get("version_type") == "release"]
        return (releases or versions)[0]
    except Exception as e:
        print(f"  Error fetching {slug}: {e}")
        return None

def download_file(url, dest):
    print(f"  Downloading {dest.name}...")
    urllib.request.urlretrieve(url, dest)

def main():
    config_path = "mods.json"
    mods_dir = Path("mods")
    backup_dir = Path("mods-backup") / datetime.now().strftime("%Y%m%d-%H%M%S")

    if len(sys.argv) > 1 and sys.argv[1] == "--help":
        print(__doc__)
        return

    if not Path(config_path).exists():
        print(f"Config not found: {config_path}")
        sys.exit(1)

    config = load_config(config_path)
    mc_version = config.get("minecraft_version", "26.4.1")
    loader = config.get("loader", "fabric")
    mods = config.get("mods", [])

    print(f"Updating mods for Minecraft {mc_version} + {loader}")
    print(f"Mods dir: {mods_dir.absolute()}")

    if not mods:
        print("No mods listed in mods.json. Add some and re-run.")
        return

    mods_dir.mkdir(exist_ok=True)
    backup_dir.mkdir(parents=True, exist_ok=True)

    for mod in mods:
        slug = mod.get("slug")
        if not slug:
            continue
        print(f"\nProcessing {slug}...")
        version = get_latest_version(slug, mc_version, loader)
        if not version:
            print(f"  No compatible version found for {slug}")
            continue

        files = version.get("files", [])
        primary = next((f for f in files if f.get("primary")), files[0] if files else None)
        if not primary:
            print(f"  No downloadable file for {slug}")
            continue

        filename = primary["filename"]
        dest = mods_dir / filename

        # Backup existing if present
        existing = list(mods_dir.glob(f"*{slug}*")) + list(mods_dir.glob(f"{filename}*"))
        for old in existing:
            if old.is_file() and old != dest:
                print(f"  Backing up {old.name}")
                shutil.copy2(old, backup_dir / old.name)
                old.unlink()

        if dest.exists():
            print(f"  {filename} already up to date")
            continue

        download_file(primary["url"], dest)
        print(f"  Installed {filename}")

    print(f"\nDone. Backups in {backup_dir}")
    print("Restart the server to load any new mods.")

if __name__ == "__main__":
    main()
