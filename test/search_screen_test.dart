import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather/Model/weatherModel.dart';
import 'package:weather/View/Pages/search.dart';

void main() {
  testWidgets('Search page renders without overflow on a small screen', (tester) async {
    tester.binding.platformDispatcher.views.first.devicePixelRatio;
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final weatherModel = [
      WeatherModel(
        name: 'London',
        weeklyWeather: [
          WeeklyWeather(mainTemp: '22C', mainImg: 'assets/icons/2.2.png'),
        ],
      ),
    ];

    await tester.pumpWidget(MaterialApp(home: Search(weatherModel: weatherModel)));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Pick location'), findsOneWidget);
  });

  testWidgets('Typing keeps nearby city suggestions visible', (tester) async {
    final weatherModel = [
      WeatherModel(
        name: 'London',
        weeklyWeather: [
          WeeklyWeather(mainTemp: '22C', mainImg: 'assets/icons/2.2.png'),
        ],
      ),
      WeatherModel(
        name: 'Paris',
        weeklyWeather: [
          WeeklyWeather(mainTemp: '24C', mainImg: 'assets/icons/2.2.png'),
        ],
      ),
      WeatherModel(
        name: 'Berlin',
        weeklyWeather: [
          WeeklyWeather(mainTemp: '20C', mainImg: 'assets/icons/2.2.png'),
        ],
      ),
    ];

    await tester.pumpWidget(MaterialApp(home: Search(weatherModel: weatherModel)));
    await tester.enterText(find.byType(TextFormField), 'lon');
    await tester.pump();

    expect(find.text('London'), findsOneWidget);
    expect(find.text('Paris'), findsOneWidget);
  });
}
