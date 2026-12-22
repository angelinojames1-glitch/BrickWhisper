#!/usr/bin/env bash
# BrickWhisper final assembly — standar tetap, SINGLE-PASS (optimasi 2026-12-22).
# Satu filter_complex, satu encode: trim 0,3 dtk + scale sekali + hook +
# watermark FULL DURATION (hook+Scene1-9+ending, standar 2026-12-22) +
# ending + concat di graph yang sama. Tidak ada file antara,
# tidak ada re-encode per klip (dulu 13 encode, kini 1).
# Usage: scripts/assemble.sh <House> "<English title>" <scenes-dir> [assets-dir] [out-dir]
# Env: WIDTH/HEIGHT (default 1080/1920 Full HD vertikal, standar 2026-12-22),
#      PRESET (default ultrafast; superfast/veryfast = file lebih kecil),
#      CRF (28; HD ultrafast crf26=52,7MB, crf28=41,1MB), THREADS (0=auto), ENCODER (libx264; h264_nvenc/qsv/videotoolbox
#      bila hardware ada — cek `ffmpeg -encoders`, fallback manual ke libx264).
set -euo pipefail
HOUSE="${1:?house name}"; TITLE="${2:?English title}"; SCENES="${3:?scenes dir}"
ASSETS="${4:-assets}"; OUT="${5:-out}"
FONT="${FONT:-/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf}"
PRESET="${PRESET:-ultrafast}"; CRF="${CRF:-28}"; THREADS="${THREADS:-0}"
ENCODER="${ENCODER:-libx264}"
WIDTH="${WIDTH:-1080}"; HEIGHT="${HEIGHT:-1920}"
WM_W=$((WIDTH*225/1080)); WM_OFF=$((WIDTH*24/1080))
mkdir -p "$OUT"
for i in 1 2 3 4 5 6 7 8 9; do [ -f "$SCENES/scene$i.mp4" ] || { echo "MISSING scene$i" >&2; exit 1; }; done
[ -f "$ASSETS/logo_watermark.png" ] || { echo "MISSING logo_watermark.png" >&2; exit 1; }
LOGO="$ASSETS/logo.png"; [ -f "$LOGO" ] || LOGO="$ASSETS/logo_watermark.png"
has_audio() { ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$1" | grep -q .; }
# Auto-fit proporsional lebar: target teks <=94% WIDTH, cap 66 @1080
FONTSIZE=$(awk -v n=${#TITLE} -v w=$WIDTH 'BEGIN{f=int(w*0.94/(n*0.62)); cap=int(w*66/1080); if(f>cap)f=cap; if(f<20)f=20; print f}')
TITLE_Y=$((HEIGHT*90/1280)); BORDERW=$((WIDTH*4/1080)); [ $BORDERW -lt 2 ] && BORDERW=2
ESC_TITLE=$(printf '%s' "$TITLE" | sed -e 's/\\/\\\\/g' -e "s/'/\\\\'/g" -e 's/:/\\:/g' -e 's/%/\\%/g')

# Input: 0-8 scene1-9, 9 watermark, 10 logo ending, 11 senyap (ending/audio kosong)
INPUTS=(); for i in 1 2 3 4 5 6 7 8 9; do INPUTS+=(-i "$SCENES/scene$i.mp4"); done
INPUTS+=(-i "$ASSETS/logo_watermark.png" -loop 1 -t 3 -i "$LOGO" -f lavfi -t 12 -i anullsrc=r=24000:cl=mono)

F="[9:v]scale=$WM_W:-1[wm];"
# Scene 9 di-split: hook + scene9_wm (scale sekali, bukan encode dua kali)
for i in 1 2 3 4 5 6 7 8 9; do
  n=$((i-1))
  F+="[$n:v]trim=start=0.3,setpts=PTS-STARTPTS,scale=$WIDTH:$HEIGHT:force_original_aspect_ratio=increase,crop=$WIDTH:$HEIGHT,fps=24,setsar=1"
  if [ "$i" = 9 ]; then F+=",split=2[s9a][s9b];"; else F+="[s$i];"; fi
  if has_audio "$SCENES/scene$i.mp4"; then
    F+="[$n:a]atrim=start=0.3,asetpts=PTS-STARTPTS,aresample=24000,aformat=channel_layouts=mono"
    if [ "$i" = 9 ]; then F+=",asplit=2[a9a][a9b];"; else F+="[a$i];"; fi
  else
    F+="[11:a]atrim=0:9.7,asetpts=PTS-STARTPTS[a$i];"
  fi
done
F+="[s9a]trim=0:2,setpts=PTS-STARTPTS,drawtext=fontfile=$FONT:text='$ESC_TITLE':fontsize=$FONTSIZE:fontcolor=white:borderw=$BORDERW:bordercolor=black:x=(w-text_w)/2:y=$TITLE_Y[hook0];"
# Watermark tampil dari awal sampai selesai: 11 salinan (hook, Scene1-9, ending)
F+="[wm]split=11[wm0][wm1][wm2][wm3][wm4][wm5][wm6][wm7][wm8][wm9][wm10];"
F+="[hook0][wm0]overlay=W-w-$WM_OFF:H-h-$WM_OFF[hook];"
for i in 1 2 3 4 5 6 7 8; do F+="[s$i][wm$i]overlay=W-w-$WM_OFF:H-h-$WM_OFF[v$i];"; done
F+="[a9a]atrim=0:2,asetpts=PTS-STARTPTS[ahook];"
F+="[s9b][wm9]overlay=W-w-$WM_OFF:H-h-$WM_OFF[v9];"
F+="[10:v]scale=$WIDTH:$HEIGHT:force_original_aspect_ratio=decrease,pad=$WIDTH:$HEIGHT:(ow-iw)/2:(oh-ih)/2,fps=24,setsar=1,trim=0:3,setpts=PTS-STARTPTS[vend0];"
F+="[vend0][wm10]overlay=W-w-$WM_OFF:H-h-$WM_OFF[vend];"
F+="[11:a]atrim=0:3,asetpts=PTS-STARTPTS[aend];"
F+="[hook][ahook][v1][a1][v2][a2][v3][a3][v4][a4][v5][a5][v6][a6][v7][a7][v8][a8][v9][a9b][vend][aend]concat=n=11:v=1:a=1[v][a]"

FINAL="$OUT/BrickWhisper_${HOUSE}_Final_Hook.mp4"
# x264-params hanya untuk libx264 (keyint 48 = GOP 2 dtk @24fps, seek ramah platform)
X264=(); [ "$ENCODER" = libx264 ] && X264=(-x264-params keyint=48:min-keyint=24:scenecut=40)
time ffmpeg -y -v error -threads "$THREADS" "${INPUTS[@]}" \
  -filter_complex "$F" -map "[v]" -map "[a]" -r 24 \
  -c:v "$ENCODER" -crf "$CRF" -preset "$PRESET" "${X264[@]}" -pix_fmt yuv420p \
  -c:a aac -b:a 96k -ar 24000 -ac 1 -movflags +faststart "$FINAL"

ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_type,width,height,r_frame_rate,duration -of default=noprint_wrappers=1 "$FINAL"
VDUR=$(ffprobe -v error -select_streams v:0 -show_entries stream=duration -of csv=p=0 "$FINAL")
ADUR=$(ffprobe -v error -select_streams a:0 -show_entries stream=duration -of csv=p=0 "$FINAL")
awk -v v="$VDUR" -v a="$ADUR" 'BEGIN{d=v-a;if(d<0)d=-d;printf "A/V drift: %.3fs\n",d;exit(d<1?0:1)}' || { echo "FAIL drift" >&2; exit 1; }
SZ=$(stat -c%s "$FINAL"); [ "$SZ" -gt 47185920 ] && echo "WARN >45MB: naikkan CRF / preset superfast" >&2
echo "OK $FINAL"
