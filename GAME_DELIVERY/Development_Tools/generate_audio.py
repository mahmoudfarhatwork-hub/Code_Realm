"""Generate original lightweight ambient music and game UI cues as PCM WAV."""
from __future__ import annotations

import math
import pathlib
import struct
import wave

ROOT = pathlib.Path(__file__).resolve().parents[1] / "Game_Project" / "audio"
RATE = 22050


def write_tone(path: pathlib.Path, notes: list[tuple[float, float]], duration: float, volume: float = 0.24, loop: bool = False) -> None:
    frames = int(RATE * duration)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        data = bytearray()
        for frame in range(frames):
            t = frame / RATE
            note = next(((freq, start) for freq, start in reversed(notes) if t >= start), (440.0, 0.0))
            frequency, start = note
            local = t - start
            fade_in = min(1.0, local / 0.035)
            fade_out = 1.0 if loop else min(1.0, max(0.0, (duration - t) / 0.09))
            envelope = fade_in * fade_out
            fundamental = math.sin(math.tau * frequency * t)
            overtone = 0.28 * math.sin(math.tau * frequency * 2 * t)
            value = int(max(-1.0, min(1.0, (fundamental + overtone) * volume * envelope)) * 32767)
            data.extend(struct.pack("<h", value))
        out.writeframes(data)


def main() -> None:
    ROOT.mkdir(parents=True, exist_ok=True)
    write_tone(ROOT / "collect.wav", [(880, 0), (1320, 0.08)], 0.32, 0.25)
    write_tone(ROOT / "success.wav", [(523, 0), (659, 0.11), (784, 0.22), (1047, 0.36)], 0.62, 0.2)
    write_tone(ROOT / "error.wav", [(220, 0), (196, 0.12)], 0.35, 0.16)
    write_tone(ROOT / "travel.wav", [(440, 0), (660, 0.09), (880, 0.2), (1100, 0.33)], 0.55, 0.13)
    write_tone(ROOT / "jump.wav", [(330, 0), (494, 0.08)], 0.24, 0.13)
    progression = [220, 261.63, 329.63, 392, 329.63, 261.63, 196, 246.94]
    notes = [(freq, index * 1.5) for index, freq in enumerate(progression)]
    write_tone(ROOT / "world_theme.wav", notes, 12.0, 0.055, loop=True)
    print(f"Generated {len(list(ROOT.glob('*.wav')))} original WAV files at {ROOT}")


if __name__ == "__main__":
    main()
