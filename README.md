# PineTime Customizations

Custom firmware and companion app for the [Pine64 PineTime](https://wiki.pine64.org/wiki/PineTime) open-source smartwatch.

## Goals

- **Discord notification forwarding** — display server, channel, and sender on the watch face, not just a generic notification
- Notification filtering and per-app DND scheduling
- Custom watch faces
- Rich notification actions (per-app dismiss, quick emoji reactions)

## Architecture

Notifications flow: `Phone App → Gadgetbridge (Android) → BLE → InfiniTime (watch firmware)`

Discord-specific work touches both ends:
- **Gadgetbridge** parses Discord's notification extras bundle and encodes server/channel/sender into the BLE notification title
- **InfiniTime** detects the Discord encoding and renders a dedicated notification screen

See [`docs/discord-notifications.md`](docs/discord-notifications.md) for the full spec.

## Project Layout

```
pine64-customizations/
├── infinitime/
│   ├── patches/          # macOS build patches applied to InfiniSim/InfiniTime
│   └── (upstream/ and sim/ cloned by scripts/setup.sh — not tracked in git)
├── gadgetbridge/
│   ├── patches/          # patches for the Android companion app
│   └── (upstream/ cloned by scripts/setup.sh — not tracked in git)
├── docs/                 # architecture notes and feature specs
└── scripts/
    ├── setup.sh          # clone upstreams, check tool dependencies
    ├── sim.sh            # build and launch the InfiniSim desktop simulator
    └── build-firmware.sh # Docker-based InfiniTime firmware build
```

## Development Setup

### Prerequisites

```bash
brew install cmake ninja sdl2 python@3.12 --cask docker android-studio
npm install -g lv_font_conv
```

### First-time setup

```bash
./scripts/setup.sh
```

This clones:
- [InfiniTime](https://github.com/InfiniTimeOrg/InfiniTime) → `infinitime/upstream/`
- [InfiniSim](https://github.com/InfiniTimeOrg/InfiniSim) → `infinitime/sim/`
- [Gadgetbridge](https://codeberg.org/Freeyourgadget/Gadgetbridge) → `gadgetbridge/upstream/`

### Apply macOS patches

The patches in `infinitime/patches/` fix macOS-specific build and runtime issues in InfiniSim:

```bash
# Fix chrono precision mismatch (AppleClang vs GCC behaviour)
cd infinitime/sim/InfiniTime
git apply ../../../infinitime/patches/macos-chrono-fix.patch

# Fix SDL Cocoa thread requirement (SDL event pump must run on main thread)
cd infinitime/sim
git apply ../../infinitime/patches/macos-sdl-main-thread.patch
```

### Launch the simulator

```bash
./scripts/sim.sh
```

The simulator opens a 240×240 watch face window and a status window.

| Input | Action |
|-------|--------|
| Left click | Touch / tap to wake |
| Right click | Side button (back / power) |
| `r` | Reload resources |
| `m` | Toggle memory usage display |

### Build firmware (Docker)

```bash
./scripts/build-firmware.sh
```

Output: `infinitime/upstream/build/src/pinetime-app-*.zip` — flash via OTA from your phone.

## Status

- [x] Development environment set up (macOS)
- [x] InfiniSim desktop simulator running
- [ ] Discord notification screen (InfiniTime)
- [ ] Discord notification parser (Gadgetbridge)
- [ ] OTA firmware flashing workflow
