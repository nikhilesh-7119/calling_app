import 'dart:async';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  PresenceService({FirebaseDatabase? db})
      : _db = db ?? FirebaseDatabase.instance;

  final FirebaseDatabase _db;

  // Batch lookup: returns uid -> "online"/"offline"
  Future<Map<String, String>> getStatusesForUids(List<String> uids) async {
    final futures = <Future<MapEntry<String, String>>>[];
    for (final uid in uids) {
      final ref = _db.ref('status/$uid');
      futures.add(ref.get().then((snap) {
        final val = snap.value;
        final status = (val is Map && val['status'] is String)
            ? (val['status'] as String)
            : 'offline';
        return MapEntry(uid, status);
      }).catchError((_) => MapEntry(uid, 'offline')));
    }
    final entries = await Future.wait(futures);
    return Map<String, String>.fromEntries(entries);
  }

  // Optional live watcher for a small visible page.
  Stream<Map<String, String>> watchStatusesForUids(List<String> uids) {
    final controllers = <StreamSubscription<DatabaseEvent>>[];
    final out = StreamController<Map<String, String>>.broadcast();
    final latest = <String, String>{};

    void emit() => out.add(Map.unmodifiable(latest));

    for (final uid in uids) {
      final sub = _db.ref('status/$uid').onValue.listen((event) {
        final val = event.snapshot.value;
        final status = (val is Map && val['status'] is String)
            ? (val['status'] as String)
            : 'offline';
        latest[uid] = status;
        emit();
      }, onError: (_) {
        latest[uid] = 'offline';
        emit();
      });
      controllers.add(sub);
    }

    out.onCancel = () {
      for (final c in controllers) {
        c.cancel();
      }
    };
    return out.stream;
  }
}
