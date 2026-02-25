class WeatherData {
  final String location;
  final String temperature;
  final String condition;
  final String humidity;
  final String windSpeed;
  final String feelsLike;
  final String description;
  final String iconUrl;

  WeatherData({
    required this.location,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.feelsLike,
    required this.description,
    required this.iconUrl,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      location: json['location'] ?? 'Tidak diketahui',
      temperature: json['temperature']?.toString() ?? '0',
      condition: json['condition'] ?? 'Tidak diketahui',
      humidity: json['humidity']?.toString() ?? '0',
      windSpeed: json['windSpeed']?.toString() ?? '0',
      feelsLike: json['feelsLike']?.toString() ?? '0',
      description: json['description'] ?? 'Tidak ada deskripsi',
      iconUrl: json['iconUrl'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location': location,
      'temperature': temperature,
      'condition': condition,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'feelsLike': feelsLike,
      'description': description,
      'iconUrl': iconUrl,
    };
  }
}
