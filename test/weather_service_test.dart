import 'package:flutter_test/flutter_test.dart';
import 'package:weather/services/weather_service.dart';

void main() {
  test('parseForecastResponse maps current weather into a WeatherModel', () {
    final weather = WeatherService.parseForecastResponse(
      {
        'city': 'London',
        'current': {
          'temperature_2m': 21.4,
          'weather_code': 3,
          'wind_speed_10m': 14.2,
          'relative_humidity_2m': 76,
        },
        'hourly': {
          'time': ['2024-01-01T00:00', '2024-01-01T01:00'],
          'temperature_2m': [20.1, 21.2],
          'weather_code': [3, 1],
        },
      },
      'London',
    );

    expect(weather.name, 'London');
    expect(weather.weeklyWeather?.first?.mainTemp, '21C');
    expect(weather.weeklyWeather?.first?.mainWind, '14 km/h');
    expect(weather.weeklyWeather?.first?.mainHumidity, '76%');
    expect(weather.weeklyWeather?.first?.mainImg, isNotNull);
    expect(weather.weeklyWeather?.first?.allTime?.hour?.length, 2);
  });
}
