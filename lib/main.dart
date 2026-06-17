import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'core/constants/env.dart';
import 'data/datasources/firebase_datasource.dart';

// Global flag to indicate if the app is running in offline/mock mode
bool isOfflineMode = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize date formatting for Indonesian locale
  await initializeDateFormatting('id_ID', null);
  
  try {
    if (DefaultFirebaseOptions.currentPlatform.apiKey == 'placeholder-api-key') {
      isOfflineMode = true;
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // Automatically seed dummy data for Firebase Auth and Firestore if connected
      await FirebaseDatasource.seedDummyData();
    }
  } catch (e) {
    isOfflineMode = true;
    debugPrint('Firebase initialization failed: $e. Running in mock offline mode.');
  }

  runApp(
    const ProviderScope(
      child: AbsenkuApp(),
    ),
  );
}
