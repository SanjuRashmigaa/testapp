import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/services/firebase_config.dart';

void main() {
  setUp(() {
    FirebaseBootstrap.resetForTest();
  });

  test('defines expected Cloud Firestore collection names', () {
    expect(FirestoreCollections.users, 'users');
    expect(FirestoreCollections.requests, 'requests');
    expect(FirestoreCollections.offers, 'offers');
    expect(FirestoreCollections.messages, 'messages');
    expect(FirestoreCollections.history, 'history');
    expect(FirestoreCollections.notifications, 'notifications');
  });

  test('gracefully falls back to offline local mode when Firebase is unconfigured',
      () async {
    final ready = await FirebaseBootstrap.tryInitialize();
    expect(ready, isFalse);
    expect(FirebaseBootstrap.isReady, isFalse);
    expect(FirebaseBootstrap.statusMessage, contains('offline'));
  });
}
