#!/usr/bin/env python3
"""Generate offline multi-accent English MP3 clips for IELTS Listening & Speaking.

Matches `AudioAssets.slug()` in `lib/core/services/audio_assets.dart` exactly so
`AudioService.speakText()` automatically plays the bundled MP3s (normal and slow)
without needing any code changes.

Voices rotate across real IELTS accents:
- Daniel   (en_GB, British)
- Karen    (en_AU, Australian)
- Samantha (en_US, North American)
"""

import json
import os
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "assets" / "ielts" / "data"
AUDIO_DIR = ROOT / "assets" / "ielts" / "audio"

UMLAUTS = {
    "ä": "ae",
    "ö": "oe",
    "ü": "ue",
    "ß": "ss",
    "é": "e",
    "è": "e",
}

VOICES = ["Daniel", "Karen", "Samantha"]
NORMAL_RATE = 175
SLOW_RATE = 128


def normalize_speech(raw: str) -> str:
    # Matches AudioService.normalizeSpeech (trim + collapse whitespace)
    return re.sub(r"\s+", " ", raw.strip())


def slug(text: str) -> str:
    lowered = text.strip().lower()
    for src, dst in UMLAUTS.items():
        lowered = lowered.replace(src, dst)
    s = re.sub(r"[^a-z0-9]+", "_", lowered)
    return s.strip("_")


def render_mp3(text: str, voice: str, rate: int, out_path: Path) -> None:
    if out_path.exists() and out_path.stat().st_size > 1000:
        return
    with tempfile.NamedTemporaryFile(suffix=".aiff", delete=False) as tmp:
        aiff_path = tmp.name
    try:
        subprocess.run(
            ["say", "-v", voice, "-r", str(rate), "-o", aiff_path, text],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        subprocess.run(
            [
                "ffmpeg",
                "-y",
                "-i",
                aiff_path,
                "-ac",
                "1",
                "-ar",
                "24000",
                "-b:a",
                "48k",
                "-af",
                "loudnorm=I=-16:TP=-1.5:LRA=11",
                str(out_path),
            ],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    finally:
        if os.path.exists(aiff_path):
            os.remove(aiff_path)


def collect_items() -> list[tuple[str, str]]:
    """Return list of (text, voice) pairs for Listening lines and Speaking sentences."""
    items: dict[str, str] = {}

    listening = json.loads((DATA_DIR / "listening.json").read_text(encoding="utf-8"))
    for idx, scenario in enumerate(listening.get("scenarios", [])):
        speaker_voices: dict[str, str] = {}
        for line in scenario.get("lines", []):
            speaker = line.get("speaker", "Speaker")
            if speaker not in speaker_voices:
                speaker_voices[speaker] = VOICES[(idx + len(speaker_voices)) % len(VOICES)]
            text = normalize_speech(line.get("text", ""))
            if text and text not in items:
                items[text] = speaker_voices[speaker]

    sentences = json.loads((DATA_DIR / "sentences.json").read_text(encoding="utf-8"))
    for idx, sent in enumerate(sentences.get("sentences", [])):
        text = normalize_speech(sent.get("text", ""))
        if text and text not in items:
            items[text] = VOICES[idx % len(VOICES)]

    return list(items.items())


def main() -> None:
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    items = collect_items()
    print(f"Rendering {len(items)} unique clips (normal + slow = {len(items) * 2} MP3s)...")
    for i, (text, voice) in enumerate(items, 1):
        stem = slug(text)
        render_mp3(text, voice, NORMAL_RATE, AUDIO_DIR / f"{stem}.mp3")
        render_mp3(text, voice, SLOW_RATE, AUDIO_DIR / f"{stem}_slow.mp3")
        if i % 10 == 0 or i == len(items):
            print(f"  {i}/{len(items)} done")

    total_bytes = sum(p.stat().st_size for p in AUDIO_DIR.glob("*.mp3"))
    print(f"Done! {len(list(AUDIO_DIR.glob('*.mp3')))} MP3 files ({total_bytes / (1024 * 1024):.2f} MB)")


if __name__ == "__main__":
    main()
