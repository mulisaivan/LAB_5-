import 'package:flutter/material.dart';
import '../models/post.dart';
import 'package:intl/intl.dart';

class PostDetailScreen extends StatelessWidget {
  final Post post;

  const PostDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(post.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [const Icon(Icons.person, size: 16), const SizedBox(width: 4), Text('By ${post.author}')]),
                  const SizedBox(height: 8),
                  Row(children: [const Icon(Icons.calendar_today, size: 16), const SizedBox(width: 4), Text(DateFormat('MMM dd, yyyy - hh:mm a').format(post.createdAt))]),
                  if (post.updatedAt != null) ...[
                    const SizedBox(height: 4),
                    Row(children: [const Icon(Icons.update, size: 16), const SizedBox(width: 4), Text('Updated: ${DateFormat('MMM dd, yyyy - hh:mm a').format(post.updatedAt!)}')]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Content', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(post.content, style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}