"""Encode the original full-length tracks as Vorbis without filtering or editing."""
import argparse
import json
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1] / "assets/audio"
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ffmpeg", default="ffmpeg")
parser.add_argument("--additional-sources", type=Path, help="Folder containing source WAV files listed in music_additions.json")
parser.add_argument("--only", nargs="+", help="Encode only the specified track IDs")
args = parser.parse_args()
target = root / "music_ogg"
target.mkdir(exist_ok=True)
tracks = [(root / track["file"], track["id"], 8) for track in json.loads((root / "original_music.json").read_text())["tracks"]]
if args.additional_sources:
    tracks.extend((args.additional_sources / track["source_file"], track["id"], track.get("vorbis_quality", 8))
                  for track in json.loads((root / "music_additions.json").read_text())["tracks"]
                  if "wav_sha256" in track)
if args.only:
    unknown = set(args.only) - {track[1] for track in tracks}
    if unknown:
        parser.error("Unknown track IDs or missing --additional-sources: " + ", ".join(sorted(unknown)))
    tracks = [track for track in tracks if track[1] in args.only]
for source, id, quality in tracks:
    subprocess.run([
        args.ffmpeg, "-hide_banner", "-loglevel", "error", "-y",
        "-i", str(source), "-map", "0:a:0", "-map_metadata", "-1",
        "-c:a", "libvorbis", "-q:a", str(quality), str(target / (id + ".ogg")),
    ], check=True)
