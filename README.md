<<<<<<< HEAD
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
=======
# ⚡ Aura Energies

**AI-powered solar energy monitoring app for Indian households — built with Flutter, Firebase, and an ESP32 hardware sensor.**

Real-time power flow tracking, AI appliance detection, energy personality scoring, smart anomaly alerts, ROI tracking, PDF reports, and more — all in one clean mobile app.

---

## 📱 App Screenshots

| Home Dashboard | AI Insights | Other Features |
|:---:|:---:|:---:|
| ![Home](assets/screenshots/home.jpg) | ![AI](assets/screenshots/ai_insights.jpg) | ![Others](assets/screenshots/others.jpg) |
| Live power flow from ESP32 | AI engine running every 10s | Full feature set |

---

## 🏠 Home — Live Power Flow Dashboard

The home screen shows real-time energy data streamed directly from an ESP32 microcontroller via Firebase Realtime Database.

**Live metrics displayed:**
- ⚡ **Solar Generation** — live kW output from panels
- 🏠 **Home Load** — current household consumption
- 🟢 **Exported to Grid** — surplus power being sold back
- 🔴 **Imported from Grid** — dependency on grid power

Personalized greeting by user name. Animated solar scene (Lottie) as the hero visual. Data updates in real time — no manual refresh needed.

**Firebase DB structure read:**
```json
{
  "AuraEnergies": {
    "LiveGeneration": 4200,
    "GridVoltage": 231
  }
}
```

---

## 🧠 AI Insights — The AI Engine

The core of the app. A rule-based AI engine runs on a **10-second heartbeat timer** and fires instantly on every new data packet from the ESP32.

```
ESP32 → Firebase Realtime DB → Flutter onValue stream
                                        ↓
                              AI Engine (_runAIEngine)
                                        ↓
                    Appliance Detection + Energy Personality + Smart Alerts
                                        ↓
                                  Live UI update
```

### 🔌 AI Appliance Prediction
Identifies the dominant running appliance using load signature + time-of-day heuristics:

| Load | Time | Detected Appliance |
|---|---|---|
| > 2000W | 9AM – 5PM | Air Conditioner ❄️ |
| > 1200W | 6AM – 9AM | Washing Machine 🧺 |
| 300 – 800W | 6PM – 10PM | Heavy Lighting 💡 |
| 100 – 300W | Any | Refrigerator 🧊 |
| Other | Any | Mixed Base Load 🔌 |

### 🌱 Energy Personality
Calculates solar vs grid usage ratio live and assigns a gamified personality label:

| Label | Condition |
|---|---|
| Energy Warrior 💪 | Solar > 75%, exporting > 20% |
| Balanced Saver 🧘 | Solar > 50% of total |
| Grid Dependent 😬 | Grid at 60–80% |
| Energy Vampire 🧛 | Grid > 80% |
| Eco Ghost 👻 | Everything else |

### 🔔 Smart Alerts — 5 Anomaly Detectors

| Alert | Trigger | Severity |
|---|---|---|
| Inverter Offline | No data for > 5 min | 🔴 Critical |
| Grid Outage Detected | Voltage < 100V | 🔴 Critical |
| High Consumption | Load exceeds solar by > 1.5kW | 🟠 Warning |
| Panel Maintenance | Solar < 1kW between 10AM–3PM | 🟠 Warning |
| Peak Efficiency | Solar ≥ 8kW | 🟢 Positive |

All alerts are timestamped, severity-coded, and displayed with actionable descriptions.

---

## 📋 Other Features

| Feature | Description |
|---|---|
| 📈 ROI Tracker | Tracks payback period on solar investment |
| 🔧 Service & AMC | Annual maintenance contract scheduling |
| 🏠 Site Info | Solar installation site details |
| ⚙️ Settings | App configuration |
| 📄 Monthly PDF Reports | Auto-generated energy usage reports |
| ⚡ Did You Know? | Solar education facts carousel |
>>>>>>> d490edb (Add all screenshots, complete README with all features)

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
<<<<<<< HEAD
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
=======
| Hardware | ESP32 microcontroller |
| Realtime Data | Firebase Realtime Database |
| Auth | Firebase Auth |
| Database | Cloud Firestore |
| Storage | Firebase Storage |
| Charts | fl_chart |
| Animations | Lottie (solar scene, AI brain, CO₂, splash) |
| Navigation | go_router |
| UI Style | Glassmorphism — BackdropFilter blur cards |
| Location | Geolocator |
| Reports | Monthly PDF generation |
>>>>>>> d490edb (Add all screenshots, complete README with all features)

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ^3.8.1
<<<<<<< HEAD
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
=======
- Firebase project (Auth + Firestore + Realtime DB + Storage)
- ESP32 pushing energy data to Firebase

### Install & Run
```bash
git clone https://github.com/pvenil/aura_energies.git
cd aura_energies
flutter pub get
>>>>>>> d490edb (Add all screenshots, complete README with all features)
flutter run
```

### Firebase Setup
<<<<<<< HEAD
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add an Android app and download `google-services.json`
3. Place it in `android/app/`
4. Run `flutterfire configure` to generate `lib/firebase_options.dart`
=======
1. Create project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add Android app → download `google-services.json` → place in `android/app/`
3. Run `flutterfire configure` → generates `lib/firebase_options.dart`
4. Enable Auth, Firestore, Realtime Database, Storage in Firebase console
>>>>>>> d490edb (Add all screenshots, complete README with all features)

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
<<<<<<< HEAD
=======
package_info_plus: ^8.3.0
url_launcher: ^6.2.5
>>>>>>> d490edb (Add all screenshots, complete README with all features)
```

---

## 🗂️ Project Structure

```
lib/
├── main.dart
<<<<<<< HEAD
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
=======
├── firebase_options.dart        # gitignored — generate via flutterfire
├── screens/
│   ├── home/                   # Live power flow dashboard
│   ├── ai_screen.dart          # Full AI engine
│   ├── roi_tracker/
│   ├── reports/
│   ├── site_info/
│   └── auth/
├── services/
└── widgets/

assets/
├── animations/
│   ├── solar_scene.json
│   ├── ai_brain.json
│   ├── co2.json
│   ├── tree.json
│   ├── spark.json
│   ├── splash.json
│   └── ai_bot.json
└── screenshots/
    ├── home.jpg
    ├── ai_insights.jpg
    └── others.jpg
```

---

## 🔒 Environment Setup

Add to `.gitignore` before pushing:
```
firebase.json
lib/firebase_options.dart
android/app/google-services.json
>>>>>>> d490edb (Add all screenshots, complete README with all features)
```

---

## 📄 License

MIT
<<<<<<< HEAD

---

*Built as part of a broader exploration into AI-integrated mobile applications for clean energy monitoring.*
=======
>>>>>>> d490edb (Add all screenshots, complete README with all features)
