#!/usr/bin/env python3
"""Cuts Tapd's recorded clips into the promo video.

`screenshots/capture` records each clip silently (simulators and emulators
don't record audio) and saves what the game would have played as
`<clip>.events.json`. This script:

1. Rebuilds each clip's audio from those events, using the app's own sound
   files, so the sounds match what the player taps.
2. Frames each clip on the brand background with a caption (ffmpeg here has
   no `drawtext`, so captions are drawn with Pillow in the app's font).
3. Joins the clips, with an end card, into the 9:16 master.

Usage (from this folder):

    python3 build_video.py --device iphone [--out ../video/tapd-promo.mp4]

Needs ffmpeg and Pillow. See README.md.
"""

import argparse
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
APP = HERE.parent.parent / "mobile"
AUDIO = APP / "assets" / "audio"
FONT = APP / "assets" / "fonts" / "Quicksand-Bold.ttf"
ICON = HERE.parent / "assets" / "app-icon.png"

# Videos aren't kept in source control. This is also capture.json's `videos`
# folder, where the capture tool publishes the raw clips (under raw/).
VIDEOS = (Path.home() / "Library/Mobile Documents/com~apple~CloudDocs"
          / "projects/tapd/marketing/store-videos")

WIDTH, HEIGHT = 1080, 1920
BACKGROUND = "#1E0336"  # The icon's dark purple.
END_BACKGROUND = "#333333"
FRAME_WIDTH = 30
FRAME_RADIUS = 70
CAPTION_HEIGHT = 300
CAPTION_FONT = 80
# The promo is smooth at 60. App Store previews are limited to 30, so build
# those with `--fps 30`.
DEFAULT_FPS = 60
MUSIC_VOLUME = 0.25

# How far into the raw video the host's recording of the scene starts. The
# events are timed from when the app started playing the scene; the recorder
# started just before that. Measured from when motion first appears in iOS
# clips (0.08s); Android's recorder takes about a second to start.
VIDEO_LEAD = {"ios": 0.08, "android": 0.97}

# The clips, in order: file stem, caption, and seconds to keep (None for all).
CLIPS = [
    ("v01-colors", "Tap the matching\ntargets", None),
    ("v02-shapes", "Shapes", None),
    ("v03-fruit", "Fruit", None),
    ("v04-animals", "Animals", None),
    ("v05-jewels", "Jewels", None),
]
# Seconds the last gameplay clip crossfades into the end card.
END_FADE = 0.8
# Captions that replace the first clip's one after it's been read.
END_TITLE = "Tapd"
END_SUBTITLE = "Play for free, always"


def run(args):
    subprocess.run([str(a) for a in args], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)


def duration(path):
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "csv=p=0", str(path)],
        check=True, capture_output=True, text=True).stdout
    return float(out.strip())


def font(size):
    return ImageFont.truetype(str(FONT), size)


def caption_png(text, path, subtitle=None):
    image = Image.new("RGBA", (WIDTH, CAPTION_HEIGHT), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    f = font(CAPTION_FONT)
    spacing = 16
    box = draw.multiline_textbbox((0, 0), text, font=f, spacing=spacing,
                                  align="center")
    draw.multiline_text(
        ((WIDTH - (box[2] - box[0])) / 2 - box[0],
         (CAPTION_HEIGHT - (box[3] - box[1])) / 2 - box[1]),
        text, font=f, fill="white", spacing=spacing, align="center")
    image.save(path)


def frame_png(path, size):
    """A transparent canvas with a rounded black frame around the video."""
    w, h = size
    image = Image.new("RGBA", (w + 2 * FRAME_WIDTH, h + 2 * FRAME_WIDTH),
                      (0, 0, 0, 0))
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, image.size[0] - 1, image.size[1] - 1), FRAME_RADIUS, fill=255)
    inner = Image.new("L", image.size, 0)
    ImageDraw.Draw(inner).rounded_rectangle(
        (FRAME_WIDTH, FRAME_WIDTH, FRAME_WIDTH + w - 1, FRAME_WIDTH + h - 1),
        FRAME_RADIUS - FRAME_WIDTH // 2, fill=255)
    black = Image.new("RGBA", image.size, (0, 0, 0, 255))
    ring = Image.composite(black, image, mask)
    ring.putalpha(Image.eval(mask, lambda v: v).point(lambda v: v))
    # Cut out the inside so the video shows through.
    alpha = Image.new("L", image.size, 0)
    alpha.paste(mask, (0, 0))
    alpha.paste(0, (0, 0), inner)
    ring.putalpha(alpha)
    ring.save(path)


def rounded_mask_png(path, size):
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, size[0] - 1, size[1] - 1), FRAME_RADIUS - FRAME_WIDTH // 2,
        fill=255)
    mask.save(path)


