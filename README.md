# ⚡ Aura Energies — AI-Powered Solar Monitoring App

> Monitor solar energy output, track CO₂ savings, and get AI-driven insights — built with Flutter and Firebase.

---

## 📱 Overview

Aura Energies is a mobile application that helps users monitor solar panel performance in real time, visualize energy data through interactive charts, and track environmental impact through CO₂ savings. Powered by an AI backend for anomaly detection and energy forecasting.

---

## ✨ Features

- **Real-time monitoring** — Live solar output data via Firebase Realtime Database
- **AI insights** — Intelligent energy forecasting and anomaly detection
- **Interactive charts** — Energy production and consumption graphs (fl_chart)
- **CO₂ tracker** — Visual environmental impact with Lottie animations
- **Glassmorphism UI** — Modern frosted glass design aesthetic
- **Location-aware** — Geolocation for site-specific solar data
- **Authentication** — Firebase Auth with secure login flow
- **Cross-platform** — Android (iOS ready)

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| Backend | Firebase (Auth, Firestore, Realtime DB, Storage) |
| Charts | fl_chart |
| Animations | Lottie |
| Navigation | go_router |
| UI | Glassmorphism, Carousel Slider |
| Location | Geolocator |
| HTTP | Dart http package |

---

## 📸 Screenshots

| Dashboard | Energy Charts | CO₂ Tracker |
|---|---|---|
| ![Dashboard](assets/screenshots/dashboard.png) | ![Charts](assets/screenshots/charts.png) | ![CO2](assets/screenshots/co2.png) |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ^3.8.1
- Firebase project configured
- Android Studio or VS Code

### Installation

```bash
# Clone the repo
git clone https://github.com/pvenil/aura_energies.git
cd aura_energies

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Firebase Setup
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add an Android app and download `google-services.json`
3. Place it in `android/app/`
4. Run `flutterfire configure` to generate `lib/firebase_options.dart`

---

## 📦 Dependencies

```yaml
firebase_core: ^3.0.0
firebase_auth: ^5.1.0
firebase_database: ^11.3.7
cloud_firestore: ^5.0.1
firebase_storage: ^12.4.7
go_router: ^13.2.0
fl_chart: ^1.0.0
lottie: ^2.7.0
glassmorphism: ^3.0.0
carousel_slider: ^5.1.1
geolocator: ^14.0.2
http: ^1.2.1
intl: ^0.19.0
```

---

## 🗂️ Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
├── screens/
│   ├── dashboard/
│   ├── charts/
│   ├── co2_tracker/
│   └── auth/
├── services/
│   ├── firebase_service.dart
│   └── ai_service.dart
├── models/
└── widgets/

assets/
└── animations/
    ├── spark.json
    ├── ai_brain.json
    ├── solar_scene.json
    ├── co2.json
    ├── tree.json
    ├── splash.json
    └── ai_bot.json
```

---

## 📄 License

MIT

---

*Built as part of a broader exploration into AI-integrated mobile applications for clean energy monitoring.*
