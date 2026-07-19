import 'package:flutter/material.dart';
import 'package:weather/Model/weatherModel.dart';
import 'package:weather/Utils/staticFile.dart';
import 'package:weather/View/Pages/forecast.dart';
import 'package:weather/View/Pages/home.dart';
import 'package:weather/View/Pages/search.dart';
import 'package:weather/View/Pages/setting.dart';

class NavBar extends StatefulWidget {
  List<WeatherModel> weatherModel = [];

  NavBar({required this.weatherModel});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int _currentIndex = 0;
  late List<WeatherModel> _weatherModel;

  late List<Widget> pages;

  void _buildPages() {
    pages = [
      Home(weatherModel: _weatherModel),
      Search(
        weatherModel: _weatherModel,
        onLocationSelected: _handleLocationSelected,
        onWeatherSelected: _handleWeatherSelected,
      ),
      Forecast(weatherModel: _weatherModel),
      Setting(),
    ];
  }

  void _handleLocationSelected(String location) {
    StaticFile.updateLocation(location);
    final index = _weatherModel.indexWhere((item) => item.name == location);
    if (index >= 0) {
      StaticFile.myLocationIndex = index;
    }
    setState(() {
      _currentIndex = 0;
      _buildPages();
    });
  }

  void _handleWeatherSelected(WeatherModel weatherItem) {
    final selectedName = weatherItem.name?.trim();
    if (selectedName == null || selectedName.isEmpty) {
      return;
    }

    final index = _weatherModel.indexWhere((item) => item.name == selectedName);
    if (index >= 0) {
      _weatherModel[index] = weatherItem;
    } else {
      _weatherModel.add(weatherItem);
    }

    StaticFile.updateLocation(selectedName);
    final updatedIndex = _weatherModel.indexWhere((item) => item.name == selectedName);
    if (updatedIndex >= 0) {
      StaticFile.myLocationIndex = updatedIndex;
    }

    setState(() {
      _currentIndex = 0;
      _buildPages();
    });
  }

  @override
  void initState() {
    _weatherModel = List<WeatherModel>.from(widget.weatherModel);
    _buildPages();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double myHeight = MediaQuery.of(context).size.height;
    double myWidth = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        backgroundColor: Color(0xff060720),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final offsetAnimation = Tween<Offset>(
              begin: const Offset(0.9, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

            return SlideTransition(position: offsetAnimation, child: child);
          },
          child: KeyedSubtree(
            key: ValueKey<int>(_currentIndex),
            child: pages.elementAt(_currentIndex),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
            backgroundColor: Color(0xff060720),
            currentIndex: _currentIndex,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            type: BottomNavigationBarType.fixed,
            onTap: (value) {
              setState(() {
                _currentIndex = value;
              });
            },
            items: [
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/icons/1.2.png',
                  height: myHeight * 0.03,
                  color: Colors.grey.withOpacity(0.5),
                ),
                label: '',
                activeIcon: Image.asset(
                  'assets/icons/1.1.png',
                  height: myHeight * 0.03,
                  color: Colors.white,
                ),
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/icons/2.2.png',
                  height: myHeight * 0.03,
                  color: Colors.grey.withOpacity(0.5),
                ),
                label: '',
                activeIcon: Image.asset(
                  'assets/icons/2.1.png',
                  height: myHeight * 0.03,
                  color: Colors.white,
                ),
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/icons/3.2.png',
                  height: myHeight * 0.03,
                  color: Colors.grey.withOpacity(0.5),
                ),
                label: '',
                activeIcon: Image.asset(
                  'assets/icons/3.1.png',
                  height: myHeight * 0.03,
                  color: Colors.white,
                ),
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/icons/4.2.png',
                  height: myHeight * 0.03,
                  color: Colors.grey.withOpacity(0.5),
                ),
                label: '',
                activeIcon: Image.asset(
                  'assets/icons/4.1.png',
                  height: myHeight * 0.03,
                  color: Colors.white,
                ),
              ),
            ]),
      ),
    );
  }
}
