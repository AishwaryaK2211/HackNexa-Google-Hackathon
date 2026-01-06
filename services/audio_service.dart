import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static AudioService? _instance;
  static AudioService get instance => _instance ??= AudioService._();

  AudioService._();

  // For fake call functionality
  bool _isFakeCallActive = false;
  bool _isCallRinging = false;
  
  // Audio player instance
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Simulate making a fake call
  Future<void> startFakeCall({
    String? contactName,
    String? contactNumber,
  }) async {
    if (_isFakeCallActive) {
      await endFakeCall();
    }

    _isFakeCallActive = true;
    _isCallRinging = true;

    // Simulate ringing for a few seconds
    await Future.delayed(const Duration(seconds: 3));
    
    if (_isFakeCallActive) {
      _isCallRinging = false;
      // Simulate call answered
      await Future.delayed(const Duration(seconds: 30)); // Simulate call duration
    }
  }

  // End the fake call
  Future<void> endFakeCall() async {
    _isFakeCallActive = false;
    _isCallRinging = false;
    
    // Stop any playing audio
    await _audioPlayer.stop();
  }

  // Check if fake call is active
  bool get isFakeCallActive => _isFakeCallActive;

  // Play actual sounds using audioplayers
  Future<void> playSound(String soundType) async {
    try {
      await _audioPlayer.stop();
      
      switch (soundType) {
        case 'sos':
          // Play SOS sound - could be a URL or asset
          await _audioPlayer.play(AssetSource('sounds/sos_alert.mp3'));
          break;
        case 'alert':
          await _audioPlayer.play(AssetSource('sounds/alert.mp3'));
          break;
        case 'notification':
          await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
          break;
        case 'warning':
          await _audioPlayer.play(AssetSource('sounds/warning.mp3'));
          break;
        case 'ringtone':
          await _audioPlayer.play(AssetSource('sounds/ringtone.mp3'));
          break;
        case 'fake_call':
          await _audioPlayer.play(AssetSource('sounds/fake_call.mp3'));
          break;
        default:
          await _audioPlayer.play(AssetSource('sounds/default.mp3'));
          break;
      }
    } catch (e) {
      // Fallback to simulated playback if assets are not available
      await _simulateAudioPlayback(1);
    }
  }

  // Play SOS sound
  Future<void> playSosSound() async {
    await playSound('sos');
  }
  
  // Play warning sound
  Future<void> playWarningSound() async {
    await playSound('warning');
  }
  
  // Play alert sound
  Future<void> playAlertSound() async {
    await playSound('alert');
  }

  // Simulate audio playback
  Future<void> _simulateAudioPlayback(int durationSeconds) async {
    await Future.delayed(Duration(seconds: durationSeconds));
  }

  // Generate a random phone number for the fake call
  String generateFakePhoneNumber() {
    final random = math.Random();
    final areaCode = random.nextInt(900) + 100; // 100-999
    final exchange = random.nextInt(900) + 100; // 100-999
    final number = random.nextInt(9000) + 1000; // 1000-9999
    
    return '($areaCode) $exchange-$number';
  }

  // Generate a fake contact name
  String generateFakeContactName() {
    const firstNames = [
      'Alex', 'Taylor', 'Jordan', 'Morgan', 'Casey', 
      'Riley', 'Avery', 'Quinn', 'Peyton', 'Skyler'
    ];
    const lastNames = [
      'Smith', 'Johnson', 'Williams', 'Brown', 'Jones',
      'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez'
    ];
    
    final random = math.Random();
    final firstName = firstNames[random.nextInt(firstNames.length)];
    final lastName = lastNames[random.nextInt(lastNames.length)];
    
    return '$firstName $lastName';
  }

  // Get current fake call status
  Map<String, dynamic> getFakeCallStatus() {
    return {
      'isActive': _isFakeCallActive,
      'isRinging': _isCallRinging,
      'callerName': _isFakeCallActive ? generateFakeContactName() : null,
      'callerNumber': _isFakeCallActive ? generateFakePhoneNumber() : null,
    };
  }
  
  // Stop all audio
  Future<void> stopAllAudio() async {
    await _audioPlayer.stop();
  }
  
  // Set volume
  Future<void> setVolume(double volume) async {
    await _audioPlayer.setVolume(volume);
  }
}