def build_audio(events, length, out, tmp):
    """Mixes the clip's sounds and music into a stereo AAC-ready WAV."""
    inputs = []
    filters = []
    labels = []

    def add(file, start, volume=1.0, loop_for=None):
        index = len(inputs) // 2
        inputs.extend(["-i", AUDIO / file])
        chain = f"[{index}:a]aformat=sample_rates=44100:channel_layouts=stereo"
        if loop_for is not None:
            chain += f",aloop=loop=-1:size=2000000000,atrim=0:{loop_for:.3f}"
        chain += f",volume={volume}"
        ms = max(0, int(start * 1000))
        chain += f",adelay={ms}|{ms}[a{index}]"
        filters.append(chain)
        labels.append(f"[a{index}]")

    music_start = None
    music_file = None
    for event in events:
        t = event["t"] / 1000.0
        if event["type"] == "sound":
            add(event["file"], t)
        elif event["type"] == "music":
            if event["isOn"]:
                music_start, music_file = t, event["file"]
            elif music_start is not None:
                add(music_file, music_start, MUSIC_VOLUME, t - music_start)
                music_start = None
    if music_start is not None:
        add(music_file, music_start, MUSIC_VOLUME, length - music_start)

    if not labels:
        run(["ffmpeg", "-y", "-f", "lavfi", "-i",
             "anullsrc=r=44100:cl=stereo", "-t", f"{length:.3f}", out])
        return

    filters.append("".join(labels) +
                   f"amix=inputs={len(labels)}:normalize=0:duration=longest,"
                   f"atrim=0:{length:.3f},apad=whole_dur={length:.3f}[out]")
    run(["ffmpeg", "-y", *inputs, "-filter_complex", ";".join(filters),
         "-map", "[out]", "-t", f"{length:.3f}", out])


def build_clip(raw, stem, text, lead, tmp, fps, max_clip=None):
    video = raw / f"{stem}.mp4"
    events = json.loads((raw / f"{stem}.events.json").read_text())
    # Clips with no events (the tour) play to the end of the recording.
    last = max((e["t"] for e in events), default=None)
    length = duration(video) - lead - 0.3
    if last is not None:
        length = min(length, last / 1000.0 + 0.8)

    if max_clip is not None:
        length = min(length, max_clip)

    inner_h = HEIGHT - CAPTION_HEIGHT - 2 * FRAME_WIDTH - 40
    probe = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
         "stream=width,height", "-of", "csv=p=0", str(video)],
        check=True, capture_output=True, text=True).stdout.strip().split(",")
    vw, vh = int(probe[0]), int(probe[1])
    inner_w = round(vw * inner_h / vh / 2) * 2

    caption = tmp / f"{stem}-caption.png"
    caption_png(text, caption)
    frame = tmp / f"{stem}-frame.png"
    frame_png(frame, (inner_w, inner_h))
    mask = tmp / f"{stem}-mask.png"
    rounded_mask_png(mask, (inner_w, inner_h))
    audio = tmp / f"{stem}.wav"
    build_audio(events, length, audio, tmp)

    out = tmp / f"{stem}-clip.mp4"
    x = (WIDTH - inner_w) // 2
    y = CAPTION_HEIGHT + FRAME_WIDTH
    run([
        "ffmpeg", "-y",
        "-ss", f"{lead:.3f}", "-t", f"{length:.3f}", "-i", video,
        "-loop", "1", "-i", frame, "-loop", "1", "-i", caption,
        "-loop", "1", "-i", mask, "-i", audio,
        "-filter_complex",
        f"color=c={BACKGROUND}:s={WIDTH}x{HEIGHT}:r={fps}[bg];"
        f"[0:v]fps={fps},scale={inner_w}:{inner_h},format=rgba[v];"
        f"[3:v]format=gray[m];[v][m]alphamerge[vm];"
        f"[bg][vm]overlay={x}:{y}:shortest=1[a];"
        f"[a][1:v]overlay={x - FRAME_WIDTH}:{y - FRAME_WIDTH}:shortest=1[b];"
        f"[b][2:v]overlay=0:0:shortest=1,format=yuv420p[vout]",
        "-map", "[vout]", "-map", "4:a",
        "-t", f"{length:.3f}",
        "-c:v", "libx264", "-crf", "18", "-preset", "medium",
        "-c:a", "aac", "-b:a", "192k", out,
    ])
    return out


