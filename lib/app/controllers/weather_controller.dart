import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import '../data/models/weather_model.dart';
import '../data/services/weather_service.dart';
import '../utils/hive_boxes.dart';
import 'routine_controller.dart';

class WeatherController extends GetxController {
  final WeatherService _service = WeatherService();
  late Box _settingsBox;

  final weatherData = Rx<WeatherModel?>(null);
  final weatherState = 'loading'.obs; // loading, loaded, error
  final smartAlert = Rx<WeatherAlert?>(null);

  @override
  void onInit() {
    super.onInit();
    _settingsBox = Hive.box(HiveBoxes.settings);
    Future.delayed(Duration.zero, _initWeather);
  }

  Future<void> _initWeather() async {
    try {
      weatherState.value = 'loading';
      _loadCachedWeather();

      // Only attempt GPS on mobile platforms where Geolocator works seamlessly
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        try {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }

          if (permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse) {
            final position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.low,
              timeLimit: const Duration(seconds: 5),
            );
            final city = _settingsBox.get('userCity', defaultValue: 'ঢাকা');
            final data = await _service.fetchWeather(
              position.latitude,
              position.longitude,
              cityLabel: city.toString().trim().isEmpty ? 'ঢাকা' : city,
            );
            _updateWeatherUI(data);
            return;
          }
        } catch (_) {}
      }

      await _fetchWeatherByCity();
    } catch (_) {
      _showFallbackWeather();
    }
  }

  Future<void> updateCity(String city) async {
    final cleaned = city.trim().isEmpty ? 'ঢাকা' : city.trim();
    await _settingsBox.put('userCity', cleaned);
    await _fetchWeatherByCity();
  }

  Future<void> _fetchWeatherByCity() async {
    try {
      final rawCity = _settingsBox.get('userCity', defaultValue: 'ঢাকা');
      final city = rawCity.toString().trim().isEmpty ? 'ঢাকা' : rawCity.toString();
      final data = await _service.fetchWeatherByCity(city);
      _updateWeatherUI(data);
    } catch (_) {
      _showFallbackWeather();
    }
  }

  void _showFallbackWeather() {
    final rawCity = _settingsBox.get('userCity', defaultValue: 'ঢাকা');
    final userCity =
        rawCity.toString().trim().isEmpty ? 'ঢাকা' : rawCity.toString();
    final month = DateTime.now().month;
    final bool isWinter = month >= 11 || month <= 2;
    final bool isMonsoon = month >= 6 && month <= 9;

    final fallback = WeatherModel(
      city: userCity,
      country: 'BD',
      temp: isWinter ? 22.0 : (isMonsoon ? 29.0 : 32.0),
      feelsLike: isWinter ? 21.0 : (isMonsoon ? 32.0 : 35.0),
      humidity: isWinter ? 62 : (isMonsoon ? 84 : 68),
      windSpeed: isMonsoon ? 14.0 : 9.0,
      condition: isWinter
          ? 'মিষ্টি রোদ ও হালকা শীত'
          : (isMonsoon ? 'আংশিক মেঘলা ও আর্দ্র' : 'উজ্জ্বল রৌদ্রোজ্জ্বল'),
      conditionCode: isMonsoon ? 803 : 800,
      icon: isMonsoon ? '04d' : '01d',
      rainProbability: isMonsoon ? 55 : 15,
    );
    _updateWeatherUI(fallback);
  }

  void _updateWeatherUI(WeatherModel data) {
    weatherData.value = data;
    smartAlert.value = _service.getSmartAlert(data);
    weatherState.value = 'loaded';

    if (data.rainProbability > 60) {
      try {
        if (Get.isRegistered<RoutineController>()) {
          Get.find<RoutineController>().postponeWateringTasks();
        }
      } catch (_) {}
    }

    _cacheWeather(data);
  }

  void _loadCachedWeather() {
    try {
      final temp = _settingsBox.get('cache_temp');
      final city = _settingsBox.get('cache_city');
      final country = _settingsBox.get('cache_country', defaultValue: 'BD');
      final condition = _settingsBox.get('cache_condition');
      final conditionCode = _settingsBox.get('cache_conditionCode');
      final humidity = _settingsBox.get('cache_humidity');
      final windSpeed = _settingsBox.get('cache_windSpeed');
      final icon = _settingsBox.get('cache_icon');

      if (temp != null && city != null) {
        weatherData.value = WeatherModel(
          city: city.toString(),
          country: country.toString(),
          temp: (temp as num).toDouble(),
          feelsLike: (temp).toDouble(),
          humidity: (humidity as num?)?.toInt() ?? 68,
          windSpeed: (windSpeed as num?)?.toDouble() ?? 8.0,
          condition: condition?.toString() ?? 'পরিষ্কার আকাশ',
          conditionCode: (conditionCode as num?)?.toInt() ?? 800,
          icon: icon?.toString() ?? '01d',
          rainProbability: 20,
        );
        weatherState.value = 'loaded';
      }
    } catch (_) {}
  }

  void _cacheWeather(WeatherModel data) {
    try {
      _settingsBox.put('cache_temp', data.temp);
      _settingsBox.put('cache_city', data.city);
      _settingsBox.put('cache_country', data.country);
      _settingsBox.put('cache_condition', data.condition);
      _settingsBox.put('cache_conditionCode', data.conditionCode);
      _settingsBox.put('cache_humidity', data.humidity);
      _settingsBox.put('cache_windSpeed', data.windSpeed);
      _settingsBox.put('cache_icon', data.icon);
      _settingsBox.put(
        'weather_last_update',
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (_) {}
  }

  void retry() {
    _initWeather();
  }
}
