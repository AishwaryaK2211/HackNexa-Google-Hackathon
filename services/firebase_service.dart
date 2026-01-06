import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();

  FirebaseService._();

  FirebaseApp? _firebaseApp;
  FirebaseFirestore? _firestore;
  FirebaseAuth? _auth;
  FirebaseStorage? _storage;
  FirebaseMessaging? _messaging;

  Future<void> initialize() async {
    try {
      _firebaseApp = await Firebase.initializeApp();
      _firestore = FirebaseFirestore.instance;
      _auth = FirebaseAuth.instance;
      _storage = FirebaseStorage.instance;
      _messaging = FirebaseMessaging.instance;
      
      // Request notification permissions
      await _messaging?.requestPermission();
      
      // Get FCM token
      String? token = await _messaging?.getToken();
      print('FCM Token: \$token');
      
      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Received a message while in foreground!');
        print('Message data: \${message.data}');
        
        if (message.notification != null) {
          print('Message also contained a notification: \${message.notification!.title}');
        }
      });
    } catch (e) {
      throw Exception('Failed to initialize Firebase: \$e');
    }
  }

  FirebaseFirestore get firestore {
    if (_firestore == null) {
      throw Exception('Firebase not initialized. Call initialize() first.');
    }
    return _firestore!;
  }

  FirebaseAuth get auth {
    if (_auth == null) {
      throw Exception('Firebase Auth not initialized. Call initialize() first.');
    }
    return _auth!;
  }

  FirebaseStorage get storage {
    if (_storage == null) {
      throw Exception('Firebase Storage not initialized. Call initialize() first.');
    }
    return _storage!;
  }
  
  FirebaseMessaging get messaging {
    if (_messaging == null) {
      throw Exception('Firebase Messaging not initialized. Call initialize() first.');
    }
    return _messaging!;
  }

  Future<void> dispose() async {
    // Clean up resources if needed
  }
  
  /// Get FCM token for push notifications
  Future<String?> getFcmToken() async {
    return await _messaging?.getToken();
  }
  
  /// Subscribe to topic for targeted notifications
  Future<void> subscribeToTopic(String topic) async {
    await _messaging?.subscribeToTopic(topic);
  }
  
  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging?.unsubscribeFromTopic(topic);
  }
}