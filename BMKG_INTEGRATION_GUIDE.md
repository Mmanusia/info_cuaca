# 🎯 GPS → Geocoding → CSV Lookup → BMKG API Flow

## Penjelasan Alur Baru

Aplikasi sekarang menggunakan flow yang lebih kompleks dan akurat:

```
1. USER BUKA APP
   ↓
2. INITIALIZE (Loading...)
   ├─ Load file base.csv ke memory
   └─ Initialize WilayahService
   ↓
3. GEOLOCATOR (GPS)
   ├─ Request permission akses lokasi
   └─ Get current position (lat, lon)
   ↓
4. GEOCODING
   ├─ lat, lon → kirim ke geocoding service
   └─ Dapatkan: kelurahan, kecamatan, kota, provinsi
   ↓
5. CSV LOOKUP
   ├─ Cari di file base.csv dengan nama kelurahan
   └─ Dapatkan: Kode Wilayah Tingkat IV (contoh: 35.73.04.1005)
   ↓
6. BMKG API
   ├─ GET https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=35.73.04.1005
   └─ Dapatkan: data cuaca (temperatur, kelembaban, angin, dll)
   ↓
7. DISPLAY UI
   └─ Tampilkan cuaca di WeatherCard
```

---

## 📁 File-File Baru

### 1. `lib/services/wilayah_service.dart`
```dart
WilayahService()
├─ initialize()                          // Load CSV
├─ findByKelurahan(kelurahan)           // Cari by kelurahan
├─ searchByKelurahan(kelurahan)         // Fuzzy search
├─ findByKodeWilayah(kodeWilayah)       // Cari by code
├─ findByKecamatanDanKelurahan()        // Cari kombinasi
├─ getProvinces()                        // Get all provinsi
└─ getKotaByProvinsi(provinsi)          // Get kota in provinsi

Model: WilayahData
├─ provinsi
├─ kota
├─ kecamatan
├─ kelurahan
└─ kodeWilayah (35.73.04.1005)
```

### 2. Update `lib/services/location_service.dart`
```dart
// Baru: Model LocationInfo
LocationInfo
├─ position
├─ kelurahan
├─ kecamatan
├─ kota
├─ provinsi
└─ alamatLengkap

// Baru: Method
LocationService.getCurrentLocationInfo()  // Dapatkan lokasi + geocoding
LocationService.getAddressFromCoordinates() // Geocoding only
```

### 3. Update `lib/services/weather_service.dart`
```dart
// Baru: Core method untuk main flow
getWeatherFromGPS(latitude, longitude)
  ├─ 1. Geocoding → nama kelurahan
  ├─ 2. Lookup CSV → kode wilayah
  ├─ 3. Call BMKG API → cuaca
  └─ return WeatherData

// Helper methods
_getWeatherFromBMKG(wilayahData)
_parseBMKGResponse(data, wilayahData)
_mapWeatherCondition(cloudHeight)
_getWeatherIcon(cloudHeight)
```

### 4. Update `lib/pages/home_page.dart`
```dart
_HomePageState
├─ _initializeApp()         // Initialize WilayahService + load data
├─ _loadWeatherDataFromGPS() // Geolocator + flow utama
├─ _loadNewsData()          // Load berita
├─ _loadMoreNews()          // Infinite scroll
└─ Loading screen saat inisialisasi
```

---

## 🔧 Setup Requirements

### Android Setup

#### 1. **AndroidManifest.xml**
Update `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
  <!-- Location Permissions -->
  <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
  <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
  
  <!-- Internet (required) -->
  <uses-permission android:name="android.permission.INTERNET" />
  
  <application>
    <!-- ... -->
  </application>
</manifest>
```

#### 2. **Build Config**
Pastikan di `android/app/build.gradle` atau `build.gradle.kts`:
```gradle
android {
  compileSdk 34  // atau lebih tinggi
  
  defaultConfig {
    minSdkVersion 21  // atau lebih tinggi
    targetSdkVersion 34
  }
}
```

### iOS Setup

#### 1. **Info.plist**
Update `ios/Runner/Info.plist`:

```plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" ...>
<plist version="1.0">
<dict>
  <!-- Existing keys... -->
  
  <!-- Location permissions -->
  <key>NSLocationWhenInUseUsageDescription</key>
  <string>Aplikasi membutuhkan akses lokasi untuk menampilkan cuaca sesuai area Anda</string>
  
  <key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
  <string>Aplikasi membutuhkan akses lokasi untuk menampilkan cuaca</string>
  
</dict>
</plist>
```

#### 2. **Podfile** (if needed)
Biasanya tidak perlu konfigurasi khusus, tapi pastikan dependencies ter-resolve dengan baik:
```bash
cd ios
pod install
```

---

## 🚀 Testing Flow

### 1. **Simulator/Emulator**
Untuk test lokasi di emulator, anda bisa:

**Android Emulator:**
- Buka Extended Controls (... menu)
- Masuk ke Location
- Set latitude/longitude
- Klik Send

