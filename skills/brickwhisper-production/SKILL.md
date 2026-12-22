---
name: brickwhisper-production
description: Standar produksi tetap BrickWhisper — storyboard sumber kebenaran, generate Scene 1-9 berantai, hook 2 detik, verifikasi frame seluruh scene, penanganan cacat. Pakai untuk setiap video rumah tradisional baru.
---

# BrickWhisper Production — Standar Tetap

Setiap storyboard baru diproduksi **sama persis** mengikuti standar ini.
Judul video selalu bahasa Inggris.

## Sumber kebenaran

- **Storyboard 9 panel adalah satu-satunya sumber kebenaran** model, warna,
  fitur khas, dan urutan scene. Prompt generate: gambar storyboard +
  "IMAGE IS THE ONLY SOURCE OF TRUTH…" + gaya terkunci + aksi scene +
  larangan.
- Gaya terkunci: vertikal 9:16, ±10 dtk/klip, cinematic macro LEGO ASMR,
  cahaya studio hangat, meja kayu gelap, tanpa talking/musik/subtitle,
  suara klik/snap LEGO saja.
- **Setiap prompt melarang** watermark/teks/huruf/logo/nama brand terbakar
  (plus aksara kanji/hanzi/hangul/dll. bila relevan). Ejaan "BrickWhisper"
  hanya untuk watermark yang dipasang sendiri.
- Kunci fitur khas per rumah ditulis eksplisit di prompt scene terkait
  (mis. atap bertingkat, tiang utama, tali menyilang) dan elemen terlarang
  disebut harfiah (mis. "dinding putih polos, jangan kuning/tan/krem",
  "kain polos tanpa cetakan/simbol/pola").

## Urutan produksi

1. **Scene 1–9 berantai**: tiap scene generate dari snapshot scene
   sebelumnya supaya model konsisten. Scene 1 murni brick drop — klip yang
   meneaser rumah jadi sebelum scene akhir dibuang/regenerate, termasuk
   siluet rumah jadi buram di latar Scene 1.
2. Maks **6 generate per run** agent; sebutkan anggaran klip di delegasi.
3. Rakit final (skill `ffmpeg-video` / `remotion-video`): hook 2 dtk model
   jadi bergerak dari Scene 9 + judul Inggris overlay, Scene 1–9, kartu
   logo ending 3 dtk; watermark 225 px kanan bawah offset 24 **tampil
   penuh hook+Scene1–9+ending** (standar 22 Des 2026), 1080×1920, ±92,6 dtk, trim kepala 0,3 dtk
   tiap klip.
4. Verifikasi frame (di bawah), baru jadwalkan (skill
   `brickwhisper-publishing`).

## Penolakan generate

Klasifikasi dari **kode + pesan error**, bukan status HTTP saja:

- Kuota (`video_daily_budget_exhausted`, "limit for the last 7 days") →
  berhenti tanpa retry. Jangan janjikan tanggal bebas dari hitungan klip
  lokal — model itu sudah terbukti meleset.
- Region ("isn't available in your country or region") → berhenti; tes
  1 klip lagi hanya atas persetujuan/sinyal pemilik channel.
- Syarat akun tugas terjadwal (`scheduled_video_not_available`) → gerbang
  terpisah; produksi langsung di chat atau hubungkan akun yang disyaratkan.
- Error transien 503 → resume dari scene terakhir selesai, klip jadi
  dipertahankan.
- Prompt ditolak → tulis ulang sekali dengan gerakan kamera lebih sederhana.

Catat persis: scene + snapshot resume, sisa generate, gerbang yang aktif.

## Verifikasi frame — seluruh scene

Verifikasi **frame saja; audio tidak bisa didengar** — nyatakan selalu,
jangan klaim audio terverifikasi.

- Cek **seluruh scene**: pembuka, tengah, detik terakhir, latar, elemen
  dekoratif di mana pun di frame — bukan hanya batas scene.
- Hook ±0,5 / 1,9 / 2,3 dtk: model bergerak, judul terbaca utuh, watermark
  ada, transisi tanpa kilatan poster.
- Empat sudut tiap scene: teks terbakar kecil. Bandingkan ejaan watermark
  persis "BrickWhisper"; watermark salah eja = cacat, tahan upload.
- Elemen dekoratif (bendera doa, lampion, spanduk, plakat gerbang) dicek
  cetakan simbol/hurufnya — tanda mirip aksara = cacat walau sudut bersih.
  Plakat vertikal di tiang gerbang Scene 9 dicek khusus.
- Drift warna scene akhir (dinding berubah di detik terakhir, putih jadi
  tan/krem) = cacat, bukan pencahayaan.
- Kemajuan bangun scene demi scene; rumah jadi tidak tampil lebih awal.
- Watermark tampil di **semua** segmen: hook, tiap Scene 1–9 (cek awal/
  tengah/akhir), dan ending — hilang di satu segmen = cacat.

## Cacat = keputusan pemilik channel

- Cacat yang melanggar kunci/storyboard: **tahan**, laporkan dengan opsi
  konkret + biaya klip tiap opsi (regenerate kunci lebih keras / hapus
  elemen dekoratif / crop-blur sudut / terima apa adanya). Pemilik yang
  memutuskan; jangan diam-diam posting, jadwalkan, atau regenerate.
- Regenerate di tengah rantai = rantai ulang scene sesudahnya.
- File superseded yang cacat dicadangkan dengan nama jelas, jangan dipakai.

## Produksi di GitHub (2026-12-22)

Produksi dialihkan ke GitHub Actions: storyboard -> animasi panel
(`scripts/storyboard-to-scenes.sh`, scene yang belum ada saja) ->
assembly watermark penuh ultrafast (`scripts/assemble.sh`).
Verifikasi frame tetap wajib (hook, scene animasi, Scene9, ending,
watermark, label panel tidak boleh terlihat). Contoh pertama Kangba:
Scene1-5 klip AI bersih + Scene6-9 animasi panel, final 92,3 dtk.
