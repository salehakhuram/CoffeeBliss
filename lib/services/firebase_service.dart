import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Singleton pattern: the whole app shares one connection to Firebase.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  // "late" means they are created when they are first used.
  // The tests put fake ones here.
  late FirebaseAuth auth = FirebaseAuth.instance;
  late FirebaseFirestore db = FirebaseFirestore.instance;
}
