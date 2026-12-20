
import 'package:flutter/material.dart';

// SharePostScreen post ko doosre users ke saath share karne ka interface hai.
class SharePostScreen extends StatefulWidget {
  const SharePostScreen({super.key});

  @override
  State<SharePostScreen> createState() => _SharePostScreenState();
}

class _SharePostScreenState extends State<SharePostScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Screen ka title show karne ke liye.
        title: const Text(
          'Share Post',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Users search karne ke liye search field.
            TextField(
              decoration: InputDecoration(
                hintText: 'Search users...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),

            const SizedBox(height: 20),

            // Suggested users section ka heading.
            const Text(
              'Suggested',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // Users list Step 3 mein Firestore se show hogi.
            const Expanded(
              child: Center(
                child: Text(
                  'Suggested users will appear here',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),

            // Selected users ko post send karne ka button.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: null,
                child: const Text('Send'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

