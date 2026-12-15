<p align="center">
  <img src="./assets/icon.svg" width="128" alt="PS5 Nexus WebKit" />
</p>
<h1 align="center">PS5 Nexus WebKit</h1>
<p align="center">
  100% offline WebKit jailbreak homescreen tile (<code>NEXW00001</code>) powered by Wobkot Relapse &mdash; keeping your console disconnected and safe from accidental firmware updates.<br>
  Supports firmwares <b>3.00&ndash;13.60</b> &bull; Created by <b><a href="https://github.com/Edigax">Edigax</a></b>.
</p>

> [!WARNING]
> **Testing Disclaimer:** Please test carefully before relying on new builds on your console. Jailbreak payloads interact directly with low-level PS5 kernel and system services and may cause **system instability, unexpected reboots, or kernel panics**.

<p align="center">
  <a href="https://github.com/Edigax/PS5-Nexus-WebKit/releases/latest"><img src="https://img.shields.io/github/v/release/Edigax/PS5-Nexus-WebKit?style=flat-square&color=155DFC" alt="Latest Release" /></a>
  <a href="https://github.com/Edigax/PS5-Nexus-WebKit/actions"><img src="https://img.shields.io/github/actions/workflow/status/Edigax/PS5-Nexus-WebKit/ci.yml?style=flat-square" alt="Build Status" /></a>
</p>

<p align="center">
  <b>UI/UX Flow Preview (WebKit Installer &rarr; Relapse &rarr; Offline Manager)</b><br>
  <img src="./.github/media/preview.gif" width="760" alt="PS5 Nexus WebKit to Offline Manager Flow Preview" />
</p>

## Why PS5 Nexus WebKit?

**PS5 Nexus WebKit** keeps WebKit jailbreaking 100% offline after one-time installation so your PS5 never needs external internet access:

