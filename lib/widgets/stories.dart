
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/models/story.dart';
import 'package:instagram/resources/story_methods.dart';
import 'package:instagram/screens/add_story_screen.dart';
import 'package:instagram/screens/story_viewer_screen.dart';

class Stories extends StatelessWidget {
  const Stories({super.key});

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

  // Story circle aur username display karna.
  Widget buildStoryItem({
    required String username,
    required String photoUrl,
    required bool isYourStory,
    required List<StoryModel> userStories,
    required BuildContext context,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          GestureDetector(
            // Main circle par click karne se story view hogi.
            onTap: () {
              if (isYourStory && userStories.isEmpty) {
                openAddStoryScreen(context);
              } else if (userStories.isNotEmpty) {
                openStoryViewer(context, userStories);
              }
            },
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.pink,
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey[800],
                    backgroundImage: photoUrl.isNotEmpty
                        ? NetworkImage(photoUrl)
                        : null,
                    child: photoUrl.isEmpty
                        ? Text(
                            username.isNotEmpty
                                ? username[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 22,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                ),

                // Plus icon ko separate clickable banana.
                // Is par click karne se existing story view nahi hogi.
                if (isYourStory)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: () {
                        openAddStoryScreen(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.black,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          Text(
            username,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current logged-in user ki UID.
    final String uid =
        FirebaseAuth.instance.currentUser!.uid;

    return SizedBox(
      height: 105,
      child: StreamBuilder<List<StoryModel>>(
        stream: StoryMethods().getActiveStories(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load stories',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            );
          }

          final List<StoryModel> allStories =
              snapshot.data ?? [];

          // Har user ki stories ko alag group karna.
          final Map<String, List<StoryModel>> userStories = {};

          for (final story in allStories) {
            userStories.putIfAbsent(
              story.uid,
              () => [],
            );

            userStories[story.uid]!.add(story);
          }

          // Stories ko purani se nayi order mein rakhna.
          for (final stories in userStories.values) {
            stories.sort(
              (a, b) => a.datePublished.compareTo(
                b.datePublished,
              ),
            );
          }

          // Current user ki stories.
          final List<StoryModel> myStories =
              userStories[uid] ?? [];

          // Doosre users ki stories.
          final otherUserIds = userStories.keys
              .where((storyUid) => storyUid != uid)
              .toList();

          return ListView(
            scrollDirection: Axis.horizontal,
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
