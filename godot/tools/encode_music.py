"""Encode the original full-length tracks as Vorbis without filtering or editing."""
import argparse
import json
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1] / "assets/audio"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ffmpeg", default="ffmpeg")
parser.add_argument("--additional-sources", type=Path, help="Folder containing Boss Battle Mode.wav and Escape.wav")
args = parser.parse_args()
target = root / "music_ogg"
target.mkdir(exist_ok=True)
tracks = [(root / track["file"], track["id"]) for track in json.loads((root / "original_music.json").read_text())["tracks"]]
if args.additional_sources:
    tracks.extend((args.additional_sources / track["source_file"], track["id"])
                  for track in json.loads((root / "music_additions.json").read_text())["tracks"])
for source, id in tracks:
    subprocess.run([
        args.ffmpeg, "-hide_banner", "-loglevel", "error", "-y",
        "-i", str(source), "-map", "0:a:0", "-map_metadata", "-1",
        "-c:a", "libvorbis", "-q:a", "8", str(target / (id + ".ogg")),
    ], check=True)
