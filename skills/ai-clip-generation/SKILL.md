# AI Clip Generation — Generate Klip ala Muse

Skill generate klip video AI untuk BrickWhisper, meniru pola yang dipakai
di Muse: **image-driven dari storyboard**, satu klip per scene, berantai
lewat snapshot. Skill ini soal *membuat klip Scene 1–9*; perakitan final
di [`ffmpeg-video`](../ffmpeg-video/SKILL.md) /
[`remotion-video`](../remotion-video/SKILL.md), standar + verifikasi di
[`brickwhisper-production`](../brickwhisper-production/SKILL.md).

## Prinsip: storyboard sumber kebenaran tunggal

- Input generate = **gambar storyboard** (9 panel) + prompt teks.
- Storyboard menentukan model, warna, fitur khas, urutan scene, dan bentuk
  akhir. Prompt tidak boleh mengarang detail yang bertentangan dengannya.
- Satu scene = satu klip ±10 detik. Sembilan scene = sembilan klip,
  digenerate **berurutan Scene 1 → 9**, bukan paralel acak.
- Judul video selalu bahasa Inggris; prompt generate juga bahasa Inggris.

## Template prompt (pola tetap BrickWhisper)

Setiap prompt disusun persis urutan ini:

```text
IMAGE IS THE ONLY SOURCE OF TRUTH. Follow the attached storyboard image
exactly: same model, same colors, same key features, same scene order.
Do not invent details that are not in the image.

STYLE (locked): vertical 9:16, about 10 seconds, cinematic macro LEGO
ASMR, warm studio light, dark wooden table, shallow depth of field.
No talking, no music, no subtitles — only LEGO brick click and snap
sounds.

SCENE <n> ACTION: <aksi scene ini dari panel storyboard, spesifik:
bagian apa yang dipasang tangan, dari keadaan apa ke keadaan apa>.

NEGATIVES: absolutely no watermark, no text, no letters, no logo, no
brand or channel name burned into the video. No kanji, no hanzi, no
hangul, no script of any kind anywhere in frame.
```

Aturan mengisi template:

- **Scene action spesifik**, bukan generik. Sebut elemen yang dibangun
  scene itu (mis. "hands place the tiered roof sections onto the pillars")
  dan keadaan akhir scene sesuai panel.
- **Kunci warna literal** bila rawan drift: sebut warna persis + warna
  terlarang, mis. "walls plain white, never yellow, tan or cream".
  Drift warna di detik akhir scene = cacat, bukan pencahayaan.
- **Dekorasi polos**: bendera, lentera, plakat, papan nama wajib kain/
  permukaan **polos tanpa cetakan** — "plain solid-color cloth strips,
  absolutely no printing, symbols, patterns or letters". Tanda mirip
  aksara/simbol pada dekorasi = cacat walau sudut frame bersih.
- Fitur khas rumah dikunci sejak scene ia pertama muncul (mis. lengkung
  atap ekstrem, tali menyilang di atap, atap tetap terpasang Scene 7–9)
  dan dijaga konsisten sampai Scene 9.

## Scene 1: brick drop murni, anti-teaser

- Scene 1 hanya tumpahan/jatuhan bata LEGO ke meja, lalu tangan mulai
  memilah/memasang fondasi. **Dilarang** menampilkan rumah jadi — tidak
  sebagai teaser, montase, maupun siluet buram di latar.
- Cek latar Scene 1 juga, bukan cuma foreground: siluet rumah jadi yang
  buram di belakang brick drop = cacat teaser, regenerate.
- Rumah jadi pertama kali terlihat utuh di Scene 9 (dan hook 2 detik yang
  diambil dari klip Scene 9 saat perakitan).

## Rantai snapshot antar scene

- Klip digenerate **berantai**: snapshot/hasil Scene n menjadi acuan
  Scene n+1, supaya model, warna, dan proporsi konsisten antar scene.
- Catat **snapshot resume persis** tiap scene selesai (id snapshot +
  scene terakhir yang bersih). Bila generate berhenti di tengah, lanjut
  dari snapshot itu — jangan mulai ulang dari Scene 1, klip jadi disimpan.
- Regenerate scene di tengah rantai berarti scene sesudahnya ikut
  dirantai ulang dari snapshot baru. Hitung biaya klipnya sebelum
  memutuskan; cacat persisten = keputusan pemilik channel
  (terima / regenerate / hilangkan elemen cacat).

## Batas run dan pacing

- **Maksimal 6 klip sukses per run** agent. Sembilan scene = minimal dua
  run (mis. Scene 1–6 lalu 7–9). Nyatakan anggaran klip di awal run.
- Jendela generate bisa tertutup sewaktu-waktu: begitu satu klip tes
  lolos, **produksi terus selagi jendela terbuka**, jangan jeda.
- Frame pertama tiap klip dicurigai poster storyboard berlogo: wajib
  potong **0,3 detik kepala klip** saat perakitan (lihat `ffmpeg-video`).

## Klasifikasi penolakan — berhenti tanpa retry

Klasifikasikan penolakan dari **kode error + pesan**, bukan status HTTP
saja (penolakan kuota pernah datang sebagai 403). Semua penolakan di
bawah = **berhenti, tanpa retry** di run yang sama:

