import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

Future<void> setupAnalytics(FirebaseOptions? settings) async {
  if (settings == null) return;
  try {
    await Firebase.initializeApp(options: settings);
  } catch (e) {
    debugPrint('Could not start Firebase: $e');
  }
}

Future<void> logLoanEvent(String event, String itemId) async {
  if (Firebase.apps.isEmpty) return;
  try {
    await FirebaseAnalytics.instance.logEvent(
      name: event,
      parameters: {'item_id': itemId},
    );
  } catch (e) {
    debugPrint('Could not record $event: $e');
  }
}
