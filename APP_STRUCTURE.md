# 📱 Struktur Aplikasi Info Cuaca

## 🏗️ Arsitektur Project

```
info_cuaca/
│
├── lib/
│   ├── main.dart                 # Entry point aplikasi
│   │
│   ├── models/
│   │   ├── weather_model.dart    # Model data cuaca (temperature, humidity, dll)
│   │   └── news_model.dart       # Model data berita (title, source, url, dll)
│   │
│   ├── services/
│   │   ├── weather_service.dart  # Service API dengan Dio
│   │   │                        # - getWeatherByCoordinates() -> BMKG API
│   │   │                        # - getWeatherNews() -> News API
│   │   │                        # - getLocalNews() -> Padi API / API lokal
│   │   └── location_service.dart # Service untuk geolocator
│   │
│   ├── widgets/
│   │   ├── weather_card.dart    # Widget display cuaca dengan gradient
│   │   └── news_card.dart       # Widget display berita dengan image thumbnail
│   │
│   └── pages/
│       └── home_page.dart       # Halaman utama
│                                # - WeatherCard di atas
│                                # - List berita di bawah (infinite scroll)
│                                # - ArticleWebViewPage untuk membuka artikel
│
├── pubspec.yaml                  # Dependencies: dio, intl, webview_flutter, dll
├── SETUP_GUIDE.md               # Panduan konfigurasi API
└── GEOLOCATOR_INTEGRATION.md    # Panduan integrasi geolocator
```

---

## 🎯 Flow Aplikasi

```
┌─────────────────────────┐
│   Buka Aplikasi         │
│   (main.dart)           │
└────────┬────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│   HomePage                      │
│   - initState()                 │
│     → _loadWeatherData()        │
│     → _loadNewsData()           │
└────────┬────────────────────────┘
         │
    ┌────┴────┐
    ▼         ▼
┌────────────────────┐    ┌──────────────────────┐
│ WeatherService     │    │ WeatherService       │
│ getWeatherBy       │    │ getWeatherNews()     │
│ Coordinates()      │    │                      │
│ ↓                  │    │ ↓                    │
│ BMKG API           │    │ News API / Padi API  │
└────────┬───────────┘    └──────────┬───────────┘
         │                           │
         ▼                           ▼
   ┌──────────────┐      ┌──────────────────────┐
   │ WeatherData  │      │ List<NewsArticle>    │
   └──────┬───────┘      └──────────┬───────────┘
          │                         │
          ▼                         ▼
    ┌────────────────────────────────────────┐
    │      HomePage - setState()             │
    │  - _weatherData                        │
    │  - _newsList                           │
    └────────────┬─────────────────────────┘
                 │
    ┌────────────┴──────────────┐
    ▼                           ▼
┌──────────────────┐   ┌──────────────────────┐
│  WeatherCard     │   │  NewsCard (List)     │
│                  │   │                      │
│ - Display temp   │   │ - Title + Source     │
│ - Humidity       │   │ - Image thumbnail    │
│ - Wind Speed     │   │ - Publish date       │
│ - Feels Like     │   │ - Preview content    │
└──────────────────┘   └──────────┬───────────┘
                                  │
                        (User tap) │
                                  ▼
                    ┌─────────────────────────┐
                    │ ArticleWebViewPage      │
                    │ (webview_flutter)       │
                    │ Tampilkan artikel link  │
                    └─────────────────────────┘
```

---

## 💻 HTTP Client Comparison: HTTP vs Dio

### ✅ Pilihan: **Dio**

| Feature | http | Dio |
|---------|------|-----|
| Basic GET/POST | ✅ | ✅ |
| Error Handling | ⚠️ | ✅✅ |
| Interceptors | ❌ | ✅ |
| Request Timeout | ⚠️ | ✅ |
| Response Transformer | ❌ | ✅ |
| Retry Logic | ❌ | ✅ |
| File Upload/Download | ⚠️ | ✅ |
| Cancel Requests | ❌ | ✅ |
| **Recommendation** | Sederhana | **Robust** |

