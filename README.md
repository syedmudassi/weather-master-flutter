# Weather Master

**Weather Master** is a modern weather forecasting application built using **Flutter** and **Dart**. The application provides real-time weather information and forecast data for cities worldwide through a live Weather API. It features a clean, attractive, and professional user interface designed to deliver an excellent user experience.

---

## Features

* Search weather for any city
* Real-time weather updates
* Multi-screen application
* Home screen displaying current weather
* Dedicated city search screen
* Weather forecast screen
* Current temperature
* Weather conditions and descriptions
* Humidity information
* Wind speed details
* Beautiful weather icons
* Professional and modern UI
* Responsive design
* Cross-platform support (Android & iOS)

---

## Technologies Used

### Frontend

* Flutter
* Dart

### API & Networking

* REST API
* HTTP Package
* JSON Parsing

### UI

* Material Design
* Custom Widgets

---

## Project Structure

```text
weather-master-flutter/
│
├── android/
├── ios/
├── lib/
│
│   ├── View/
│   │   ├── Components/
│   │   │   ├── item.dart
│   │   ├── Pages/
│   │   │   ├── bottomNavigationBar.dart
│   │   │   ├── forecast.dart
│   │   │   ├── home.dart
│   │   │   ├── search.dart
│   │   │   ├── setting.dart
│   │   │   ├── splash.dart

│   ├── widgets/
│   │   ├── weather_card.dart
│   │   ├── forecast_card.dart
│   │   ├── search_box.dart
│   │   ├── custom_button.dart
│   │   └── weather_icon.dart
│   │
│   ├── services/
│   │   └── weather_service.dart
│   │
│   ├── models/
│   │   └── weather_model.dart
│   │
│   ├── utils/
│   │   └── staticFile.dart
│   │
│   └── main.dart
│
├── assets/
│   ├── img/
│   ├── icons/
│   ├── myJson/
│   └── loading1/
│
├── screenshots/
│   ├── splash-screen.png
│   ├── home-screen.png
│   ├── search-screen.png
│   └── forecast-screen.png
│
├── pubspec.yaml
├── README.md
└── .gitignore
```

---

## Screenshots

### Splash Screen

![Splash Screen](screenshots/splash-screen.png)

### Home Screen

![Home Screen](screenshots/home-screen.png)

### Search Screen

![Search Screen](screenshots/search-screen.png)

### Forecast Screen

![Forecast Screen](screenshots/forecast-screen.png)


---

## Getting Started

### Clone the Repository

```bash
git clone https://github.com/syedmudassi/weather-master-flutter.git
```

### Install Dependencies

```bash
flutter pub get
```

### Run the Application

```bash
flutter run
```

---

## API Integration

This application uses a live **Weather API** to retrieve:

* Current weather conditions
* Temperature
* Weather descriptions
* Humidity
* Wind speed
* Multi-day weather forecast

---

## Learning Objectives

This project helped me improve my understanding of:

* Flutter application architecture
* REST API integration
* HTTP networking
* JSON parsing
* Asynchronous programming (`async`/`await`)
* Future handling
* Multi-screen navigation
* State management
* Custom widget development
* Responsive UI design
* Material Design principles
* Error handling for API requests

---

## Future Improvements

* Current location weather using GPS
* Hourly weather forecast
* Weather alerts and notifications
* Air Quality Index (AQI)
* Sunrise and sunset information
* Favorite cities
* Offline weather caching
* Dark and light themes
* Multi-language support
* Weather widgets for the home screen

---

## Author

**Mudassir Hussain**

Junior Flutter & Web Developer
