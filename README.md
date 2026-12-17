# KOST GALAK 3D LIVE

Project ini disiapkan untuk deployment tanpa Render:

- **Koyeb Free** menjalankan FastAPI relay, koneksi TikTokLive, overlay 3D, dan WebSocket.
- **Streamlit Community Cloud** menjalankan dashboard monitoring dan panel simulasi event.
- **GitHub** menyimpan source code dan menjadi sumber deploy kedua layanan.

Overlay 3D menggunakan `overlay.html` asli. Pemrosesan komentar/gift tetap memakai alur pada `relay.py`, dengan health check, token untuk endpoint simulasi, dan heartbeat WebSocket.

## Struktur project

```text
kost-galak-3d-live/
├── .streamlit/
│   ├── config.toml
│   └── secrets.toml.example
├── .env.example
├── .gitignore
├── Dockerfile
├── README.md
├── overlay.html
├── relay.py
├── requirements-backend.txt
├── requirements.txt
└── streamlit_app.py
```

## 1. Upload ke GitHub

1. Unduh dan ekstrak ZIP project.
2. Buat repository baru di GitHub, misalnya `kost-galak-3d-live`.
3. Upload **isi folder hasil ekstrak** ke root repository. Jangan hanya mengunggah file ZIP.
4. Pastikan `Dockerfile`, `overlay.html`, `relay.py`, `requirements-backend.txt`, `requirements.txt`, dan `streamlit_app.py` terlihat di root repository.
5. Jangan mengunggah file `.env` atau `.streamlit/secrets.toml` yang berisi token asli.

## 2. Deploy backend di Koyeb Free

Koyeb Free menyediakan satu Free Web Service per organisasi dengan 512 MB RAM, 0.1 vCPU, dan 2 GB SSD. Free Instance dapat scale down ke nol setelah satu jam tanpa traffic. Koyeb mendukung WebSocket pada Web Service; koneksi WebSocket dapat berlangsung hingga 12 jam bila keep-alive dikonfigurasi. Overlay pada project ini mengirim heartbeat setiap 25 detik dan mencoba reconnect otomatis bila koneksi terputus.

