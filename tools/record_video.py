#!/usr/bin/env python3
"""Enregistre une vidéo MP4 de cheminee : capture le vrai terminal (ConPTY),
rend les trames ANSI en 1280x720, et y mêle la bande-son synthétisée (MIDI + craquements).

Dépendances (dev uniquement) : pywinpty, Pillow, fonttools, ffmpeg dans le PATH.
Le rendu vidéo se fait sans capture d'écran : chaque frame ANSI est peinte en pixels.
"""
import sys, os, time, re, subprocess, base64
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parent.parent
EXE = ROOT / "cheminee.exe"
OUT = ROOT / "cheminee.mp4"
TMP = Path(os.environ.get("TEMP", ".")) / "cheminee_record"
TMP.mkdir(parents=True, exist_ok=True)

try:
    from winpty import PtyProcess
except Exception:
    sys.path.insert(0, r"C:\Users\elekt\AppData\Local\Temp\opencode\pylibs")
    from winpty import PtyProcess

COLS, ROWS = 128, 36
CW, CH = 10, 20
FPS = 24
DURATION = 30.0
# Pressions sur [f] : « remettre des logs dans le feu ».
KEYS = [(5.5, "f"), (15.5, "f"), (24.5, "f")]
START = "\x1b[?2026h"
END = "\x1b[?2026l"

# --- 1. Bande-son synthétisée par cheminee (MIDI -> WAV) ---
def make_soundtrack(path: Path):
    subprocess.run([str(EXE), "--wav-out", str(path)], cwd=str(ROOT), check=True, stdout=subprocess.DEVNULL)

# --- 2. Capture des trames ANSI depuis le vrai terminal (ConPTY) ---
def capture_frames():
    proc = PtyProcess.spawn([str(EXE), "--no-music", "--warm", "6.0"], dimensions=(ROWS, COLS), cwd=str(ROOT))
    frames = []
    buf = ""
    t0 = None
    ki = 0
    deadline = None
    while True:
        try:
            data = proc.read(65536)
        except EOFError:
            break
        if not data:
            continue
        now = time.time()
        buf += data
        while True:
            i = buf.find(START)
            if i < 0:
                buf = buf[-len(START):]
                break
            j = buf.find(END, i)
            if j < 0:
                buf = buf[i:]
                break
            frame = buf[i:j + len(END)]
            buf = buf[j + len(END):]
            if t0 is None:
                t0 = now
                deadline = t0 + DURATION
            frames.append((now - t0, frame))
        if t0 is not None:
            el = now - t0
            while ki < len(KEYS) and el >= KEYS[ki][0]:
                proc.write(KEYS[ki][1]); ki += 1
            if el >= DURATION:
                break
    proc.write("q")
    t_end = time.time() + 3.0
    while time.time() < t_end and proc.isalive():
        try:
            proc.read(65536)
        except Exception:
            break
        time.sleep(0.02)
    print(f"capturé {len(frames)} trames sur {frames[-1][0]:.2f}s")
    return frames

# --- 3. Rendu ANSI -> pixels ---
FONT_MONO = r"C:\Windows\Fonts\CascadiaMono.ttf"
FONT_SYM = r"C:\Windows\Fonts\seguisym.ttf"
COV = set(TTFont(FONT_MONO).getBestCmap().keys())
SCOV = set(TTFont(FONT_SYM).getBestCmap().keys())
FONT = ImageFont.truetype(FONT_MONO, 16)
SYMFONT = ImageFont.truetype(FONT_SYM, 16)
SGR = re.compile(r"\x1b\[([0-9;]*)m")
POS = re.compile(r"\x1b\[(\d+);1H")

