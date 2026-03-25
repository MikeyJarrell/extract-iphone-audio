# Extract iPhone Audio

A macOS app that extracts high-quality audio from iPhone videos.

## The problem

iPhones record two audio tracks in video files:

1. **AAC stereo** — a processed, compressed track
2. **Apple Positional Audio (`apac`)** — the raw spatial audio from the iPhone's multiple microphones

When you export audio from Final Cut Pro, QuickTime, or most other tools (including ffmpeg), you get the inferior AAC track. The `apac` codec is proprietary and not supported by ffmpeg. This results in noticeably worse audio quality — it can sound like aggressive noise cancellation or processing artifacts.

QuickTime *plays* the good spatial audio track, but *exports* the bad one.

## The solution

This app uses Apple's native AVFoundation framework to decode the spatial audio track and export it as a lossless 24-bit 48kHz stereo WAV file — the same quality you hear during playback.

## Usage

1. Double-click **Extract iPhone Audio.app**
2. Select one or more iPhone video files (`.mov` or `.mp4`)
3. Click **Open**
4. A WAV file appears next to each original (e.g., `IMG_9854.mov` → `IMG_9854_audio.wav`)
5. Import the WAV into Final Cut Pro, DaVinci Resolve, or any editor

## Building from source

Requires macOS with Xcode command line tools installed.

```bash
chmod +x build.sh
./build.sh
```

The app will be in the `build/` directory.

## Installing on another Mac

Copy the `.app` to the other machine. On first launch, you may need to clear the quarantine flag:

```bash
xattr -cr "Extract iPhone Audio.app"
```

Or right-click → Open → Open (to bypass Gatekeeper once).

## Command-line usage

The Swift tool also works standalone:

```bash
# Build just the CLI tool
swiftc -O -o extract_iphone_audio extract_iphone_audio.swift -framework AVFoundation -framework CoreMedia

# Extract audio from a video
./extract_iphone_audio video.mov
```

## How it works

The tool inspects all audio tracks in the video file and selects the one with the most channels (the spatial audio track, if present). It then uses AVFoundation's native `apac` decoder to convert the spatial audio to 24-bit stereo PCM, written as a standard WAV file.

If no spatial audio track is found, it falls back to the standard AAC track.

## Requirements

- macOS (uses Apple's AVFoundation framework)
- Xcode command line tools (for building from source only)
