// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return FirebaseOptions(
        apiKey: 'AIzaSyBulW5ShR5ABQrteMhzyF3TJRUZ7M7cd1Y',
        appId: '1:776049317743:web:d63a7c22aae634a8f37a9a',
        messagingSenderId: '776049317743',
        projectId: 'stokkontrol-fb6d2',
        authDomain: 'stokkontrol-fb6d2.firebaseapp.com',
        storageBucket: 'stokkontrol-fb6d2.appspot.com',
        measurementId: 'G-4R1MJ79GC7',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return FirebaseOptions(
          apiKey: 'AIzaSyAZJbyuwBkgE9mz7fAYb4XK_7cSUwXGKQw',
          appId: '1:776049317743:android:4b305b54aa209db4f37a9a',
          messagingSenderId: '776049317743',
          projectId: 'stokkontrol-fb6d2',
          storageBucket: 'stokkontrol-fb6d2.appspot.com',
        );
      default:
        throw UnsupportedError(
          'This platform is not supported. Configure Firebase for your platform.',
        );
    }
  }
}
