import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/blog_post.dart';

class BlogPostDetailScreen extends StatelessWidget {
  const BlogPostDetailScreen({super.key, required this.post});

  final BlogPost post;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(post.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(post.category),
            if (post.createdAt != null) Text(post.createdAt!.toIso8601String()),
            Text(
              '${post.starCount} star • ${post.isStarred ? 'Sudah diberi star' : 'Belum diberi star'}',
            ),
            const SizedBox(height: 16),
            if (post.pictureLink?.trim().isNotEmpty ?? false) ...[
              Text(post.pictureLink!),
              Image.network(
                post.pictureLink!,
                height: 200,
                fit: BoxFit.contain,
                errorBuilder: (_, error, stackTrace) =>
                    const Text('Gambar tidak dapat dimuat.'),
              ),
            ] else
              const Text('Tidak ada gambar.'),
            const SizedBox(height: 16),
            Text(post.content),
          ],
        ),
      ),
    );
  }
}
