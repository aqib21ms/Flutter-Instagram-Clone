
import 'package:flutter/material.dart';
import 'package:instagram/resources/follow_methods.dart';

class FollowButton extends StatefulWidget {
  // Jis user ko follow karna hai uski Firebase UID.
  final String targetUid;

  const FollowButton({
    super.key,
    required this.targetUid,
  });

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  // User follow hai ya nahi.
  bool isFollowing = false;

  // Button ki loading state.
  bool isLoading = true;

  // Follow aur Unfollow ke Firebase methods.
  final FollowMethods followMethods = FollowMethods();

  @override
  void initState() {
    super.initState();

    // Screen open hone par check karna ke user already follow hai ya nahi.
    checkFollowingStatus();
  }

  // Firebase se current following status check karna.
  Future<void> checkFollowingStatus() async {
    try {
      final result = await followMethods.isFollowing(widget.targetUid);

      if (!mounted) return;

      setState(() {
        isFollowing = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  // Follow ya Unfollow button ka action.
  Future<void> toggleFollow() async {
    setState(() {
      isLoading = true;
    });

    // Agar already follow hai to unfollow, warna follow.
    final result = isFollowing
        ? await followMethods.unfollowUser(widget.targetUid)
        : await followMethods.followUser(widget.targetUid);

    if (!mounted) return;

    if (result == 'success') {
      setState(() {
        isFollowing = !isFollowing;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading ke waqt progress indicator show karna.
    if (isLoading) {
      return const SizedBox(
        height: 36,
        width: 100,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.blue,
          ),
        ),
      );
    }

    // Follow aur Following button UI.
    return SizedBox(
      width: 120,
      height: 36,
      child: ElevatedButton(
        onPressed: toggleFollow,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isFollowing ? Colors.grey[800] : Colors.blue,
          foregroundColor: Colors.white,
        ),
        child: Text(
          isFollowing ? 'Following' : 'Follow',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
