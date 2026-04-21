# Flutter Migration - StockPilotApps

Folder ini berisi migrasi React Native ke Flutter menggunakan:

- GetX untuk state management, dependency injection, dan routing
- Clean Architecture (data, domain, presentation)
- Dio sebagai HTTP client

## Struktur Utama

```text
lib/
  app/
    bindings/
    routes/
  core/
    constants/
    network/
    storage/
    usecase/
  features/
    auth/
    product/
    stock_analysis/
```

## Flow Analisis Saham yang Sudah Dimigrasikan

- App shell (setara App.tsx): tab `Analyzer` dan `Watchlist`
- `StockAnalyzerScreen`
  - Quick Scan
  - Manual Recommendation
  - Market Data
  - Market Intelligence
- `MarketWatchlistScreen` (Flutter: `MarketWatchlistScannerScreen`)
  - Home recommendation list
  - Market data watchlist snapshot

## Endpoint Saham yang Sudah Terhubung

- GET `/stockpilot/market/recommendations`
- GET `/stockpilot/stock-analysis/market-data`
- GET `/stockpilot/stock-analysis/market-data/{symbol}`
- POST `/stockpilot/stock-analysis/recommendation`
- POST `/stockpilot/stock-analysis/recommendation/auto`
- GET `/stockpilot/market/technical`
- GET `/stockpilot/market/events`
- GET `/stockpilot/market/sync-status`

## Menjalankan Project

1. Pastikan Flutter SDK sudah terinstall.
2. Masuk ke folder `flutter_migration`.
3. Jalankan:

```bash
flutter pub get
flutter run --dart-define=API_URL=http://YOUR_API_HOST:PORT
```

## Catatan

- Route awal app diarahkan ke `/stock-analysis`.
- Fitur `auth` dan `product` tetap ada, tetapi bukan entry utama.
