import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthMethods {
  final FirebaseAuth _auth=FirebaseAuth.instance;
  final FirebaseFirestore _firestore=FirebaseFirestore.instance;


  Future<String>SignupUser({
    required String email,
    required String password,
    required String username,
    required String fullname,
    // required Uint8List file,

  }) async{
    String res="Some error occured";
    try{
      if(email.isNotEmpty && password.isNotEmpty && username.isNotEmpty && fullname.isNotEmpty){
        UserCredential _cred=await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password
          );

        // String uploadurl = await StorageMethods().uploadImageTostorage(
        //   "profilepics",
        //   file,
        // );

          await _firestore.collection('users').doc(_cred.user!.uid).set({
            'uid':_cred.user!.uid,
            'email':email,
            'username':username,
            'fullname':fullname,
            'followers': [],
            'followings': [],
            'photoUrl':'',
          }
          );

          res="success";
          }
           else {
        res = "Please enter all fields";
      }
    } on FirebaseAuthException catch (err) {
      res = err.message ?? "Signup failed";
    }
    catch(err){
        res=err.toString();
    }

    return res;
  }

  Future<String>LoginUser({
    required String email,
    required String password,

  }) async{
    String res="Some error occured";
    try{
      if(email.isNotEmpty && password.isNotEmpty){
        UserCredential _cred=await _auth.signInWithEmailAndPassword(
          email: email,
          password: password
          );

          res="success";
          }
           else {
        res = "Please enter all fields";
      }
    } on FirebaseAuthException catch (err) {
      res = err.message ?? "login failed";
    }
    catch(err){
        res=err.toString();
    }

    return res;
  }


}