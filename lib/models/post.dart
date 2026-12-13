
import 'package:cloud_firestore/cloud_firestore.dart';

// PostModel har post ki information store karega.
class PostModel {
  final String postId;
  final String uid;
  final String username;
  final String description;
  final String postUrl;
  final DateTime datePublished;
  final List<String> likes;

  const PostModel({
    required this.postId,
    required this.uid,
    required this.username,
    required this.description,
    required this.postUrl,
    required this.datePublished,
    required this.likes,
  });

  // Firestore se aane wale data ko PostModel mein convert karega.
  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      postId: json['postId'] ?? '',
      uid: json['uid'] ?? '',
      username: json['username'] ?? '',
      description: json['description'] ?? '',
      postUrl: json['postUrl'] ?? '',
      datePublished: (json['datePublished'] as Timestamp).toDate(),
      likes: List<String>.from(json['likes'] ?? []),
    );
  }

  // PostModel ko Firestore mein save karne ke liye Map banayega.
  Map<String, dynamic> toJson() {
    return {
      'postId': postId,
      'uid': uid,
      'username': username,
      'description': description,
      'postUrl': postUrl,
      'datePublished': Timestamp.fromDate(datePublished),
      'likes': likes,
    };
  }
}
