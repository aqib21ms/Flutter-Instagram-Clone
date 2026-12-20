import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instagram/models/user.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  UserModel? get user => _user;

  // Firebase se logged-in user ka latest data load karna.
  Future<void> refreshUser(String uid) async {
    DocumentSnapshot<Map<String, dynamic>> userSnap =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();

    if (userSnap.exists && userSnap.data() != null) {
      _user = UserModel.fromJson(userSnap.data()!);
    } else {
      _user = null;
    }

    notifyListeners();
  }

  // Logout ke waqt purana user data memory se clear karna.
  // Is se next login par previous account ka data show nahi hoga.
  void clearUser() {
    _user = null;
    notifyListeners();
  }
}