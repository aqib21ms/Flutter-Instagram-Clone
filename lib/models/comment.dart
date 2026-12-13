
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
      'datePublished': datePublished,
    };
  }

  // Firestore se comment data lekar CommentModel object banata hai.
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      commentId: json['commentId'] ?? '',
      uid: json['uid'] ?? '',
      username: json['username'] ?? '',
      profilePic: json['profilePic'] ?? '',
      text: json['text'] ?? '',
      datePublished: (json['datePublished'] as Timestamp).toDate(),
    );
  }
}
