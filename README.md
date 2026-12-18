# fenix-faces

Watch face designs for a Garmin Fenix (MIP / transflective screen), in two flavours:
Weyland-Yutani / Alien and Omarchy.

Status: mocks done; Monkey C source for faces 1 and 2 written (branch `feat/monkeyc-faces`), **not yet compiled** (SDK not installed).

![mocks](mocks.png)

## View the mocks
Open `index.html` in a browser. Time and heart rate tick live.

## Design rules (MIP)
- 64-colour palette only (RGB channels 00/55/AA/FF), flat fills, no glow, gradients or animation.
- Large text, 1-2 px lines; redraw once a second at most.
- Mocks are drawn at 454 px for legibility; the screen is probably 280x280 (scale ~0.62). Confirm the exact model.

## Faces
1. MU-TH-UR terminal: green/amber text, bezel ticks = step progress
2. Motion tracker: static radar, pulse as centre blip
3. Tiled: Hyprland-style tiles, workspace numbers, status line
4. Fetch: `date` prompt + fastfetch-style list

## Next
Pick faces, then build with the Garmin Connect IQ SDK (Monkey C) using `Activity`, `ActivityMonitor`,
`SensorHistory` and `System` for live data.

## Build (Fenix 8 Solar 51mm, `fenix8solar51mm`)
1. `yay -S --needed jdk17-openjdk connectiq-sdk-manager`, open the SDK Manager, log in to Garmin, download the latest SDK and the fenix 8 device files.
2. Developer key lives at `~/.Garmin/developer_key.der` (never commit it).
3. `./build.sh` builds `bin/nostromo.prg`; `./build.sh sim` also runs it in the simulator.
4. Install: plug in the watch, copy `bin/nostromo.prg` to `GARMIN/APPS/`.
5. Pick the face in Garmin Connect / watch settings: "Face style" (MU-TH-UR terminal or Motion tracker).