**iOS Simulator:**
- Features menu → Location → Custom Location
- Set latitude/longitude

### 2. **Test dengan Real Device**
Cukup install dan jalankan di real device dengan GPS aktif

### 3. **Debug Output**
Lihat logs di VS Code terminal untuk debug info:
```
📍 Getting weather for: -6.208, 106.845
🏘️ Kelurahan: Sukun, Kecamatan: Malang
✅ Kode wilayah ditemukan: 35.73.04.1005
📡 BMKG Response Status: 200
🌡️ Temperature: 28°C, Humidity: 85%, Wind: 12 km/h
```

---

## ⚠️ Potential Issues & Solutions

### Issue 1: "Location service tidak aktif"
**Solusi:**
- Android: Nyalakan GPS di settings
- iOS: Nyalakan Location Services di settings

### Issue 2: "Permission ditolak"
**Solusi:**
- App akan request permission saat first use
- Jika user reject, app akan throw error
- User bisa enable manually di app settings

### Issue 3: "Kode wilayah tidak ditemukan"
**Solusi:**
- Geocoding mengembalikan nama kelurahan
- Nama mungkin berbeda dengan data CSV (typo, format berbeda)
- Check debug logs untuk nama yang diterima
- Gunakan fuzzy search (sudah implemented)

### Issue 4: CSV terlalu besar/slow
**Solusi:**
- File CSV dimuat 1x saat app initialize
- Data di-cache di memory (singleton pattern)
- tidak ada API calls ke CSV
- Performance tidak masalah untuk 91k+ entries

### Issue 5: BMKG API Error
**Kemungkinan:**
- Kode wilayah salah
- BMKG API down
- Network error

**Debug:**
```dart
// Check response di POSTMAN
// https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=35.73.04.1005

// Check logs di app
[Dio] {adm4: 35.73.04.1005}
[Dio] Response body: {...}
```

---

## 📊 Performance Considerations

| Operation | Time | Notes |
|-----------|------|-------|
| CSV Load (startup) | ~500ms-1s | One-time, cached |
| GPS Request | 2-5s | Depends on signal |
| Geocoding | 1-2s | Network call |
| CSV Lookup | <10ms | In-memory search |
| BMKG API | 2-3s | Network call |
| **Total First Load** | **6-12s** | Acceptable |

---

## 🔍 Debugging Tips

### Enable verbose logging
Di `weather_service.dart`, sudah ada:
```dart
LogInterceptor(
  requestBody: true,
  responseBody: true,
  logPrint: (object) {
    print('[Dio] $object');
  },
)
```

### Check CSV parsing
```dart
// Di home_page.dart
print('📍 WilayahService initialized');
print('Total wilayah entries: ${_weatherService...}');
```

### Test individual services
```dart
// Test WilayahService
final wilayah = WilayahService();
await wilayah.initialize();
final data = wilayah.findByKelurahan('Sukun');
print(data?.kodeWilayah); // Should print: 35.73.04.1005
```

---

## 🎯 Flow Diagram

```
┌─────────────────────┐
│  App Start          │
└──────────┬──────────┘
           │
    ┌──────▼──────┐
    │  Initialize │
    │ WilayahData │
    └──────┬──────┘
           │
    ┌──────▼──────────┐
    │  GPS Request    │ ◄─── LocationService.getCurrentPosition()
    │  lat, lon       │
    └──────┬──────────┘
           │
    ┌──────▼────────────────────┐
    │  Geocoding               │ ◄─── LocationService.getAddressFromCoordinates()
    │  → kelurahan, kecamatan  │
    └──────┬────────────────────┘
           │
    ┌──────▼─────────────────┐
    │  CSV Lookup            │ ◄─── WilayahService.findByKelurahan()
    │  → kode wilayah        │
    │  (35.73.04.1005)       │
    └──────┬─────────────────┘
           │
    ┌──────▼─────────────────────────┐
    │  BMKG API Call              │ ◄─── WeatherService.getWeatherFromGPS()
    │  ?adm4=35.73.04.1005        │
    └──────┬─────────────────────────┘
           │
    ┌──────▼───────────┐
    │  Parse Response  │
    │  → WeatherData   │
    └──────┬───────────┘
           │
    ┌──────▼──────────┐
    │  Display in UI  │
    │  WeatherCard    │
    └─────────────────┘
```

---

## ✅ Checklist Before Deploy

- [ ] Android: Added location permissions in AndroidManifest.xml
- [ ] iOS: Added location permissions in Info.plist
- [ ] Tested GPS on real device (not just emulator)
- [ ] Tested error handling (GPS off, network down, etc)
- [ ] Tested with multiple locations
- [ ] News API key added (or commented out if not ready)
- [ ] CSV file path correct in pubspec.yaml (if needed)
- [ ] All imports correct
- [ ] No hardcoded API keys in source code

---

Good luck! 🚀
