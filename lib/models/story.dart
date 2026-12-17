
import 'package:cloud_firestore/cloud_firestore.dart';

// StoryModel har story ki information store karega.
class StoryModel {
  final String storyId;
  final String uid;
  final String username;
  final String photoUrl;
  final String imageUrl;
  final DateTime datePublished;
  final DateTime expiresAt;
  final List<String> views;

  const StoryModel({
    required this.storyId,
    required this.uid,
    required this.username,
    required this.photoUrl,
    required this.imageUrl,
    required this.datePublished,
    required this.expiresAt,
    required this.views,
  });

  // Firestore se aane wale data ko StoryModel mein convert karega.
  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      storyId: json['storyId'] ?? '',
      uid: json['uid'] ?? '',
      username: json['username'] ?? '',
      photoUrl: json['photoUrl'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      datePublished: (json['datePublished'] as Timestamp).toDate(),
      expiresAt: (json['expiresAt'] as Timestamp).toDate(),
      views: List<String>.from(json['views'] ?? []),
    );
  }

  // StoryModel ko Firestore mein save karne ke liye Map banayega.
  Map<String, dynamic> toJson() {
    return {
      'storyId': storyId,
      'uid': uid,
      'username': username,
      'photoUrl': photoUrl,
      'imageUrl': imageUrl,
      'datePublished': Timestamp.fromDate(datePublished),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'views': views,
    };
  }
}
