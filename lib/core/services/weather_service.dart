import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.tempC,
    required this.humidityPercent,
    this.isManual = false,
    this.locationLabel,
  });

  final double tempC;
  final int humidityPercent;
  final bool isManual;
  final String? locationLabel;

  WeatherSnapshot copyWith({
    double? tempC,
    int? humidityPercent,
    bool? isManual,
    String? locationLabel,
  }) {
    return WeatherSnapshot(
      tempC: tempC ?? this.tempC,
      humidityPercent: humidityPercent ?? this.humidityPercent,
      isManual: isManual ?? this.isManual,
      locationLabel: locationLabel ?? this.locationLabel,
    );
  }
}

class WeatherService extends GetxService {
  static const double defaultTempC = 20;
  static const int defaultHumidity = 50;

  final Rx<WeatherSnapshot> snapshot = WeatherSnapshot(
    tempC: defaultTempC,
    humidityPercent: defaultHumidity,
    locationLabel: 'Default',
  ).obs;

  final RxBool isLoading = false.obs;

  void setManual({required double tempC, required int humidityPercent}) {
    snapshot.value = WeatherSnapshot(
      tempC: tempC,
      humidityPercent: humidityPercent.clamp(0, 100),
      isManual: true,
      locationLabel: 'Manual entry',
    );
  }

  void resetToDefaults() {
    snapshot.value = const WeatherSnapshot(
      tempC: defaultTempC,
      humidityPercent: defaultHumidity,
      locationLabel: 'Default',
    );
  }

  Future<void> refreshFromLocation() async {
    isLoading.value = true;
    try {
      final permission = await _ensurePermission();
      if (!permission) {
        resetToDefaults();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );

      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${position.latitude}'
        '&longitude=${position.longitude}'
        '&current=temperature_2m,relative_humidity_2m',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        resetToDefaults();
        return;
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final current = json['current'] as Map<String, dynamic>?;
      if (current == null) {
        resetToDefaults();
        return;
      }

      final temp = (current['temperature_2m'] as num?)?.toDouble() ?? defaultTempC;
      final humidity =
          (current['relative_humidity_2m'] as num?)?.round() ?? defaultHumidity;

      snapshot.value = WeatherSnapshot(
        tempC: temp,
        humidityPercent: humidity.clamp(0, 100),
        isManual: false,
        locationLabel: 'Current location',
      );
    } catch (_) {
      resetToDefaults();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> _ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return false;
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    return serviceEnabled;
  }
}