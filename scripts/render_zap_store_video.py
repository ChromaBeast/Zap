"""Compose a 20-second store preview from genuine Android screen recordings."""
from array import array
from pathlib import Path
import json
import math
import subprocess
import wave

ROOT = Path(__file__).resolve().parents[1]
VIDEO = ROOT / "assets/banners/play-store/video"


def run(*args):
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *args], check=True)


def score():
    """Original, quiet five-chord bell bed; no third-party samples."""
    rate = 48000
    count = rate * 20
    audio = [0.0] * count
    chords = [(62, 66, 69), (59, 62, 66), (55, 59, 62), (57, 61, 64), (62, 66, 69)]
    for chord_i, chord in enumerate(chords):
        for note_i, note in enumerate(chord):
            start = int((chord_i * 4 + note_i * 0.32) * rate)
            frequency = 440 * 2 ** ((note - 69) / 12)
            for k in range(min(int(5 * rate), count - start)):
                t = k / rate
                envelope = min(t / 0.045, 1) * math.exp(-1.15 * t)
                tone = math.sin(2 * math.pi * frequency * t)
                tone += 0.16 * math.sin(4 * math.pi * frequency * t)
                audio[start + k] += 0.045 * envelope * tone
    pcm = array("h")
    for i, sample in enumerate(audio):
        fade = min(i / (rate * 0.6), (count - i) / (rate * 1.4), 1)
        value = int(max(-1, min(1, sample * fade)) * 32767)
        pcm.extend((value, value))
    with wave.open(str(VIDEO / "original-score.wav"), "wb") as wav:
        wav.setnchannels(2)
        wav.setsampwidth(2)
        wav.setframerate(rate)
        wav.writeframes(pcm.tobytes())


scenes = [
    ("00-intro", 2, None, None),
    ("01-recipients", 5, "recipients-raw.mp4", "crop=720:784:0:296,scale=650:708"),
    ("02-files", 5, "files-fixed-raw.mp4", "crop=720:790:0:60,scale=650:714"),
    ("03-qr", 5, "qr-raw.mp4", "crop=720:940:0:352,scale=620:810"),
    ("04-outro", 3, None, None),
]

for name, duration, footage, crop in scenes:
    inputs = ["-loop", "1", "-framerate", "30", "-i", str(VIDEO / f"{name}.png")]
    fade = f"fade=t=in:st=0:d=0.2:color=0x111110,fade=t=out:st={duration - 0.2}:d=0.2:color=0x111110"
    if footage:
        inputs += ["-i", str(VIDEO / footage)]
        x, y = (1110, 110) if name == "03-qr" else (1100, 186)
        filters = (
            f"[0:v]setsar=1[bg];"
            f"[1:v]setpts=PTS-STARTPTS,fps=30,{crop},setsar=1,"
            "tpad=stop_mode=clone:stop_duration=5[screen];"
            f"[bg][screen]overlay={x}:{y}:shortest=1,{fade},format=yuv420p[out]"
        )
    else:
        filters = f"[0:v]setsar=1,{fade},format=yuv420p[out]"
    run(*inputs, "-filter_complex", filters, "-map", "[out]", "-an", "-t", str(duration),
        "-r", "30", "-c:v", "libx264", "-preset", "medium", "-crf", "18",
        "-movflags", "+faststart", str(VIDEO / f"{name}-segment.mp4"))
    print(f"Rendered {name}: {duration} seconds", flush=True)

concat = VIDEO / "segments.txt"
concat.write_text("".join(f"file '{name}-segment.mp4'\n" for name, *_ in scenes), encoding="utf-8")
score()
run("-f", "concat", "-safe", "0", "-i", str(concat), "-i", str(VIDEO / "original-score.wav"),
    "-map", "0:v:0", "-map", "1:a:0", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k",
    "-t", "20", "-movflags", "+faststart", str(VIDEO / "zap-intro-20s-1920x1080.mp4"))
info = subprocess.check_output([
    "ffprobe", "-v", "error", "-show_entries", "format=duration:stream=codec_name,width,height,r_frame_rate",
    "-of", "json", str(VIDEO / "zap-intro-20s-1920x1080.mp4")], text=True)
print(info)
