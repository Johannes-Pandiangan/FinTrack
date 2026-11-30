import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/finance_repository.dart';
import 'data/repositories/firestore_finance_repository.dart';
import 'providers/app_state.dart';
import 'services/auth_service.dart';
import 'services/finai_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/firebase_finai_service.dart';
import 'services/local_reminder_service.dart';
import 'services/reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {}

  final localFinance = LocalFinanceRepository(prefs);
  AuthService? authService;
  FinanceRepository financeRepository = localFinance;
  FinAIService finAIService = const RuleBasedFinAIService();

  try {
    await Firebase.initializeApp();
    await FirebaseAppCheck.instance.activate(
      androidProvider:
      kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
    );
    authService = FirebaseAuthService();
    financeRepository = FirestoreFinanceRepository(
      localFallback: localFinance,
    );
    finAIService = FirebaseFinAIService(prefs: prefs);
    debugPrint('=== FinTrack: Firebase & FinAI Gemini AKTIF ===');
  } catch (e) {
    debugPrint('Info: Firebase gagal init, memakai mode lokal ($e)');
  }

  final appState = AppState(
    prefs: prefs,
    auth: authService,
    finance: financeRepository,
    reminder: LocalReminderService.isSupported
        ? LocalReminderService()
        : const NoopReminderService(),
  );
  await appState.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: appState),
        Provider<FinAIService>.value(value: finAIService),
      ],
      child: const FinTrackApp(),
    ),
  );
}