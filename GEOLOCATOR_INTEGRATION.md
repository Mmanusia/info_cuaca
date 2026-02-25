// Ini adalah contoh bagaimana mengintegrasikan geolocator dengan home_page.dart
// 
// CARA PENGGUNAAN:
// 1. Di HomePage initState(), ganti _loadWeatherData() dengan:
// 
// @override
// void initState() {
//   super.initState();
//   _weatherService = WeatherService();
//   _scrollController = ScrollController();
//   _scrollController.addListener(_onScroll);
//   
//   // Load cuaca berdasarkan lokasi user
//   _loadWeatherDataFromUserLocation();
//   _loadNewsData();
// }
//
// 2. Tambahkan method ini ke _HomePageState:
//
// Future<void> _loadWeatherDataFromUserLocation() async {
//   if (!mounted) return;
//   
//   setState(() => _isLoadingWeather = true);
//   try {
//     // Dapatkan lokasi user
//     final position = await LocationService.getCurrentLocation();
//     
//     // Request cuaca berdasarkan koordinat
//     final weather = await _weatherService.getWeatherByCoordinates(
//       position.latitude,
//       position.longitude,
//     );
//     
//     if (mounted) {
//       setState(() => _weatherData = weather);
//     }
//   } catch (e) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e')),
//       );
//     }
//   } finally {
//     if (mounted) {
//       setState(() => _isLoadingWeather = false);
//     }
//   }
// }
//
// REQUIREMENTS DI ANDROID:
// ===========================
// 1. Update android/app/build.gradle (atau build.gradle.kts):
//    - minSdkVersion 19 (atau lebih tinggi)
// 
// 2. Update android/app/src/main/AndroidManifest.xml tambahkan:
//    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
//    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
//
// 3. Jika targetSdkVersion >= 31, tambahkan:
//    <uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION" />
//
// REQUIREMENTS DI iOS:
// ===========================
// 1. Update ios/Runner/Info.plist:
//    <key>NSLocationWhenInUseUsageDescription</key>
//    <string>Aplikasi ini membutuhkan akses lokasi untuk menampilkan cuaca sesuai lokasi Anda</string>
//    
//    <key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
//    <string>Aplikasi ini membutuhkan akses lokasi untuk menampilkan cuaca sesuai lokasi Anda</string>

// OPTIONAL: Implementasi automatic location updates
// Jika ingin cuaca update secara otomatis saat user bergerak:
/*
@override
void initState() {
  super.initState();
  _weatherService = WeatherService();
  _scrollController = ScrollController();
  _scrollController.addListener(_onScroll);
  
  _loadWeatherDataFromUserLocation();
  _loadNewsData();
  
  // Listen untuk location updates
  LocationService.getLocationUpdates().listen((position) {
    // Update cuaca saat lokasi berubah
    _weatherService.getWeatherByCoordinates(
      position.latitude,
      position.longitude,
    ).then((weather) {
      if (mounted) {
        setState(() => _weatherData = weather);
      }
    });
  });
}
*/

// Import yang perlu ditambahkan di home_page.dart:
// import '../services/location_service.dart';
