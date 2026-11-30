import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/blog_post.dart';

class BlogPostDetailScreen extends StatelessWidget {
  const BlogPostDetailScreen({super.key, required this.post});

  final BlogPost post;

  @override
  Widget build(BuildContext context) {
    final imageUrl = post.pictureLink?.trim() ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(post.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (imageUrl.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image_outlined),
                        Text('Gambar tidak dapat dimuat.'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(post.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          _BlogPostDetail(label: 'Konten', value: post.content),
          _BlogPostDetail(label: 'Kategori', value: post.category),
          if (post.createdAt != null)
            _BlogPostDetail(
              label: 'Tanggal dibuat',
              value: post.createdAt!.toIso8601String(),
            ),
          _BlogPostDetail(
            label: 'Star',
            value:
                '${post.starCount} star • ${post.isStarred ? 'Sudah diberi star' : 'Belum diberi star'}',
          ),
          _BlogPostDetail(
            label: 'URL Gambar',
            value: imageUrl.isEmpty ? 'Tidak ada gambar.' : imageUrl,
          ),
        ],
      ),
    );
  }
}

class _BlogPostDetail extends StatelessWidget {
  const _BlogPostDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          SelectableText(value),
        ],
      ),
    );
  }
}
