
import 'package:cloud_firestore/cloud_firestore.dart';

// CommentModel comment ka data represent karta hai.
class CommentModel {
  final String commentId;
  final String uid;
  final String username;
  final String profilePic;
  final String text;
  final DateTime datePublished;

  // Constructor: comment banate waqt ye information provide hogi.
  CommentModel({
    required this.commentId,
    required this.uid,
    required this.username,
    required this.profilePic,
    required this.text,
    required this.datePublished,
  });

  // CommentModel ko Firestore mein save karne ke liye Map mein convert karta hai.
  Map<String, dynamic> toJson() {
    return {
      'commentId': commentId,
      'uid': uid,
      'username': username,
      'profilePic': profilePic,
      'text': text,
      'datePublished': Timestamp.fromDate(datePublished),
    };
  }

  // Firestore date ko safely DateTime mein convert karna.
  static DateTime _readDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    throw const FormatException('Invalid or missing comment date');
  }

  // Firestore se comment data lekar safely CommentModel object banana.
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      commentId: json['commentId'] is String ? json['commentId'] : '',
      uid: json['uid'] is String ? json['uid'] : '',
      username: json['username'] is String ? json['username'] : '',
      profilePic: json['profilePic'] is String ? json['profilePic'] : '',
      text: json['text'] is String ? json['text'] : '',
      datePublished: _readDateTime(json['datePublished']),
    );
  }
}