- **100% offline after setup.** Caches everything inside the PS5 browser via AppCache and installs the **PS5 Nexus WebKit** homescreen tile (`NEXW00001`, local port `18183`), keeping your console completely disconnected and safe from accidental Sony updates.
- **Flat low-memory UI.** Eliminates heavy shadows, blur filters, and gradients so WebKit keeps maximum exploit memory headroom.
- **Wobkot Relapse + `elfldr v0.28-8e1af35`.** Covers PS5 firmwares `3.00–13.60` without legacy bloat.
- **Virtually instantaneous launch.** Near-instant handoff from exploit completion to [**PS5 Nexus Loader**](https://github.com/Edigax/PS5-Nexus-Loader) and offline [**PS5 Nexus Manager**](https://github.com/Edigax/PS5-Nexus-Manager) with zero post-jailbreak delay.

---

## Setup Instructions

### Already jailbroken? Just load the installer ELF

1. Download `ps5-nexus-webkit-v1.0.1.elf` from [Releases](https://github.com/Edigax/PS5-Nexus-WebKit/releases/latest).
2. Send it to your PS5 with `elfldr` (port `9021`) or launch it from **PS5 Nexus Manager**.
3. Wait for AppCache caching + homescreen tile installation to finish.
4. **Reboot once**, then launch **PS5 Nexus WebKit** from your homescreen.

### Not jailbroken yet?

1. Download **`ps5-nexus-webkit-host-v1.0.1.exe`** (Windows) or **`ps5-nexus-webkit-host-v1.0.1.py`** (macOS/Linux) from [Releases](https://github.com/Edigax/PS5-Nexus-WebKit/releases/latest) and run it (`sudo python3 ps5-nexus-webkit-host-v1.0.1.py` on macOS/Linux).
2. Set your PS5 primary DNS to your PC/Mac IP address.
3. Open **Settings &rarr; User's Guide** to run the local setup host and install the homescreen tile.
   - **Note:** Depending on firmware timing, User's Guide may take a couple of tries &mdash; press **&triangle; Reload**, or reboot the PS5 cleanly and retry.
4. Once installed, **reboot once**, disconnect the console from the internet / clear DNS, and launch **PS5 Nexus WebKit** completely offline from your homescreen.

---

## How to Use

### Option 1: PS5 Nexus Manager (Zero Config)

If no `autoload.txt` config is present, **PS5 Nexus WebKit** runs **PS5 Nexus Loader**, which opens the 100% offline [**PS5 Nexus Manager**](https://github.com/Edigax/PS5-Nexus-Manager) (`http://<ps5-ip>:8085`) for launching local USB and `/data/nexusmgr` payloads.

### Option 2: Manual Config (`autoload.txt`)

- Create `/nexus_autoloader` on a USB drive root (highest priority) or `/data/nexus_autoloader/` internally (or extract `ps5-nexus-mirrors-pack-v1.0.0.zip` downloaded offline from [**PS5 Nexus Mirrors**](https://github.com/Edigax/PS5-Nexus-Mirrors/releases/latest)).
- List one `.elf` / `.bin` filename per line in `autoload.txt` (use `!1000` for a 1000 ms delay between payloads).

---

## Screenshots

| **Offline Tile Installer** *(AppCache &amp; Homescreen App Setup)* | **Homescreen App Launcher** *(WebKit &rarr; Relapse &rarr; Loader)* |
| :---: | :---: |
| <img src="./.github/media/installer.png" alt="PS5 Nexus WebKit Installer Screen" /> | <img src="./.github/media/launcher.png" alt="PS5 Nexus WebKit Launcher Screen" /> |

---

## PS5 Nexus Ecosystem

| Project | Role | Supported FW | Latest Release |
| :--- | :--- | :--- | :--- |
| **[PS5-Nexus](https://github.com/Edigax/PS5-Nexus)** | Central hub &amp; 100% offline setup guides | `3.00 – 13.60` | [Releases](https://github.com/Edigax/PS5-Nexus/releases/latest) |
| **[PS5-Nexus-Y2JB](https://github.com/Edigax/PS5-Nexus-Y2JB)** | Offline YouTube (`download0.dat` &amp; `y2jb_update.zip`) entrypoint | `4.03 – 13.60` | [Releases](https://github.com/Edigax/PS5-Nexus-Y2JB/releases/latest) |
| **[PS5-Nexus-Loader](https://github.com/Edigax/PS5-Nexus-Loader)** | Unified native ELF autoloader + embedded offline Manager fallback | `All` | [Releases](https://github.com/Edigax/PS5-Nexus-Loader/releases/latest) |
| **[PS5-Nexus-Manager](https://github.com/Edigax/PS5-Nexus-Manager)** | Standalone 100% offline payload manager (`NEXM00001`, port `8085`) | `All` | [Releases](https://github.com/Edigax/PS5-Nexus-Manager/releases/latest) |
| **[PS5-Nexus-Mirrors](https://github.com/Edigax/PS5-Nexus-Mirrors)** | Curated offline payload download catalog &amp; `ps5-nexus-mirrors-pack-v1.0.0.zip` | `All` | [Releases](https://github.com/Edigax/PS5-Nexus-Mirrors/releases/latest) |

---

## For Developers

Requires `ps5-payload-sdk` (`PS5_PAYLOAD_SDK`), static `libmicrohttpd`, Python 3, Make, and `xxd`:

```bash
./tools/download_deps.sh
./build_release.sh
make test
```

---

## Credits

Code references and foundational tooling used by this project:

- **[ufm42](https://github.com/ufm42)** &mdash; [Wobkot](https://github.com/ufm42/wobkot) userland, ROP &amp; Relapse exploit base
- **[itsPLK](https://github.com/itsPLK)** &mdash; [ps5-webkit-autoloader](https://github.com/itsPLK/ps5-webkit-autoloader), [ps5-webkit-remote-loader](https://github.com/itsPLK/ps5-webkit-remote-loader), and [ps5-elfldr](https://github.com/itsPLK/ps5-elfldr) upstream architecture &amp; hardened ELF loader
- **[john-tornblom](https://github.com/john-tornblom)** &mdash; [ps5-payload-sdk](https://github.com/ps5-payload-dev/sdk) toolchain
- **[Edigax](https://github.com/Edigax)** &mdash; **PS5 Nexus WebKit** flat UI/UX design, custom icon &amp; release pipeline

---

## Disclaimer

This tool is provided as-is for research and educational use only. Use at your own risk.

## License

Licensed under the **GNU General Public License v3.0** &mdash; see [LICENSE](./LICENSE).
