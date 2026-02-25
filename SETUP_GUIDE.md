# Panduan Konfigurasi Info Cuaca App

## ✅ Sudah Diimplementasikan

### 1. **Struktur Folder**
```
lib/
├── models/           # Model data untuk Weather dan News
├── services/         # Service untuk API calls (menggunakan Dio)
├── widgets/          # Reusable widgets (WeatherCard, NewsCard)
├── pages/            # Halaman utama dengan WebView
└── main.dart         # Entry point aplikasi
```

### 2. **Fitur Utama**
- ✅ Tampilan cuaca dengan design gradient menarik
- ✅ Detail cuaca: Temperatur, Kondisi, Kelembaban, Angin, Feels Like
- ✅ List berita dengan image, judul, source, dan tanggal
- ✅ Click berita → Buka di WebView
- ✅ Infinite scroll untuk berita (pagination)
- ✅ Pull-to-refresh untuk refresh data
- ✅ Error handling
- ✅ Loading state

### 3. **HTTP Client: Dio**
Menggunakan **Dio** karena:
- ✅ Lebih powerful daripada http
- ✅ Support interceptors (logging, error handling)
- ✅ Built-in timeout handling
- ✅ Request/Response transformation
- ✅ File upload/download support

### 4. **Layout**
- ✅ Satu halaman dengan scroll
- ✅ Cuaca di atas (fixed/prominent)
- ✅ Berita di bawah dengan infinite scroll

---

## 🔧 TODO: Konfigurasi API

### 1. **BMKG Weather API**
Anda perlu:
1. Cek dokumentasi BMKG API: https://api.bmkg.go.id/publik/
2. Update endpoint di `lib/services/weather_service.dart` baris ~40
3. Sesuaikan parsing response sesuai struktur BMKG

**Contoh untuk mendapatkan koordinat dari Geolocator:**
```dart
// Tambahkan ini di HomePage sebelum calling getWeatherByCoordinates
Position position = await Geolocator.getCurrentPosition();
final weather = await _weatherService.getWeatherByCoordinates(
  position.latitude,
  position.longitude,
);
```

### 2. **News API**
Anda perlu:
1. Daftar di https://newsapi.org/
2. Dapatkan API Key
3. Ganti `newsApiKey` di `lib/services/weather_service.dart` baris ~19
4. Atau gunakan API berita lokal/Padi API Anda sendiri

**Untuk API lokal, update fungsi `getLocalNews()`:**
```dart
Future<List<NewsArticle>> getLocalNews({int page = 1}) async {
  // Ganti URL dengan endpoint berita Anda
  final response = await _dio.get('YOUR_API_ENDPOINT');
  // ...
}
```

### 3. **Padi API** (jika tersedia)
Update di `lib/services/weather_service.dart`:
```dart
static const String padiApiUrl = 'YOUR_PADI_API_URL';
static const String padiApiKey = 'YOUR_PADI_API_KEY';

Future<List<NewsArticle>> getPadiNews() async {
  // Implement call ke Padi API
}
```

---

## 📱 Testing Lokal

### 1. Pubspec.yaml sudah update dengan dependencies:
```yaml
dio: ^5.4.0          # HTTP Client
intl: ^0.19.0        # Date formatting
webview_flutter: ^4.0.7  # WebView untuk artikel
geolocator: ^10.1.0  # Lokasi user
geocoding: ^2.1.1    # Reverse geocoding
```

### 2. Run aplikasi:
```bash
flutter pub get
flutter run
```

---

## 🎨 Customization

### Weather Card Colors
Edit di `lib/widgets/weather_card.dart`:
```dart
gradient: LinearGradient(
  colors: [Colors.blue.shade300, Colors.blue.shade600],
  // Ubah colors sesuai tema Anda
)
```

### News Card Layout
Edit di `lib/widgets/news_card.dart` jika ingin mengubah tampilan

### API Timeout & Retry
Edit di `lib/services/weather_service.dart`:
```dart
BaseOptions(
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 10),
)
```

---

## ⚠️ Penting

1. **Replace API Keys**: Jangan lupa ganti `newsApiKey` dengan API key asli Anda
2. **CORS/SSL Issues**: Jika ada masalah dengan SSL saat running di Android, check AndroidManifest.xml
3. **Geolocator Permissions**: Jika ingin auto-detect lokasi user, setup permissions di Android/iOS
4. **WebView Configuration**: WebView sudah di-configure untuk JavaScript, bisa disesuaikan lebih lanjut

---

## 📚 File Structure Reference

| File | Purpose |
|------|---------|
| `models/weather_model.dart` | Model untuk cuaca |
| `models/news_model.dart` | Model untuk berita |
| `services/weather_service.dart` | Semua API calls (Dio) |
| `widgets/weather_card.dart` | UI komponen cuaca |
| `widgets/news_card.dart` | UI komponen berita |
| `pages/home_page.dart` | Page utama + WebView page |
| `main.dart` | App entry point |

---

## 🚀 Next Steps

1. **Dapat API URLs dan Keys** dari:
   - BMKG API documentation
   - News API / Padi API
   
2. **Update WeatherService** dengan endpoint asli Anda

3. **Test** dengan `flutter run`

4. **Add error handling** dan **logging** lebih detail jika diperlukan

5. **Styling fine-tuning** berdasarkan preference Anda

---

Good luck! 🎉
