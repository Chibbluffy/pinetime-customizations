# Discord Notification Forwarding

## Overview

Standard BLE notification packets (ANS protocol) carry:
- `title` — typically the app name or sender
- `message` — notification body

Discord notifications on Android contain richer data in the notification extras bundle:
- Server (guild) name
- Channel name
- Sender username
- Message content
- Notification category (message, mention, DM)

The goal is to extract this data in Gadgetbridge and encode it into the BLE packet in a way
InfiniTime can parse and render distinctly.

## Gadgetbridge Side (Android)

**File to modify:** `app/src/main/java/nodomain/freeyourgadget/gadgetbridge/service/devices/pinetime/PineTimeJFSupport.java`

Discord's package name: `com.discord`

The notification `extras` bundle keys to extract:
- `android.title` — usually `"ServerName #channel"` or `"Username"` for DMs
- `android.text` — message body
- `android.subText` — sometimes contains server name
- `android.category` — `"msg"` for messages

Proposed encoding: prefix the title with a Discord marker so InfiniTime can detect it:
```
title:  "DISCORD|ServerName|#channel|Username"
body:   message text (truncated to BLE MTU)
```

For DMs:
```
title:  "DISCORD|DM||Username"
body:   message text
```

## InfiniTime Side (Firmware)

**File to modify:** `src/displayapp/screens/Notifications.cpp` / `Notifications.h`

When the notification title starts with `"DISCORD|"`, parse the fields and render:
```
┌──────────────────────┐
│ 🎮  Discord          │
│ ServerName           │
│ #channel             │
│ Username             │
│ ─────────────────────│
│ message text here    │
│ truncated if long... │
└──────────────────────┘
```

For DMs:
```
┌──────────────────────┐
│ 💬  Discord DM       │
│ Username             │
│ ─────────────────────│
│ message text here    │
└──────────────────────┘
```

## BLE MTU Constraints

nRF52832 BLE MTU is 20 bytes by default (up to 247 with negotiation).
InfiniTime negotiates a larger MTU — in practice notifications arrive in chunks.
Keep title encoding under 64 bytes; message body can be longer and will scroll.

## Testing Without Hardware

1. Use the InfiniTime simulator (`scripts/sim.sh`) to test the watch-side rendering
2. Use a mock notification broadcaster (see `gadgetbridge/test/`) to send test payloads
   without needing a real Discord notification
