# Inforadio

A small macOS menu bar player for the live stream of rbb Inforadio, Berlin's
news radio. One click starts it, one click stops it.

## What it does

- Sits in the menu bar as a radio icon. The icon changes while it plays.
- Plays one of two live streams. Pick one from the menu; it starts straight away:
  - **inforadio-Berlin**: the rbb Inforadio stream. Its address is set in `config.json`.
  - **inforadio-FR**: the French-language feed from inforadio.fr, delivered as an
    HLS stream (`.m3u8`) over Infomaniak's servers. Its address is fixed in the
    code and is not in `config.json`.
- Volume slider in the menu.
- Space plays and stops, and Command-Q quits.

<img src="docs/inforadio-menu.png" alt="The Inforadio menu open under the menu bar, with inforadio-Berlin playing" width="420" />

The menu, with inforadio-Berlin playing.

It has no window, no account, no settings screen and no analytics. It only
connects to the radio's stream servers.

## Requirements

- macOS 13 or newer (set in `Package.swift`).
- Xcode or the Swift command line tools, to build it.

## Build and run

The source is a Swift package in `Sources/Inforadio`:

    swift build -c release

Then run the built binary, or copy it into an app bundle with an `Info.plist`
that sets `LSUIElement` to `true`, so it stays out of the Dock.

## Stream address

The Berlin stream address is in `config.json`:

    {
      "name": "rbb24 Inforadio",
      "streamURL": "https://dispatcher.rndfnk.com/rbb/inforadio/live/mp3/mid"
    }

The app is sandboxed, so it reads this file from its own container's Documents
folder. If the file is missing or unreadable, it uses the same address built
in. The French station address is fixed in the code, so changing `config.json`
does not change it.

Only `https://` streams are played.

## Entitlements

`Inforadio.entitlements` turns on the App Sandbox and outgoing network access,
and nothing else.

## Licence

No licence file yet. Add one before sharing the code.

---

Enjoy the news, and happy listening!

```
   _________________________
  |  (o)       ~~~~~~~      |
  |   ___________________   |
  |  |  |  |  |  |  |  |  |  |
  |__|__|__|__|__|__|__|__|__|
                    Inforadio
```
