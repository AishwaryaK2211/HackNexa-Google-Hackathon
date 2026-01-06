# SafeGuardian Services Documentation

This document provides an overview of all services in the SafeGuardian women safety application.

## Service Overview

### 1. AudioService
Handles all audio-related functionality in the app:
- Playing SOS alerts and emergency sounds
- Managing fake call feature
- Volume control
- Audio state management

### 2. FirebaseService
Manages all Firebase-related operations:
- Authentication (sign in, sign up, sign out)
- User profile management
- SOS alert saving and retrieval
- Safety report management
- Trusted contacts management

### 3. LocationService
Handles location-related functionality:
- Current location retrieval
- Location permission management
- Distance calculation between points
- Location updates streaming

### 4. NotificationService
Manages local notifications:
- SOS alert notifications
- Safety warnings
- Area risk notifications
- Custom notification patterns

### 5. SecurityService
Provides security-related utilities:
- Token generation
- Input validation and sanitization
- Password strength checking
- Data hashing

### 6. VibrationService
Handles vibration patterns:
- SOS vibration pattern (Morse code S-O-S)
- Emergency vibration patterns
- Warning vibrations
- Vibration capability checks

## Dependencies

The application uses the following key dependencies:

### Firebase
- `firebase_core`: Core Firebase functionality
- `firebase_auth`: Authentication services
- `cloud_firestore`: Database services

### Location
- `geolocator`: Location services

### Audio
- `audioplayers`: Audio playback

### Notifications
- `flutter_local_notifications`: Local notification management

### Vibration
- `vibration`: Device vibration control

### Other
- `provider`: State management
- `google_maps_flutter`: Map integration
- `permission_handler`: Permission management

## Setup Instructions

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Configure Firebase (for production):
   - Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Update the Firebase project configuration

3. Add audio assets to `assets/sounds/` directory:
   - `sos_alert.mp3`
   - `warning.mp3`
   - `notification.mp3`
   - `emergency_alarm.mp3`
   - `fake_call.mp3`

4. Run the application:
   ```bash
   flutter run
   ```

## Platform-Specific Configuration

### Android
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
```

### iOS
Add to `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to provide safety features.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs location access to provide safety features.</string>
```

## Key Features

1. **SOS System**: One-tap emergency alert with location sharing
2. **Safety Map**: Real-time visualization of safe/unsafe zones
3. **Risk Assessment**: Time and location-based risk calculation
4. **Community Reporting**: Anonymous safety incident reporting
5. **Trusted Contacts**: Emergency contact management
6. **Fake Call**: Safety feature to simulate incoming calls
7. **Safety Notifications**: Real-time safety alerts

## Architecture

The application follows Clean Architecture principles:
- **Presentation Layer**: UI and state management
- **Domain Layer**: Business logic and use cases
- **Data Layer**: Data models and repositories
- **Service Layer**: Platform-specific functionality