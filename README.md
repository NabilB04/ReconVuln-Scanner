# ReconVuln Flutter — Mobile Security Scanner

Mobile app untuk ReconVuln Scanner. Flutter + Provider + SQLite.
Komunikasi ke Python backend via HTTP (ngrok untuk remote, local IP untuk LAN).

---

## Struktur Project

```
lib/
├── main.dart                        # Entry point + Provider setup
├── models/
│   ├── scan_result.dart             # Data models (ScanResult, TechStack, dll)
│   └── scan_history.dart            # History item model (SQLite row)
├── providers/
│   └── scan_provider.dart           # State management — scan, history, logs
├── services/
│   ├── api_service.dart             # HTTP client ke Python backend
│   └── db_service.dart              # SQLite CRUD untuk scan history
├── screens/
│   ├── home_screen.dart             # Scan input + progress
│   ├── result_screen.dart           # Detail hasil scan
│   ├── history_screen.dart          # Scan history list (Phase 3)
│   └── settings_screen.dart         # Backend URL config
└── widgets/
    └── common/
        ├── app_theme.dart           # Design tokens, colors, typography
        ├── severity_badge.dart      # Reusable badge widget
        └── section_card.dart        # Reusable section card
```

---

## Setup

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Jalankan Python backend

```bash
# Di folder reconvuln/
pip install -r requirements.txt
python main.py --serve --port 5000
```

### 3. Expose via ngrok (recommended)

```bash
ngrok http 5000
# Dapat URL: https://abc123.ngrok.io
```

### 4. Set backend URL di app

Buka Settings → paste URL ngrok → Save → Test Connection

### 5. Run app

```bash
flutter run
```

---

## Koneksi Backend

| Mode | URL Format | Keterangan |
|------|-----------|-----------|
| Android Emulator | `http://10.0.2.2:5000` | Default di code |
| Local Network | `http://192.168.x.x:5000` | HP & laptop 1 WiFi |
| Ngrok | `https://abc123.ngrok.io` | Recommended untuk demo |
| VPS | `https://yourdomain.com` | Production |

---

## Fitur

### Phase 1 + 2 ✅
- URL validation
- Technology detection
- Security header checker (6 headers)
- SSL/TLS analysis
- CORS misconfiguration
- Clickjacking check
- Cookie security flags
- Sensitive file detection
- HTTP methods check
- Risk scoring (0-10)

### Phase 3 ✅
- **Scan History** — SQLite local storage
- **History Detail** — tap history → buka full result
- **Delete History** — swipe atau tap delete
- **Clear All** — hapus semua history

---

## Tech Stack

| Layer | Tech |
|-------|------|
| UI Framework | Flutter 3.x |
| State Management | Provider |
| Local Storage | SQLite (sqflite) |
| HTTP Client | http package |
| Design | Custom dark theme (JetBrains Mono + Space Grotesk) |
| Backend | Python Flask (reconvuln/) |
