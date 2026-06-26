import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';

/// Dunne abstractie rond Cloud Firestore zodat repositories niet rechtstreeks
/// van de FirebaseFirestore-singleton afhangen (handig voor tests/mocking).
class FirestoreService {
  FirestoreService(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _db.collection(name);

  CollectionReference<Map<String, dynamic>> get users => collection(Fs.users);
  CollectionReference<Map<String, dynamic>> get groups => collection(Fs.groups);
  CollectionReference<Map<String, dynamic>> get memberships =>
      collection(Fs.memberships);
  CollectionReference<Map<String, dynamic>> get events => collection(Fs.events);
  CollectionReference<Map<String, dynamic>> get attendance =>
      collection(Fs.attendance);
  CollectionReference<Map<String, dynamic>> get polls => collection(Fs.polls);
  CollectionReference<Map<String, dynamic>> get votes => collection(Fs.votes);
  CollectionReference<Map<String, dynamic>> get notifications =>
      collection(Fs.notifications);
}
