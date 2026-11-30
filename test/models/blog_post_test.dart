import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/blog_post.dart';

void main() {
  group('BlogPost JSON contract', () {
    test('serializes only writable fields for create', () {
      final post = BlogPost(
        id: 42,
        title: 'Judul tulisan',
        content: 'Isi tulisan',
        category: 'web-development',
        pictureLink: 'https://example.com/blog.png',
        createdAt: DateTime.utc(2026, 11, 27, 12),
        starCount: 7,
        isStarred: true,
      );

      expect(post.toJson(), {
        'title': 'Judul tulisan',
        'content': 'Isi tulisan',
        'category': 'web-development',
        'picture_link': 'https://example.com/blog.png',
      });
    });

    for (final explicitNulls in [false, true]) {
      test(
        'uses defaults when optional fields are ${explicitNulls ? 'null' : 'absent'}',
        () {
          final post = BlogPost.fromJson({
            'title': 'Judul tulisan',
            'content': 'Isi tulisan',
            if (explicitNulls) ...{
              'id': null,
              'category': null,
              'picture_link': null,
              'created_at': null,
              'star_count': null,
              'is_starred': null,
            },
          });

          expect(post.id, isNull);
          expect(post.category, 'ai');
          expect(post.pictureLink, isNull);
          expect(post.createdAt, isNull);
          expect(post.starCount, 0);
          expect(post.isStarred, isFalse);
        },
      );
    }

    test('reads a complete DRF response with snake_case fields', () {
      final post = BlogPost.fromJson({
        'id': 42,
        'title': 'Judul tulisan',
        'content': 'Isi tulisan',
        'category': 'web-development',
        'picture_link': 'https://example.com/blog.png',
        'created_at': '2026-11-27T12:00:00Z',
        'star_count': 7,
        'is_starred': true,
      });

      expect(post.id, 42);
      expect(post.id, isA<int>());
      expect(post.title, 'Judul tulisan');
      expect(post.content, 'Isi tulisan');
      expect(post.category, 'web-development');
      expect(post.pictureLink, 'https://example.com/blog.png');
      expect(post.createdAt, DateTime.utc(2026, 11, 27, 12));
      expect(post.starCount, 7);
      expect(post.isStarred, isTrue);
    });
  });
}
