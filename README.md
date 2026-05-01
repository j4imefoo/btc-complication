# BTC Complication for Garmin Connect IQ

A small Garmin Connect IQ watch app that publishes Bitcoin values as public complications for compatible Garmin watch faces.

It was built for the Forerunner 255 family and tested as a companion data provider for watch faces that can consume external Connect IQ complications.

## What it publishes

- `BTC EUR` — formatted as `65.1 kEUR`
- `BTC USD` — formatted as `76.3 kUSD`
- `BTC 24h` — formatted as `+0.7%`

If the cached price is older than two hours, the app appends `*` to the published value.

## Supported devices

The manifest currently targets:

- Forerunner 255 (`fr255`)
- Forerunner 255 Music (`fr255m`)
- Forerunner 255S (`fr255s`)
- Forerunner 255S Music (`fr255sm`)

## Data sources

Primary source:

- CoinGecko simple price API

Fallback source:

- Kraken public ticker API

The app does not use API keys.

## How it works

- Runs as a Connect IQ `watch-app`.
- Uses `Toybox.Communications.makeWebRequest()` to fetch BTC prices via the paired phone.
- Stores the last known good values in `Application.Storage`.
- Publishes values through `Toybox.Complications.updateComplication()`.
- Registers a background temporal event roughly every 15 minutes.
- Publishes cached values on app stop/background exit so third-party watch faces can read them reliably.

## Install from compiled app

Prebuilt `.prg` files are in `dist/`.

To sideload one on a Garmin watch:

1. Connect the watch over USB.
2. Copy the matching `.prg` file to `GARMIN/Apps/` on the watch.
3. Disconnect safely.
4. Open the app once on the watch so it can fetch and publish the first value.
5. In your watch face settings, choose the external/custom Connect IQ complication.

## Build locally

Requires the Garmin Connect IQ SDK and a local developer key.

```bash
export PATH="$HOME/garmin-dev/bin:$PATH"
export CIQ_SDK="$(connect-iq-sdk-manager sdk current-path)"
export PATH="$CIQ_SDK/bin:$PATH"

for d in fr255 fr255m fr255s fr255sm; do
  monkeyc -o "dist/BtcComplication-$d-v012.prg" -f monkey.jungle -y developer_key.der -d "$d"
done
```

Generate a local developer key if needed:

```bash
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
chmod 600 developer_key.pem developer_key.der
```

Do not commit the developer key. The repository `.gitignore` excludes it on purpose.

## Repository contents

- `source/` — Monkey C source code
- `resources/` — strings, drawables, and complication declarations
- `manifest.xml` — Connect IQ manifest
- `monkey.jungle` — build project file
- `dist/` — compiled sideloadable `.prg` builds

## License

No license has been selected yet.
