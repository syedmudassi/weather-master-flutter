import 'package:flutter/material.dart';
import 'package:weather/Model/weatherModel.dart';
import 'package:weather/Utils/staticFile.dart';
import 'package:weather/services/weather_service.dart';

class Search extends StatefulWidget {
  final List<WeatherModel> weatherModel;
  final ValueChanged<String>? onLocationSelected;
  final ValueChanged<WeatherModel>? onWeatherSelected;

  const Search({
    super.key,
    required this.weatherModel,
    this.onLocationSelected,
    this.onWeatherSelected,
  });

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  List<WeatherModel> _searchResults = [];
  bool _hasSubmitted = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchWeather(String city) async {
    if (city.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _errorMessage = null;
        _isLoading = false;
        _hasSubmitted = false;
      });
      return;
    }

    final normalizedCity = city.trim();
    final fallbackMatches = widget.weatherModel.where((item) {
      final name = item.name?.toLowerCase() ?? '';
      return name.contains(normalizedCity.toLowerCase());
    }).toList();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasSubmitted = true;
      _searchResults = widget.weatherModel;
    });

    final result = await WeatherService.fetchWeatherForCity(normalizedCity);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result != null) {
        final otherCities = widget.weatherModel
            .where((item) => item.name != result.name)
            .toList();
        _searchResults = [result, ...otherCities];
        _errorMessage = null;
        widget.onWeatherSelected?.call(result);
        widget.onLocationSelected?.call(result.name.toString());
      } else if (fallbackMatches.isNotEmpty) {
        _searchResults = [
          ...fallbackMatches,
          ...widget.weatherModel.where((item) => !fallbackMatches.contains(item)).toList(),
        ];
        _errorMessage = 'Live weather lookup unavailable, showing local matches.';
      } else {
        _searchResults = widget.weatherModel;
        _errorMessage = 'No weather data found for that city.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final myHeight = MediaQuery.of(context).size.height;
    final myWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = myHeight < 700 || myWidth < 360;
    final searchText = _searchController.text.trim().toLowerCase();
    final displayWeather = _searchResults.isNotEmpty
        ? _searchResults
        : widget.weatherModel;
    final shouldShowNearbyCities = searchText.isNotEmpty && !_hasSubmitted;
    final nearbyCities = shouldShowNearbyCities
        ? widget.weatherModel
        : displayWeather;

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xff060720),
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: myWidth * 0.05),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: myHeight * 0.03),
                    const Text(
                      'Pick location',
                      style: TextStyle(fontSize: 30, color: Colors.white),
                    ),
                    SizedBox(height: myHeight * 0.025),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: myWidth * 0.01),
                      child: Column(
                        children: [
                          Text(
                            'find the area or city that you want to know',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 15 : 18,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                          Text(
                            'the detailed weather info at this time',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 15 : 18,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: myHeight * 0.03),
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: Colors.white.withOpacity(0.05),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: myWidth * 0.04),
                              child: TextFormField(
                                controller: _searchController,
                                style: const TextStyle(color: Colors.white),
                                textInputAction: TextInputAction.search,
                                onChanged: (value) {
                                  setState(() {});
                                },
                                onFieldSubmitted: (value) {
                                  if (value.trim().length >= 2) {
                                    _searchWeather(value);
                                  }
                                },
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  icon: Image.asset(
                                    'assets/icons/2.2.png',
                                    height: myHeight * 0.025,
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                  hintText: 'Search',
                                  hintStyle: TextStyle(
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: myWidth * 0.03),
                        GestureDetector(
                          onTap: () {
                            final value = _searchController.text.trim();
                            if (value.isNotEmpty) {
                              _searchWeather(value);
                            }
                          },
                          child: Container(
                            width: isSmallScreen ? 72 : 84,
                            height: isSmallScreen ? 44 : 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: Colors.white.withOpacity(0.05),
                            ),
                            child: Center(
                              child: Text(
                                'Enter',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isSmallScreen ? 12 : 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: myHeight * 0.03),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.6),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: nearbyCities.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final weatherItem = nearbyCities[index];
                          final weeklyWeather = weatherItem.weeklyWeather?.isNotEmpty == true
                              ? weatherItem.weeklyWeather![0]
                              : null;
                          final isSelectedLocation = StaticFile.myLocation == weatherItem.name.toString();
                          final tempText = weeklyWeather?.mainTemp?.replaceAll('C', '') ?? '--';

                          return GestureDetector(
                            onTap: () {
                              final selectedName = weatherItem.name.toString();
                              StaticFile.updateLocation(selectedName);
                              widget.onLocationSelected?.call(selectedName);
                              widget.onWeatherSelected?.call(weatherItem);
                            },
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: isSelectedLocation
                                    ? null
                                    : Colors.white.withOpacity(0.05),
                                gradient: isSelectedLocation
                                    ? const LinearGradient(colors: [
                                        Color.fromARGB(255, 21, 85, 169),
                                        Color.fromARGB(255, 44, 162, 246),
                                      ])
                                    : null,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tempText,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 26,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(height: myHeight * 0.006),
                                          Text(
                                            weather_state[index % weather_state.length],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.white.withOpacity(0.5),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            weatherItem.name.toString(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Image.asset(
                                      weeklyWeather?.mainImg ?? 'assets/icons/2.2.png',
                                      height: myHeight * 0.05,
                                      width: myWidth * 0.12,
                                      fit: BoxFit.contain,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  final List<String> weather_state = [
    'Rainny',
    'Rainny',
    'Rainny',
    'Cloudy',
    'Sunny',
    'Sunny',
  ];
}
