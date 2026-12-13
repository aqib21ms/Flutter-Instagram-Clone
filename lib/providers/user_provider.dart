
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instagram/models/user.dart';

class UserProvider extends ChangeNotifier {

  // Yahan currently logged-in user ka data store hoga.
  UserModel? _user;

  // Doosri screens is getter se user ka data access kar sakengi.
  UserModel? get user => _user;

  // Firestore se user ka data fetch karke Provider mein save karenge.
  Future<void> refreshUser(String uid) async {

    // Firebase Firestore mein users collection se specific user ka document lena.
    DocumentSnapshot<Map<String, dynamic>> userSnap =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();

    // Check karna ke user ka document database mein available hai.
    if (userSnap.exists && userSnap.data() != null) {

      // Firestore ke Map data ko UserModel object mein convert karna.
      _user = UserModel.fromJson(userSnap.data()!);

    } else {

      // Agar document nahi mila to user data empty rakhna.
      _user = null;
    }

    // Provider ko batana ke user data update ho chuka hai.
    notifyListeners();
  }
}
