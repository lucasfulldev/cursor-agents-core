#!/usr/bin/env python3
"""Converte áudio (ogg/opus do WhatsApp inclusive) para wav 16 kHz mono."""

import sys
import wave


def main() -> int:
    if len(sys.argv) != 3:
        print("uso: ogg_para_wav.py <entrada> <saida.wav>", file=sys.stderr)
        return 2
    try:
        import av
    except ImportError:
        print(
            "falta o pacote av. Instale com: python3 -m pip install --user av",
            file=sys.stderr,
        )
        return 127

    src, dst = sys.argv[1], sys.argv[2]
    container = av.open(src)
    if not container.streams.audio:
        print(f"sem trilha de áudio em {src}", file=sys.stderr)
        return 1
    stream = container.streams.audio[0]
    resampler = av.AudioResampler(format="s16", layout="mono", rate=16000)
    samples = 0
    with wave.open(dst, "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(16000)
        frames = []
        for frame in container.decode(stream):
            frames.extend(resampler.resample(frame))
        frames.extend(resampler.resample(None))
        for frame in frames:
            wav.writeframes(bytes(frame.planes[0]))
            samples += frame.samples
    if samples == 0:
        print(f"áudio vazio: {src}", file=sys.stderr)
        return 1
    print(f"wav {dst} {samples / 16000:.1f}s", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
