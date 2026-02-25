import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationInfo {
  final Position position;
  final String kelurahan;
  final String kecamatan;
  final String kota;
  final String provinsi;
  final String alamatLengkap;

  LocationInfo({
    required this.position,
    required this.kelurahan,
    required this.kecamatan,
    required this.kota,
    required this.provinsi,
    required this.alamatLengkap,
  });

  @override
  String toString() =>
      '$kelurahan, $kecamatan, $kota, $provinsi (${position.latitude}, ${position.longitude})';
}

class LocationService {
  /// Fungsi untuk mendapatkan lokasi user saat ini
  static Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Cek apakah location service aktif
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location service tidak aktif');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Permission ditolak');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permission ditolak secara permanent');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  /// Fungsi untuk mendapatkan info lokasi lengkap (position + alamat)
  static Future<LocationInfo> getCurrentLocationInfo() async {
    try {
      final position = await getCurrentPosition();
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        throw Exception('Tidak dapat menemukan alamat dari koordinat');
      }

      final placemark = placemarks.first;

      // Parsing address components
      // subLocality = Kelurahan/Desa
      // locality = Kota
      // administrativeArea = Provinsi
      // thoroughfare = Jalan
      final kelurahan = placemark.subLocality ?? 'Tidak diketahui';
      final kecamatan = placemark.subAdministrativeArea ?? 'Tidak diketahui';
      final kota = placemark.locality ?? 'Tidak diketahui';
      final provinsi = placemark.administrativeArea ?? 'Tidak diketahui';

      final alamatLengkap =
          '${placemark.street}, $kelurahan, $kecamatan, $kota, $provinsi';

      return LocationInfo(
        position: position,
        kelurahan: kelurahan,
        kecamatan: kecamatan,
        kota: kota,
        provinsi: provinsi,
        alamatLengkap: alamatLengkap,
      );
    } catch (e) {
      throw Exception('Error mendapatkan info lokasi: $e');
    }
  }

  /// Fungsi untuk stream lokasi real-time
  static Stream<Position> getLocationUpdates() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      ),
    );
  }

  /// Fungsi untuk geocode dari koordinat
  static Future<List<Placemark>> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    return await placemarkFromCoordinates(latitude, longitude);
  }
}
