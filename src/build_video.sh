#!/usr/bin/env bash
# build_video.sh — assembles "Astral Age" (pilot for an 80s New Age space
# magic fantasy series) from the 8 original stills in frames/ into a
# vertical 1080x1920 MP4 with an original synthesized synth-pad soundtrack.
#
# Pipeline:
#   1. Each still becomes a ~7.3 s clip with a slow Ken Burns zoom (zoompan).
#   2. Clips are joined with 0.8 s crossfades (xfade), total ~52.8 s.
#   3. An ambient pad is synthesized from layered sine oscillators plus
#      filtered noise (no borrowed music), faded in and out.
#   4. Video + audio are muxed to video.mp4 (H.264 + AAC, <= 100 MiB).
#   5. keyframes.jpg is made with the EXACT commands from competition.yaml.
#
# Usage: ./src/build_video.sh   (run from the repo root)
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

FRAMES=(frames/shot-1.jpg frames/shot-2.jpg frames/shot-3.jpg frames/shot-4.jpg
        frames/shot-5.jpg frames/shot-6.jpg frames/shot-7.jpg frames/shot-8.jpg)
CLIP_LEN=7.3     # seconds per zoompan clip (includes 0.8 s fade overlap)
FADE=0.8         # crossfade duration between shots
FPS=30
W=1080
H=1920

# --- 0. Normalise frame filenames (short, stable names) -------------------
i=1
for f in frames/media-generation-shot-*.jpg; do
  [ -e "$f" ] || continue
  mv -n "$f" "frames/shot-$i.jpg" || true
  i=$((i + 1))
done

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# --- 1. One slow-zoom clip per still --------------------------------------
echo "Building 8 zoom clips..."
n=0
for img in "${FRAMES[@]}"; do
  n=$((n + 1))
  ffmpeg -v error -y -loop 1 -i "$img" \
    -vf "scale=${W}:${H}:force_original_aspect_ratio=increase,crop=${W}:${H},zoompan=z='1+0.00045*on':d=$((FPS * 7 + 9)):s=${W}x${H}:fps=${FPS}" \
    -t "$CLIP_LEN" -c:v libx264 -pix_fmt yuv420p -r "$FPS" \
    "$TMP/clip-$n.mp4"
done

# --- 2. Crossfade the clips into one timeline -----------------------------
# Total = 8*7.3 - 7*0.8 = 52.8 s; shot boundaries land at 6.5 s multiples,
# so the 8 keyframe samples (3.3, 9.9, 16.5, ...) each sit mid-shot.
echo "Crossfading clips..."
FILTER="[0:v][1:v]xfade=transition=fade:duration=${FADE}:offset=6.5[x1]"
OFFSET=13.0
for k in 2 3 4 5 6 7; do
  FILTER="${FILTER};[x$((k-1))][$k:v]xfade=transition=fade:duration=${FADE}:offset=${OFFSET}[x$k]"
  OFFSET=$(awk -v o="$OFFSET" 'BEGIN { printf "%.1f", o + 6.5 }')
done
ffmpeg -v error -y \
  -i "$TMP/clip-1.mp4" -i "$TMP/clip-2.mp4" -i "$TMP/clip-3.mp4" -i "$TMP/clip-4.mp4" \
  -i "$TMP/clip-5.mp4" -i "$TMP/clip-6.mp4" -i "$TMP/clip-7.mp4" -i "$TMP/clip-8.mp4" \
  -filter_complex "$FILTER" -map "[x7]" -c:v libx264 -pix_fmt yuv420p -r "$FPS" \
  "$TMP/video-only.mp4"

DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$TMP/video-only.mp4")
echo "Video-only duration: $DUR s"

# --- 3. Original ambient synth pad (sine layers + airy noise) -------------
# A-major-ish pad: A2, E3, A3, C#4, E4 with slow tremolo swells, a high
# shimmer voice, and low-passed noise for air. All synthesized, nothing sampled.
echo "Synthesizing soundtrack..."
ffmpeg -v error -y \
  -f lavfi -i "sine=frequency=110:duration=$DUR" \
  -f lavfi -i "sine=frequency=164.81:duration=$DUR" \
  -f lavfi -i "sine=frequency=220:duration=$DUR" \
  -f lavfi -i "sine=frequency=277.18:duration=$DUR" \
  -f lavfi -i "sine=frequency=329.63:duration=$DUR" \
  -f lavfi -i "sine=frequency=880:duration=$DUR" \
  -f lavfi -i "anoisesrc=color=pink:duration=$DUR" \
  -filter_complex "\
[0:a]volume=0.30,tremolo=f=0.10:d=0.45[a0];\
[1:a]volume=0.22,tremolo=f=0.11:d=0.45[a1];\
[2:a]volume=0.26,tremolo=f=0.12:d=0.45[a2];\
[3:a]volume=0.16,tremolo=f=0.13:d=0.45[a3];\
[4:a]volume=0.14,tremolo=f=0.15:d=0.45[a4];\
[5:a]volume=0.05,tremolo=f=0.23:d=0.6,vibrato=f=4:d=0.4[a5];\
[6:a]lowpass=f=1200,volume=0.035[a6];\
[a0][a1][a2][a3][a4][a5][a6]amix=inputs=7:normalize=0,afade=t=in:st=0:d=3,afade=t=out:st=$(awk -v d="$DUR" 'BEGIN { printf "%.2f", d - 4 }'):d=4,volume=0.9[aout]" \
  -map "[aout]" -c:a aac -b:a 128k "$TMP/audio.m4a"

# --- 4. Mux ----------------------------------------------------------------
ffmpeg -v error -y -i "$TMP/video-only.mp4" -i "$TMP/audio.m4a" \
  -map 0:v -map 1:a -c:v copy -c:a copy -shortest video.mp4
echo "video.mp4: $(stat -c%s video.mp4) bytes"

# --- 5. keyframes.jpg — EXACT commands from competition.yaml --------------
echo "Making keyframes.jpg..."
KF="$TMP/keyframes"
mkdir -p "$KF"
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 video.mp4)
for i in 0 1 2 3 4 5 6 7; do
  T=$(awk -v i=$i -v d="$D" 'BEGIN { printf "%.3f", (i + 0.5) * d / 8 }')
  ffmpeg -v error -y -ss "$T" -i video.mp4 -frames:v 1 \
    -vf "scale=248:441:force_original_aspect_ratio=decrease,pad=248:441:(ow-iw)/2:(oh-ih)/2:black" "$KF/still-$i.png"
done
ffmpeg -v error -y -i "$KF/still-%d.png" -vf "tile=4x2:padding=4:color=black" -frames:v 1 -q:v 3 keyframes.jpg
KF_SIZE=$(stat -c%s keyframes.jpg)
echo "keyframes.jpg: $KF_SIZE bytes"
if [ "$KF_SIZE" -gt 1048576 ]; then
  echo "keyframes.jpg over 1 MiB, re-encoding at -q:v 8"
  ffmpeg -v error -y -i "$KF/still-%d.png" -vf "tile=4x2:padding=4:color=black" -frames:v 1 -q:v 8 keyframes.jpg
  echo "keyframes.jpg now: $(stat -c%s keyframes.jpg) bytes"
fi

ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_type,codec_name,width,height -of default=noprint_wrappers=1 video.mp4
echo "Done."
