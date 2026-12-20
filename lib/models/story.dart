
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

  // Firestore date ko safely DateTime mein convert karna.
  // Invalid ya missing date par exception throw hogi.
  static DateTime _readDateTime(dynamic value, String fieldName) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    throw FormatException('Invalid or missing $fieldName');
  }

  // Firestore se aane wale data ko StoryModel mein safely convert karna.
  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      storyId: json['storyId'] is String ? json['storyId'] : '',
      uid: json['uid'] is String ? json['uid'] : '',
      username: json['username'] is String ? json['username'] : '',
      photoUrl: json['photoUrl'] is String ? json['photoUrl'] : '',
      imageUrl: json['imageUrl'] is String ? json['imageUrl'] : '',

      // Invalid dates par story parsing fail hogi.
      datePublished: _readDateTime(
        json['datePublished'],
        'datePublished',
      ),
      expiresAt: _readDateTime(
        json['expiresAt'],
        'expiresAt',
      ),

      // Views mein sirf String UIDs accept karna.
      views: json['views'] is List
          ? (json['views'] as List)
              .whereType<String>()
              .toList()
          : [],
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
