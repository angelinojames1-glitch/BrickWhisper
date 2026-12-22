---
name: ffmpeg-video
description: Rakit video vertikal 1080x1920 dengan ffmpeg — trim kepala klip, concat re-encode, hook 2 detik + overlay judul, watermark logo, ending card, normalisasi landscape, cek durasi A/V. Pakai untuk final BrickWhisper dan video Shorts/Reels sejenis.
---

# FFmpeg Video — Rakit Final Vertikal

Standar output: **1080×1920, 24 fps, H.264 ultrafast crf 28 (cepat, HD) /
 superfast crf 25 (lebih kecil), audio AAC 24 kHz mono**, watermark
**full duration** hook+Scene1–9+ending,
final ±92,6 detik (hook 2 dtk + Scene 1–9 + ending 3 dtk).

## 1. Trim 0,3 detik kepala tiap klip

Frame pertama klip generate biasanya poster storyboard (ada logo/teks
terbakar). Potong kepala tiap klip, video + audio, re-encode — trim satu-satu
dulu, baru gabung (jangan re-encode file gabungan sekali jalan).

```bash
for i in 1 2 3 4 5 6 7 8 9; do
  ffmpeg -y -ss 0.3 -i raw/scene$i.mp4 \
    -vf "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,fps=24" \
    -c:v libx264 -crf 23 -preset medium -pix_fmt yuv420p \
    -c:a aac -ar 24000 -ac 1 trimmed/scene$i.mp4
done
```

## 2. Hook 2 detik + overlay judul + watermark

Hook = 2 detik pertama klip Scene 9 (model jadi bergerak), judul Inggris
overlay, watermark logo 150 px kanan bawah offset 24 px.

```bash
ffmpeg -y -i trimmed/scene9.mp4 -i assets/logo_watermark.png \
  -filter_complex "[0:v]trim=0:2,setpts=PTS-STARTPTS,\
drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:\
text='Building a Traditional Tibetan Stone House — Kangba':\
fontsize=44:fontcolor=white:borderw=3:bordercolor=black:\
x=(w-text_w)/2:y=90[v];\
[1:v]scale=150:-1[wm];[v][wm]overlay=W-w-16:H-h-16" \
  -t 2 -c:v libx264 -crf 23 -preset medium -pix_fmt yuv420p \
  -c:a aac -ar 24000 -ac 1 trimmed/hook.mp4
```

- Judul harus terbaca utuh di dalam frame (cek frame ±0,5 dtk dan ±1,9 dtk).
  Teks kepotong tepi → kecilkan `fontsize`, encode ulang.
- Watermark **semua segmen** (standar 22 Des 2026): overlay yang sama di
  hook, Scene 1–9, dan ending. Di single-pass: `[wm]split=11` lalu overlay
  ke tiap segmen sebelum concat — jangan hanya hook+Scene 9.

## 3. Concat dengan re-encode (jangan stream copy)

Stream copy bikin drift A/V dan kilatan frame di transisi. Selalu concat
filter + re-encode penuh. Urutan: hook, Scene 1–9, ending card 3 detik
— semuanya ber-watermark.

```bash
ffmpeg -y -i trimmed/hook.mp4 -i trimmed/scene1.mp4 -i trimmed/scene2.mp4 \
  -i trimmed/scene3.mp4 -i trimmed/scene4.mp4 -i trimmed/scene5.mp4 \
  -i trimmed/scene6.mp4 -i trimmed/scene7.mp4 -i trimmed/scene8.mp4 \
  -i trimmed/scene9_wm.mp4 -i trimmed/ending.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a][3:v][3:a][4:v][4:a]\
[5:v][5:a][6:v][6:a][7:v][7:a][8:v][8:a][9:v][9:a][10:v][10:a]\
concat=n=11:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -r 24 -c:v libx264 -crf 23 -preset medium \
  -pix_fmt yuv420p -c:a aac -ar 24000 -ac 1 \
  BrickWhisper_<Nama>_Final_Hook.mp4
```

Ending card dipakai ulang antarvideo (logo di tengah, 3 detik, 1080×1920).
Buat sekali:

```bash
ffmpeg -y -loop 1 -i assets/logo.png -f lavfi -i anullsrc=r=24000:cl=mono \
  -filter_complex "[0:v]scale=1080:1920:force_original_aspect_ratio=decrease,\
pad=1080:1920:(ow-iw)/2:(oh-ih)/2,fps=24" \
  -t 3 -c:v libx264 -crf 23 -pix_fmt yuv420p -c:a aac -shortest trimmed/ending.mp4
```

## 4. Normalisasi klip landscape

Klip landscape jangan di-crop membuang struktur sekunder penting (mis. lumbung
di samping rumah). Skala masuk + pad, atau crop yang memuat struktur itu,
lalu verifikasi struktur tampil di scene yang seharusnya.

