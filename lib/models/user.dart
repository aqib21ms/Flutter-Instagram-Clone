
class UserModel {
  // User ki basic information store karne ke liye variables.
  final String uid;
  final String email;
  final String username;
  final String fullname;
  final String photoUrl;

  // Followers aur followings ki lists store hongi.
  final List<String> followers;
  final List<String> followings;

  // Constructor: UserModel ka object create karne ke liye.
  const UserModel({
    required this.uid,
    required this.email,
    required this.username,
    required this.fullname,
    required this.photoUrl,
    required this.followers,
    required this.followings,
  });

  // Firestore se Map data receive karke UserModel object banayega.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      fullname: json['fullname'] ?? '',
      photoUrl: json['photoUrl'] ?? '',
      followers: List<String>.from(json['followers'] ?? []),
      followings: List<String>.from(json['followings'] ?? []),
    );
  }

  // UserModel object ko Map mein convert karega.
  // Ye Map Firestore mein data save karne ke kaam aa sakta hai.
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'username': username,
      'fullname': fullname,
      'photoUrl': photoUrl,
      'followers': followers,
      'followings': followings,
    };
  }
}
