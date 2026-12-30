import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) return android;
    if (defaultTargetPlatform == TargetPlatform.iOS) return ios;
    return null;
  }

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyAV3oKq9DbRE52EHXpmJXukQ9qmKJDM0cM',
    appId: '1:904367246017:android:b384f9a533bab6c6336240',
    messagingSenderId: '904367246017',
    projectId: 'cpd-equipment-loans',
    storageBucket: 'cpd-equipment-loans.firebasestorage.app',
  );

  static const ios = FirebaseOptions(
    apiKey: 'AIzaSyCHBCwWM-yR9RvUM6S90ixRe2mKLJ5-g9o',
    appId: '1:904367246017:ios:d741031d9635e544336240',
    messagingSenderId: '904367246017',
    projectId: 'cpd-equipment-loans',
    storageBucket: 'cpd-equipment-loans.firebasestorage.app',
    iosBundleId: 'com.example.equipmentloans',
  );
}
