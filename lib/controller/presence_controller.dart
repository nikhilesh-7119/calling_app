import 'dart:async';

import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceController extends GetxController {
  final db = FirebaseDatabase.instance;
  DatabaseReference? _statusRef;
  StreamSubscription<DatabaseEvent>? _connSub;

  // Start presence for signed-in user
  Future<void> start(String uid) async {
    _statusRef = db.ref('status/$uid');

    // Listen to connection state
    final connectedRef = db.ref('.info/connected');
    _connSub = connectedRef.onValue.listen((event) async {
      final connected = (event.snapshot.value == true);
      if (!connected) return;
      // Set server-side onDisconnect first
      await _statusRef!.onDisconnect().set({
        'userId': uid,
        'status': 'offline',
        // 'last_changed': ServerValue.timestamp, // optional
      });
      // Then mark online now
      await _statusRef!.set({
        'userId': uid,
        'status': 'online',
        // 'last_changed': ServerValue.timestamp,
      });
    });
  }

  // Optional explicit offline on sign-out
  Future<void> stop({String? uid}) async {
    try {
      await _statusRef?.set({'userId': uid ?? '', 'status': 'offline'});
      await _statusRef?.onDisconnect().cancel();
    } catch (_) {}
    await _connSub?.cancel();
    _connSub = null;
    _statusRef = null;
  }
}
