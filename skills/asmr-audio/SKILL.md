---
name: asmr-audio
description: Audio ASMR BrickWhisper — klik/snap LEGO saja, tanpa musik/talking/subtitle, normalisasi loudness, trim sinkron A/V, format AAC 24 kHz mono. Termasuk batas verifikasi audio oleh agent.
---

# ASMR Audio — Klik LEGO Saja

Suara adalah produknya: **klik, snap, dan gesekan bata LEGO** saja.
Tanpa talking, tanpa musik, tanpa jingle ending, tanpa subtitle terbakar.

## Standar

- Format final: **AAC, 24 kHz, mono** (selaras klip generate; jangan
  upsample sia-sia).
- Loudness konsisten antarvideo: target **-16 LUFS** integrated, true peak
  ≤ -1 dBTP — cukup keras di feed HP, tidak pecah.
- Trim kepala klip 0,3 dtk memotong **video + audio bersamaan** supaya
  sinkron; jangan trim salah satu saja.
- Concat selalu re-encode (concat filter), bukan stream copy — stream copy
  bikin drift A/V antar-scene.

## Normalisasi loudness (dua tahap)

Ukur dulu, lalu terapkan linear:

```bash
# Tahap 1: ukur
ffmpeg -i final.mp4 -af loudnorm=I=-16:TP=-1:LRA=11:print_format=json \
  -f null - 2>&1 | tail -15

# Tahap 2: terapkan dengan nilai measured_* dari tahap 1
ffmpeg -y -i final.mp4 -c:v copy \
  -af "loudnorm=I=-16:TP=-1:LRA=11:measured_I=<I>:measured_TP=<TP>:\
measured_LRA=<LRA>:measured_thresh=<thresh>:offset=<offset>:linear=true" \
  -c:a aac -ar 24000 -ac 1 final_norm.mp4
```

Normalisasi hanya bila loudness antarvideo memang timpang; klip generate
biasanya sudah selevel — ukur dulu, jangan proses membabi buta.

## Cek sinkron & durasi

```bash
ffprobe -v error -show_entries stream=codec_type,duration \
  -of csv=p=0 final.mp4
```

- Durasi audio vs video selisih **< 1 detik**; lebih → rakit ulang concat
  filter.
- Gelombang audio tidak senyap total di scene mana pun:

```bash
ffmpeg -i final.mp4 -af "astats=metadata=1:reset=1,ametadata=print:key=lavfi.astats.Overall.RMS_level" -f null - 2>&1 | grep RMS | head
```

## Batas verifikasi — wajib dinyatakan

Agent **tidak bisa mendengar audio**. Yang bisa dicek hanya teknis:
durasi, loudness terukur, senyap/tidak, sinkron A/V. Kualitas klik,
suara asing, atau musik bocor dari klip generate **tidak terverifikasi** —
laporkan apa adanya di setiap laporan final, jangan klaim "audio bersih".
