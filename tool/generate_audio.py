"""Deterministically synthesize Colorfun's original audio assets.

Uses the Python standard library plus ffmpeg for MP3 encoding. Run from the repository root with:
    python tool/generate_audio.py
"""

from __future__ import annotations

import math
import random
import shutil
import struct
import subprocess
import wave
from pathlib import Path


RATE = 44_100
TAU = 2.0 * math.pi
PEAK = 10 ** (-6 / 20)  # Manifest target: about -6 dBFS.
OUT = Path(__file__).resolve().parents[1] / "assets" / "audio"

PACK_FILTERS = {
    "colorfun": "anull",
    "fruitfun": "asetrate=46746,aresample=44100,atempo=0.9439,equalizer=f=900:t=q:w=1:g=2",
    "shapefun": "tremolo=f=7:d=0.08,equalizer=f=1800:t=q:w=1:g=2",
    "candyfun": "asetrate=49480,aresample=44100,atempo=0.8913,equalizer=f=2400:t=q:w=1:g=3",
    "animalfun": "asetrate=41630,aresample=44100,atempo=1.0593,equalizer=f=420:t=q:w=1:g=2",
    "gemfun": "asetrate=52435,aresample=44100,atempo=0.8410,equalizer=f=3200:t=q:w=1:g=3",
    "spacefun": "asetrate=39293,aresample=44100,atempo=1.1224,lowpass=f=6500",
}


def write_wav(path: Path, channels: list[list[float]]) -> None:
    peak = max(abs(sample) for channel in channels for sample in channel) or 1.0
    gain = PEAK / peak
    frames = bytearray()
    for frame in zip(*channels):
        for sample in frame:
            value = max(-1.0, min(1.0, sample * gain))
            frames.extend(struct.pack("<h", round(value * 32767)))
    with wave.open(str(path), "wb") as output:
        output.setnchannels(len(channels))
        output.setsampwidth(2)
        output.setframerate(RATE)
        output.writeframes(frames)


def render(seconds: float, synth) -> list[float]:
    return [synth(i / RATE) for i in range(round(seconds * RATE))]


def jump() -> list[float]:
    duration = 0.09

    def synth(t: float) -> float:
        x = t / duration
        phase = TAU * (420 * t + (680 - 420) * t * t / (2 * duration))
        envelope = min(1.0, t / 0.003) * (1 - x) ** 2.6
        return envelope * (math.sin(phase) + 0.16 * math.sin(2 * phase))

    return render(duration, synth)


def switch() -> list[float]:
    duration = 0.30

    def bell(t: float, start: float, frequency: float) -> float:
        age = t - start
        if age < 0:
            return 0.0
        attack = min(1.0, age / 0.004)
        decay = math.exp(-age * 10.0)
        phase = TAU * frequency * age
        return attack * decay * (
            math.sin(phase)
            + 0.32 * math.sin(2.01 * phase)
            + 0.12 * math.sin(3.98 * phase)
        )

    return render(duration, lambda t: bell(t, 0.0, 659.25) + bell(t, 0.095, 987.77))


def star() -> list[float]:
    duration = 0.115

    def synth(t: float) -> float:
        envelope = min(1.0, t / 0.0015) * math.exp(-t * 35)
        return 0.68 * envelope * (
            math.sin(TAU * 1318.51 * t) + 0.28 * math.sin(TAU * 2637.02 * t)
        )

    return render(duration, synth)


def clear() -> list[float]:
    duration = 0.24
    rng = random.Random(0xC010F0)
    low = 0.0
    previous_low = 0.0
    result: list[float] = []
    for i in range(round(duration * RATE)):
        t = i / RATE
        x = t / duration
        low += 0.055 * (rng.uniform(-1, 1) - low)
        airy = low - previous_low
        previous_low = low
        envelope = math.sin(math.pi * x) ** 1.5 * (1 - 0.3 * x)
        shimmer = math.sin(TAU * (800 * t + 900 * t * t)) * 0.06
        result.append(envelope * (airy * 7.5 + shimmer))
    return result


def death() -> list[float]:
    duration = 0.58
    rng = random.Random(0xDEAD)

    def synth(t: float) -> float:
        phase = TAU * (48 * t + 75 * (1 - math.exp(-11 * t)) / 11)
        body = math.sin(phase) * math.exp(-t * 6.5)
        transient = rng.uniform(-1, 1) * math.exp(-t * 55)
        return min(1.0, t / 0.002) * (body + 0.4 * transient)

    return render(duration, synth)