1. Buka [Koyeb](https://app.koyeb.com/) dan login/daftar.
2. Pilih **Create App → Deploy from GitHub**.
3. Hubungkan GitHub dan pilih repository `kost-galak-3d-live`.
4. Pilih builder **Dockerfile** dan pastikan path Dockerfile adalah `./Dockerfile`.
5. Pilih Web Service dan Free Instance. Pada akun Free, region yang tersedia terbatas (misalnya Frankfurt atau Washington, D.C.).
6. Pastikan port HTTP yang diekspos adalah `8000` (Koyeb mengatur `PORT`; Dockerfile akan memakai nilai tersebut).
7. Tambahkan environment variables berikut:

   | Name | Value |
   |---|---|
   | `TIKTOK_USERNAME` | `@alvn.xd` |
   | `CONTROL_TOKEN` | Buat token acak panjang, jangan gunakan contoh ini |
   | `LOG_LEVEL` | `INFO` |

8. Klik Deploy dan tunggu hingga service berstatus Healthy/Running.
9. Buka URL service Koyeb, misalnya `https://nama-service.koyeb.app/health`.
10. Pastikan respons JSON berisi `"status": "online"`. Salin URL dasar service (tanpa `/health`) untuk dashboard dan OBS.

**Penting soal paket gratis:** service dapat tidur setelah satu jam tanpa traffic. Saat OBS/browser overlay tersambung melalui WebSocket, koneksi yang tertahan dan heartbeat akan menjaga aktivitas. Koneksi WebSocket dibatasi hingga 12 jam; overlay akan mencoba menyambung kembali jika koneksi ditutup. Free Instance memiliki sumber daya terbatas, sehingga ini cocok untuk uji coba/hobi, bukan jaminan siaran 24/7 tanpa putus.

## 3. Deploy dashboard di Streamlit Community Cloud

1. Buka [Streamlit Community Cloud](https://share.streamlit.io/).
2. Login menggunakan GitHub dan pilih **Create app**.
3. Pilih repository `kost-galak-3d-live`, branch `main`, dan Main file path `streamlit_app.py`.
4. Sebelum deploy, buka **Advanced settings → Secrets** dan isi:

```toml
BACKEND_URL = "https://NAMA-SERVICE.koyeb.app"
CONTROL_TOKEN = "TOKEN_YANG_SAMA_DENGAN_KOYEB"
```

5. Ganti URL dengan URL Koyeb milikmu dan token dengan nilai `CONTROL_TOKEN` yang sama persis.
6. Klik Deploy.

Streamlit Community Cloud memakai `requirements.txt` di root untuk dependensi dashboard. Dockerfile backend menggunakan `requirements-backend.txt`, jadi dependensi kedua layanan tetap terpisah.

## 4. Pasang overlay di OBS

1. Di OBS, tambahkan **Browser Source**.
2. Isi URL dengan URL dasar Koyeb, misalnya `https://nama-service.koyeb.app`.
3. Atur ukuran **Width 1080** dan **Height 1920** untuk layout portrait.
4. Aktifkan refresh browser source saat scene menjadi aktif bila dibutuhkan.
5. Pastikan Browser Source aktif selama LIVE agar WebSocket terhubung.
6. Buka dashboard Streamlit dan coba kirim komentar/gift simulasi.

Halaman root backend menampilkan `overlay.html`. WebSocket tersambung ke host yang sama melalui endpoint `/ws`.

## 5. Pengaturan akun TikTok

Default username diambil dari project awal: `@alvn.xd`. Bila akun yang digunakan berbeda, ubah environment variable `TIKTOK_USERNAME` di Koyeb lalu redeploy.

Listener TikTok berjalan ketika backend aktif. Untuk menerima event sungguhan, akun target harus sedang LIVE dan koneksi TikTokLive harus berhasil. Periksa log service Koyeb bila event tidak masuk.

TikTokLive adalah library pihak ketiga/tidak resmi. Perilaku dan kompatibilitasnya dapat berubah mengikuti perubahan sistem TikTok; koneksi LIVE tidak dijamin selalu tersedia.

## 6. Endpoint backend

| Endpoint | Kegunaan |
|---|---|
| `GET /` | Menampilkan overlay 3D |
| `GET /health` | Memeriksa proses relay dan status listener |
| `WS /ws` | Mengirim event ke overlay yang tersambung |
| `POST /simulate` | Mengirim event uji coba; wajib header `X-Control-Token` |

## 7. Menjalankan secara lokal (opsional)

Gunakan Python 3.10 atau lebih baru.

### Backend

```bash
python -m venv .venv
# Windows PowerShell:
.venv\\Scripts\\Activate.ps1
# macOS/Linux:
# source .venv/bin/activate
pip install -r requirements-backend.txt
```

Set environment variable `TIKTOK_USERNAME`, `CONTROL_TOKEN`, dan `LOG_LEVEL`, lalu jalankan:

```bash
uvicorn relay:app --reload --host 127.0.0.1 --port 8000
```

### Dashboard

Di terminal kedua:

```bash
pip install -r requirements.txt
streamlit run streamlit_app.py
```

Atur `BACKEND_URL=http://127.0.0.1:8000` dan `CONTROL_TOKEN` yang sama melalui environment variable atau `.streamlit/secrets.toml` lokal. Jangan unggah secrets ke GitHub.

## Troubleshooting

- **Koyeb build gagal:** pastikan builder yang dipilih adalah Dockerfile dan `Dockerfile` berada di root repository.
- **Koyeb tidak Healthy:** cek logs; pastikan service mengekspos port `8000` dan environment `PORT` digunakan oleh perintah startup.
- **`/health` tidak bisa dibuka:** periksa status service dan URL Koyeb.
- **Dashboard tidak dapat menghubungi backend:** periksa `BACKEND_URL` di Streamlit Secrets; gunakan URL Koyeb tanpa `/health` atau `/ws`.
- **Simulasi mendapat 401:** nilai `CONTROL_TOKEN` pada Koyeb dan Streamlit Secrets harus identik.
- **Simulasi mendapat 503:** `CONTROL_TOKEN` belum diatur pada Koyeb.
- **Simulasi terkirim tetapi overlay tidak berubah:** pastikan OBS membuka URL root Koyeb dan koneksi WebSocket `/ws` berhasil.
- **TikTok tidak mengirim event:** periksa username, pastikan akun target sedang LIVE, lalu periksa logs Koyeb. Status API online saja tidak membuktikan TikTok sedang LIVE.
- **Service tertidur:** buka ulang URL service atau aktifkan Browser Source untuk membangunkannya; pada paket gratis service dapat scale to zero bila tidak ada traffic.

## Batasan dan catatan

- Tidak menggunakan Render.
- Koyeb Free memiliki resource terbatas (512 MB RAM, 0.1 vCPU, 2 GB SSD) dan hanya satu Free Instance per organisasi. Free Instance ditujukan untuk proyek uji coba/hobi, bukan produksi yang menuntut uptime tinggi.
- Koyeb Free bisa tidur setelah satu jam tanpa traffic. WebSocket memiliki batas durasi sampai 12 jam saat keep-alive dikonfigurasi; reconnect overlay akan mencoba memulihkan koneksi.
- Koyeb Free region terbatas, sehingga bisa ada tambahan latency dari Indonesia.
- TikTokLive merupakan library tidak resmi dan koneksinya tidak dijamin stabil.
