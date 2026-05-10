# Week 13 Lab — Location Display App
**Flutter Mobile Development | PC20 | National Teachers College**

---

## Overview
A Flutter app that retrieves and displays the user's real-time GPS coordinates (Latitude and Longitude) using the `geolocator` package.

---

## Lab Steps Completed

| Step | Task | Status |
|------|------|--------|
| 1 | Create Flutter project: `flutter create location_app` | ✅ |
| 2 | Add `geolocator: ^10.0.0` to `pubspec.yaml` | ✅ |
| 3 | Configure iOS `Info.plist` with `NSLocationWhenInUseUsageDescription` | ✅ |
| 4 | Configure `AndroidManifest.xml` with `ACCESS_FINE_LOCATION` | ✅ |
| 5 | Create `_determinePosition()` with full permission checks | ✅ |
| 6 | Display `position.latitude` and `position.longitude` via `Text` widget | ✅ |
| 7 | Test on device / emulator with GPS enabled | ⬜ (run locally) |

---

## Project Structure

```
location_app/
├── lib/
│   └── main.dart                          # Main app + LocationScreen widget
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml            # Step 4: Android permissions
├── ios/
│   └── Runner/
│       └── Info.plist                     # Step 3: iOS permissions
├── pubspec.yaml                           # Step 2: geolocator dependency
└── README.md
```

---

## Setup & Run Instructions

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Run on Android emulator or physical device
```bash
flutter run
```

### 3. Run on Chrome (web — GPS simulated)
```bash
flutter run -d chrome
```

> **Note:** For real GPS coordinates, test on a physical Android or iOS device, or use the emulator's location spoofing feature.

---

## Key Files Explained

### `lib/main.dart`
The complete Flutter app. Key sections:

```dart
// _determinePosition() — full permission flow
Future<Position> _determinePosition() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  // ... check + request permissions ...
  return await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );
}
```

```dart
// Step 6: Display lat/lng using Text widget
Text('Latitude: ${_position?.latitude ?? 'N/A'}'),
Text('Longitude: ${_position?.longitude ?? 'N/A'}'),
```

### `android/app/src/main/AndroidManifest.xml`
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

### `ios/Runner/Info.plist`
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to your location...</string>
```

---

## Permission Flow (Runtime)

```
App Starts
    ↓
isLocationServiceEnabled()  →  false → show error
    ↓ true
checkPermission()
    ↓ denied
requestPermission()         →  denied → show error
    ↓ granted               →  deniedForever → open settings
getCurrentPosition()
    ↓
Display Lat / Lng on screen
```

---

## Expected Output
```
Latitude:   14.599512
Longitude:  120.984222
Accuracy:   ± 8.3 m
```

---

## Dependencies
| Package | Version | Purpose |
|---------|---------|---------|
| `geolocator` | ^10.0.0 | GPS coordinates & permission handling |
| `flutter` | SDK | UI framework |

---

## References
- [geolocator on pub.dev](https://pub.dev/packages/geolocator)
- [Flutter Docs — Permissions](https://docs.flutter.dev)
- [Android Permissions Guide](https://developer.android.com/training/permissions)
- [Apple — Location Services](https://developer.apple.com/documentation)
- Head First Mobile App Development — O'Reilly Media