def bgm() -> tuple[list[float], list[float]]:
    """A 40-second mathematically periodic ambient loop.

    Every oscillator completes an integer number of cycles, and every envelope
    is periodic over the full buffer, making the PCM boundary continuous.
    """

    duration = 40.0
    frames = round(duration * RATE)
    left: list[float] = []
    right: list[float] = []
    # Frequencies are close to D3, F3, A3, C4 but quantized to 1/duration Hz.
    chord_cycles = [5875, 6985, 8800, 10465]
    pan = [-0.55, 0.45, -0.25, 0.60]
    for i in range(frames):
        x = i / frames
        l = r = 0.0
        breath = 0.72 + 0.20 * math.sin(TAU * 2 * x) + 0.08 * math.sin(TAU * 5 * x)
        for index, cycles in enumerate(chord_cycles):
            phase = TAU * cycles * x
            tone = math.sin(phase) + 0.16 * math.sin(2 * phase) + 0.05 * math.sin(3 * phase)
            motion = 0.78 + 0.22 * math.sin(TAU * (index + 1) * x + index)
            value = tone * motion * breath * 0.105
            l += value * (1 - pan[index]) * 0.5
            r += value * (1 + pan[index]) * 0.5

        # Soft repeating sparkle pattern: 16 events across the loop.
        step = (x * 16) % 1.0
        note = int(x * 16) % 4
        sparkle_cycles = [17600, 20930, 23495, 27935][note]
        sparkle = math.sin(TAU * sparkle_cycles * x) * math.exp(-step * 9.0) * 0.035
        l += sparkle * (0.35 if note % 2 else 0.8)
        r += sparkle * (0.8 if note % 2 else 0.35)

        # Very low sub pulse, present enough to give motion without a hard beat.
        pulse = ((math.sin(TAU * 8 * x - math.pi / 2) + 1) * 0.5) ** 5
        sub = math.sin(TAU * 2935 * x) * pulse * 0.035
        left.append(l + sub)
        right.append(r + sub)
    return left, right


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, samples in {
        "jump.wav": jump(),
        "switch.wav": switch(),
        "star.wav": star(),
        "clear.wav": clear(),
        "death.wav": death(),
    }.items():
        write_wav(OUT / name, [samples])
    music_left, music_right = bgm()
    master = OUT / "bgm_source.wav"
    write_wav(master, [music_left, music_right])
    bundled_ffmpeg = Path(r"C:\Program Files\Softdeluxe\Free Download Manager\ffmpeg.exe")
    ffmpeg = shutil.which("ffmpeg") or (str(bundled_ffmpeg) if bundled_ffmpeg.exists() else None)
    if ffmpeg is None:
        raise RuntimeError("ffmpeg is required to encode assets/audio/bgm.mp3")
    subprocess.run(
        [
            ffmpeg,
            "-y",
            "-hide_banner",
            "-loglevel",
            "warning",
            "-i",
            str(master),
            "-af",
            "loudnorm=I=-18:TP=-2:LRA=5",
            "-ar",
            str(RATE),
            "-ac",
            "2",
            "-codec:a",
            "libmp3lame",
            "-b:a",
            "128k",
            str(OUT / "bgm.mp3"),
        ],
        check=True,
    )
    master.unlink()
    build_variant_packs(ffmpeg)


def build_variant_packs(ffmpeg: str) -> None:
    """Derive seven timing-compatible sonic identities from the master pack."""
    names = ["jump.wav", "switch.wav", "star.wav", "clear.wav", "death.wav", "bgm.mp3"]
    for variant, audio_filter in PACK_FILTERS.items():
        target = OUT / variant
        target.mkdir(parents=True, exist_ok=True)
        for name in names:
            source = OUT / name
            destination = target / name
            if audio_filter == "anull":
                shutil.copy2(source, destination)
                continue
            command = [
                ffmpeg, "-y", "-hide_banner", "-loglevel", "warning",
                "-i", str(source), "-af", audio_filter,
            ]
            if name.endswith(".mp3"):
                command += ["-codec:a", "libmp3lame", "-b:a", "128k"]
            else:
                command += ["-ar", str(RATE), "-ac", "1", "-codec:a", "pcm_s16le"]
            subprocess.run(command + [str(destination)], check=True)


if __name__ == "__main__":
    main()
