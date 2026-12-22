#!/usr/bin/env bash
# BrickWhisper GitHub production: storyboard panel -> animated scene clips.
# Jalur saat generate klip AI tidak tersedia (mis. gerbang region Muse):
# crop panel Scene1-9 dari storyboard grid, zoompan halus 1080x1920 HD 24fps
# +-10 dtk/scene, audio klik LEGO dipinjam dari scene existing.
# Scene yang sudah ada TIDAK ditimpa. Kualitas di bawah klip AI (gambar
# diam bergerak kamera, bukan aksi bangun) — catat di laporan produksi.
#
# Usage: scripts/storyboard-to-scenes.sh <storyboard.png> <scenes-dir> [audio-source.mp4]
# Env: SCENES="6 7 8 9" (default: semua yang belum ada), DUR=10, FPS=24,
#      LABEL_CROP=0.15 (fraksi atas panel dibuang: label "6 Stone Walls"),
#      WIDTH/HEIGHT=1080/1920, PRESET=ultrafast CRF=23
# Layout storyboard standar BrickWhisper (1120x2240): hero di atas,
# lalu grid 3x3 panel. Fraksi di bawah relatif terhadap ukuran gambar.
set -euo pipefail
SB="${1:?storyboard png}"; OUT="${2:?scenes dir}"; AUDIO_SRC="${3:-}"
DUR="${DUR:-10}"; FPS="${FPS:-24}"; LABEL_CROP="${LABEL_CROP:-0.15}"
PRESET="${PRESET:-ultrafast}"; CRF="${CRF:-23}"
WIDTH="${WIDTH:-1080}"; HEIGHT="${HEIGHT:-1920}"
SUPER_W=$((WIDTH*2)); SUPER_H=$((HEIGHT*2))
mkdir -p "$OUT"
[ -f "$SB" ] || { echo "MISSING storyboard $SB" >&2; exit 1; }
# Audio klik: dari argumen, atau scene existing pertama di OUT
if [ -z "$AUDIO_SRC" ]; then
  for i in 1 2 3 4 5 6 7 8 9; do
    [ -f "$OUT/scene$i.mp4" ] && { AUDIO_SRC="$OUT/scene$i.mp4"; break; }
  done
fi
# Panel grid fractions (x0 per kolom, y0 per baris, w, h)
COLX=(0.032 0.349 0.666); ROWY=(0.308 0.540 0.762); PW=0.302; PH=0.216
for i in ${SCENES:-1 2 3 4 5 6 7 8 9}; do
  [ -f "$OUT/scene$i.mp4" ] && { echo "scene$i exists, skip"; continue; }
  col=$(( (i-1) % 3 )); row=$(( (i-1) / 3 ))
  # Crop panel, buang label atas, ambil tengah 9:16, upscale 2x lalu
  # zoompan (hindari jitter: render 2x target, turun ke WIDTHxHEIGHT)
  VF="crop=iw*$PW:ih*$PH:iw*${COLX[$col]}:ih*${ROWY[$row]}"
  VF+=",crop=iw:ih*(1-$LABEL_CROP):0:ih*$LABEL_CROP"
  VF+=",crop=ih*9/16:ih:(iw-ih*9/16)/2:0,scale=$SUPER_W:$SUPER_H:flags=lanczos"
  VF+=",zoompan=z='min(1+0.0012*on,1.30)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=$((DUR*FPS)):s=${WIDTH}x${HEIGHT}:fps=$FPS,setsar=1"
  if [ -n "$AUDIO_SRC" ] && ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$AUDIO_SRC" | grep -q .; then
    # Loop audio klik scene existing, fade in/out, samakan durasi
    ffmpeg -v error -y -loop 1 -i "$SB" -stream_loop -1 -i "$AUDIO_SRC" \
      -filter_complex "[0:v]$VF[v];[1:a]atrim=0:$DUR,asetpts=PTS-STARTPTS,aresample=24000,aformat=channel_layouts=mono,afade=t=in:d=0.3,afade=t=out:st=$(awk "BEGIN{print $DUR-0.5}"):d=0.5[a]" \
      -map "[v]" -map "[a]" -t "$DUR" -c:v libx264 -preset "$PRESET" -crf "$CRF" \
      -pix_fmt yuv420p -c:a aac -b:a 96k "$OUT/scene$i.mp4"
  else
    ffmpeg -v error -y -loop 1 -i "$SB" -f lavfi -t "$DUR" -i anullsrc=r=24000:cl=mono \
      -filter_complex "[0:v]$VF[v]" -map "[v]" -map 1:a -t "$DUR" \
      -c:v libx264 -preset "$PRESET" -crf "$CRF" -pix_fmt yuv420p \
      -c:a aac -b:a 96k "$OUT/scene$i.mp4"
  fi
  echo "scene$i animated from storyboard panel"
done
ls -la "$OUT"/scene*.mp4
