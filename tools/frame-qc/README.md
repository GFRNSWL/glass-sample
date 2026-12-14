# frame-qc

A small command-line tool for AI video quality checks. It extracts frames from a video at a fixed interval and tiles them into contact sheets, so every frame can be inspected at a glance instead of scrubbing the timeline.

## Usage

```bash
python3 frame_qc.py input.mp4 --interval 0.5 --cols 6 --out qc/
```

Requires Python 3.10+ and ffmpeg on PATH. No third-party packages.

## Why

Generated video often hides defects between keyframes: face drift, hand artifacts, text corruption. A full contact sheet makes those defects visible in one image and easy to archive with the project.
