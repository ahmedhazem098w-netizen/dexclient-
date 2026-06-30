import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// خيارات Firebase المُولَّدة بواسطة flutterfire configure
/// مشروع: creative-performance-282-127a3
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web غير مدعوم في هذا التطبيق.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions غير مُعرَّف لـ ${defaultTargetPlatform.name}',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDxHmBORqHGVfyBiaeDHwZh-PzMk3ZX8Xc',
    appId: '1:283401345183:android:8c26cac4fc1ac54b936aaa',
    messagingSenderId: '283401345183',
    projectId: 'creative-performance-282-127a3',
    storageBucket: 'creative-performance-282-127a3.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBqOvtWbkvj7c2CcdVOmy5yAB9WRnV3ZOU',
    appId: '1:283401345183:ios:a504c92979df799f936aaa',
    messagingSenderId: '283401345183',
    projectId: 'creative-performance-282-127a3',
    storageBucket: 'creative-performance-282-127a3.firebasestorage.app',
    iosBundleId: 'com.dex.client.dexClientApp',
  );
}