**Kenapa Dio untuk project ini:**
- Better error handling untuk API failures
- Interceptors untuk logging
- Built-in timeout handling
- Future-proof untuk features lebih kompleks

---

## 🎨 UI/UX Design

### HomePage Layout (ListView)
```
┌─────────────────────────────┐
│           AppBar            │ ← Dengan refresh button
│     (Info Cuaca Title)      │
├─────────────────────────────┤
│                             │
│       WeatherCard           │ ← Gradient blue
│  ┌───────────────────────┐  │   - Lokasi
│  │   Jakarta - 28°C      │  │   - Temperatur besar
│  │  ☁️ Berawan / Hujan  │  │   - Kelembaban, Angin
│  │  Kelembaban: 85%      │  │   - Card elevation
│  │  Angin: 12 km/h       │  │
│  └───────────────────────┘  │
│                             │
├─────────────────────────────┤
│       Berita Terkini        │ ← Section header
│          (12 items)         │
├─────────────────────────────┤
│                             │
│       NewsCard #1           │ ← Horizontal card
│  ┌────────┐                 │   - Image left
│  │ 📷     │ Judul Berita    │   - Content right
│  │ Thumb  │ BMKG · 2 jam    │   - Click → WebView
│  │        │ Preview konten  │
│  └────────┘                 │
│                             │
│       NewsCard #2           │
│  ┌────────┐                 │
│  │ 📷     │ Judul Berita 2  │
│  │        │ DetikNews · 3h  │
│  └────────┘                 │
│                             │
│  ...infinite scroll...      │ ← Pagination on scroll
│                             │
│  [Loading 🔄 Indicator]    │ ← Saat load lebih berita
│                             │
└─────────────────────────────┘
```

### ArticleWebViewPage
```
┌─────────────────────────────┐
│  AppBar (Judul artikel)  ◄─ │ ← Back & Title
├─────────────────────────────┤
│                             │
│      WebView (Article)      │ ← Render HTML/Web content
│                             │
│   [Full website content]    │
│                             │
└─────────────────────────────┘
```

---

## 📍 Data Flow

### 1. Weather Data
```
User Location (optional via Geolocator)
        ↓
WeatherService.getWeatherByCoordinates(lat, lon)
        ↓
[HTTP GET] BMKG API
        ↓
JSON Response → WeatherData model
        ↓
setState() → WeatherCard widget
```

### 2. News Data (Infinite Scroll)
```
Page 1 load
    ↓
getWeatherNews(page: 1)
    ↓
[HTTP GET] News API
    ↓
JSON Response → List<NewsArticle>
    ↓
setState() → ListView NewsCard items
    ↓
User scroll to bottom → _onScroll listener
    ↓
Page 2 load → getWeatherNews(page: 2)
    ↓
Response append ke _newsList
    ↓
setState() → Add new cards
```

### 3. Article Click
```
User tap NewsCard
        ↓
_openArticleInWebView(article)
        ↓
Navigator.push() → ArticleWebViewPage
        ↓
WebViewController.loadRequest(article.url)
        ↓
Display artikel di WebView
```

---

## 🔑 Key Dependencies

```yaml
# HTTP Client
dio: ^5.4.0

# WebView untuk artikel
webview_flutter: ^4.0.7

# Lokasi user
geolocator: ^10.1.0
geocoding: ^2.1.1

# Date formatting
intl: ^0.19.0
```

---

## 🚀 Features Lengkap

- ✅ Tampilan cuaca dengan gradient design
- ✅ Detail cuaca: suhu, kelembaban, angin, feels like
- ✅ List berita dengan thumbnail image
- ✅ Source berita dan publish date
- ✅ Click berita → WebView
- ✅ Infinite scroll pagination untuk berita
- ✅ Pull-to-refresh
- ✅ Error handling
- ✅ Loading states
- ✅ Responsive design
- ✅ Material 3 theming

---

## ⚙️ Next: API Integration

Tunggu dari user untuk:
1. Link BMKG API Anda
2. Link Padi API / News API
3. API Key (jika diperlukan)

Kemudian update `lib/services/weather_service.dart` dengan endpoint asli.

---

Good luck building! 🎉
