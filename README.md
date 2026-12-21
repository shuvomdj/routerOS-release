# routerOS-release

One-command install and update of **RouterOS**, a web interface for OpenWrt 25.12 routers,
with hotspot billing, WireGuard VPN, policy routing and backup internet.

## Install or update

1. Open a terminal (Windows: Command Prompt or PowerShell).
2. Log in to the router:

   ```
   ssh root@192.168.1.1
   ```

3. Run:

   ```
   wget -qO- https://raw.githubusercontent.com/shuvomdj/routerOS-release/main/setup.sh | sh
   ```

4. When you see `>> RouterOS installed`, open `http://192.168.1.1/` and press **Ctrl+F5**.

Running the same command again updates to the latest version. Your RouterOS settings
(hotspot packages, payment numbers and so on) are kept.

## Requirements

- OpenWrt 25.12 (tested on 25.12.6, Buffalo WSR-2533DHP2, mediatek/mt7622)
- Internet on the router

## What it does

- Downloads `routeros-router.tar.gz` and checks its SHA-256 checksum. If the check fails, nothing is changed.
- Unpacks it, keeps your existing RouterOS settings, and installs any missing official OpenWrt packages.
- Your OpenWrt firmware is not replaced. LuCI stays at `http://192.168.1.1/cgi-bin/luci/`.

## Files

| File | Purpose |
|---|---|
| `setup.sh` | The installer that runs on the router |
| `routeros-router.tar.gz` | The RouterOS package |
| `routeros-router.tar.gz.sha256` | Checksum of the package |
