import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _openWeatherKey =
      String.fromEnvironment('OPENWEATHER_API_KEY', defaultValue: '');
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<WeatherModel> fetchWeather(double lat, double lon,
      {String cityLabel = 'আপনার এলাকা'}) async {
    if (_openWeatherKey.isNotEmpty) {
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_openWeatherKey&units=metric&lang=bn',
            ),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(json.decode(response.body));
      }
    }

    // Free, keyless Open-Meteo fallback so weather works reliably without exposed secrets
    final meteoUri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m'
      '&timezone=auto',
    );
    final res = await http.get(meteoUri).timeout(const Duration(seconds: 8));
    if (res.statusCode == 200) {
      final body = json.decode(res.body) as Map<String, dynamic>;
      final current = body['current'] as Map<String, dynamic>? ?? {};
      final wmo = (current['weather_code'] as num?)?.toInt() ?? 0;
      final mapped = _mapWmoToOpenWeather(wmo);
      final precip = (current['precipitation'] as num?)?.toDouble() ?? 0.0;
      return WeatherModel(
        city: cityLabel,
        country: 'BD',
        temp: (current['temperature_2m'] as num?)?.toDouble() ?? 28.0,
        feelsLike: (current['apparent_temperature'] as num?)?.toDouble() ?? 30.0,
        humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 70,
        windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 8.0,
        condition: mapped.$2,
        conditionCode: mapped.$1,
        icon: mapped.$3,
        rainProbability: precip > 0 ? 75 : (wmo >= 51 ? 65 : 20),
      );
    }

    throw Exception('Weather API unavailable');
  }

  Future<WeatherModel> fetchWeatherByCity(String city) async {
    final normalized = city.trim().isEmpty ? 'Dhaka' : city.trim();

    if (_openWeatherKey.isNotEmpty) {
      final response = await http
          .get(
            Uri.parse(
              '$_baseUrl/weather?q=${Uri.encodeComponent(normalized)}&appid=$_openWeatherKey&units=metric&lang=bn',
            ),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(json.decode(response.body));
      }
    }

    final coords = _cityCoordinates(normalized);
    return fetchWeather(coords.$1, coords.$2, cityLabel: normalized);
  }

  (double, double) _cityCoordinates(String city) {
    final lower = city.toLowerCase();
    if (lower.contains('chittagong') ||
        lower.contains('chattogram') ||
        city.contains('চট্টগ্রাম')) {
      return (22.3569, 91.7832);
    }
    if (lower.contains('sylhet') || city.contains('সিলেট')) {
      return (24.8949, 91.8687);
    }
    if (lower.contains('rajshahi') || city.contains('রাজশাহী')) {
      return (24.3745, 88.6042);
    }
    if (lower.contains('khulna') || city.contains('খুলনা')) {
      return (22.8456, 89.5403);
    }
    if (lower.contains('barisal') ||
        lower.contains('barishal') ||
        city.contains('বরিশাল')) {
      return (22.7010, 90.3535);
    }
    if (lower.contains('rangpur') || city.contains('রংপুর')) {
      return (25.7439, 89.2752);
    }
    if (lower.contains('mymensingh') || city.contains('ময়মনসিংহ')) {
      return (24.7471, 90.4203);
    }
    // Default Dhaka
    return (23.8103, 90.4125);
  }

  (int, String, String) _mapWmoToOpenWeather(int wmo) {
    if (wmo == 0) return (800, 'পরিষ্কার আকাশ', '01d');
    if (wmo <= 3) return (802, 'আংশিক মেঘলা', '03d');
    if (wmo <= 48) return (804, 'কুয়াশাচ্ছন্ন', '04d');
    if (wmo <= 67) return (500, 'হালকা থেকে মাঝারি বৃষ্টি', '10d');
    if (wmo <= 77) return (600, 'শীতল আবহাওয়া', '13d');
    if (wmo <= 82) return (502, 'বৃষ্টির সম্ভাবনা', '09d');
    return (200, 'ঝড়-বৃষ্টি', '11d');
  }

  WeatherAlert? getSmartAlert(WeatherModel weather) {
    if (weather.rainProbability > 60) {
      return WeatherAlert(
        message: 'বৃষ্টির সম্ভাবনা আছে ☔ আজ আলাদা করে পানি দেওয়ার দরকার নেই',
        type: 'info',
      );
    }
    if (weather.temp > 35) {
      return WeatherAlert(
        message: 'তীব্র গরম 🌡️ সকালে ও সন্ধ্যায় পানি দিন, দুপুরে ছায়া দিন',
        type: 'warning',
      );
    }
    if (weather.windSpeed > 40) {
      return WeatherAlert(
        message: 'ঝড়ের সম্ভাবনা 🌪️ ছাদ ও বারান্দার হালকা টব নিরাপদে সরিয়ে নিন',
        type: 'danger',
      );
    }
    if (weather.humidity < 35) {
      return WeatherAlert(
        message: 'বাতাস শুষ্ক 💨 গাছের পাতায় হালকা পানি স্প্রে করুন',
        type: 'info',
      );
    }
    return null;
  }
}
