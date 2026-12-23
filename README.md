# routerOS-release

One-command install and update of **RouterOS**, a web interface for OpenWrt 25.12 routers,
with hotspot billing, WireGuard VPN, policy routing and backup internet.

![RouterOS dashboard](screenshots/dashboard.png)

[Install](#install-or-update) · [Android app](#mfs-verify-android-app) · [Screenshots](#screenshots) · [Supported routers](#supported-routers) · [Uninstall](#uninstall)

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

**New: automatic payment approval.** Hotspot Billing can check bKash / Nagad / Rocket TrxIDs by itself.
The [MFS Verify Android app](#mfs-verify-android-app) on the phone that gets the payment SMS reports each payment straight
to the router, so no payment server or domain is needed. It is off until you turn it on in
**Hotspot Billing → Settings**. Without it, you approve payments by hand as before.

## MFS Verify Android app

**[Download MFS Verify 1.7 (mfs-verify.apk)](https://github.com/shuvomdj/routerOS-release/raw/main/mfs-verify.apk)**, for Android 7 or newer.
This is a phone app. Do not upload it to the router.

1. Install or update RouterOS on the router first (see above).
2. On the phone that gets the bKash / Nagad / Rocket payment SMS, open the download link and install the app.
   The same download button is in **Hotspot Billing → Settings** on the router.
   Android asks you to allow installing from your browser.
3. In the app, open the menu > **Permission**. Allow SMS and, if you want, notifications, and turn off battery limits.
   If **Allow** is greyed out, tap **Open app info**, then the three dots, then **Allow restricted settings**.
4. Connect the phone to your **main Wi-Fi** (not the hotspot) and open `http://192.168.1.1/` in its browser. In
   **Hotspot Billing → Settings**, turn on **Approve payments automatically** and press **Save settings**.
5. On the same page, tap **Set up MFS Verify on this phone**, then **Save** in the app.

Keep **High Security** on in the app's Setting page. **Deep Scan** is for testing only: with it on, anyone who can send
the phone a message can fake a payment. The **Test** page also gives real internet access, so keep a screen lock on the phone.

The app reads payment messages on the phone and sends only the amount, TrxID, sender number and time, to your own router.
To update, install the new version over the old one.

## Screenshots

Taken in demo mode: all names, numbers and TrxIDs are examples.

**Hotspot Billing: automatic approval and approved customers**

<p>
  <img src="screenshots/hotspot-settings.png" width="49%" alt="Hotspot settings">
  <img src="screenshots/hotspot-approved.png" width="49%" alt="Approved customers">
</p>

**Customer page and the MFS Verify app**

<p>
  <img src="screenshots/portal.png" width="24%" alt="Buy a package">
  <img src="screenshots/portal-active.png" width="24%" alt="Internet is on">
  <img src="screenshots/app-history.png" width="24%" alt="App: History">
  <img src="screenshots/app-setting.png" width="24%" alt="App: Setting">
</p>

## Uninstall

Log in with `ssh root@192.168.1.1` and run:

```
wget -qO- https://raw.githubusercontent.com/shuvomdj/routerOS-release/main/uninstall.sh | sh
```

This removes RouterOS and its settings, whether it was installed with `setup.sh` or the `.apk`.
LuCI stays at `http://192.168.1.1/`; your internet, Wi-Fi and password settings are not touched.

## Install with the .apk package (LuCI, no SSH)

`routeros-ui.apk` is RouterOS as an OpenWrt package. It does not include automatic payment approval yet;
use the one-command install above for that. It works on any router with
OpenWrt 25.12 or newer. Everything is done in the browser at `http://192.168.1.1/`; the
router needs internet.

**First time (two uploads):**

1. Download [`routeros-key.tar.gz`](https://github.com/shuvomdj/routerOS-release/raw/main/routeros-key.tar.gz)
   and [`routeros-ui.apk`](https://github.com/shuvomdj/routerOS-release/raw/main/routeros-ui.apk).
2. In LuCI go to **System → Backup / Flash Firmware → Restore backup → Upload archive…**,
   choose `routeros-key.tar.gz` and press **Upload**. The list shows a single file,
   `etc/apk/keys/routeros.pem`. Press **Continue**. This only adds the RouterOS key so
   OpenWrt trusts the package; your settings are not changed. The router restarts (about 1–2 minutes).
3. Log in to LuCI again, go to **System → Software → Upload Package…**, choose
   `routeros-ui.apk` and press **Install**.
4. Open `http://192.168.1.1/` and press **Ctrl+F5**.

Without step 2, LuCI stops with `UNTRUSTED signature` and nothing is installed.

**Updates:** System → Software → Upload Package… → choose the new `routeros-ui.apk` → **Install**.
Your RouterOS settings are kept.

**Remove:** LuCI **System → Software → Installed → routeros-ui → Remove**, or the uninstall command above.

**With SSH instead of step 2–3:**

```
wget -O /etc/apk/keys/routeros.pem https://raw.githubusercontent.com/shuvomdj/routerOS-release/main/routeros.pem
wget -O /tmp/routeros-ui.apk https://raw.githubusercontent.com/shuvomdj/routerOS-release/main/routeros-ui.apk
apk add /tmp/routeros-ui.apk
```

## Supported routers

RouterOS runs on any router with **official OpenWrt 25.12** and enough memory and storage.
It is fully tested on the Buffalo WSR-2533DHP2 (mediatek/mt7622). The routers below have an
official OpenWrt 25.12.6 build; flash sizes are from the OpenWrt source.

| Router | OpenWrt 25.12 target | Flash | RouterOS |
|---|---|---|---|
| Buffalo WSR-2533DHP2 | mediatek/mt7622 | 128 MB NAND | ✅ Tested |
| Imou HX21 | mediatek/filogic | 128 MB NAND | ✅ Very good |
| Cudy WR3000 V1 | mediatek/filogic | 16 MB | ✅ Very good |
| Cudy WR3000S V1 | mediatek/filogic | NAND | ✅ Very good |
| Mercusys MR80X V3 | mediatek/filogic | NAND | ✅ Very good |
| Cudy M1800 V1 | ramips/mt7621 | 16 MB | ✅ Good |
| TP-Link Archer AX23 V1 | ramips/mt7621 | 16 MB | ✅ Good |
| Cudy WR1300 V3 | ramips/mt7621 | 16 MB | ✅ Good |
| TP-Link Archer C6 V3 | ramips/mt7621 | 16 MB | ✅ Good |
| TP-Link Archer A6 V3 | ramips/mt7621 | 16 MB | ✅ Good |
| Xiaomi Mi Router 4A Gigabit Edition V1, V2 | ramips/mt7621 | 16 MB | ✅ Good |
| Ruijie RG-EW1200G PRO v1.1 | ramips/mt7621 | 16 MB | ✅ Good |
| TP-Link Archer A7 V5 | ath79/generic | 16 MB | ✅ Good |
| TP-Link Archer A9 V6 | ath79/generic | 16 MB | ✅ Good |
| TP-Link Archer C6 V2 (US) / Archer A6 V2 (US/TW) | ath79/generic | 16 MB | ✅ Good |
| TP-Link Archer C6 V2 (EU/RU/JP) | ath79/generic | 8 MB | ⚠️ Not recommended: too little space for the extra packages |
| Cudy WR1300 V4 | — | — | ❌ No official OpenWrt 25.12 build |

- **Very good:** newer MediaTek routers with plenty of memory and storage, best for hotspot billing with many users plus WireGuard.
- **Archer AX23 V1.2 and Archer C6 V3.20:** OpenWrt has no separate build for these revisions. Check OpenWrt's device page for your exact label before flashing.
- **LED Settings** fills in the Buffalo's LEDs automatically. On other routers, check the LED choices once and press Save.

To use one of these routers, first flash **official OpenWrt 25.12** for that exact model and revision, then install RouterOS. The router needs internet during the install.

## What it does

- Downloads `routeros-router.tar.gz` and checks its SHA-256 checksum. If the check fails, nothing is changed.
- Unpacks it, keeps your existing RouterOS settings, and installs any missing official OpenWrt packages.
- Your OpenWrt firmware is not replaced. LuCI stays at `http://192.168.1.1/cgi-bin/luci/`.

## Files

| File | Purpose |
|---|---|
| `setup.sh` | The installer that runs on the router |
| `uninstall.sh` | The uninstaller that runs on the router |
| `routeros-router.tar.gz` | The RouterOS package |
| `routeros-router.tar.gz.sha256` | Checksum of the package |
| `mfs-verify.apk` | MFS Verify, the Android phone app for automatic payment approval |
| `mfs-verify.apk.sha256` | Checksum of the phone app |
| `routeros-ui.apk` | RouterOS as an OpenWrt 25.12 package (LuCI upload or `apk add`) |
| `routeros-ui.apk.sha256` | Checksum of the .apk |
| `routeros.pem` | Public key that lets OpenWrt trust `routeros-ui.apk` |
| `routeros-key.tar.gz` | The same key, for adding it in LuCI (Restore backup) without SSH |
| `screenshots/` | Pictures used on this page |
