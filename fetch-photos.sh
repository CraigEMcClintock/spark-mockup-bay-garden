#!/bin/bash
# Download and process the free-license sample photos used by this mockup.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)/photos"
mkdir -p "$DIR"
UA="BayGardenMockup/1.0 (sample site photos; Wikimedia/Pexels)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -sL -A "$UA" --fail -o "$tmp/sonoma.jpg" \
  "https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0c/Artificial_turf_yard_in_Sonoma%2C_California_-_Sarah_Stierch.jpg/1920px-Artificial_turf_yard_in_Sonoma%2C_California_-_Sarah_Stierch.jpg"
curl -sL -A "$UA" --fail -o "$tmp/front-yard.jpg" \
  "https://upload.wikimedia.org/wikipedia/commons/0/02/Artificial_grass_in_the_front_yard.jpg"
curl -sL -A "$UA" --fail -o "$tmp/putting-green.jpg" \
  "https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Artificial_Putting_Green.JPG/1920px-Artificial_Putting_Green.JPG"
curl -sL -A "$UA" --fail -o "$tmp/play-area.jpg" \
  "https://images.pexels.com/photos/11669598/pexels-photo-11669598.jpeg?auto=compress&cs=tinysrgb&w=1600"
curl -sL -A "$UA" --fail -o "$tmp/patio.jpg" \
  "https://upload.wikimedia.org/wikipedia/commons/5/51/Artificial_Grass_-_PerfectLawn_Series_-_Balcony_Makeover.jpg"
curl -sL -A "$UA" --fail -o "$tmp/closeup.jpg" \
  "https://images.pexels.com/photos/14169364/pexels-photo-14169364.jpeg?auto=compress&cs=tinysrgb&w=1600"

python3 - "$tmp" "$DIR" << 'PY'
import sys
from pathlib import Path
from PIL import Image
src, dst = Path(sys.argv[1]), Path(sys.argv[2])

def save(im, path, max_w, quality):
    im = im.convert("RGB")
    w, h = im.size
    if w > max_w:
        im = im.resize((max_w, int(round(h * max_w / w))), Image.Resampling.LANCZOS)
    im.save(path, "JPEG", quality=quality, optimize=True, progressive=True)

sonoma = Image.open(src / "sonoma.jpg")
w, h = sonoma.size
crop_w = int(w * 0.56)
crop_h = int(crop_w * 9 / 16)
y0 = 200 if h >= 200 + crop_h else max(0, h - crop_h)
hero = sonoma.crop((0, y0, crop_w, y0 + crop_h))
hero = hero.resize((1600, int(1600 * hero.size[1] / hero.size[0])), Image.Resampling.LANCZOS)
save(hero, dst / "hero-backyard.jpg", 1600, 80)
save(Image.open(src / "front-yard.jpg"), dst / "front-yard.jpg", 1400, 78)
save(Image.open(src / "putting-green.jpg"), dst / "putting-green.jpg", 1200, 76)
save(Image.open(src / "play-area.jpg"), dst / "play-area.jpg", 1400, 78)
save(Image.open(src / "patio.jpg"), dst / "patio-turf.jpg", 1000, 76)
save(Image.open(src / "closeup.jpg"), dst / "turf-closeup.jpg", 1000, 75)
print("photos ready in", dst)
PY