```bash
ffmpeg -y -ss 0.3 -i raw/scene6.mp4 \
  -vf "scale=1080:-2,pad=1080:1920:0:(1920-ih)/2,fps=24" \
  -c:v libx264 -crf 23 -preset medium -pix_fmt yuv420p \
  -c:a aac -ar 24000 -ac 1 trimmed/scene6.mp4
```

## 5. Cek hasil

```bash
ffprobe -v error -show_entries format=duration,size \
  -show_entries stream=codec_type,width,height,r_frame_rate,duration \
  -of default=noprint_wrappers=1 BrickWhisper_<Nama>_Final_Hook.mp4
```

Checklist:

- [ ] Durasi ±92,6 dtk, 1080×1920, 24 fps, ukuran <35 MB
      (lebih besar → crf naik / preset superfast)
- [ ] Watermark tampil frame awal (hook), tengah (scene acak), akhir
      (Scene 9 + ending)
- [ ] Durasi video vs audio selisih < 1 detik (drift → concat filter ulang)
- [ ] Frame hook 0,5 / 1,9 / 2,3 dtk: model bergerak, judul terbaca,
      watermark ada, transisi tanpa kilatan poster
- [ ] Encode satu final sekali jalan, awasi ukuran file saat encode;
      file membengkak/hang → stop, trim per klip, ulangi

## 6. Optimasi render (terukur 22 Des 2026, Tulou, 4 core)

| Jalur | Waktu | Ukuran | Durasi |
|---|---|---|---|
| Lama: 13 encode (trim 9 + hook + scene9_wm + ending + concat), preset medium | 226 dtk | 17,8 MB | 92,38 dtk |
| Single-pass veryfast crf23 (watermark hook+Scene9) | 50 dtk | 17,8 MB | 92,30 dtk |
| Single-pass veryfast crf23, watermark FULL | 51,9 dtk | 17,9 MB | 92,30 dtk |
| Single-pass superfast crf23, watermark FULL | 38,3 dtk | 26,1 MB | 92,30 dtk |
| Single-pass superfast crf25, watermark FULL | 36,1 dtk | 20,2 MB | PSNR 43,3 dB* |
| Single-pass ultrafast crf23, watermark FULL | 27,8 dtk | 45,8 MB | ✗ >35 MB |
| **Single-pass ultrafast crf26, watermark FULL (default)** | **25,9 dtk** | **31,9 MB** | PSNR 41,6 dB* |
| Paralel segmen xargs/concurrent P4 ultrafast crf26 (9 scene saja) | 23,8 dtk | 28 MB | +hook/ending/concat → kalah dari single-pass total |

*PSNR vs veryfast crf23. Watermark full nyaris gratis (+~2 dtk).
**Default HD: ultrafast crf28** (1080×1920, 36,8 dtk, 41,1 MB <45 MB; crf26 HD = 52,7 MB terlalu besar). Tabel di atas ukur lama 720×1280;
superfast crf25 bila ukuran/kualitas lebih penting. Kunci:

1. **Satu pass filter_complex** — trim/atrim, scale/crop/fps sekali per klip,
   `split` Scene 9 untuk hook + watermark, ending dari logo, concat di graph
   sama. Hindari file antara + re-encode berulang (penyebab utama lambat).
2. **Preset**: `ultrafast`+crf28 default HD; crf lebih rendah membengkak
   45,8 MB — crf harus naik mengimbangi. File >35 MB → superfast crf25.
3. `-threads 0` (auto semua core); di CI sesuaikan core runner.
4. **Hardware accel opsional**: `ENCODER=h264_nvenc|h264_qsv|h264_videotoolbox`
   bila ada (`ffmpeg -encoders`), fallback `libx264`. Catatan: crf tidak
   berlaku sama di encoder hardware (pakai -cq/-qp), verifikasi ukuran/kualitas.
5. `-x264-params keyint=48:min-keyint=24:scenecut=40` (GOP 2 dtk, seek ramah).
6. Scale sekali, drawtext/overlay sekali, watermark di-split bukan di-scale ulang.
7. Audio AAC 96k 24kHz mono sekali encode; `copy` hanya bila semua klip sudah
   format identik + tanpa trim audio (jarang — trim 0,3 dtk mewajibkan re-encode).
8. `-movflags +faststart` (moov di depan, upload/preview cepat).
9. Cache ending card + watermark ter-scale antarvideo; hook template per judul.
10. Paralel segmen/matrix CI **tidak** dipakai: terukur kalah (overhead
    job/concat, core terbagi) vs single-pass multi-thread. Di GitHub
    Actions hemat di luar encode: lewati apt bila ffmpeg ada, lewati
    setup-node bila Remotion mati, aria2 download, artifact
    compression-level 0, concurrency cancel-in-progress.
11. Ukur selalu: `time` + ffprobe durasi/ukuran/drift; target <35 MB, ±92,6 dtk.
12. Judul panjang: fontsize otomatis turun (44→34→28) agar tidak kepotong tepi.

Implementasi: `scripts/assemble.sh` (env PRESET/CRF/THREADS/ENCODER).
