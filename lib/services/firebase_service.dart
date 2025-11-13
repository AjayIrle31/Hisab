import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/sheet_model.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> uploadSheet(SheetModel sheet) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('No authenticated user');
    final doc = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('sheets')
        .doc(sheet.id);
    await doc.set(sheet.toMap());
  }
}
