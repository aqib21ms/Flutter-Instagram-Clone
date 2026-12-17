
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:instagram/models/story.dart';
import 'package:instagram/resources/story_methods.dart';
import 'package:instagram/screens/add_story_screen.dart';

class Stories extends StatelessWidget {
  const Stories({super.key});

  // Current logged-in user ki UID.
  final String currentUid = '';

  // Your story par click karne se AddStoryScreen open hogi.
  void openAddStoryScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddStoryScreen(),
      ),
    );
  }

  // Story circle aur username display karna.
  Widget buildStoryItem({
    required String username,
    required String photoUrl,
    required bool isYourStory,
    required BuildContext context,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          GestureDetector(
            onTap: isYourStory
                ? () => openAddStoryScreen(context)
                : null,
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

                // Sirf apni story par plus icon show karna.
                if (isYourStory)
                  Positioned(
                    right: 0,
                    bottom: 0,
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
    // Current user ki UID hasil karna.
    final String uid =
        FirebaseAuth.instance.currentUser!.uid;

    return SizedBox(
      height: 105,
      child: StreamBuilder<List<StoryModel>>(
        // Firebase se active stories ki live stream.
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

          // Har user ki sirf ek story circle mein show karna.
          final Map<String, StoryModel> uniqueStories = {};

          StoryModel? myStory;

          for (final story in allStories) {
            if (story.uid == uid) {
              myStory ??= story;
            } else {
              uniqueStories.putIfAbsent(
                story.uid,
                () => story,
              );
            }
          }

          final List<StoryModel> otherStories =
              uniqueStories.values.toList();

          return ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // Apna story circle hamesha sab se pehle.
              buildStoryItem(
                username: 'Your story',
                photoUrl: myStory?.photoUrl ?? '',
                isYourStory: true,
                context: context,
              ),

              // Firebase se doosre users ki stories.
              ...otherStories.map((story) {
                return buildStoryItem(
                  username: story.username,
                  photoUrl: story.photoUrl,
                  isYourStory: false,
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