def build_end_card(tmp, fps, seconds=2.5):
    card = Image.new("RGB", (WIDTH, HEIGHT), END_BACKGROUND)
    icon = Image.open(ICON).convert("RGBA").resize((360, 360))
    mask = Image.new("L", icon.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, icon.size[0] - 1, icon.size[1] - 1), 80, fill=255)
    shift = (HEIGHT - 1920) // 2  # keep the layout centered on other sizes
    card.paste(icon, ((WIDTH - 360) // 2, 560 + shift), mask)
    draw = ImageDraw.Draw(card)
    for text, size, top in ((END_TITLE, 150, 980), (END_SUBTITLE, 64, 1170)):
        f = font(size)
        w = draw.textlength(text, font=f)
        draw.text(((WIDTH - w) / 2, top + shift), text, font=f, fill="white")
    png = tmp / "end.png"
    card.save(png)
    out = tmp / "end-clip.mp4"
    run(["ffmpeg", "-y", "-loop", "1", "-i", png, "-f", "lavfi", "-i",
         "anullsrc=r=44100:cl=stereo", "-t", str(seconds), "-r", str(fps),
         "-vf", "format=yuv420p", "-c:v", "libx264", "-crf", "18",
         "-c:a", "aac", "-shortest", out])
    return out


def main():
    global WIDTH, HEIGHT
    parser = argparse.ArgumentParser()
    parser.add_argument("--device", default="iphone", help="iphone or ipad")
    parser.add_argument("--raw", type=Path,
                        help="the folder the capture published to")
    parser.add_argument("--out", type=Path,
                        default=VIDEOS / "tapd-promo.mp4")
    parser.add_argument("--max-clip", type=float,
                        help="longest each clip may be, in seconds (the "
                             "App Store allows 30s in all)")
    parser.add_argument("--fps", type=int, default=DEFAULT_FPS,
                        help="output frame rate (App Store previews: 30)")
    parser.add_argument("--width", type=int, default=WIDTH,
                        help="video width (App Store previews on the 6.9\" "
                             "iPhone need 886; the height stays 1920)")
    parser.add_argument("--height", type=int, default=HEIGHT,
                        help="video height (App Store previews on the 13\" "
                             "iPad need 1200x1600)")
    parser.add_argument("--lead", type=float,
                        help="seconds into each raw video the scene starts")
    args = parser.parse_args()
    WIDTH, HEIGHT = args.width, args.height
    # A relative --out is a file name in the videos folder.
    args.out = VIDEOS / args.out

    output = f"screenshots/apple/{args.device}"
    raw = args.raw or VIDEOS / "raw" / output / "en"
    lead = args.lead if args.lead is not None else VIDEO_LEAD[
        "ios" if args.device in ("iphone", "ipad") else "android"]

    with tempfile.TemporaryDirectory() as t:
        tmp = Path(t)
        clips = [build_clip(raw, stem, text, lead, tmp, args.fps,
                            args.max_clip)
                 for stem, text, _ in CLIPS if (raw / f"{stem}.mp4").exists()]
        end = build_end_card(tmp, args.fps)

        # Hard cuts between the gameplay clips, then a crossfade into the
        # end card so the call to action doesn't pop in.
        listing = tmp / "clips.txt"
        listing.write_text("".join(f"file '{c}'\n" for c in clips))
        body = tmp / "body.mp4"
        run(["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", listing,
             "-c", "copy", body])

        args.out.parent.mkdir(parents=True, exist_ok=True)
        offset = duration(body) - END_FADE
        run(["ffmpeg", "-y", "-i", body, "-i", end, "-filter_complex",
             f"[0:v][1:v]xfade=transition=fade:duration={END_FADE}"
             f":offset={offset:.3f}[v];"
             f"[0:a][1:a]acrossfade=d={END_FADE}[a]",
             "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-crf", "18",
             "-preset", "medium", "-pix_fmt", "yuv420p", "-c:a", "aac",
             "-b:a", "192k", args.out])
    print(f"Wrote {args.out} ({duration(args.out):.1f}s)")


if __name__ == "__main__":
    sys.exit(main())
