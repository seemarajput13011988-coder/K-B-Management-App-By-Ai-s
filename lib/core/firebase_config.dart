import 'package:firebase_core/firebase_core.dart';

/// Firebase configuration is supplied at build time. Never commit private keys.
/// The Android appId must belong to the registered K&B Android app, not the Web App.
class FirebaseConfig {
  static const projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'kandb-net-sevice',
  );

  static FirebaseOptions get currentPlatform {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');

    if (apiKey.isEmpty || appId.isEmpty || senderId.isEmpty) {
      throw StateError(
        'K&B Firebase Android configuration is missing. Build with the registered '
        'Android app API key, App ID and messaging sender ID.',
      );
    }
    if (projectId != 'kandb-net-sevice') {
      throw StateError('Wrong Firebase project. Expected kandb-net-sevice.');
    }

    return const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
      storageBucket: 'kandb-net-sevice.firebasestorage.app',
    );
  }
}
