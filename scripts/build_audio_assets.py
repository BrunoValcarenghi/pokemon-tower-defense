#!/usr/bin/env python3
"""
Download authentic original Pokémon cries (.ogg from PokeAPI/cries/legacy)
and generate authentic GBA FireRed-style PSG chiptune SFX (.wav) into assets_raw/audio/.
"""

import math
import struct
import wave
from pathlib import Path
import requests

ROOT_DIR = Path(__file__).resolve().parent.parent
AUDIO_DIR = ROOT_DIR / "assets_raw" / "audio"
SAMPLE_RATE = 22050


def write_wav(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            val = max(-1.0, min(1.0, s))
            frames.extend(struct.pack("<h", int(val * 28000)))
        wf.writeframes(bytes(frames))


def square_tone(freq: float, dur: float, vol: float = 0.4, duty: float = 0.5, decay: float = 0.0) -> list[float]:
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        phase = (t * freq) % 1.0
        v = 1.0 if phase < duty else -1.0
        env = math.exp(-decay * t) if decay > 0 else 1.0
        if i > n - 120:
            env *= max(0.0, (n - i) / 120.0)
        out.append(v * vol * env)
    return out


def sweep_tone(f0: float, f1: float, dur: float, vol: float = 0.4, duty: float = 0.25) -> list[float]:
    n = int(SAMPLE_RATE * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / max(1, n - 1)
        freq = f0 + (f1 - f0) * t
        phase = (phase + freq / SAMPLE_RATE) % 1.0
        v = 1.0 if phase < duty else -1.0
        env = 1.0 - (t * 0.65)
        out.append(v * vol * env)
    return out


def noise_burst(dur: float, vol: float = 0.45, decay: float = 16.0) -> list[float]:
    n = int(SAMPLE_RATE * dur)
    out = []
    lfsr = 0x7FFF
    for i in range(n):
        t = i / SAMPLE_RATE
        if i % 3 == 0:
            bit = ((lfsr >> 0) ^ (lfsr >> 1)) & 1
            lfsr = (lfsr >> 1) | (bit << 14)
        v = 1.0 if (lfsr & 1) else -1.0
        out.append(v * vol * math.exp(-decay * t))
    return out


def seq_notes(notes: list[tuple[float, float]], vol: float = 0.36, duty: float = 0.5, decay: float = 3.5) -> list[float]:
    out = []
    for freq, dur in notes:
        if freq <= 0:
            out.extend([0.0] * int(SAMPLE_RATE * dur))
        else:
            out.extend(square_tone(freq, dur, vol=vol, duty=duty, decay=decay))
    return out


def main() -> int:
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Download authentic original Pokémon cries (.ogg) from PokeAPI/cries/legacy
    s = requests.Session()
    s.headers.update({"User-Agent": "PokemonRTD-Audio/1.0"})
    for pid in (1, 4, 7, 16, 19):
        dest = AUDIO_DIR / f"snd_cry_{pid:03d}.ogg"
        if not dest.exists():
            r = s.get(f"https://raw.githubusercontent.com/PokeAPI/cries/main/cries/pokemon/legacy/{pid}.ogg", timeout=15)
            r.raise_for_status()
            dest.write_bytes(r.content)
        print("Cry OK:", dest.name)

    # 2. Authentic GBA FireRed PSG chiptune SFX
    # SE_SELECT (classic GBA A-button double blip)
    write_wav(AUDIO_DIR / "snd_select.wav", seq_notes([(1046.5, 0.035), (1568.0, 0.055)], vol=0.34, duty=0.25, decay=10.0))

    # SE_CURSOR (subtle FireRed menu move tick)
    write_wav(AUDIO_DIR / "snd_cursor.wav", square_tone(880.0, 0.028, vol=0.22, duty=0.25, decay=18.0))

    # SE_CANCEL (classic GBA B-button downward blip)
    write_wav(AUDIO_DIR / "snd_cancel.wav", seq_notes([(784.0, 0.035), (523.25, 0.06)], vol=0.30, duty=0.25, decay=10.0))

    # SE_BALL_THROW (rising swoosh)
    write_wav(AUDIO_DIR / "snd_ball_throw.wav", sweep_tone(320.0, 1180.0, 0.16, vol=0.32, duty=0.25))

    # SE_BALL_WOBBLE (short capture shake)
    write_wav(AUDIO_DIR / "snd_ball_wobble.wav", sweep_tone(480.0, 260.0, 0.09, vol=0.30, duty=0.5))

    # SE_BALL_CATCH (classic Pokémon caught chime)
    write_wav(
        AUDIO_DIR / "snd_ball_catch.wav",
        seq_notes([(523.25, 0.09), (659.25, 0.09), (783.99, 0.09), (1046.5, 0.24)], vol=0.34, duty=0.5, decay=4.0),
    )

    # SE_HEAL (iconic 5-note Pokémon Center / Mom heal jingle: B4 - B4 - B4 - G#4 - E5)
    write_wav(
        AUDIO_DIR / "snd_heal.wav",
        seq_notes(
            [(493.88, 0.16), (0, 0.03), (493.88, 0.16), (0, 0.03), (493.88, 0.16), (0, 0.03), (415.30, 0.18), (0, 0.02), (659.25, 0.42)],
            vol=0.36,
            duty=0.5,
            decay=3.2,
        ),
    )

    # SE_ITEM_GET (classic item obtained fanfare)
    write_wav(
        AUDIO_DIR / "snd_item_get.wav",
        seq_notes([(587.33, 0.08), (739.99, 0.08), (880.0, 0.08), (1174.66, 0.22)], vol=0.34, duty=0.25, decay=4.5),
    )

    # SE_HIT (classic GBA tackle impact)
    hit_s = [a + b for a, b in zip(noise_burst(0.10, vol=0.32, decay=22.0), sweep_tone(240.0, 80.0, 0.10, vol=0.28, duty=0.5))]
    write_wav(AUDIO_DIR / "snd_hit.wav", hit_s)

    # SE_LEVEL_UP (classic rising fanfare)
    write_wav(
        AUDIO_DIR / "snd_level_up.wav",
        seq_notes([(523.25, 0.07), (587.33, 0.07), (659.25, 0.07), (783.99, 0.07), (1046.5, 0.26)], vol=0.34, duty=0.5, decay=4.0),
    )

    print("Generated all GBA FireRed SFX in assets_raw/audio/")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
