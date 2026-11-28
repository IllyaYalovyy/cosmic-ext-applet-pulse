# Pulse for COSMIC

Pulse shows live system resource meters in the COSMIC panel or dock. Click the meters to see exact readings or open System Monitor.

![Pulse in the COSMIC panel with the Readings popup showing CPU, memory, network and disk activity](docs/pulse-readings.png)

## Features

- **CPU** — Show a bar for each logical core, a scrolling graph of average and busiest-core usage, or both.
- **Memory and swap** — See how much RAM and swap are in use.
- **Network** — Track download and upload speeds for one interface or all non-loopback interfaces combined.
- **Disk** — Choose which mounts to monitor. Each shows used space and its device’s read and write speeds.
- **GPU** — See utilization and video memory usage when the driver exposes them. Pulse reads NVIDIA metrics through NVML.

Open **Settings** in the popup to choose panel meters, change the refresh interval, or show fading peaks. Changes save automatically.

## Install on Fedora 45 (x86_64)

Enable the [Pulse Copr repository](https://copr.fedorainfracloud.org/coprs/etf2026/cosmic-ext-applet-pulse/) and install the RPM with DNF:

```sh
sudo dnf copr enable etf2026/cosmic-ext-applet-pulse
sudo dnf install cosmic-ext-applet-pulse
```

Pulse will receive updates with your regular Fedora packages. You can also download a standalone RPM from [GitHub Releases](https://github.com/IllyaYalovyy/cosmic-ext-applet-pulse/releases/latest).

## Build from source on Ubuntu or Fedora

Install the build dependencies for your distribution.

**Ubuntu**

```sh
sudo apt update
sudo apt install git python3 build-essential pkg-config libwayland-dev \
  libxkbcommon-dev libudev-dev libinput-dev libseat-dev libegl-dev \
  libfontconfig1-dev libdbus-1-dev
```

**Fedora**

```sh
sudo dnf install git python3 gcc gcc-c++ pkgconf-pkg-config wayland-devel \
  libxkbcommon-devel systemd-devel libinput-devel libseat-devel \
  mesa-libEGL-devel fontconfig-devel dbus-devel
```

Both distributions also need **Rust 1.95 or newer** and **Cargo**. Check with `rustc --version` and `cargo --version`. To install the current stable toolchain, follow the [rustup instructions](https://rustup.rs/).

Clone the project and run the installer as your normal user. It builds the release binary and installs the applet under `~/.local`.

```sh
git clone https://github.com/IllyaYalovyy/cosmic-ext-applet-pulse.git
cd cosmic-ext-applet-pulse
./scripts/install.sh
```

To build only, run `cargo build --release --locked` in the project directory.

## Add Pulse to your panel or dock

In a **COSMIC desktop session**, open **COSMIC Settings → Desktop**, choose **Panel** or **Dock**, then open **Applets** and add **Pulse**. If Pulse is missing from the list after installation, sign out and back in to refresh the catalog.
