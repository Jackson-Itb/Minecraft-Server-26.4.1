# Minecraft Fabric Server (26.4.1)

Clean shell for a Fabric server with improved scripts and a Modrinth-based mod updater.

## Setup
1. Place your Fabric launcher jar (from fabricmc.net for MC 26.4.1 + loader 0.20.1) in `Minecraft-Server/` and name it `server.jar`.
2. Edit `Minecraft-Server/start.sh` and set `MEMORY` to your desired heap (default 4G).
3. Add mods to `Minecraft-Server/mods.json` (see below).
4. Run `python3 Minecraft-Server/update-mods.py` to download the latest compatible versions.
5. Start with `./start.sh` or via systemd.

## Adding mods
Edit `Minecraft-Server/mods.json` and add entries like:
```json
{
  "slug": "your-mod-slug",
  "comment": "Optional note"
}
```
The slug is the Modrinth project ID (from the URL, e.g. `fabric-api`).

Then re-run the updater.

## Systemd
Copy `minecraft.service` to `/etc/systemd/system/`, adjust `User`, `WorkingDirectory`, and `ExecStart`, then:
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now minecraft
```

## Notes
- Server must be stopped before running the updater.
- Backups of replaced jars go into `mods-backup/`.
- Java 25 is required for 26.4.1.
