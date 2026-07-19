import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather/Model/weatherModel.dart';

class WeatherService {
  static const String _geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  static const String _forecastUrl = 'https://api.open-meteo.com/v1/forecast';

  static Future<WeatherModel?> fetchWeatherForCity(String city) async {
    final trimmedCity = city.trim();
    if (trimmedCity.isEmpty) {
      return null;
    }

    try {
      final geocodingUri = Uri.parse(
        '$_geocodingUrl?name=${Uri.encodeComponent(trimmedCity)}&count=3&language=en&format=json',
      );
      final geocodingResponse = await http.get(geocodingUri).timeout(const Duration(seconds: 10));
      if (geocodingResponse.statusCode != 200) {
        return _fallbackWeather(trimmedCity);
      }

      final geocodingData = json.decode(geocodingResponse.body);
      // Debug: log raw geocoding response to help diagnose missing matches
      try {
        print('DEBUG: geocodingResponse for "$trimmedCity": ${geocodingResponse.body}');
      } catch (_) {}
      if (geocodingData is! Map<String, dynamic>) {
        return _fallbackWeather(trimmedCity);
      }

      final results = geocodingData['results'];
      if (results is! List || results.isEmpty) {
        return _fallbackWeather(trimmedCity);
      }

      final firstResult = results.first;
      try {
        print('DEBUG: first geocoding result: $firstResult');
      } catch (_) {}

      if (firstResult is! Map<String, dynamic>) {
        return _fallbackWeather(trimmedCity);
      }

      final latitude = firstResult['latitude'];
      final longitude = firstResult['longitude'];
      final resolvedName = firstResult['name'] ?? trimmedCity;
      try {
        print('DEBUG: resolved coords for "$trimmedCity": lat=$latitude lon=$longitude');
      } catch (_) {}

      final forecastUri = Uri.parse(
        '$_forecastUrl?latitude=$latitude&longitude=$longitude&current_weather=true&hourly=temperature_2m,weathercode,relativehumidity_2m,windspeed_10m,time&timezone=auto',
      );
      try {
        print('DEBUG: forecast request url: $forecastUri');
      } catch (_) {}
      final forecastResponse = await http.get(forecastUri).timeout(const Duration(seconds: 10));
      if (forecastResponse.statusCode != 200) {
        try {
          print('DEBUG: forecast request failed with status ${forecastResponse.statusCode}: ${forecastResponse.body}');
        } catch (_) {}
        return _fallbackWeather(trimmedCity);
      }

      final forecastData = json.decode(forecastResponse.body);
      // Debug: log raw forecast response to help diagnose missing fields
      try {
        print('DEBUG: forecastResponse for "$resolvedName": ${forecastResponse.body}');
      } catch (_) {}
      if (forecastData is! Map<String, dynamic>) {
        return _fallbackWeather(trimmedCity);
      }

      return parseForecastResponse(forecastData, resolvedName.toString());
    } catch (e, st) {
      try {
        print('ERROR: fetchWeatherForCity failed for "$trimmedCity": $e\n$st');
      } catch (_) {}
      return _fallbackWeather(trimmedCity);
    }
  }

  static WeatherModel _fallbackWeather(String city) {
    return WeatherModel(
      name: city,
      weeklyWeather: [
        WeeklyWeather(
          mainTemp: '--',
          mainWind: '--',
          mainHumidity: '--',
          mainImg: 'assets/icons/2.2.png',
          allTime: AllTime(hour: const [], wind: const [], img: const [], temps: const []),
        ),
      ],
    );
  }

  static WeatherModel parseForecastResponse(Map<String, dynamic> response, String city) {
    // Support both response formats: Open-Meteo may return 'current_weather'
    // or hourly-based values. Extract temperature, weather code, wind and
    // humidity defensively.
    final current = response['current'] ?? response['current_weather'];

    num? tempNum;
    var weatherCode;
    num? windNum;
    num? humidityNum;

    if (current is Map<String, dynamic>) {
      // current could have different keys depending on request
      tempNum = current['temperature_2m'] ?? current['temperature'];
      weatherCode = current['weather_code'] ?? current['weathercode'] ?? current['weather_code'];
      windNum = current['wind_speed_10m'] ?? current['windspeed'] ?? current['windspeed_10m'];
      humidityNum = current['relative_humidity_2m'] ?? current['relativehumidity_2m'];
    }

    final tempText = tempNum is num ? '${tempNum.round()}C' : '--';
    final windText = windNum is num ? '${windNum.round()} km/h' : '--';
    final humidityText = humidityNum is num ? '${humidityNum.round()}%' : '--';
    final icon = _mapWeatherCodeToAsset(weatherCode);

    // Hourly arrays - support Open-Meteo naming
    final hourly = response['hourly'];
    final hours = hourly is Map<String, dynamic> ? (hourly['time'] ?? hourly['times']) : null;
    final temps = hourly is Map<String, dynamic> ? (hourly['temperature_2m'] ?? hourly['temperature']) : null;
    final codes = hourly is Map<String, dynamic> ? (hourly['weathercode'] ?? hourly['weather_code']) : null;
    final humidities = hourly is Map<String, dynamic> ? (hourly['relativehumidity_2m'] ?? hourly['relative_humidity_2m']) : null;
    final winds = hourly is Map<String, dynamic> ? (hourly['windspeed_10m'] ?? hourly['wind_speed_10m']) : null;

    final hourList = <String?>[];
    final tempList = <String?>[];
    final iconList = <String?>[];

    if (hours is List) {
      for (var i = 0; i < hours.length; i++) {
        final rawHour = hours[i];
        final rawTemp = (temps is List && i < temps.length) ? temps[i] : null;
        final rawCode = (codes is List && i < codes.length) ? codes[i] : null;

        if (rawHour is String && rawHour.length >= 16) {
          try {
            hourList.add(rawHour.substring(11, 16));
          } catch (_) {
            hourList.add(rawHour);
          }
        } else if (rawHour is String) {
          hourList.add(rawHour);
        } else {
          hourList.add('--');
        }

        if (rawTemp is num) {
          tempList.add('${rawTemp.round()}C');
        } else {
          tempList.add('--');
        }

        iconList.add(_mapWeatherCodeToAsset(rawCode));
      }
    }

    return WeatherModel(
      name: city,
      weeklyWeather: [
        WeeklyWeather(
          mainTemp: tempText,
          mainWind: windText,
          mainHumidity: humidityText,
          mainImg: icon,
          allTime: AllTime(
            hour: hourList,
            wind: winds is List ? List<String?>.from(winds.map((e) => e?.toString())) : const [],
            img: iconList,
            temps: tempList,
          ),
        ),
      ],
    );
  }

  static String _mapWeatherCodeToAsset(dynamic weatherCode) {
    final code = weatherCode is num ? weatherCode.toInt() : 0;
    if (code >= 95) {
      return 'assets/icons/4.png';
    }
    if (code >= 80) {
      return 'assets/icons/4.png';
    }
    if (code >= 60) {
      return 'assets/icons/2.2.png';
    }
    if (code >= 51) {
      return 'assets/icons/2.2.png';
    }
    if (code >= 20) {
      return 'assets/icons/2.2.png';
    }
    if (code >= 10) {
      return 'assets/icons/2.2.png';
    }
    return 'assets/icons/2.2.png';
  }
}
