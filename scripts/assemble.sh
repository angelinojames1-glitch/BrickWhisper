#!/usr/bin/env bash
# BrickWhisper final assembly — standar tetap.
# Usage:
#   scripts/assemble.sh <House> "<English title>" <scenes-dir> [assets-dir] [out-dir]
# scenes-dir berisi scene1.mp4 .. scene9.mp4 (klip generate mentah).
# assets-dir berisi logo_watermark.png (wajib) dan logo.png (untuk ending card,
# fallback logo_watermark.png). Output: <out-dir>/BrickWhisper_<House>_Final_Hook.mp4
set -euo pipefail

HOUSE="${1:?house name, mis. Kangba}"
TITLE="${2:?English title overlay}"
SCENES="${3:?scenes dir berisi scene1.mp4..scene9.mp4}"
ASSETS="${4:-assets}"
OUT="${5:-out}"
FONT="${FONT:-/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUT" "$WORK/trimmed"

for i in 1 2 3 4 5 6 7 8 9; do
  [ -f "$SCENES/scene$i.mp4" ] || { echo "MISSING $SCENES/scene$i.mp4" >&2; exit 1; }
done
[ -f "$ASSETS/logo_watermark.png" ] || { echo "MISSING $ASSETS/logo_watermark.png" >&2; exit 1; }
LOGO="$ASSETS/logo.png"; [ -f "$LOGO" ] || LOGO="$ASSETS/logo_watermark.png"

has_audio() { ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$1" | grep -q .; }

# 1) Trim 0,3 dtk kepala tiap klip (buang frame poster storyboard), normalisasi
#    720x1280/24fps, audio AAC 24kHz mono. Klip tanpa audio diberi senyap.
for i in 1 2 3 4 5 6 7 8 9; do
  if has_audio "$SCENES/scene$i.mp4"; then
    ffmpeg -y -v error -ss 0.3 -i "$SCENES/scene$i.mp4" \
      -vf "scale=720:1280:force_original_aspect_ratio=increase,crop=720:1280,fps=24" \
      -c:v libx264 -crf 23 -preset medium -pix_fmt yuv420p \
      -c:a aac -ar 24000 -ac 1 "$WORK/trimmed/scene$i.mp4"
  else
    ffmpeg -y -v error -ss 0.3 -i "$SCENES/scene$i.mp4" \
      -f lavfi -i anullsrc=r=24000:cl=mono \
      -vf "scale=720:1280:force_original_aspect_ratio=increase,crop=720:1280,fps=24" \
      -map 0:v -map 1:a -shortest \
      -c:v libx264 -crf 23 -preset medium -pix_fmt yuv420p \
      -c:a aac -ar 24000 -ac 1 "$WORK/trimmed/scene$i.mp4"
  fi
done

# Escape karakter khusus drawtext pada judul.
ESC_TITLE=$(printf '%s' "$TITLE" | sed -e 's/\\/\\\\/g' -e "s/'/\\\\'/g" -e 's/:/\\:/g' -e 's/%/\\%/g')

# 2) Hook 2 dtk dari Scene 9 + judul Inggris + watermark 150px kanan bawah offset 16.
ffmpeg -y -v error -i "$WORK/trimmed/scene9.mp4" -i "$ASSETS/logo_watermark.png" \
  -filter_complex "[0:v]trim=0:2,setpts=PTS-STARTPTS,drawtext=fontfile=$FONT:text='$ESC_TITLE':fontsize=44:fontcolor=white:borderw=3:bordercolor=black:x=(w-text_w)/2:y=90[v];[1:v]scale=150:-1[wm];[v][wm]overlay=W-w-16:H-h-16" \
  -t 2 -c:v libx264 -crf 23 -preset medium -pix_fmt yuv420p \
  -c:a aac -ar 24000 -ac 1 "$WORK/trimmed/hook.mp4"

# 3) Scene 9 ber-watermark (tanpa judul).
ffmpeg -y -v error -i "$WORK/trimmed/scene9.mp4" -i "$ASSETS/logo_watermark.png" \
  -filter_complex "[1:v]scale=150:-1[wm];[0:v][wm]overlay=W-w-16:H-h-16" \
  -c:v libx264 -crf 23 -preset medium -pix_fmt yuv420p \
  -c:a aac -ar 24000 -ac 1 "$WORK/trimmed/scene9_wm.mp4"

# 4) Ending card logo 3 dtk.
ffmpeg -y -v error -loop 1 -i "$LOGO" -f lavfi -i anullsrc=r=24000:cl=mono \
  -filter_complex "[0:v]scale=720:1280:force_original_aspect_ratio=decrease,pad=720:1280:(ow-iw)/2:(oh-ih)/2,fps=24" \
  -t 3 -c:v libx264 -crf 23 -pix_fmt yuv420p -c:a aac -shortest "$WORK/trimmed/ending.mp4"

# 5) Concat filter re-encode penuh (jangan stream copy): hook, Scene1-8,
#    Scene9_wm, ending. Target final +-92,6 dtk.
FINAL="$OUT/BrickWhisper_${HOUSE}_Final_Hook.mp4"
ffmpeg -y -v error \
  -i "$WORK/trimmed/hook.mp4" \
  -i "$WORK/trimmed/scene1.mp4" -i "$WORK/trimmed/scene2.mp4" \
  -i "$WORK/trimmed/scene3.mp4" -i "$WORK/trimmed/scene4.mp4" \
  -i "$WORK/trimmed/scene5.mp4" -i "$WORK/trimmed/scene6.mp4" \
  -i "$WORK/trimmed/scene7.mp4" -i "$WORK/trimmed/scene8.mp4" \
  -i "$WORK/trimmed/scene9_wm.mp4" -i "$WORK/trimmed/ending.mp4" \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a][3:v][3:a][4:v][4:a][5:v][5:a][6:v][6:a][7:v][7:a][8:v][8:a][9:v][9:a][10:v][10:a]concat=n=11:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -r 24 -c:v libx264 -crf 23 -preset medium \
  -pix_fmt yuv420p -c:a aac -ar 24000 -ac 1 "$FINAL"

# 6) Cek ffprobe: durasi, dimensi, drift A/V < 1 dtk.
ffprobe -v error -show_entries format=duration,size \
  -show_entries stream=codec_type,width,height,r_frame_rate,duration \
  -of default=noprint_wrappers=1 "$FINAL"
VDUR=$(ffprobe -v error -select_streams v:0 -show_entries stream=duration -of csv=p=0 "$FINAL")
ADUR=$(ffprobe -v error -select_streams a:0 -show_entries stream=duration -of csv=p=0 "$FINAL")
awk -v v="$VDUR" -v a="$ADUR" 'BEGIN{d=v-a; if(d<0)d=-d; printf "A/V drift: %.3fs\n", d; exit (d<1?0:1)}' \
  || { echo "FAIL: drift A/V >= 1 detik" >&2; exit 1; }
echo "OK $FINAL"
