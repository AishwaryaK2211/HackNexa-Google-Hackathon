import 'package:vibration/vibration.dart';

class VibrationService {
  static VibrationService? _instance;
  static VibrationService get instance => _instance ??= VibrationService._();

  VibrationService._();

  // Check if vibration is supported
  Future<bool> hasVibrator() async {
    return await Vibration.hasVibrator() ?? false;
  }

  // Check if amplitude control is supported
  Future<bool> hasAmplitudeControl() async {
    return await Vibration.hasAmplitudeControl() ?? false;
  }

  // Vibrate with default pattern
  Future<void> vibrate() async {
    if (await hasVibrator()) {
      Vibration.vibrate();
    }
  }

  // Vibrate with custom duration
  Future<void> vibrateWithDuration(int milliseconds) async {
    if (await hasVibrator()) {
      Vibration.vibrate(duration: milliseconds);
    }
  }

  // Vibrate with a pattern
  Future<void> vibrateWithPattern(List<int> pattern) async {
    if (await hasVibrator()) {
      Vibration.vibrate(pattern: pattern);
    }
  }

  // Vibrate SOS pattern (short short short long long long short short short)
  Future<void> vibrateSos() async {
    if (await hasVibrator()) {
      // Pattern: short(100ms) short(100ms) short(100ms) long(300ms) long(300ms) long(300ms) short(100ms) short(100ms) short(100ms)
      const sosPattern = [0, 100, 100, 100, 100, 100, 300, 100, 300, 100, 300, 100, 100, 100, 100, 100, 100];
      Vibration.vibrate(pattern: sosPattern);
    }
  }

  // Vibrate with danger pattern (long, short, long, short)
  Future<void> vibrateDanger() async {
    if (await hasVibrator()) {
      const dangerPattern = [0, 500, 100, 500, 100];
      Vibration.vibrate(pattern: dangerPattern);
    }
  }

  // Vibrate with warning pattern (short, long, short)
  Future<void> vibrateWarning() async {
    if (await hasVibrator()) {
      const warningPattern = [0, 200, 300, 200];
      Vibration.vibrate(pattern: warningPattern);
    }
  }

  // Vibrate with heartbeat pattern (long, short, long)
  Future<void> vibrateHeartbeat() async {
    if (await hasVibrator()) {
      const heartbeatPattern = [0, 100, 100, 100, 500, 100, 100, 100];
      Vibration.vibrate(pattern: heartbeatPattern);
    }
  }

  // Cancel vibration
  Future<void> cancelVibration() async {
    Vibration.cancel();
  }

  // Vibrate with different intensities if supported
  Future<void> vibrateWithIntensity(int intensity) async {
    if (await hasVibrator()) {
      if (await hasAmplitudeControl()) {
        Vibration.vibrate(amplitude: intensity);
      } else {
        Vibration.vibrate();
      }
    }
  }
  
  // Vibrate with a safety alert pattern
  Future<void> vibrateSafetyAlert() async {
    if (await hasVibrator()) {
      const alertPattern = [0, 150, 100, 150, 100, 150, 500, 150, 100, 150, 100, 150];
      Vibration.vibrate(pattern: alertPattern);
    }
  }
  
  // Vibrate with a double pulse pattern
  Future<void> vibrateDoublePulse() async {
    if (await hasVibrator()) {
      const pulsePattern = [0, 200, 100, 200, 1000, 200, 100, 200];
      Vibration.vibrate(pattern: pulsePattern);
    }
  }
  
  // Vibrate with a long continuous pattern
  Future<void> vibrateLong() async {
    if (await hasVibrator()) {
      Vibration.vibrate(duration: 2000); // 2 seconds
    }
  }
  
  // Vibrate with a pattern for fake call notification
  Future<void> vibrateFakeCall() async {
    if (await hasVibrator()) {
      const callPattern = [0, 500, 200, 500, 200, 500];
      Vibration.vibrate(pattern: callPattern);
    }
  }
}