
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

    // Screen open hone par existing following status check karna.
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

    // Already follow hai to unfollow, warna follow karna.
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
    // Loading ke waqt button ka size same rakhna.
    return SizedBox(
      width: 120,
      height: 38,
      child: ElevatedButton(
        onPressed: isLoading ? null : toggleFollow,

        // Follow aur Following ke liye different colors.
        style: ElevatedButton.styleFrom(
          backgroundColor: isFollowing
              ? const Color(0xFF262626)
              : const Color(0xFF0095F6),
          foregroundColor: Colors.white,
          disabledBackgroundColor: isFollowing
              ? const Color(0xFF262626)
              : const Color(0xFF0095F6),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),

            // Following button par subtle border show karna.
            side: isFollowing
                ? const BorderSide(color: Colors.white24)
                : BorderSide.none,
          ),
        ),

        // Loading, Follow aur Following states ka content.
        child: isLoading
            ? const SizedBox(
                height: 17,
                width: 17,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                isFollowing ? 'Following' : 'Follow',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
