import 'package:dio/dio.dart';
import 'dart:convert';
import '../models/weather_model.dart';
import '../models/news_model.dart';
import 'location_service.dart';
import 'wilayah_service.dart';

class WeatherService {
  late Dio _dio;
  late WilayahService _wilayahService;
  
  // BMKG API endpoint
  static const String bmkgBaseUrl = 'https://api.bmkg.go.id/publik/prakiraan-cuaca';
  // News API
  static const String newsBaseUrl = 'https://newsapi.org/v2';
  static const String newsApiKey = 'fbefb74f8c15475aa777239252af1749'; // Ganti dengan API key berita Anda

  WeatherService() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
      ),
    );

    // Tambahkan interceptor untuk logging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (object) {
          print('[Dio] $object');
        },
      ),
    );

    _wilayahService = WilayahService();
  }

  /// Initialize WilayahService (call ini sekali saat app startup)
  Future<void> initialize() async {
    await _wilayahService.initialize();
  }

  /// Fungsi utama: Dapatkan cuaca berdasarkan lat/lon
  /// Flow: GPS → Geocoding → CSV lookup → BMKG API
  Future<WeatherData> getWeatherFromGPS(double latitude, double longitude) async {
    try {
      print('📍 Getting weather for: $latitude, $longitude');

      // 1. Geocoding: lat/lon → nama kelurahan + kecamatan + kota
      final locationInfo = await LocationService.getAddressFromCoordinates(
        latitude,
        longitude,
      );

      if (locationInfo.isEmpty) {
        throw Exception('Tidak dapat menemukan lokasi dari koordinat GPS');
      }

      final placemark = locationInfo.first;
      final kelurahan = placemark.subLocality ?? placemark.locality ?? 'Tidak diketahui';
      final kecamatan = placemark.subAdministrativeArea ?? 'Tidak diketahui';

      print('🏘️ Kelurahan: $kelurahan, Kecamatan: $kecamatan');

      // 2. Lookup CSV: Cari kode wilayah berdasarkan kelurahan + kecamatan
      WilayahData? wilayahData = _wilayahService.findByKelurahan(kelurahan);

      // Jika tidak ketemu, coba dengan fuzzy search
      if (wilayahData == null) {
        final results = _wilayahService.searchByKelurahan(kelurahan);
        if (results.isNotEmpty) {
          // Pilih yang cocok dengan kecamatan
          wilayahData = results.firstWhere(
            (w) => w.kecamatan.toLowerCase().contains(kecamatan.toLowerCase()),
            orElse: () => results.first,
          );
        }
      }

      if (wilayahData == null) {
        throw Exception(
          'Kode wilayah tidak ditemukan untuk: $kelurahan, $kecamatan\n'
          'Pastikan data CSV sudah lengkap dan nama kelurahan sesuai.',
        );
      }

      print('✅ Kode wilayah ditemukan: ${wilayahData.kodeWilayah}');
      print('📍 ${wilayahData.provinsi} > ${wilayahData.kota} > ${wilayahData.kecamatan} > ${wilayahData.kelurahan}');

      // 3. Call BMKG API dengan kode wilayah
      return await _getWeatherFromBMKG(wilayahData);
    } catch (e) {
      print('❌ Error: $e');
      throw Exception('Error mendapatkan data cuaca: $e');
    }
  }

  /// Fungsi internal: Call BMKG API dengan kode wilayah
  Future<WeatherData> _getWeatherFromBMKG(WilayahData wilayahData) async {
    try {
      final response = await _dio.get(
        bmkgBaseUrl,
        queryParameters: {
          'adm4': wilayahData.kodeWilayah,
        },
      );

      print('📡 BMKG Response Status: ${response.statusCode}');
      print('📦 BMKG RAW RESPONSE: ${_safeJson(response.data)}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is! Map<String, dynamic>) {
          throw Exception('Format response BMKG tidak valid (bukan JSON object)');
        }
        return _parseBMKGResponse(data, wilayahData);
      }
      throw Exception('BMKG API returned ${response.statusCode}');
    } on DioException catch (e) {
      print('❌ Dio Error: ${e.message}');
      throw Exception('API Error: ${e.message}');
    }
  }

  /// Parse response dari BMKG dan konversi ke WeatherData
  WeatherData _parseBMKGResponse(
    Map<String, dynamic> data,
    WilayahData wilayahData,
  ) {
    try {
      final cuacaData = _extractFirstForecastEntry(data);
      if (cuacaData == null) {
        throw Exception('Data cuaca dari BMKG kosong / format tidak dikenali');
      }

      // Extract data
      final temperature = cuacaData['t']?.toString() ?? '0'; // t = temperature
      final humidity = cuacaData['hu']?.toString() ?? '0'; // hu = humidity
      final windSpeed = cuacaData['ws']?.toString() ?? '0'; // ws = wind speed
      final pressure = cuacaData['p']?.toString() ?? '1013'; // p = pressure
      final condition = _mapWeatherCondition(cuacaData['ch'] ?? 'low');
      final description = cuacaData['desc'] ?? condition;

      final locationName = '${wilayahData.kelurahan}, ${wilayahData.kota}';

      print('🌡️ Temperature: $temperature°C, Humidity: $humidity%, Wind: $windSpeed km/h');

      return WeatherData(
        location: locationName,
        temperature: temperature,
        condition: condition,
        humidity: humidity,
        windSpeed: windSpeed,
        feelsLike: temperature, // BMKG tidak provide feels like, gunakan temperature
        description: description,
        iconUrl: _getWeatherIcon(cuacaData['ch'] ?? 'low'),
      );
    } catch (e) {
      print('❌ Parse error: $e');
      throw Exception('Error parsing BMKG data: $e');
    }
  }

  Map<String, dynamic>? _extractFirstForecastEntry(Map<String, dynamic> data) {
    final cuacaRoot = data['cuaca'];
    final fromCuaca = _findFirstForecastMap(cuacaRoot);
    if (fromCuaca != null) return fromCuaca;

    final dataNode = data['data'];
    final fromData = _findFirstForecastMap(dataNode);
    if (fromData != null) return fromData;

    return _findFirstForecastMap(data);
  }

  Map<String, dynamic>? _findFirstForecastMap(dynamic node) {
    if (node is Map<String, dynamic>) {
      final hasWeatherKeys =
          node.containsKey('t') ||
          node.containsKey('hu') ||
          node.containsKey('ws') ||
          node.containsKey('ch');
      if (hasWeatherKeys) {
        return node;
      }

      for (final value in node.values) {
        final result = _findFirstForecastMap(value);
        if (result != null) return result;
      }
    }

    if (node is List) {
      for (final item in node) {
        final result = _findFirstForecastMap(item);
        if (result != null) return result;
      }
    }

    return null;
  }

  String _safeJson(dynamic value) {
    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } catch (_) {
      return value.toString();
    }
  }

  /// Map BMKG cloud height (ch) ke kondisi cuaca deskriptif
  String _mapWeatherCondition(String? cloudHeight) {
    switch (cloudHeight) {
      case 'clear':
      case 'low':
        return 'Cerah / Berawan Rendah';
      case 'mid':
        return 'Berawan Sedang';
      case 'high':
        return 'Berawan Tinggi';
      default:
        return 'Berawan';
    }
  }

  /// Get icon URL berdasarkan cloud height
  String _getWeatherIcon(String? cloudHeight) {
    // Anda bisa menggunakan emoji atau URL icon dari service eksternal
    switch (cloudHeight) {
      case 'clear':
        return '☀️'; // Clear
      case 'low':
        return '⛅'; // Partly cloudy
      case 'mid':
        return '☁️'; // Cloudy
      case 'high':
        return '🌤️'; // High cloud
      default:
        return '🌥️';
    }
  }

  /// Fungsi untuk mendapatkan berita cuaca
  Future<List<NewsArticle>> getWeatherNews({int page = 1}) async {
    try {
      final response = await _dio.get(
        '$newsBaseUrl/everything',
        queryParameters: {
          'q': 'cuaca OR bencana alam OR gempa',
          'sortBy': 'publishedAt',
          'language': 'id',
          'apiKey': newsApiKey,
          'page': page,
          'pageSize': 10,
        },
      );

      if (response.statusCode == 200) {
        final List articles = response.data['articles'] ?? [];
        return articles
            .map((article) => NewsArticle.fromJson(article))
            .toList();
      }
      throw Exception('Gagal mengambil berita');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  /// Fungsi untuk berita lokal (Padi API atau API lokal lainnya)
  Future<List<NewsArticle>> getLocalNews({int page = 1}) async {
    try {
      // Ganti URL ini dengan endpoint berita lokal/Padi API Anda
      final response = await _dio.get(
        'https://your-local-news-api.com/articles',
        queryParameters: {
          'page': page,
          'limit': 10,
        },
      );

      if (response.statusCode == 200) {
        final List articles = response.data['data'] ?? [];
        return articles
            .map((article) => NewsArticle.fromJson(article))
            .toList();
      }
      throw Exception('Gagal mengambil berita lokal');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }
}
