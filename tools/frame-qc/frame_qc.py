#!/usr/bin/env python3
"""Extract frames from a video and tile them into contact sheets for QC."""
import argparse, math, shutil, subprocess, sys
from pathlib import Path

def probe_duration(video: Path) -> float:
    out = subprocess.check_output([
        'ffprobe','-v','error','-show_entries','format=duration',
        '-of','default=noprint_wrappers=1:nokey=1',str(video)], text=True)
    return float(out.strip())

def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('video', type=Path)
    ap.add_argument('--interval', type=float, default=0.5, help='seconds between frames')
    ap.add_argument('--cols', type=int, default=6)
    ap.add_argument('--rows', type=int, default=6)
    ap.add_argument('--width', type=int, default=320, help='tile width in pixels')
    ap.add_argument('--out', type=Path, default=Path('qc'))
    args = ap.parse_args()
    if not shutil.which('ffmpeg') or not shutil.which('ffprobe'):
        print('ffmpeg/ffprobe not found on PATH', file=sys.stderr); return 1
    if not args.video.exists():
        print(f'not found: {args.video}', file=sys.stderr); return 1
    duration = probe_duration(args.video)
    frames = max(1, math.ceil(duration / args.interval))
    per_sheet = args.cols * args.rows
    sheets = math.ceil(frames / per_sheet)
    args.out.mkdir(parents=True, exist_ok=True)
    vf = (f"fps=1/{args.interval},scale={args.width}:-1,"
          f"tile={args.cols}x{args.rows}:margin=4:padding=4")
    cmd = ['ffmpeg','-y','-i',str(args.video),'-vf',vf,
           '-frames:v',str(sheets),str(args.out/'sheet-%03d.jpg')]
    subprocess.run(cmd, check=True)
    print(f'{duration:.1f}s video -> {frames} frames, {sheets} sheet(s) in {args.out}/')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
