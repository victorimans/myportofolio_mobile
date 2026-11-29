import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/blog_post.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  for (final status in [400, 401, 403, 500]) {
    test('create reports API status $status', () async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('Rejected', status)),
      );
      addTearDown(api.close);
      await expectLater(
        api.createBlogPost(
          const BlogPost(title: 'Draft', content: 'Text'),
          token: 'token',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'status', status),
        ),
      );
    });
  }

  test(
    'create sends token and writable JSON and returns server post',
    () async {
      final api = ApiClient(
        baseUrl: 'https://example.com',
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/blog-posts/');
          expect(request.headers['Authorization'], 'Token fresh-token');
          expect(request.headers['Accept'], 'application/json');
          expect(
            request.headers['Content-Type'],
            startsWith('application/json'),
          );
          expect(jsonDecode(request.body), {
            'title': 'Draft',
            'content': 'Text',
            'category': 'ai',
            'picture_link': null,
          });
          return http.Response(
            '{"id":42,"title":"Server title","content":"Text"}',
            201,
          );
        }),
      );
      addTearDown(api.close);
      final post = await api.createBlogPost(
        const BlogPost(id: 5, title: 'Draft', content: 'Text', starCount: 3),
        token: 'fresh-token',
      );
      expect(post.id, 42);
      expect(post.title, 'Server title');
    },
  );
}
