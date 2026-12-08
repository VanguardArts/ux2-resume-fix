# ux2-resume-fix

Fix crackling, slowed-down audio on USB audio interfaces (like the **Line 6
POD Studio UX2**) after your laptop sleeps and wakes.

After a suspend/resume, the kernel's USB-audio driver fails to re-sync the
device's internal sample-rate clock, so playback comes back slow and distorted.
The only manual fix is to unplug and replug the device. **ux2-resume-fix does
that automatically on every wake** — it re-enumerates the device on the USB bus
and restarts PipeWire so your running apps reconnect cleanly.

![license](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)
![platform](https://img.shields.io/badge/platform-Linux-orange.svg)

## Screenshots

It's a command-line tool. `ux2-resume-fix --help` and `ux2-resume-fix status`:

<p align="center">
  <img src="screenshots/help.png" alt="ux2-resume-fix --help" width="78%">
  <img src="screenshots/status.png" alt="ux2-resume-fix status" width="78%">
</p>

## The problem it solves

Some USB audio interfaces (notably Line 6 TonePort/POD Studio devices, driven by
the `snd_usb_line6` kernel module) don't recover correctly from a full system
suspend/resume:

1. You plug in the device — audio works perfectly.
2. You close the lid (or suspend) and wake the machine.
3. Playback is now **slow, crackly, and distorted**.
4. You have to unplug/replug the USB cable (and sometimes restart the app) to
   recover.

The root cause is a **sample-rate clock desync** — the device's internal clock
comes back running at a different rate than the stream PipeWire is feeding it.
Replugging forces a full USB re-enumeration and ALSA re-init, which re-syncs
everything.

## What it does

On resume it runs a small [systemd system-sleep](https://www.freedesktop.org/software/systemd/man/systemd-sleep.html)
hook that, in order:

1. **Re-enumerates** the configured device (the scripted equivalent of
   unplug/replug), found by USB vendor/product ID.
2. **Waits** a beat for the re-initialized ALSA card to come back.
3. **Restarts** each logged-in user's `pipewire` + `pipewire-pulse` +
   `wireplumber`, so already-open apps (Firefox, media players, …) drop their
   stale stream and reconnect to the fresh device automatically.

No unplugging, no app restarts.

## Supported formats

| Distro family               | Format     |
| --------------------------- | ---------- |
| Debian / Ubuntu / Mint      | `.deb`     |
| Fedora                      | `.rpm`     |
| RHEL / Rocky / Alma         | `.rpm`     |
| openSUSE Leap / Tumbleweed  | `.rpm`     |
| Arch / Manjaro / Endeavour  | `PKGBUILD` |
| NixOS / Nix                 | flake      |
| Any Linux                   | `install.sh` portable installer |

Prebuilt `.deb` and `.rpm` artifacts are on the
[releases](https://github.com/VanguardArts/ux2-resume-fix/releases) page.

> **Why no Flatpak/AppImage:** this is a system-level utility that installs a
> hook into `/usr/lib/systemd/system-sleep/`, which requires root and writes
> outside any user home. Flatpak and AppImage are sandboxed single-binary
> formats that cannot do that, so they're intentionally omitted.

## Install

### Debian / Ubuntu

```bash
sudo apt install ./ux2-resume-fix_1.0.0_all.deb
```

### Fedora / RHEL / Rocky / Alma

```bash
sudo dnf install ./ux2-resume-fix-1.0.0-1.noarch.rpm
```

### openSUSE

```bash
sudo zypper install ./ux2-resume-fix-1.0.0-1.noarch.rpm
```

### Arch Linux

```bash
cd arch && makepkg -si
```

### NixOS / Nix

```bash
nix run github:VanguardArts/ux2-resume-fix
# or, on a mutable (non-atomic) system, after installing:  sudo ux2-resume-fix install
```

### Portable installer (any distro)

```bash
./install.sh            # installs the CLI to ~/.local, then installs the hook (asks for sudo)
```

Override with `PREFIX=/usr/local ./install.sh`.

## Usage

The hook runs automatically once installed. You can also use the CLI directly:

```bash
ux2-resume-fix status          # show config, detected devices, and hook status
ux2-resume-fix install         # (re)install the resume hook (root)
ux2-resume-fix uninstall       # remove the resume hook (root)
ux2-resume-fix reset           # replug the device + restart PipeWire right now (root)
```

### Configure additional devices

The device list defaults to `0e41:4151` (Line 6 POD Studio UX2). To add other
USB audio interfaces, create `/etc/ux2-resume-fix.conf` with one
`vendorid:productid` (hex) per line, e.g.:

```
0e41:4151
```

## Uninstall

```bash
sudo apt remove ux2-resume-fix       # .deb
sudo dnf remove ux2-resume-fix       # .rpm (Fedora/RHEL)
sudo zypper remove ux2-resume-fix    # .rpm (openSUSE)
sudo pacman -R ux2-resume-fix        # PKGBUILD
nix profile remove ux2-resume-fix    # NixOS / Nix (if installed via `nix profile`)
./uninstall.sh                       # portable install
```

## Building the packages

```bash
make icons        # regenerate the PNG icon set (requires cairosvg)
make screenshots  # regenerate terminal screenshots (requires Pillow)
make deb          # -> build/deb/*.deb
make rpm          # -> build/rpm/RPMS/noarch/*.rpm
```

`.github/workflows/release.yml` builds the `.deb` and `.rpm` on every `v*` tag
and attaches them to a GitHub release.

## Website & Support

- **Website:** https://vanguardarts.vip/
- **Support:** [https://vanguardarts.vip/contact](https://vanguardarts.vip/contact)

## License

GPL-3.0-or-later — see [LICENSE](LICENSE).

Copyright © 2026 Vanguard Arts SRL.
