# 3. The watch app

**English** · [Español](es/03-reloj-garmin.md)

Most recent Garmin watches don't let you sideload your own apps from a computer, but Garmin does let you upload them to its store as a **private beta**: only you can see and install it, with no public review.

## 1. Developer account
Go to [developer.garmin.com/connect-iq](https://developer.garmin.com/connect-iq/) and sign in with your regular Garmin account. Accept the developer terms.

## 2. SDK Manager
1. Download the **Connect IQ SDK Manager** for your system from the same page.
2. Open it and sign in.
3. **SDK** tab: download the latest version and set it as current (*Use as current SDK*).
4. **Devices** tab: download your watch (for example *Forerunner 170*).

On Linux the SDK Manager is a binary: unzip it and run `bin/sdkmanager`. The SDK needs Java 17+.

## 3. Build

If you already ran `scripts/setup.sh`, you have the app ID and the key. Then:

```bash
./watch/build.sh              # simulator build
./watch/build.sh package      # .iq package to upload
```

To try it in the simulator:
```bash
SDK="$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg)"
"$SDK/bin/connectiq" &                 # opens the simulator
"$SDK/bin/monkeydo" watch/bin/VidaFit.prg fr170
```

### Other watches
The package is built for the models in `PRODUCTS` (default `fr170 fr170m`). Find your watch's ID in `~/.Garmin/ConnectIQ/Devices/` (it's the folder name) and run:

```bash
DEVICE=fr965 ./watch/build.sh
PRODUCTS="fr965 fenix843mm" ./watch/build.sh package
```

The layout uses sizes relative to the screen, so it should look right on round watches. On square ones (Venu Sq) or small monochrome ones (Instinct) you may need to adjust positions in [`MainView.mc`](../watch/source/MainView.mc). The list of models it builds for is in the [README](../README.md#garmin-watches).

## 4. Upload as a beta
1. Go to [apps.garmin.com/developer/upload](https://apps.garmin.com/developer/upload).
2. Upload `watch/bin/VidaFit.iq` and tick **Beta app**.
3. Fill in the minimum (name, description, category) and a square 500×500 px icon. Screenshots are optional.
4. Wait until the status stops saying **Pending Scan** (Garmin scans the file; it takes minutes to hours).

## 5. Install
- On your phone: **Connect IQ** app → your profile → *My apps* → Vida Fit → **Install**, or from the app's page on apps.garmin.com.
- Sync the watch with Garmin Connect.
- On the watch: from the watch face, scroll to the glances → **Edit** → add **Vida Fit**.

## Updating
After any change: `./watch/build.sh package`, then in your developer dashboard open the app → **Upload a new version** with a version number **higher** than the previous one. Wait for the scan and tap *Update* in Connect IQ.

## How to use it
- **Glance**: what's left for the day and your macros.
- **Open (START)**: macros screen with a calorie ring.
- **START again or down**: **Entrenos** (workouts). "Descargar todos" downloads the week; tapping one downloads it; tapping one marked *Listo* starts it as a native workout.
- Settings (Garmin Connect → your watch → Connect IQ apps → Vida Fit → Settings): bridge URL and watch token, in case you change bridges.
