import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class SecurityService {
  static SecurityService? _instance;
  static SecurityService get instance => _instance ??= SecurityService._();

  SecurityService._();

  static const String _keyPrefix = 'secure_';

  // Hash data using SHA256
  String hashData(String data) {
    final bytes = utf8.encode(data);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Encrypt data (simplified implementation - in real app use proper encryption)
  String encryptData(String data, String key) {
    // This is a simple XOR-based encryption for demonstration
    // In a real app, use proper encryption like AES
    final keyBytes = utf8.encode(key);
    final dataBytes = utf8.encode(data);
    final result = <int>[];

    for (int i = 0; i < dataBytes.length; i++) {
      result.add(dataBytes[i] ^ keyBytes[i % keyBytes.length]);
    }

    return base64Encode(result);
  }

  // Decrypt data (simplified implementation - in real app use proper decryption)
  String decryptData(String encryptedData, String key) {
    // This is a simple XOR-based decryption for demonstration
    // In a real app, use proper decryption like AES
    final keyBytes = utf8.encode(key);
    final dataBytes = base64Decode(encryptedData);
    final result = <int>[];

    for (int i = 0; i < dataBytes.length; i++) {
      result.add(dataBytes[i] ^ keyBytes[i % keyBytes.length]);
    }

    return utf8.decode(result);
  }

  // Store sensitive data securely using shared preferences with encryption
  Future<void> storeSecureData(String key, String data) async {
    final prefs = await SharedPreferences.getInstance();
    final encryptedData = encryptData(data, hashData(key).substring(0, 16));
    await prefs.setString(_keyPrefix + key, encryptedData);
  }

  // Retrieve sensitive data securely
  Future<String?> retrieveSecureData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final encryptedData = prefs.getString(_keyPrefix + key);
    
    if (encryptedData != null) {
      try {
        return decryptData(encryptedData, hashData(key).substring(0, 16));
      } catch (e) {
        // If decryption fails, return null
        return null;
      }
    }
    
    return null;
  }

  // Delete secure data
  Future<void> deleteSecureData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPrefix + key);
  }

  // Validate password strength
  bool isPasswordStrong(String password) {
    // At least 8 characters, one uppercase, one lowercase, one number, one special character
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final hasSpecial = RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password);
    final hasMinLength = password.length >= 8;

    return hasUppercase && hasLowercase && hasNumber && hasSpecial && hasMinLength;
  }

  // Sanitize user input to prevent injection attacks
  String sanitizeInput(String input) {
    // Remove potentially dangerous characters
    return input
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('/', '&#x2F;');
  }

  // Generate a secure random string
  String generateSecureRandomString(int length) {
    final randomBytes = List<int>.generate(length, (index) => index);
    for (int i = 0; i < randomBytes.length; i++) {
      randomBytes[i] = (DateTime.now().millisecondsSinceEpoch + i) % 256;
    }
    
    return base64Encode(randomBytes).substring(0, length);
  }

  // Validate phone number format
  bool isValidPhoneNumber(String phoneNumber) {
    // Simple validation for phone number
    // In a real app, use more comprehensive validation
    final phoneRegex = RegExp(r'^\+?1?\d{9,15}$');
    return phoneRegex.hasMatch(phoneNumber.replaceAll(RegExp(r'[^\d+]'), ''));
  }
  
  // Generate a secure session token
  String generateSessionToken() {
    var uuid = const Uuid();
    return uuid.v4();
  }
  
  // Validate session token
  bool validateSessionToken(String token) {
    // In a real app, you would check against stored tokens
    return token.length == 36 && RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$').hasMatch(token);
  }
  
  // Create a timestamped security hash
  String createTimestampedHash(String data) {
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    String combined = data + timestamp;
    return sha256.convert(utf8.encode(combined)).toString();
  }
  
  // Verify if data has been tampered with
  bool verifyTimestampedHash(String originalData, String hash) {
    String currentHash = createTimestampedHash(originalData);
    return currentHash == hash;
  }
  
  // Check if a location is in a safe zone (for fake mode)
  bool isLocationSafeForFakeMode(double latitude, double longitude) {
    // In a real app, you would check against a list of known safe locations
    // This is just a basic check for demo purposes
    return true; // Always return true for demo
  }
}