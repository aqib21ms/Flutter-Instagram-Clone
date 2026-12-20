
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/models/story.dart';
import 'package:instagram/resources/story_methods.dart';
import 'package:instagram/screens/add_story_screen.dart';
import 'package:instagram/screens/story_viewer_screen.dart';

class Stories extends StatelessWidget {
  const Stories({super.key});

  // Instagram-style gradient story ring.
  static const LinearGradient storyGradient = LinearGradient(
    colors: [
      Color(0xFFFCAF45),
      Color(0xFFFF5F6D),
      Color(0xFFC13584),
      Color(0xFF833AB4),
    ],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  // Add Story screen open karna.
  void openAddStoryScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddStoryScreen(),
      ),
    );
  }

  // Selected user's stories open karna.
  void openStoryViewer(
    BuildContext context,
    List<StoryModel> stories,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoryViewerScreen(
          stories: stories,
        ),
      ),
    );
  }

  // Profile image fail hone par username ka initial show karna.
  Widget buildProfileInitial(String username) {
    return Center(
      child: Text(
        username.isNotEmpty ? username[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 21,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Profile image ko loading aur error handling ke saath display karna.
  Widget buildStoryAvatar(String photoUrl, String username) {
    return CircleAvatar(
      radius: 29,
      backgroundColor: const Color(0xFF292929),
      child: photoUrl.isEmpty
          ? buildProfileInitial(username)
          : ClipOval(
              child: Image.network(
                photoUrl,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const SizedBox(
                    width: 58,
                    height: 58,
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 1.5,
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Story profile image failed: $error');
                  return buildProfileInitial(username);
                },
              ),
            ),
    );
  }

  // Story circle aur username display karna.
  Widget buildStoryItem({
    required String username,
    required String photoUrl,
    required bool isYourStory,
    required List<StoryModel> userStories,
    required BuildContext context,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            GestureDetector(
              onTap: () {
                if (isYourStory && userStories.isEmpty) {
                  openAddStoryScreen(context);
                } else if (userStories.isNotEmpty) {
                  openStoryViewer(context, userStories);
                }
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Gradient ring avatar ke around show karna.
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: storyGradient,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Color(0xFF000000),
                        shape: BoxShape.circle,
                      ),
                      child: buildStoryAvatar(
                        photoUrl,
                        username,
                      ),
                    ),
                  ),

                  // Current user ke avatar par plus button.
                  if (isYourStory)
                    Positioned(
                      right: -1,
                      bottom: -1,
                      child: GestureDetector(
                        onTap: () {
                          openAddStoryScreen(context);
                        },
                        child: Container(
                          height: 23,
                          width: 23,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0095F6),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.black,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 7),

            // Username ko one line mein show karna.
            Text(
              username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current logged-in user ki UID.
    final String uid = FirebaseAuth.instance.currentUser!.uid;

    return SizedBox(
      height: 112,
      child: StreamBuilder<List<StoryModel>>(
        stream: StoryMethods().getActiveStories(),
        builder: (context, snapshot) {
          // Error state ko user-friendly show karna.
          if (snapshot.hasError) {
            return const Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.wifi_off_rounded,
                    color: Colors.grey,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Unable to load stories',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          // Loading state.
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: Color(0xFF0095F6),
                  strokeWidth: 2,
                ),
              ),
            );
          }

          final List<StoryModel> allStories = snapshot.data ?? [];

          // Har user ki stories ko alag group karna.
          final Map<String, List<StoryModel>> userStories = {};

          for (final story in allStories) {
            userStories.putIfAbsent(story.uid, () => []);
            userStories[story.uid]!.add(story);
          }

          // Har user ki stories ko purani se nayi order mein rakhna.
          for (final stories in userStories.values) {
            stories.sort(
              (a, b) => a.datePublished.compareTo(b.datePublished),
            );
          }

          // Current user ki stories.
          final List<StoryModel> myStories = userStories[uid] ?? [];

          // Doosre users ki stories.
          final otherUserIds = userStories.keys
              .where((storyUid) => storyUid != uid)
              .toList();

          return ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            children: [
              // Apni story sab se pehle show karna.
              buildStoryItem(
                username: 'Your story',
                photoUrl: myStories.isNotEmpty
                    ? myStories.first.photoUrl
                    : '',
                isYourStory: true,
                userStories: myStories,
                context: context,
              ),

              // Doosre users ki stories.
              ...otherUserIds.map((storyUid) {
                final stories = userStories[storyUid]!;

                return buildStoryItem(
                  username: stories.first.username,
                  photoUrl: stories.first.photoUrl,
                  isYourStory: false,
                  userStories: stories,
                  context: context,
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
