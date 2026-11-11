"""Encode the original full-length tracks as Vorbis without filtering or editing."""
import argparse
import json
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1] / "assets/audio"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ffmpeg", default="ffmpeg")
args = parser.parse_args()
target = root / "music_ogg"
target.mkdir(exist_ok=True)
for track in json.loads((root / "original_music.json").read_text())["tracks"]:
    subprocess.run([
        args.ffmpeg, "-hide_banner", "-loglevel", "error", "-y",
        "-i", str(root / track["file"]), "-map", "0:a:0", "-map_metadata", "-1",
        "-c:a", "libvorbis", "-q:a", "8", str(target / (track["id"] + ".ogg")),
    ], check=True)
