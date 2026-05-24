# PineTime Customizations

Custom firmware and companion app work for the Pine64 PineTime smartwatch.

## Project Structure

```
pine64-customizations/
├── infinitime/       # InfiniTime firmware customizations (C++/FreeRTOS, nRF52832)
├── gadgetbridge/     # Gadgetbridge Android companion app customizations (Java)
├── docs/             # Architecture notes and feature specs
└── scripts/          # Build, flash, and dev utility scripts
```

## Hardware

- **Watch:** PineTime (Pine64)
- **SoC:** Nordic nRF52832 (ARM Cortex-M4, 64MHz, 64KB RAM, 512KB flash)
- **External flash:** 4MB SPI
- **Comms:** BLE 5.0

## Notification Architecture

Notifications flow: `Phone App → Gadgetbridge → BLE (ANS) → InfiniTime`

Discord-specific work touches both sides:
- **Gadgetbridge** parses Discord notification payloads and enriches BLE packets with server/channel/sender metadata
- **InfiniTime** renders a Discord-aware notification screen using that metadata

## Upstream Repos

- InfiniTime: https://github.com/InfiniTimeOrg/InfiniTime
- Gadgetbridge: https://codeberg.org/Freeyourgadget/Gadgetbridge

## Development Setup

See `scripts/setup.sh` to clone upstreams and configure the build environment.

Firmware builds use Docker — no local ARM toolchain required.
The InfiniTime simulator (`infinitime-sim`) lets you develop watch-side UI on desktop.

## Planned Features

- [ ] Discord notification forwarding with server/channel/sender display
- [ ] Notification filtering/DND by app and schedule
- [ ] Custom watch faces
- [ ] Rich notification actions (dismiss per-app, quick emoji reactions)