| Jenis | Tanda | Tindakan |
|---|---|---|
| Kuota (harian/mingguan) | kode `video_daily_budget_exhausted` / pesan "limit for the last 7 days" | Berhenti. Jangan janjikan tanggal/jam bebas dari hitungan klip lokal — model jendela bergulir tidak terbukti bisa diprediksi. Tes berikutnya 1 klip di hari berbeda. |
| Region | pesan "isn't available in your country or region" | Berhenti. Jendela region kadang terbuka tidak konsisten; tes 1 klip hanya atas izin/sinyal pemilik. Jangan memalsukan region. |
| Syarat akun terjadwal | kode `scheduled_video_not_available` | Video dari tugas terjadwal butuh subscription atau akun Facebook/Instagram terhubung. Ini gerbang terpisah — tidak membuktikan apa pun soal kuota/region. |
| Transient | 503 / error server sesaat | Lanjut dari scene terakhir yang bersih (snapshot resume), klip jadi tidak dibuang. |
| Prompt ditolak | penolakan isi prompt | Tulis ulang prompt sekali dengan gerakan kamera lebih sederhana; jangan retry kata-kata yang sama. |

Aturan tes:

- **Tes = tepat 1 klip**, hanya atas izin pemilik atau sinyal jendela
  terbuka. Perintah eksplisit "lanjut produksi" dihitung izin tes 1 klip.
- Tes ditolak 0 klip → **jangan tes ulang di hari yang sama**, walau
  perkiraan jam bebas sudah lewat. Satu tes kuota per hari kalender.
- Laporkan gerbang persisnya dari pesan error, bukan gerbang yang
  diperkirakan. Tiga gerbang (kuota, region, syarat akun) bisa aktif
  bergantian — menyebut gerbang yang salah menyesatkan keputusan.

## Verifikasi frame tiap klip

Sebelum klip disebut bersih, cek frame **seluruh scene**: awal, tengah,
detik-detik akhir, dan transisi. Khusus:

- Progres bangun masuk akal, rumah jadi tidak muncul sebelum Scene 9.
- Fitur khas sesuai storyboard; elemen terlarang tidak muncul.
- Dekorasi (bendera, lentera, plakat gerbang) bebas cetakan/simbol;
  cek tiang gerbang Scene 9 secara khusus.
- Empat sudut frame bebas teks terbakar; teks sudut yang mirip nama
  channel tapi salah eja = cacat, tahan upload.
- Warna tidak drift di akhir scene.
- Audio **tidak bisa didengar** agent: verifikasi frame saja, nyatakan
  apa adanya, jangan pernah klaim audio terverifikasi.

## Alternatif provider

Bila generate di Muse tertahan, provider lain bisa dipakai **asal
format disesuaikan standar BrickWhisper** (vertikal 9:16, ±10 dtk/klip,
image-driven dari storyboard yang sama, prompt + negatives yang sama,
rantai acuan antar scene, trim kepala 0,3 dtk, verifikasi frame sama):

- **Google Flow / Veo** — image-to-video; perhatikan batas durasi klip
  dan kredit harian, sesuaikan pembagian scene bila klip lebih pendek.
- **Runway** — image-to-video dengan kontrol kamera; kunci gaya lewat
  prompt yang sama, cek konsistensi warna antar scene manual.
- **Kling** — image-to-video durasi fleksibel; waspadai teks terbakar,
  negatives tetap wajib.
- **Luma** — image-to-video; cek ketersediaan format vertikal dan
  konsistensi model antar klip.

Catatan: ketersediaan tiap provider **berbeda per negara/region dan bisa
berubah** — tidak ada jaminan provider mana pun tersedia di region
pengguna. Cek ketersediaan resmi sebelum beralih, dan jangan memalsukan
region untuk mengaksesnya. Hasil provider mana pun tetap harus lolos
verifikasi frame + standar final yang sama sebelum dijadwalkan.

## Checklist run generate

1. Storyboard bersih (tanpa teks/aksara terbakar) + kunci per rumah siap.
2. Anggaran klip run dinyatakan (≤6 sukses).
3. Prompt per scene dari template di atas, negatives lengkap.
4. Generate berurutan, snapshot tiap scene dicatat.
5. Verifikasi frame tiap klip sebelum lanjut scene berikutnya.
6. Ditolak → berhenti tanpa retry, catat gerbang + snapshot resume.
7. Selesai 9 scene → rakit final (`ffmpeg-video`), verifikasi penuh,
   jadwalkan (`brickwhisper-publishing`).

## Jalur produksi GitHub (2026-12-22, perintah James)

Semua produksi dialihkan ke GitHub. Actions TIDAK bisa generate klip AI
Muse (gerbang region di luar GitHub), jadi produksi GitHub =
`scripts/storyboard-to-scenes.sh`: crop panel Scene1-9 storyboard grid
(hero + 3x3, label panel dibuang), zoompan halus 1080x1920 24fps
+-10 dtk/scene, audio klik LEGO dipinjam/di-loop dari scene existing,
lalu `scripts/assemble.sh` (hook 2 dtk, watermark FULL duration,
ending, ultrafast crf28, 1080×1920). Scene AI yang sudah bersih dipakai apa
adanya; hanya scene yang belum ada yang dianimasikan dari panel.
Beda kualitas jujur: panel = gambar diam gerak kamera, bukan aksi
tangan membangun seperti klip AI; resolusi panel lebih rendah.
Workflow Actions menerima paket zip (scene existing + storyboard.png
+ assets) dan menjalankan kedua script.
