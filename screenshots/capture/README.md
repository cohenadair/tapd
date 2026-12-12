# Tapd screenshot and video capture

Tapd's configuration for the shared
[`screenshots/capture`](../../../screenshots/capture) tool. It drives the real
game on simulators and emulators, takes the store screenshots into
[`../assets`](../assets), and records the promo clips into iCloud Drive (`projects/tapd/marketing/store-videos/raw`; videos aren't kept in source control).
See that tool's README for how a run works and the `capture.json` format.

```bash
cd screenshots/capture
dart run bin/capture.dart tapd --devices iphone --only 01,03
dart run bin/capture.dart tapd --devices iphone --only v01-colors,v02-shapes,v03-fruit,v04-animals,v05-jewels
```

| File | What it is |
| --- | --- |
| `seed/seed.json` | What the player has: coins, unlocked targets and palettes, reward streak, high scores. Edit this. |
| `capture.json` | Devices, the screens (`screens`), and which file each device captures (`captures`). `01`-`05` are the deck's slides; `v01`-`v05` are video clips. |
| `capture_app.dart` | The app-side entrypoint: seeds the app, plays the game with a bot, and shows each screen. |
| `build_video.py` | Cuts the clips into the promo video (needs ffmpeg and Pillow). |

No app code is changed. The entrypoint stubs, through the app's wrappers,
the banner ad (so there are no test ads), audio (nothing plays out loud, and
the sounds are recorded as events), and RevenueCat (offline, so the Remove
Ads button has no price).

## Screens

| `screen` | Parameters | Shows |
| --- | --- | --- |
| `menu` | `warmupHits` (videos) | Main menu |
| `game` | `hits`, `targetType`, `palette`, `difficulty` | A run, paused after `hits` correct taps |
| `targets` | | The Targets page |
| `high_score` | `hits` | A run ended on purpose: the new high score page |

Any screen takes the seed's preference names as overrides (`targetType`,
`palette`, `difficulty`, `coins`), plus `didOnboard` and `fpsOn` (shows the FPS
counter). Videos add `"video": true` and a `scene`
(`gameplay`).

## Video

Simulators and emulators don't record audio, so each clip is recorded silently
and the app reports what it would have played (`<clip>.events.json`).
`build_video.py` mixes those sounds from `mobile/assets/audio` back in, frames
each clip on the brand purple with a caption, adds an end card, and joins them:

```bash
python3 build_video.py --device iphone                      # promo, 60 fps, ~40s, written to store-videos/
python3 build_video.py --device iphone --max-clip 4.5 --fps 30 --out tapd-store-preview.mp4   # under 30s; previews max out at 30 fps
```

For social, add a voiceover and captions with the `social-posts` skill.
`VIDEO_LEAD` is how long each recorder takes to start; re-measure it if the
sound drifts from the taps.

## Android sizes

There is one AVD, `Pixel_9_Pro`. `android-phone` (1080x2400) and
`android-tablet` (1600x2560) override its display size and restore it
afterwards, so no AVDs are created.
