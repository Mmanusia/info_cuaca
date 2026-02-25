import 'package:flutter/services.dart';

class WilayahData {
  final String provinsi;
  final String kota;
  final String kecamatan;
  final String kelurahan;
  final String kodeWilayah; // Format: 35.73.04.1005

  WilayahData({
    required this.provinsi,
    required this.kota,
    required this.kecamatan,
    required this.kelurahan,
    required this.kodeWilayah,
  });

  @override
  String toString() => '$provinsi > $kota > $kecamatan > $kelurahan ($kodeWilayah)';
}

class WilayahService {
  static final WilayahService _instance = WilayahService._internal();
  late List<WilayahData> _wilayahList;
  bool _isInitialized = false;

  factory WilayahService() {
    return _instance;
  }

  WilayahService._internal();

  /// Initialize dan load CSV data dari file
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final csvData = await rootBundle.loadString('lib/wilayah/base.csv');
      _parseCsvData(csvData);
      _isInitialized = true;
      print('✅ WilayahService initialized with ${_wilayahList.length} data');
    } catch (e) {
      print('❌ Error loading CSV: $e');
      _wilayahList = [];
      _isInitialized = true;
    }
  }

  /// Parse CSV dan konversi ke WilayahData list
  void _parseCsvData(String csvContent) {
    _wilayahList = [];
    final lines = csvContent.split('\n');

    // Track current hierarchy
    String currentProvinsi = '';
    String currentKota = '';
    String currentKecamatan = '';

    for (var line in lines) {
      if (line.trim().isEmpty) continue;

      final parts = line.split(',');
      if (parts.length < 2) continue;

      final code = parts[0].trim();
      final name = parts[1].trim();

      // Hitung level berdasarkan jumlah dot
      final codeLevel = code.split('.').length;

      switch (codeLevel) {
        case 1:
          // Provinsi
          currentProvinsi = name;
          break;
        case 2:
          // Kota/Kabupaten
          currentKota = name;
          break;
        case 3:
          // Kecamatan
          currentKecamatan = name;
          break;
        case 4:
          // Kelurahan - ini yang kita simpan
          _wilayahList.add(WilayahData(
            provinsi: currentProvinsi,
            kota: currentKota,
            kecamatan: currentKecamatan,
            kelurahan: name,
            kodeWilayah: code,
          ));
          break;
      }
    }
  }

  /// Cari wilayah berdasarkan nama kelurahan (case-insensitive)
  WilayahData? findByKelurahan(String kelurahan) {
    if (!_isInitialized) {
      throw Exception('WilayahService belum diinisialisasi. Panggil initialize() terlebih dahulu.');
    }

    final kelurahanLower = kelurahan.toLowerCase().trim();
    try {
      return _wilayahList.firstWhere(
        (w) => w.kelurahan.toLowerCase() == kelurahanLower,
      );
    } catch (e) {
      return null;
    }
  }

  /// Cari dengan fuzzy search (partial match)
  List<WilayahData> searchByKelurahan(String kelurahan) {
    if (!_isInitialized) {
      throw Exception('WilayahService belum diinisialisasi.');
    }

    final kelurahanLower = kelurahan.toLowerCase().trim();
    return _wilayahList
        .where((w) => w.kelurahan.toLowerCase().contains(kelurahanLower))
        .toList();
  }

  /// Cari berdasarkan kode wilayah lengkap (4 level)
  WilayahData? findByKodeWilayah(String kodeWilayah) {
    if (!_isInitialized) {
      throw Exception('WilayahService belum diinisialisasi.');
    }

    try {
      return _wilayahList.firstWhere(
        (w) => w.kodeWilayah == kodeWilayah.trim(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Cari berdasarkan kombinasi kecamatan + kelurahan
  WilayahData? findByKecamatanDanKelurahan(String kecamatan, String kelurahan) {
    if (!_isInitialized) {
      throw Exception('WilayahService belum diinisialisasi.');
    }

    final kecamatanLower = kecamatan.toLowerCase().trim();
    final kelurahanLower = kelurahan.toLowerCase().trim();

    try {
      return _wilayahList.firstWhere(
        (w) =>
            w.kecamatan.toLowerCase() == kecamatanLower &&
            w.kelurahan.toLowerCase() == kelurahanLower,
      );
    } catch (e) {
      return null;
    }
  }

  /// Get list semua provinces
  List<String> getProvinces() {
    if (!_isInitialized) {
      throw Exception('WilayahService belum diinisialisasi.');
    }
    return _wilayahList
        .map((w) => w.provinsi)
        .toSet()
        .toList();
  }

  /// Get list kota/kabupaten untuk provinsi tertentu
  List<String> getKotaByProvinsi(String provinsi) {
    if (!_isInitialized) {
      throw Exception('WilayahService belum diinisialisasi.');
    }
    return _wilayahList
        .where((w) => w.provinsi == provinsi)
        .map((w) => w.kota)
        .toSet()
        .toList();
  }
}
