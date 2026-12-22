---
name: thumbnail-cover
description: Cover/thumbnail BrickWhisper dari frame Scene 9 — model jadi utuh, judul Inggris terbaca, logo resmi, 1080x1920. Untuk TikTok cover, YouTube Shorts, Facebook Reels.
---

# Thumbnail / Cover — Frame Scene 9

Cover = janji hook: **model jadi utuh** dari Scene 9, judul Inggris terbaca,
logo resmi. Konsisten antarvideo supaya seri dikenali di grid profil.

## Ambil frame

Pilih frame Scene 9 saat model utuh dan tangan tidak menutupi fasad
(biasanya 1–2 detik sebelum scene berakhir):

```bash
# Frame pada detik tertentu dari final
ffmpeg -y -ss 88.5 -i BrickWhisper_<Nama>_Final_Hook.mp4 \
  -frames:v 1 -q:v 2 cover_raw.jpg

# Atau dari klip Scene 9 trimmed
ffmpeg -y -ss 7.5 -i trimmed/scene9.mp4 -frames:v 1 -q:v 2 cover_raw.jpg
```

## Komposisi cover

Judul di atas (zona aman, tidak tertutup UI platform), logo kanan bawah
150 px offset 24 px — sama persis watermark video:

```bash
ffmpeg -y -i cover_raw.jpg -i assets/logo_watermark.png \
  -filter_complex "[0:v]scale=1080:1920,\
drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:\
text='Building a Traditional Tibetan Stone House — Kangba':\
fontsize=44:fontcolor=white:borderw=3:bordercolor=black:\
x=(w-text_w)/2:y=90[v];\
[1:v]scale=150:-1[wm];[v][wm]overlay=W-w-16:H-h-16" \
  -frames:v 1 -q:v 2 BrickWhisper_<Nama>_Cover.jpg
```

Judul panjang: pecah dua baris manual di `text=` (tambah `\n`) atau
kecilkan `fontsize` — jangan biarkan kepotong tepi.

## Checklist

- [ ] Model jadi utuh, fitur khas rumah terlihat (atap/fasad ikonik)
- [ ] Judul Inggris terbaca utuh, kontras cukup di atas latar
- [ ] Logo resmi, posisi/ukuran sama antarvideo (150 px, kanan bawah, 16 px)
- [ ] Tanpa teks terbakar lain, tanpa aksara asing, tanpa watermark generator
- [ ] Zona tengah-bawah bersih dari teks (tertutup caption/UI feed)
- [ ] 1080×1920 JPG; nama file `BrickWhisper_<Nama>_Cover.jpg`
- [ ] Frame sumber bukan frame poster storyboard (kepala klip sudah
      ter-trim 0,3 dtk sebelum ambil frame)