def parse_frame(frame):
    parts = POS.split(frame)
    rows = [[(" ", 0xFFFFFF, 0x000000, False)] * COLS for _ in range(ROWS)]
    for ri in range(1, len(parts), 2):
        r = int(parts[ri]) - 1
        if not (0 <= r < ROWS):
            continue
        content = parts[ri + 1]
        row = list(rows[r])
        fg = 0xFFFFFF; bg = 0x000000; bold = False
        col = 0; i = 0; n = len(content)
        while i < n and col < COLS:
            if content[i] == "\x1b":
                m = SGR.match(content, i)
                if not m:
                    i += 1; continue
                params = [int(x) if x else 0 for x in m.group(1).split(";")] if m.group(1) else [0]
                k = 0
                while k < len(params):
                    p = params[k]
                    if p == 0:
                        fg = 0xFFFFFF; bg = 0x000000; bold = False; k += 1
                    elif p == 1:
                        bold = True; k += 1
                    elif p == 38 and k + 4 < len(params) and params[k + 1] == 2:
                        fg = (params[k + 2] << 16) | (params[k + 3] << 8) | params[k + 4]; k += 5
                    elif p == 48 and k + 4 < len(params) and params[k + 1] == 2:
                        bg = (params[k + 2] << 16) | (params[k + 3] << 8) | params[k + 4]; k += 5
                    else:
                        k += 1
                i = m.end()
                continue
            row[col] = (content[i], fg, bg, bold)
            col += 1; i += 1
        rows[r] = row
    return rows

def render(rows):
    img = Image.new("RGB", (COLS * CW, ROWS * CH), (5, 5, 6))
    d = ImageDraw.Draw(img)
    for y, row in enumerate(rows):
        bg = row[0][2]
        d.rectangle([0, y * CH, COLS * CW, (y + 1) * CH - 1], fill=((bg >> 16) & 255, (bg >> 8) & 255, bg & 255))
    for y, row in enumerate(rows):
        yy = y * CH - 2
        for x, (ch, fg, bg, bold) in enumerate(row):
            if ch == " " or ch == "\x00":
                continue
            f = FONT
            oc = ord(ch)
            if oc not in COV:
                f = SYMFONT if oc in SCOV else FONT
            col = ((fg >> 16) & 255, (fg >> 8) & 255, fg & 255)
            if bold:
                d.text((x * CW, yy), ch, font=f, fill=col, stroke_width=1, stroke_fill=col)
            else:
                d.text((x * CW, yy), ch, font=f, fill=col)
    return img

def main():
    soundtrack = TMP / "soundtrack.wav"
    print("1/4 bande-son (MIDI -> WAV)…", flush=True)
    make_soundtrack(soundtrack)
    print("2/4 capture du terminal…", flush=True)
    frames = capture_frames()
    n_out = int(round(DURATION * FPS))
    # Sélectionne, pour chaque instant de sortie, la dernière trame capturée.
    order = []
    ci = 0
    for fi in range(n_out):
        t = fi / FPS
        while ci + 1 < len(frames) and frames[ci + 1][0] <= t:
            ci += 1
        order.append(ci)
    print(f"3/4 rendu de {n_out} images {COLS*CW}x{ROWS*CH} à {FPS} i/s…", flush=True)
    ff = subprocess.Popen([
        "ffmpeg", "-y", "-loglevel", "error",
        "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{COLS*CW}x{ROWS*CH}", "-r", str(FPS), "-i", "-",
        "-i", str(soundtrack),
        "-filter_complex", "[1:a]aresample=44100,adelay=600:all=1,atrim=0:30,afade=t=out:st=27.5:d=2.5[a]",
        "-map", "0:v:0", "-map", "[a]", "-t", str(DURATION),
        "-c:v", "libx264", "-preset", "fast", "-crf", "20", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", str(OUT),
    ], stdin=subprocess.PIPE)
    last_ci = -1
    last_bytes = None
    t_start = time.time()
    for fi, ci in enumerate(order):
        if ci == last_ci and last_bytes is not None:
            raw = last_bytes
        else:
            img = render(parse_frame(frames[ci][1]))
            raw = img.tobytes()
            last_ci = ci; last_bytes = raw
        ff.stdin.write(raw)
        if fi % 120 == 0:
            print(f"   image {fi}/{n_out} ({time.time()-t_start:.0f}s)", flush=True)
    ff.stdin.close()
    rc = ff.wait()
    print(f"4/4 ffmpeg rc={rc}; vidéo : {OUT} ({OUT.stat().st_size/1024/1024:.1f} Mo)" if OUT.exists() else f"ffmpeg rc={rc}, sortie absente", flush=True)

if __name__ == "__main__":
    main()
